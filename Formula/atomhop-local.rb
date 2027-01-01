class AtomhopLocal < Formula
  desc "Local Swift build of AtomHop Desktop for Apple Silicon"
  homepage "https://github.com/AtomHop/atomhop-desktop"
  url "https://github.com/AtomHop/atomhop-desktop/archive/refs/tags/v0.1.0-alpha.5.tar.gz"
  version "0.1.0-alpha.5"
  sha256 "4132bb34f9d8c99f17216db6e26fe6be14ffb6977c5eb7e915019c07e7019db5"
  license "MIT"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  resource "atomhop-cli" do
    url "https://github.com/AtomHop/atomhop-cli/releases/download/v0.1.0-alpha.5/atomhop-v0.1.0-alpha.5-macos-arm64.tar.gz"
    sha256 "214ca0842345389479fb52167a133c766fbde0a55dbd0e9d02588739ce3e3329"
  end

  def install
    resource("atomhop-cli").stage buildpath/"cli"
    system "/bin/bash", "Scripts/build.sh", "cli", "dist"
    libexec.install "dist/AtomHop.app"
    (bin/"atomhop-local").write <<~SH
      #!/bin/sh
      exec /usr/bin/open "#{opt_libexec}/AtomHop.app"
    SH
  end

  def caveats
    <<~EOS
      Run atomhop-local to open this build. Quit any other AtomHop app first.
      For application routing, install the official ProxyBridge provider
      from AtomHop settings and approve it in macOS when prompted.
    EOS
  end

  test do
    app = libexec/"AtomHop.app"
    system "/usr/bin/codesign", "--verify", "--deep", "--strict", app
    assert_equal "atomhop #{version}", shell_output("#{app}/Contents/Helpers/atomhop version").strip
  end
end
