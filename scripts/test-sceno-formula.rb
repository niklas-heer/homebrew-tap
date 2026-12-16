require "minitest/autorun"
require_relative "sceno-formula"

class ScenoFormulaTest < Minitest::Test
  def setup
    @names = ScenoFormula::TARGETS.map { |target| "sceno_#{target}.tar.gz" }
    @release = { "tag_name" => "v0.1.0", "draft" => false, "prerelease" => false,
                 "assets" => (@names + ["SHA256SUMS"]).map { |name| { "name" => name } } }
    @manifest = @names.each_with_index.map { |name, index| "#{index.to_s * 64}  #{name}\n" }.join
  end

  def test_complete_release_binds_each_url_to_its_own_checksum
    formula = ScenoFormula.render(@release, @manifest)
    refute_includes formula, "version \"", "Homebrew reads the version from the release URLs"
    @names.each_with_index do |name, index|
      assert_match(%r{/v0\.1\.0/#{Regexp.escape(name)}"\n\s+sha256 "#{index.to_s * 64}"}, formula)
    end
    assert_equal 4, formula.scan('sha256 "').size
  end

  def test_rejects_incomplete_or_malformed_checksums
    ["", @manifest.lines.drop(1).join, @manifest + @manifest.lines.first,
     @manifest.sub("0" * 64, "invalid"), @manifest + "#{'f' * 64}  extra.tar.gz\n"].each do |manifest|
      assert_raises(RuntimeError) { ScenoFormula.render(@release, manifest) }
    end
  end

  def test_rejects_missing_assets_and_unpublished_versions
    [@release.merge("draft" => true), @release.merge("prerelease" => true),
     @release.merge("tag_name" => "v1.0.0; bad"), @release.merge("assets" => [])].each do |release|
      assert_raises(RuntimeError) { ScenoFormula.render(release, @manifest) }
    end
  end
end
