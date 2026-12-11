cask "zeile" do
  version "0.5.1,1"
  sha256 "4350f76232ff01244850a9f7d7cf612eaf366983946f5d5876cb0ee0ae32760b"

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
