require "minitest/autorun"
require_relative "yearwood-formula"

class YearwoodFormulaTest < Minitest::Test
  def setup
    @names = YearwoodFormula::TARGETS.map { |target| "yearwood-v0.2.0-#{target}.tar.gz" }
    @release = { "tag_name" => "v0.2.0", "draft" => false, "prerelease" => false,
                 "assets" => (@names + ["SHA256SUMS"]).map { |name| { "name" => name, "digest" => "sha256:#{'a' * 64}" } } }
    @manifest = @names.map { |name| "#{'a' * 64}  ./#{name}\n" }.join
  end

  def test_complete_release
    manifest = @manifest + "#{'b' * 64}  refunds.html\n"
    formula = YearwoodFormula.render(@release, manifest)
    refute_includes formula, 'b' * 64
    assert_includes formula, "x86_64-unknown-linux-musl.tar.gz"
    assert_includes formula, 'version "0.2.0"'
    @names.each { |name| assert_includes formula, name }
    assert_equal 4, formula.scan('sha256 "').size
  end

  def test_rejects_incomplete_or_malformed_checksums
    ["", @manifest.lines.drop(1).join, @manifest + @manifest.lines.first,
     @manifest.sub('a' * 64, 'b' * 64), @manifest.sub('a' * 64, 'invalid')].each do |manifest|
      assert_raises(RuntimeError) { YearwoodFormula.render(@release, manifest) }
    end
  end

  def test_rejects_missing_assets_and_unpublished_versions
    [@release.merge("draft" => true), @release.merge("prerelease" => true),
     @release.merge("tag_name" => 'v1.0.0; bad'), @release.merge("assets" => [])].each do |release|
      assert_raises(RuntimeError) { YearwoodFormula.render(release, @manifest) }
    end
  end
end
