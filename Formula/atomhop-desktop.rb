class AtomhopDesktop < Formula
  desc "Native macOS menu bar app for managing AI agent proxy routes"
  homepage "https://github.com/AtomHop/atomhop-desktop"
  url "https://github.com/AtomHop/atomhop-desktop/archive/refs/tags/v0.1.0-alpha.6.tar.gz"
  version "0.1.0-alpha.6"
  sha256 "e926afe7a41622214a3dab615d17c792a11fb46402bc9b0103e04b37e05a3eaf"
  license "MIT"
  revision 1

  depends_on arch: :arm64
  depends_on :macos

  on_macos do
    depends_on macos: :sonoma
  end

  resource "atomhop-core" do
    url "https://github.com/AtomHop/atomhop-desktop/releases/download/v0.1.0-alpha.6/atomhop-core-v0.1.0-alpha.6-macos-arm64.tar.gz"
    sha256 "8d678f6dd45eaf78646d2764934f8aaae2c1631a8aec58aff617d306a3d0ce85"
  end

  # Keep the locally signed bundle intact, including the embedded license files.
  skip_clean "libexec/AtomHop.app"

  def install
    resource("atomhop-core").stage buildpath/"core"

    # Prefer the standalone tools and support machines with only full Xcode.
    clt = "/Library/Developer/CommandLineTools"
    ENV["DEVELOPER_DIR"] = clt if File.executable?("#{clt}/usr/bin/swiftc")
    ENV["SDKROOT"] = Utils.safe_popen_read("/usr/bin/xcrun", "--sdk", "macosx", "--show-sdk-path").strip
    swift = Utils.safe_popen_read("/usr/bin/xcrun", "--find", "swiftc").strip
    ohai "Linking the verified static engine with #{swift}"
    system "/bin/bash", "Scripts/build.sh", buildpath/"core", buildpath/"dist"

    libexec.install "dist/AtomHop.app"
    (bin/"atomhop-desktop").write <<~SH
      #!/bin/sh
      exec /usr/bin/open "#{opt_libexec}/AtomHop.app"
    SH
  end

  def caveats
    <<~EOS
      Run atomhop-desktop to open AtomHop.
      The proxy starts off. Only routing selected apps requires ProxyBridge.
      You can request its installer in Settings.
    EOS
  end

  test do
    app = libexec/"AtomHop.app"
    assert_predicate app/"Contents/MacOS/AtomHop", :executable?
    refute_path_exists app/"Contents/Helpers"
    refute_path_exists app/"Contents/Library/SystemExtensions"
    assert_path_exists app/"Contents/Resources/Core/THIRD-PARTY.md"
    assert_empty app.glob("**/*.{a,dylib,h,o}")
    assert_equal [app/"Contents/MacOS/AtomHop"], app.glob("**/*").select { |path| path.file? && path.executable? }
    info = app/"Contents/Info.plist"
    assert_equal version.to_s, shell_output("/usr/bin/plutil -extract AtomHopRelease raw -o - #{info}").strip
    system "/usr/bin/codesign", "--verify", "--deep", "--strict", app
  end
end
