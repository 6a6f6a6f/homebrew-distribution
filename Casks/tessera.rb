cask "tessera" do
  version "0.1.0"
  sha256 "4661e080f31ee2019557ef33eefc2d473a80135b37e16340f3ec54bb776ec66e"

  url "https://assets.jojo.dev.br/tessera/#{version}/Tessera-#{version}-osx-arm64.dmg"
  name "Tessera"
  desc "Disk usage explorer with an interactive treemap"
  homepage "https://jojo.dev.br/products/tessera/"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "Tessera.app"

  caveats <<~EOS
    Tessera is ad hoc signed without Developer ID or notarization.
    Gatekeeper may block the first launch. See https://support.apple.com/102445.
  EOS
end
