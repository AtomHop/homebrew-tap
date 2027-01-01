"""Build a disposable tap using a verified archive from the current workflow run."""
from hashlib import sha256
import os
from pathlib import Path
import re

env = os.environ
assert env["GITHUB_ACTIONS"] == "true" and env["RUNNER_ENVIRONMENT"] == "github-hosted"
temp = Path(env["RUNNER_TEMP"])
archive = temp / "input/atomhop-core-macos-arm64.tar.gz"
digest = env["CORE_DIGEST"]
assert re.fullmatch("[a-f0-9]{64}", digest) and sha256(archive.read_bytes()).hexdigest() == digest
print("Verified core archive", digest, archive.stat().st_size, "bytes")
recipe = Path("Formula/atomhop-desktop.rb")
source = recipe.read_text().replace('  depends_on "rust" => :build\n', "")
prefix = source.split('  resource "atomhop-core" do')[0]
suffix = source[source.index('    system "/bin/bash", "Scripts/build.sh"'):]
# The file URL points to the authenticated GitHub Actions download. There is no public release asset.
resource = f'''  resource "atomhop-core" do
    url "{archive.as_uri()}"
    sha256 "{digest}"
  end
'''
install = '''
  skip_clean "libexec/AtomHop.app"

  def install
    resource("atomhop-core").stage buildpath/"core"
    ENV["DEVELOPER_DIR"] = "/Library/Developer/CommandLineTools"
    ENV["SDKROOT"] = Utils.safe_popen_read("/usr/bin/xcrun", "--sdk", "macosx", "--show-sdk-path").strip
    %w[swiftc ld].each do |tool|
      path = Utils.safe_popen_read("/usr/bin/xcrun", "--find", tool).strip
      odie "Unexpected developer tool path" unless path.start_with?("/Library/Developer/CommandLineTools/")
      ohai "Using #{path}"
    end
    odie "Unexpected SDK" unless ENV["SDKROOT"].start_with?("/Library/Developer/CommandLineTools/")
    ohai "Using #{ENV["SDKROOT"]}"
'''
updated = prefix + resource + install + suffix
assert "cargo" not in updated and "rust" not in updated and updated.count("Scripts/build.sh") == 1
assert "atomhop-cli" not in updated
path = temp / "fixture" / recipe
path.parent.mkdir(parents=True)
path.write_text(updated)
