require "json"

module ZdeckFormula
  TARGETS = %w[aarch64-apple-darwin x86_64-apple-darwin aarch64-unknown-linux-gnu x86_64-unknown-linux-gnu].freeze

  def self.render(release, manifest)
    tag = release.fetch("tag_name")
    raise "Expected a published stable vX.Y.Z release" unless tag.match?(/\Av\d+\.\d+\.\d+\z/) &&
                                                            release["draft"] == false && release["prerelease"] == false

    names = TARGETS.map { |target| "zdeck-#{tag}-#{target}.tar.gz" }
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
        name = "zdeck-#{tag}-#{target}.tar.gz"
        <<~RUBY.chomp
          on_#{arch.zero? ? "arm" : "intel"} do
            url "https://github.com/niklas-heer/zdeck/releases/download/#{tag}/#{name}"
            sha256 "#{checksums.fetch(name)}"
          end
        RUBY
      end.join("\n\n").lines.map { |line| line.strip.empty? ? "\n" : "    #{line}" }.join
      "  on_#{platform} do\n#{architectures}\n  end"
    end.join("\n\n")

    <<~RUBY
      class Zdeck < Formula
        desc "Interactive Bash and Zsh prompt with completions and task discovery"
        homepage "https://zdeck.nheer.io"
        license "MIT"

        head do
          url "https://github.com/niklas-heer/zdeck.git", branch: "main"

          depends_on "rust" => :build
        end

      #{stanzas}

        def install
          if build.head?
            system "cargo", "install", *std_cargo_args(path: "crates/zdeck-cli")
          else
            bin.install "zdeck"
          end
          generate_completions_from_executable(bin/"zdeck", "completions")
        end

        def caveats
          text = <<~EOS
            Run `zdeck` to start your shell. Choose Bash or Zsh explicitly with
            `zdeck --shell bash` or `zdeck --shell zsh`.
          EOS
          text += "The Linux release binaries require host glibc 2.39 or newer.\\n" if OS.linux? && !build.head?
          text
        end

        test do
          expected = build.head? ? "zdeck " : "zdeck \#{version}"
          assert_match expected, shell_output("\#{bin}/zdeck --version")
          assert_match "tokyo-night", shell_output("\#{bin}/zdeck themes")
          assert_path_exists bash_completion/"zdeck"
          assert_path_exists zsh_completion/"_zdeck"
          assert_path_exists fish_completion/"zdeck.fish"

          shells = ["bash"]
          shells << "zsh" if OS.mac?
          shells.each do |shell|
            report = JSON.parse(shell_output("\#{bin}/zdeck doctor --shell \#{shell} --json"))
            assert report.fetch("healthy")
          end

          # The starter plugin runs its own tests in the embedded Morrow runtime.
          system bin/"zdeck", "plugins", "new", "demo", "--dir", testpath
          plugin_report = JSON.parse(shell_output("\#{bin}/zdeck plugins test \#{testpath}/demo.mr --json"))
          assert plugin_report.fetch("ok")
          assert_operator plugin_report.fetch("passed"), :>, 0
        end
      end
    RUBY
  end
end

if $PROGRAM_NAME == __FILE__
  abort "Usage: ruby zdeck-formula.rb release.json SHA256SUMS" unless ARGV.length == 2
  puts ZdeckFormula.render(JSON.parse(File.read(ARGV[0])), File.read(ARGV[1]))
end
