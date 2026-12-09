require "minitest/autorun"
require_relative "morrow-formula"

class MorrowFormulaTest < Minitest::Test
  def setup
    @names = MorrowFormula::TARGETS.map { |target| "morrow-0.6.0-#{target}.tar.gz" }
    @release = { "tag_name" => "v0.6.0", "draft" => false, "prerelease" => false,
                 "assets" => (@names + ["morrow-0.6.0-x86_64-pc-windows-gnu.zip", "SHA256SUMS"]).map { |name| { "name" => name } } }
    @manifest = @names.each_with_index.map { |name, index| "#{index.to_s * 64}  ./#{name}\n" }.join +
                "#{'9' * 64}  ./morrow-0.6.0-x86_64-pc-windows-gnu.zip\n"
  end

  def test_complete_release_binds_each_url_to_its_own_checksum
    formula = MorrowFormula.render(@release, @manifest)
    refute_includes formula, "version \"", "Homebrew reads the version from the release URLs"
    @names.each_with_index do |name, index|
      assert_match(%r{/v0\.6\.0/#{Regexp.escape(name)}"\n\s+sha256 "#{index.to_s * 64}"}, formula)
    end
    assert_equal 4, formula.scan('sha256 "').size
    assert_includes formula, 'std_cargo_args(path: "crates/morrow-cli")'
    assert_includes formula, 'system "cargo", "rustc", "--release", "--locked", "-p", "morrow-ffi", "--lib"'
    assert_includes formula, 'lib.install "target/release/libmorrow_ffi.a"'
    assert_includes formula, 'lib.install "target/release/#{shared_library("libmorrow_ffi")}"'
  end

  def test_accepts_manifest_without_dot_slash_prefix
    plain_manifest = @manifest.gsub("  ./", "  ")
    assert_equal MorrowFormula.render(@release, @manifest), MorrowFormula.render(@release, plain_manifest)
  end

  def test_rejects_incomplete_or_malformed_checksums
    ["", @manifest.lines.drop(1).join, @manifest + @manifest.lines.first,
     @manifest.sub("0" * 64, "invalid")].each do |manifest|
      assert_raises(RuntimeError) { MorrowFormula.render(@release, manifest) }
    end
  end

  def test_rejects_missing_assets_and_unpublished_versions
    [@release.merge("draft" => true), @release.merge("prerelease" => true),
     @release.merge("tag_name" => "v1.0.0; bad"), @release.merge("assets" => [])].each do |release|
      assert_raises(RuntimeError) { MorrowFormula.render(release, @manifest) }
    end
  end
end
