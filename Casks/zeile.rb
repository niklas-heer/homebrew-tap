cask "zeile" do
  version "1.8.1,1"
  sha256 "73614fa91845c556d51bbc8308fe83fbe55f22899c23131798d4b4b8f3c73d39"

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

  zap trash: [
    "~/.config/zeile",
    "~/.local/share/zeile",
    "~/Library/Saved Application State/com.niklasheer.zeile.savedState",
  ]
end
