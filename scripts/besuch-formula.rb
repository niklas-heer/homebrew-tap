require "json"

module BesuchFormula
  TARGETS = %w[aarch64-apple-darwin x86_64-apple-darwin aarch64-unknown-linux-musl x86_64-unknown-linux-musl].freeze

  def self.render(release, manifest)
    tag = release.fetch("tag_name")
    raise "Expected a published stable vX.Y.Z release" unless tag.match?(/\Av\d+\.\d+\.\d+\z/) &&
                                                            release["draft"] == false && release["prerelease"] == false

    version = tag.delete_prefix("v")
    names = TARGETS.map { |target| "besuch-#{version}-#{target}.tar.gz" }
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
      architectures = targets.each_with_index.map do |target, arch|
        name = "besuch-#{version}-#{target}.tar.gz"
        <<~RUBY.chomp
          on_#{arch.zero? ? "arm" : "intel"} do
            url "https://github.com/morrow-lang/besuch/releases/download/#{tag}/#{name}"
            sha256 "#{checksums.fetch(name)}"
          end
        RUBY
      end.join("\n\n").lines.map { |line| line.strip.empty? ? "\n" : "    #{line}" }.join
      "  on_#{platform} do\n#{architectures}\n  end"
    end.join("\n\n")

    <<~RUBY
      class Besuch < Formula
        desc "Run small scripts from GitHub and choose what they may do"
        homepage "https://besuch.nheer.io"
        license "MIT"

      #{stanzas}

        def install
          bin.install "besuch", "besuch-window"
          pkgshare.install "examples"
          prefix.install "THIRD_PARTY_LICENSES.txt"
        end

        test do
          assert_match "besuch \#{version}", shell_output("\#{bin}/besuch --version")
          (testpath/"notes.txt").write "one\\ntwo\\n"
          script = pkgshare/"examples/report.mr"
          # Besuch 0.1.0 counts /var/tmp, where Homebrew tests on Linux, as a system folder.
          run = "\#{bin}/besuch run --accept medium --block 'exec git'"
          assert_match "2 lines", shell_output("\#{run} \#{script} notes.txt")
          # A built app runs without the command that made it.
          system bin/"besuch", "build", "-o", "report", script
          assert_match "2 lines", shell_output("./report notes.txt")
          # Besuch starts this program for its windows. Without a question it closes at once.
          # On Linux it needs glibc 2.35. On older systems, Besuch asks in the terminal.
          window_runs = OS.mac? || OS::Linux::Glibc.system_version >= "2.35"
          pipe_output("\#{bin}/besuch-window ask", "", 0) if window_runs
        end
      end
    RUBY
  end
end

if $PROGRAM_NAME == __FILE__
  abort "Usage: ruby besuch-formula.rb release.json SHA256SUMS" unless ARGV.length == 2
  puts BesuchFormula.render(JSON.parse(File.read(ARGV[0])), File.read(ARGV[1]))
end
