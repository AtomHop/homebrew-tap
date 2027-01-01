"""Check repository copy, package versions and shared release digests."""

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

cli = Path("Formula/atomhop.rb").read_text()
source = Path("Formula/atomhop-local.rb").read_text()
cask = Path("Casks/atomhop-desktop.rb").read_text()


def version(recipe):
    (value,) = re.findall(r'^\s+version "([^"]+)"$', recipe, re.MULTILINE)
    return value


def digests(recipe):
    return re.findall(r'^\s+sha256 "([0-9a-f]{64})"$', recipe, re.MULTILINE)


current = version(cli)
assert current == version(source) == version(cask)
mac, linux = digests(cli)
archive, embedded = digests(source)
(desktop,) = digests(cask)
assert embedded == mac
assert len({mac, linux, archive, desktop}) == 4
assert f"v{current}.tar.gz" in source
assert f"/v{current}/atomhop-v{current}-macos-arm64.tar.gz" in source
assert 'depends_on cask: "proxybridge"' in cask
assert 'app "AtomHop.app"' in cask
readme = Path("README.md").read_text()
assert set(re.findall(r"\d+\.\d+\.\d+-alpha\.\d+", readme)) == {current}
print("Verified aligned AtomHop release pins for", current)
