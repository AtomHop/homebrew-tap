class AtomhopDesktop < Formula
  desc "Native macOS menu bar app for managing AI agent proxy routes"
  homepage "https://github.com/AtomHop/atomhop-desktop"
  url "https://github.com/AtomHop/atomhop-desktop/archive/refs/tags/v0.1.0-alpha.6.tar.gz"
  version "0.1.0-alpha.6"
  sha256 "e926afe7a41622214a3dab615d17c792a11fb46402bc9b0103e04b37e05a3eaf"
  license "MIT"

  depends_on "rust" => :build
  depends_on arch: :arm64
  depends_on :macos

  on_macos do
    depends_on macos: :sonoma
  end

  resource "atomhop-core" do
    url "https://github.com/AtomHop/atomhop-cli/archive/6a90df262447c11c8d1888847182393d13568ec6860ec5c2f179169671cfe814.tar.gz"
    sha256 "6e56121e24c8e33878193eeb1943a76163f0649efbf70fe2587eb66d80a56852"
  end

  # Keep the locally signed bundle intact, including the embedded license files.
  skip_clean "libexec/AtomHop.app"

  def install
    engine = resource("atomhop-core")
    commit = File.basename(engine.url, ".tar.gz")
    pins = (buildpath/"Scripts/fetch-core.sh").read
    odie "Mismatched engine source" unless pins.include?("commit=#{commit}\n")
    odie "Mismatched engine checksum" unless pins.include?("expected=#{engine.checksum}\n")

    engine.stage buildpath/"engine"
    ENV["CARGO_HOME"] = buildpath/".cargo-home"
    ENV["CARGO_TARGET_DIR"] = buildpath/"target"
    ENV["CARGO_BUILD_JOBS"] = ENV.make_jobs.to_s
    cd "engine" do
      system "cargo", "fetch", "--locked", "--target", "aarch64-apple-darwin"
    end
    ENV["CARGO_NET_OFFLINE"] = "true"
    system "/bin/bash", "engine/scripts/build-core.sh", buildpath/"core"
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
    info = app/"Contents/Info.plist"
    assert_equal version.to_s, shell_output("/usr/bin/plutil -extract AtomHopRelease raw -o - #{info}").strip
    system "/usr/bin/codesign", "--verify", "--deep", "--strict", app
  end
end
