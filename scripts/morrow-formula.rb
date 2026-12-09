require "json"

module MorrowFormula
  TARGETS = %w[aarch64-apple-darwin x86_64-apple-darwin aarch64-unknown-linux-gnu x86_64-unknown-linux-gnu].freeze

  def self.render(release, manifest)
    tag = release.fetch("tag_name")
    raise "Expected a published stable vX.Y.Z release" unless tag.match?(/\Av\d+\.\d+\.\d+\z/) &&
                                                            release["draft"] == false && release["prerelease"] == false

    ver = tag.delete_prefix("v")
    names = TARGETS.map { |target| "morrow-#{ver}-#{target}.tar.gz" }
    assets = release.fetch("assets").map { |asset| asset.fetch("name") }
    raise "Release is missing required assets" unless (names + ["SHA256SUMS"] - assets).empty?

    checksums = {}
    manifest.each_line do |line|
      match = line.chomp.match(/\A([a-f0-9]{64})  (?:\.\/)?([^\/]+)\z/)
      raise "Invalid checksum entry" unless match
      raise "Duplicate checksum" if checksums.key?(match[2])

      checksums[match[2]] = match[1]
    end
    raise "Checksums must cover all four macOS/Linux release archives" unless (names - checksums.keys).empty?

    stanzas = TARGETS.each_slice(2).with_index.map do |targets, index|
      platform = index.zero? ? "macos" : "linux"
      architectures = targets.each_with_index.map do |target, arch|
        name = "morrow-#{ver}-#{target}.tar.gz"
        <<~RUBY.chomp
          on_#{arch.zero? ? "arm" : "intel"} do
            url "https://github.com/morrow-lang/morrow/releases/download/#{tag}/#{name}"
            sha256 "#{checksums.fetch(name)}"
          end
        RUBY
      end.join("\n\n").lines.map { |line| line.strip.empty? ? "\n" : "    #{line}" }.join
      "  on_#{platform} do\n#{architectures}\n  end"
    end.join("\n\n")

    <<~RUBY
      class Morrow < Formula
        desc "Tiny, statically typed, deterministic, sandboxed embeddable language"
        homepage "https://morrow-lang.org"
        license "MIT"

        head do
          url "https://github.com/morrow-lang/morrow.git", branch: "main"

          depends_on "rust" => :build
        end

      #{stanzas}

        def install
          if build.head?
            system "cargo", "install", *std_cargo_args(path: "crates/morrow-cli")
            system "cargo", "rustc", "--release", "--locked", "-p", "morrow-ffi", "--lib"
            include.install "c/include/morrow.h", "cpp/include/morrow.hpp"
            lib.install "target/release/libmorrow_ffi.a"
            lib.install "target/release/\#{shared_library("libmorrow_ffi")}"
            (pkgshare/"std").install Dir["crates/morrow-std/std/*.mr"]
          else
            bin.install "bin/morrow"
            include.install Dir["include/*"]
            lib.install Dir["lib/*"]
            (pkgshare/"std").install Dir["std/*.mr"]
          end
        end

        def caveats
          return unless OS.linux?

          <<~EOS
            The Linux release binaries require host glibc 2.39 or newer.
          EOS
        end

        test do
          expected = build.head? ? "morrow " : "morrow \#{version}"
          assert_match expected, shell_output("\#{bin}/morrow --version")
          assert_equal "3", shell_output("\#{bin}/morrow run -e '1 + 2'").strip
          assert_path_exists include/"morrow.h"
          assert_path_exists pkgshare/"std/math.mr"
        end
      end
    RUBY
  end
end

if $PROGRAM_NAME == __FILE__
  abort "Usage: ruby morrow-formula.rb release.json SHA256SUMS" unless ARGV.length == 2
  puts MorrowFormula.render(JSON.parse(File.read(ARGV[0])), File.read(ARGV[1]))
end
