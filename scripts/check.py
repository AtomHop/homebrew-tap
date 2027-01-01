"""Check repository copy, the single desktop formula and both source pins."""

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

formulae = sorted(Path("Formula").rglob("*.rb"))
assert formulae == [Path("Formula/atomhop-desktop.rb")]
assert not list(Path("Casks").rglob("*.rb"))
recipe = formulae[0].read_text()
(version,) = re.findall(r'^  version "(\d+\.\d+\.\d+-alpha\.\d+)"$', recipe, re.MULTILINE)
desktop, engine = re.findall(r'^ +url "([^"]+)"$', recipe, re.MULTILINE)
assert desktop == f"https://github.com/AtomHop/atomhop-desktop/archive/refs/tags/v{version}.tar.gz"
assert re.fullmatch(r"https://github\.com/AtomHop/atomhop-cli/archive/[0-9a-f]{64}\.tar\.gz", engine)
digests = re.findall(r'^ +sha256 "([0-9a-f]{64})"$', recipe, re.MULTILINE)
assert len(digests) == len(set(digests)) == 2
assert 'depends_on arch: :arm64' in recipe and 'depends_on macos: :sonoma' in recipe
assert 'depends_on "rust" => :build' in recipe
assert '"engine/scripts/build-core.sh"' in recipe and '"Scripts/build.sh"' in recipe
assert 'libexec.install "dist/AtomHop.app"' in recipe
assert 'exec /usr/bin/open "#{opt_libexec}/AtomHop.app"' in recipe
command = "brew install atomhop/tap/atomhop-desktop && atomhop-desktop"
readme = Path("README.md").read_text()
workflow = Path(".github/workflows/test.yml").read_text()
assert re.findall(r"^brew install .+$", readme, re.MULTILINE) == [command]
assert set(re.findall(r"\d+\.\d+\.\d+-alpha\.\d+", readme)) == {version}
assert re.findall(r"^ +run: (brew install .+)$", workflow, re.MULTILINE) == [command]
for forbidden in ["--no-quarantine", "HOMEBREW_NO_QUARANTINE", "xattr ", "spctl --", "sudo "]:
    assert forbidden not in recipe + workflow + readme
print("Verified one source formula, both SHA-256 pins and the published command for", version)
