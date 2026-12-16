require "json"

module ScenoFormula
  TARGETS = %w[darwin_arm64 darwin_amd64 linux_arm64 linux_amd64].freeze

  def self.render(release, manifest)
    tag = release.fetch("tag_name")
    raise "Expected a published stable vX.Y.Z release" unless tag.match?(/\Av\d+\.\d+\.\d+\z/) &&
                                                            release["draft"] == false && release["prerelease"] == false

    names = TARGETS.map { |target| "sceno_#{target}.tar.gz" }
    assets = release.fetch("assets").map { |asset| asset.fetch("name") }
    raise "Release is missing required assets" unless (names + ["SHA256SUMS"] - assets).empty?

    checksums = {}
    manifest.each_line do |line|
      match = line.chomp.match(/\A([a-f0-9]{64})  (?:\.\/)?([^\/]+)\z/)
      raise "Invalid checksum entry" unless match
      raise "Duplicate checksum" if checksums.key?(match[2])

      checksums[match[2]] = match[1]
    end
    raise "Checksums must cover exactly the four release archives" unless checksums.keys.sort == names.sort

    stanzas = TARGETS.each_slice(2).with_index.map do |targets, index|
      platform = index.zero? ? "macos" : "linux"
      requirement = index.zero? ? "    depends_on macos: :ventura\n\n" : ""
      architectures = targets.each_with_index.map do |target, arch|
        name = "sceno_#{target}.tar.gz"
        <<~RUBY.chomp
          on_#{arch.zero? ? "arm" : "intel"} do
            url "https://github.com/niklas-heer/sceno/releases/download/#{tag}/#{name}"
            sha256 "#{checksums.fetch(name)}"
          end
        RUBY
      end.join("\n\n").lines.map { |line| line.strip.empty? ? "\n" : "    #{line}" }.join
      "  on_#{platform} do\n#{requirement}#{architectures}\n  end"
    end.join("\n\n")

    <<~RUBY
      class Sceno < Formula
        desc "Declarative architecture diagrams and slide decks from KDL"
        homepage "https://github.com/niklas-heer/sceno"
        license "MIT"

      #{stanzas}

        def install
          bin.install "sceno"
        end

        test do
          assert_match version.to_s, shell_output("\#{bin}/sceno version")
          assert_match "agent handbook", shell_output("\#{bin}/sceno docs --json")
        end
      end
    RUBY
  end
end

if $PROGRAM_NAME == __FILE__
  abort "Usage: ruby sceno-formula.rb release.json SHA256SUMS" unless ARGV.length == 2
  puts ScenoFormula.render(JSON.parse(File.read(ARGV[0])), File.read(ARGV[1]))
end
