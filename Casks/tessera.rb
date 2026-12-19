cask "tessera" do
  version "0.1.0"
  sha256 "fb46d2fdb81e6aa44f2edf9ae1e04ab8c5ccd1091979efca2a2cc9f10afb59eb"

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
