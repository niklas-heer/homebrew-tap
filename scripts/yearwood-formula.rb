require "json"

module YearwoodFormula
  TARGETS = %w[aarch64-apple-darwin x86_64-apple-darwin aarch64-unknown-linux-gnu x86_64-unknown-linux-musl].freeze

  def self.render(release, manifest)
    tag = release.fetch("tag_name")
    raise "Expected a published stable vX.Y.Z release" unless tag.match?(/\Av\d+\.\d+\.\d+\z/) &&
                                                            release["draft"] == false && release["prerelease"] == false

    names = TARGETS.map { |target| "yearwood-#{tag}-#{target}.tar.gz" }
    assets = release.fetch("assets").to_h { |asset| [asset.fetch("name"), asset] }
    raise "Release is missing required assets" unless (names + ["SHA256SUMS"] - assets.keys).empty?

    checksums = {}
    manifest.each_line do |line|
      match = line.chomp.match(/\A([a-f0-9]{64})  (?:\.\/)?([^\/]+)\z/)
      raise "Invalid checksum entry" unless match
      raise "Duplicate checksum" if checksums.key?(match[2])

      checksums[match[2]] = match[1]
    end
    names.each do |name|
      raise "Missing checksum for #{name}" unless checksums.key?(name)
      raise "Release digest mismatch for #{name}" unless assets.fetch(name)["digest"] == "sha256:#{checksums.fetch(name)}"
    end

    stanzas = TARGETS.each_slice(2).with_index.map do |targets, index|
      platform = index.zero? ? "macos" : "linux"
      requirement = index.zero? ? "    depends_on macos: :sequoia\n\n" : ""
      architectures = targets.each_with_index.map do |target, arch|
        name = "yearwood-#{tag}-#{target}.tar.gz"
        <<~RUBY.chomp
            on_#{arch.zero? ? "arm" : "intel"} do
              url "https://github.com/niklas-heer/yearwood/releases/download/#{tag}/#{name}"
              sha256 "#{checksums.fetch(name)}"
            end
        RUBY
      end.join("\n\n").lines.map { |line| line.strip.empty? ? "\n" : "    #{line}" }.join
      "  on_#{platform} do\n#{requirement}#{architectures}\n  end"
    end.join("\n\n")

    <<~RUBY
      class Yearwood < Formula
        desc "Embedded database with writable branches and replayable history"
        homepage "https://github.com/niklas-heer/yearwood"
        version "#{tag.delete_prefix('v')}"
        license "MIT"

      #{stanzas}

        def install
          bin.install "yearwood"
          doc.install "README.md", "docs", "licenses"
        end

        test do
          assert_match version.to_s, shell_output("\#{bin}/yearwood --version")
          system bin/"yearwood", "pricing", "shop.db", "refunds.html"
          assert_path_exists testpath/"refunds.html"
          system bin/"yearwood", "verify", "shop.db"
        end
      end
    RUBY
  end
end

if $PROGRAM_NAME == __FILE__
  abort "Usage: ruby yearwood-formula.rb release.json SHA256SUMS" unless ARGV.length == 2
  puts YearwoodFormula.render(JSON.parse(File.read(ARGV[0])), File.read(ARGV[1]))
end
