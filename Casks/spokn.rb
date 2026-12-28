cask "spokn" do
  version "0.5.0,10"
  sha256 "598d57fae6ce78779d1eec8975c0a9c9c2e1649d297d072ef7d22c5c07719860"

  url "https://github.com/niklas-heer/spokn-tts/releases/download/v#{version.csv.first}/Spokn-#{version.csv.first}-#{version.csv.second}.zip"
  name "Spokn"
  desc "Text-to-speech reader with karaoke-style highlighting"
  homepage "https://github.com/niklas-heer/spokn-tts"

  livecheck do
    url "https://github.com/niklas-heer/spokn-tts/releases/latest/download/appcast.xml"
    strategy :sparkle
  end

  auto_updates true
  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "Spokn.app"

  zap trash: [
    "~/Library/Application Support/Spokn",
    "~/Library/Caches/com.niklasheer.spokn",
    "~/Library/HTTPStorages/com.niklasheer.spokn",
    "~/Library/HTTPStorages/com.niklasheer.spokn.binarycookies",
    "~/Library/Preferences/com.niklasheer.spokn.plist",
  ]
end
