"""Check repository copy, the single desktop cask and its release pin."""

from pathlib import Path
import re
import subprocess

# Keep Unicode support in the product. This check only reads tracked source.
untranslated = re.compile(r"[\u3000-\u303f\u3040-\u30ff\u3400-\u9fff\uac00-\ud7af"
                          r"\uf900-\ufaff\uff01-\uff60\U00020000-\U000323af]"
                          r"|\.zh[-_]CN\b", re.IGNORECASE)
failures = []
paths = subprocess.check_output(["git", "ls-files", "-z"]).decode().split("\0")
for name in filter(None, paths):
    if untranslated.search(name):
        failures.append(name)
    if Path(name).suffix in {".icns", ".png"}:
        continue
    for number, line in enumerate(Path(name).read_text(encoding="utf-8").splitlines(), 1):
        if untranslated.search(line):
            failures.append(f"{name}:{number}")
if failures:
    raise SystemExit("Use English throughout the repository. Check " + ", ".join(failures))
print("No untranslated copy or localized links found.")

casks = sorted(Path("Casks").rglob("*.rb"))
assert casks == [Path("Casks/atomhop-desktop.rb")]
assert not list(Path("Formula").rglob("*.rb"))
cask = casks[0].read_text()
(version,) = re.findall(r'^  version "(\d+\.\d+\.\d+-alpha\.\d+)"$', cask, re.MULTILINE)
(digest,) = re.findall(r'^  sha256 "([0-9a-f]{64})"$', cask, re.MULTILINE)
assert 'url "https://github.com/AtomHop/atomhop-desktop/releases/download/v#{version}/AtomHop-v#{version}-macos-arm64.zip"' in cask
assert 'depends_on arch: :arm64' in cask and 'depends_on macos: ">= :sonoma"' in cask
assert 'depends_on cask:' not in cask and 'depends_on formula:' not in cask
assert re.findall(r'^  app "([^"]+)"$', cask, re.MULTILINE) == ["AtomHop.app"]
readme = Path("README.md").read_text()
assert set(re.findall(r"\d+\.\d+\.\d+-alpha\.\d+", readme)) == {version}
assert re.findall(r"^brew install (.+)$", readme, re.MULTILINE) == ["--cask atomhop/tap/atomhop-desktop"]
assert "https://github.com/AtomHop/atomhop-cli/releases/tag/v" + version in readme
print("Verified one native desktop cask", version, digest)
