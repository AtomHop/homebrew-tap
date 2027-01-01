cask "atomhop-desktop" do
  version "0.1.0-alpha.5"
  sha256 "70216cd5c5ae04ec2fe4751801fd740e8a0f0f087e19f1ee1d0b943c38b5a49a"

  url "https://github.com/AtomHop/atomhop-desktop/releases/download/v#{version}/AtomHop-v#{version}-macos-arm64.zip"
  name "AtomHop"
  desc "Manage local proxies and application routing for AI agents"
  homepage "https://github.com/AtomHop/atomhop-desktop"

  depends_on arch: :arm64
  depends_on macos: ">= :sonoma"
  depends_on cask: "proxybridge"

  app "AtomHop.app"

  uninstall quit: "io.atomhop.desktop"

  caveats <<~EOS
    This preview is ad-hoc signed. It has no Apple notarization.
    If macOS blocks the app, build it locally with the atomhop-local formula.
    The first app routing session requires macOS approval for ProxyBridge.
    Explicit mode needs no system extension. The app starts stopped.
  EOS
end
