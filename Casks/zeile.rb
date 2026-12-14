cask "zeile" do
  version "1.3.0,1"
  sha256 "5a71ff88e249a0a1ee3188a3eb4aa9df6c0694dbb5287253ba2f0fdb4db817a5"

  url "https://github.com/niklas-heer/zeile/releases/download/v#{version.csv.first}/Zeile-#{version.csv.first}-#{version.csv.second}.zip"
  name "Zeile"
  desc "GPU-rendered modal code editor in Rust powered by Rune and Morrow"
  homepage "https://github.com/niklas-heer/zeile"

  livecheck do
    url :url
    regex(/^Zeile[._-]v?(\d+(?:\.\d+)+)[._-](\d+)\.zip$/i)
    strategy :github_releases do |json, regex|
      json.flat_map do |release|
        next [] if release["draft"] || release["prerelease"]

        Array(release["assets"]).filter_map do |asset|
          match = asset["name"]&.match(regex)
          next if match.blank?

          "#{match[1]},#{match[2]}"
        end
      end
    end
  end

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "Zeile.app"
  binary "#{appdir}/Zeile.app/Contents/MacOS/zeile"

  postflight do
    system_command "/usr/bin/xattr",
                   args: ["-w", "com.niklasheer.zeile.homebrew", "1", "#{appdir}/Zeile.app"]
  end

  zap trash: [
    "~/.config/zeile",
    "~/.local/share/zeile",
    "~/Library/Saved Application State/com.niklasheer.zeile.savedState",
  ]
end
