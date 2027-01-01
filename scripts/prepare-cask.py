"""Add a single postflight hook to a disposable copy of the original release Cask."""
import os
from pathlib import Path
import sys

assert os.environ["RUNNER_ENVIRONMENT"] == "github-hosted" and os.environ["VARIANT"] == "local-adhoc"
cask = Path(sys.argv[1])
assert cask == Path(os.environ["RUNNER_TEMP"]) / "cask-fixture/Casks/atomhop-desktop.rb"
text = cask.read_text()
assert 'sha256 "6def766af8646a7fa0673eb405252d3d24f33bd82a816fdc5e694ee103bdb29a"' in text
anchor = '  app "AtomHop.app"\n'
assert text.count(anchor) == 1
hook = '''
  postflight do
    bundle = "#{appdir}/AtomHop.app"
    system_command "/usr/bin/codesign", args: ["--verify", "--strict", "--deep", bundle]
    system_command "/usr/bin/codesign", args: ["--force", "--sign", "-", "--timestamp=none", bundle]
    system_command "/usr/bin/codesign", args: ["--verify", "--strict", "--deep", bundle]
    system_command "/bin/echo", args: ["Local ad hoc signing completed"], print_stdout: true
  end
'''
cask.write_text(text.replace(anchor, anchor + hook))
