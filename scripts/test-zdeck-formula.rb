require "minitest/autorun"
require_relative "zdeck-formula"

class ZdeckFormulaTest < Minitest::Test
  def setup
    @names = ZdeckFormula::TARGETS.map { |target| "zdeck-v0.3.1-#{target}.tar.gz" }
    @release = { "tag_name" => "v0.3.1", "draft" => false, "prerelease" => false,
                 "assets" => (@names + ["SHA256SUMS"]).map { |name| { "name" => name } } }
    @manifest = @names.each_with_index.map { |name, index| "#{index.to_s * 64}  ./#{name}\n" }.join
  end

  def test_complete_release_binds_each_url_to_its_own_checksum
    formula = ZdeckFormula.render(@release, @manifest)
    refute_includes formula, "version \"", "Homebrew reads the version from the release URLs"
    @names.each_with_index do |name, index|
      assert_match(%r{/v0\.3\.1/#{Regexp.escape(name)}"\n\s+sha256 "#{index.to_s * 64}"}, formula)
    end
    assert_equal 4, formula.scan('sha256 "').size
  end

  def test_metadata_matches_homebrew_rules
    formula = ZdeckFormula.render(@release, @manifest)
    assert_includes formula, %(\n  homepage "https://zdeck.nheer.io"\n)
    desc = formula[/^  desc "(.+)"$/, 1]
    assert_equal "Interactive Bash and Zsh prompt with completions and task discovery", desc
    assert_operator desc.length, :<=, 80
    refute_match(/\A(an?|the|zdeck)\b|\.\z/i, desc)
  end

  # `zdeck completions` exists since v1.2.0, so every build installs the scripts.
  def test_every_build_generates_completions
    assert_equal [[:system, "cargo", "install", "crates/zdeck-cli"], [:completions, "bin/zdeck", "completions"]],
                 evaluate(head: true).tap(&:install).calls
    assert_equal [[:bin_install, "zdeck"], [:completions, "bin/zdeck", "completions"]],
                 evaluate(head: false).tap(&:install).calls
  end

  def test_caveats_show_usage_everywhere_and_glibc_only_for_linux_releases
    [[true, true], [true, false], [false, true], [false, false]].each do |linux, head|
      caveats = evaluate(linux: linux, head: head).caveats
      assert_includes caveats, "Run `zdeck` to start your shell."
      assert_includes caveats, "`zdeck --shell bash` or `zdeck --shell zsh`"
      assert caveats.end_with?("\n")
      assert_equal linux && !head, caveats.include?("\nThe Linux release binaries require host glibc 2.39 or newer.\n")
    end
  end

  def test_formula_test_exercises_shells_and_the_morrow_plugin_runtime
    test_block = ZdeckFormula.render(@release, @manifest)[/^  test do\n.*?^  end$/m]
    ['shell_output("#{bin}/zdeck --version")', 'shell_output("#{bin}/zdeck themes")',
     'shells << "zsh" if OS.mac?', 'zdeck doctor --shell #{shell} --json',
     'system bin/"zdeck", "plugins", "new", "demo", "--dir", testpath',
     'shell_output("#{bin}/zdeck plugins test #{testpath}/demo.mr --json")',
     'assert_path_exists bash_completion/"zdeck"', 'assert_path_exists zsh_completion/"_zdeck"',
     'assert_path_exists fish_completion/"zdeck.fish"',
     'assert plugin_report.fetch("ok")', 'assert_operator plugin_report.fetch("passed"), :>, 0'].each do |line|
      assert_includes test_block, line
    end
  end

  def test_accepts_manifest_without_dot_slash_prefix
    plain_manifest = @manifest.gsub("  ./", "  ")
    assert_equal ZdeckFormula.render(@release, @manifest), ZdeckFormula.render(@release, plain_manifest)
  end

  def test_rejects_incomplete_or_malformed_checksums
    ["", @manifest.lines.drop(1).join, @manifest + @manifest.lines.first,
     @manifest.sub("0" * 64, "invalid"), @manifest + "#{'f' * 64}  extra.tar.gz\n"].each do |manifest|
      assert_raises(RuntimeError) { ZdeckFormula.render(@release, manifest) }
    end
  end

  def test_rejects_missing_assets_and_unpublished_versions
    [@release.merge("draft" => true), @release.merge("prerelease" => true),
     @release.merge("tag_name" => "v1.0.0; bad"), @release.merge("assets" => [])].each do |release|
      assert_raises(RuntimeError) { ZdeckFormula.render(release, @manifest) }
    end
  end

  private

  # Load the rendered formula against a minimal stand-in for Homebrew's DSL, so
  # the tests check what `install` and `caveats` do rather than how they read.
  def evaluate(head:, linux: true)
    sandbox = Module.new
    sandbox.const_set(:OS, Module.new { define_singleton_method(:linux?) { linux } })
    sandbox.const_set(:Formula, FakeFormula)
    sandbox.module_eval(ZdeckFormula.render(@release, @manifest))
    sandbox.const_get(:Zdeck).new(head)
  end

  class FakeFormula
    %i[desc homepage license head on_macos on_linux test].each do |stanza|
      define_singleton_method(stanza) { |*_args, **_options, &_block| }
    end

    attr_reader :calls

    def initialize(head)
      @head = head
      @calls = []
    end

    def build = Struct.new(:head?).new(@head)

    def bin
      calls = @calls
      Object.new.tap do |directory|
        directory.define_singleton_method(:install) { |file| calls << [:bin_install, file] }
        directory.define_singleton_method(:/) { |file| "bin/#{file}" }
      end
    end

    def std_cargo_args(path:) = [path]
    def system(*command) = @calls << [:system, *command]
    def generate_completions_from_executable(*command) = @calls << [:completions, *command]
  end
end
