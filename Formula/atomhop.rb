class Atomhop < Formula
  desc "TUN-free network layer for AI agents"
  homepage "https://github.com/AtomHop/atomhop-cli"
  version "0.1.0-alpha.5"
  license "MIT"

  on_macos do
    url "https://github.com/AtomHop/atomhop-cli/releases/download/v#{version}/atomhop-v#{version}-macos-arm64.tar.gz"
    sha256 "214ca0842345389479fb52167a133c766fbde0a55dbd0e9d02588739ce3e3329"

    depends_on arch: :arm64
    depends_on macos: :ventura
  end

  on_linux do
    url "https://github.com/AtomHop/atomhop-cli/releases/download/v#{version}/atomhop-v#{version}-linux-x86_64.tar.gz"
    sha256 "8c7a7edc6489f396e70b3f26f285e6757cf4104c6c515484e6186b8239d921d8"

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
