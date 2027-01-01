cask "atomhop-desktop" do
  version "0.1.0-alpha.6"
  sha256 "6def766af8646a7fa0673eb405252d3d24f33bd82a816fdc5e694ee103bdb29a"

  url "https://github.com/AtomHop/atomhop-desktop/releases/download/v#{version}/AtomHop-v#{version}-macos-arm64.zip"
  name "AtomHop"
  desc "Manage local proxies and application routing for AI agents"
  homepage "https://github.com/AtomHop/atomhop-desktop"

  depends_on arch: :arm64
  depends_on macos: ">= :sonoma"

  app "AtomHop.app"

  uninstall quit: "io.atomhop.desktop"

  caveats <<~EOS
    This preview is ad-hoc signed. It has no Apple notarization.
    For a local build, see https://github.com/AtomHop/atomhop-desktop#build-and-test
    Only selected app routing needs ProxyBridge. Install it from Settings.
    Explicit mode needs no system extension. The app starts stopped.
  EOS
end
