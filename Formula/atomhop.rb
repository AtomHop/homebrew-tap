class Atomhop < Formula
  desc "TUN-free network layer for AI agents"
  homepage "https://github.com/AtomHop/atomhop-cli"
  version "0.1.0-alpha.4"
  license "MIT"

  on_macos do
    url "https://github.com/AtomHop/atomhop-cli/releases/download/v#{version}/atomhop-v#{version}-macos-arm64.tar.gz"
    sha256 "ca40878b7e3987aef229fd44b058406e28901231c8e07ed8e0ce74b2383e2b3b"

    depends_on arch: :arm64
    depends_on macos: :ventura
  end

  on_linux do
    url "https://github.com/AtomHop/atomhop-cli/releases/download/v#{version}/atomhop-v#{version}-linux-x86_64.tar.gz"
    sha256 "8c3fdd104d82bc091a6b1e47a9cf72b82a60eea7cc2b89e202b8bf833a5a0472"

    depends_on arch: :x86_64
  end

  def install
    bin.install "atomhop"
    pkgshare.install "examples", "docs", "licenses", "THIRD-PARTY.md", "LICENSE"
  end

  test do
    assert_equal "atomhop #{version}", shell_output("#{bin}/atomhop version").strip
    assert_match "valid=1 skipped=0", shell_output("#{bin}/atomhop check -c #{pkgshare}/examples/basic.yaml")
    assert_match "valid=5 skipped=0", shell_output("#{bin}/atomhop check -c #{pkgshare}/examples/five-nodes.yaml")
  end
end
