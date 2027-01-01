"""Check repository copy, the single desktop formula and both release inputs."""

import json
import os
from pathlib import Path
import re
import subprocess
import sys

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
assert formulae == [Path("Formula/atomhop.rb")]
assert json.loads(Path("formula_renames.json").read_text()) == {"atomhop-desktop": "atomhop"}
assert not list(Path("Casks").rglob("*.rb"))
recipe = formulae[0].read_text()
assert recipe.startswith("class Atomhop < Formula")
assert 'homepage "https://github.com/AtomHop/AtomHop"' in recipe
assert re.findall(r'\(bin/"([^"]+)"\)\.write', recipe) == ["atomhop"]
(version,) = re.findall(r'^  version "(\d+\.\d+\.\d+-alpha\.\d+)"$', recipe, re.MULTILINE)
desktop, engine = re.findall(r'^ +url "([^"]+)"$', recipe, re.MULTILINE)
assert desktop == f"https://github.com/AtomHop/AtomHop/archive/refs/tags/v{version}.tar.gz"
assert engine == (f"https://github.com/AtomHop/AtomHop/releases/download/v{version}/"
                  f"atomhop-core-v{version}-macos-arm64.tar.gz")
digests = re.findall(r'^ +sha256 "([0-9a-f]{64})"$', recipe, re.MULTILINE)
assert len(digests) == len(set(digests)) == 2
assert 'depends_on arch: :arm64' in recipe and 'depends_on macos: :sonoma' in recipe
for tool in ("rust", "cargo", "llvm", "rustup", "build-core.sh", "fetch-core.sh", "atomhop-cli"):
    assert tool not in recipe.lower(), tool
assert 'resource("atomhop-core").stage buildpath/"core"' in recipe
assert 'system "/bin/bash", "Scripts/build.sh", buildpath/"core", buildpath/"dist"' in recipe
assert 'libexec.install "dist/AtomHop.app"' in recipe
assert 'exec /usr/bin/open "#{opt_libexec}/AtomHop.app"' in recipe
command = "brew install atomhop/tap/atomhop && atomhop"
readme = Path("README.md").read_text()
workflow = Path(".github/workflows/test.yml").read_text()
assert re.findall(r"^brew install .+$", readme, re.MULTILINE) == [command]
assert set(re.findall(r"\d+\.\d+\.\d+-alpha\.\d+", readme)) == {version}
assert re.findall(r"^ +run: (brew install .+)$", workflow, re.MULTILINE) == [command]
migration = Path("scripts/test-migration.sh").read_text()
steps = ["brew " + action + " --formula atomhop/tap/atomhop" for action in ("trust", "migrate", "upgrade")]
assert re.findall(r"^\s*(brew (?:trust|migrate|upgrade) --formula atomhop/tap/atomhop)$",
                  migration, re.MULTILINE) == steps
assert "previous: [atomhop, atomhop-desktop]" in workflow
assert " && ".join(steps) in re.sub(r"\\\s+", "", readme)
for forbidden in ["--no-quarantine", "HOMEBREW_NO_QUARANTINE", "xattr ", "spctl --", "sudo "]:
    assert forbidden not in recipe + workflow + migration + readme
print("Verified the Swift source, prebuilt core pins and install command for", version)

# Give the integration test the same validated inputs that Homebrew downloads.
if sys.argv[1:] == ["--github-output"]:
    with Path(os.environ["GITHUB_OUTPUT"]).open("a", encoding="utf-8") as output:
        print("source_url=" + desktop, file=output)
        print("source_digest=" + digests[0], file=output)
        print("core_url=" + engine, file=output)
        print("core_digest=" + digests[1], file=output)
