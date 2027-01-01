"""Measure a quarantined Cask's first launch without accepting dialogs or changing policy."""
import os
from pathlib import Path
import subprocess
import time

env = os.environ
if (env.get("GITHUB_ACTIONS"), env.get("RUNNER_ENVIRONMENT"), env.get("ATOMHOP_CASK_TEST")) != (
        "true", "github-hosted", "1") or os.getuid() == 0:
    raise SystemExit("This probe runs on a disposable hosted Mac only")
variant = env["VARIANT"]
temp = Path(env["RUNNER_TEMP"])
app = Path("/Applications/AtomHop.app")
exe = app / "Contents/MacOS/AtomHop"
assert app.resolve() == app and exe.is_file()
assert not (app / "Contents/Helpers").exists()
assert not (app / "Contents/Library/SystemExtensions").exists()


def run(*argv, timeout=25):
    try:
        res = subprocess.run(argv, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=timeout,
                             text=True, errors="replace")
        status, output = res.returncode, res.stdout.strip()
    except subprocess.TimeoutExpired:
        status, output = 124, "Timed out"
    print(" ".join(map(str, argv)), "exit", status, "\n" + output[:1800], flush=True)
    return status, output


def quarantine(path):
    p = subprocess.run(["/usr/bin/xattr", "-p", "com.apple.quarantine", path],
                       capture_output=True, text=True, timeout=5)
    flags = p.stdout.split(";")[0].strip() if p.returncode == 0 else "absent"
    print("Quarantine flags", path, flags, flush=True)
    return flags


version = run("/usr/bin/plutil", "-extract", "AtomHopRelease", "raw", "-o", "-", app / "Contents/Info.plist")[1]
assert version == "0.1.0-alpha.6"
policy = run("/usr/sbin/spctl", "--status")[1]
signature = run("/usr/bin/codesign", "--verify", "--deep", "--strict", app)[0]
identity = run("/usr/bin/codesign", "-dvvv", app)[1]
assert signature == 0 and "Signature=adhoc" in identity
run("/usr/bin/shasum", "-a", "256", exe)
before = quarantine(app)
quarantine(exe)

# No distribution assessment, overrides or direct executable launch before this open.
started = time.monotonic()
with subprocess.Popen(["/usr/bin/open", app], stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                      text=True) as launch:
    window, observation = run(temp / "window", app, timeout=52)
    try:
        output = launch.communicate(timeout=3)[0]
    except subprocess.TimeoutExpired:
        launch.kill()
        output = "Launch Services client timed out. " + launch.communicate(timeout=2)[0]
    print("Launch Services exit", launch.returncode, output.strip(), flush=True)
print("Observation seconds", round(time.monotonic() - started, 2))
visible = "Visible main window" in observation
after = quarantine(app)
assess = run("/usr/sbin/spctl", "--assess", "--type", "execute", "--verbose=4", app)[0]
distribution = run("/usr/bin/syspolicy_check", "distribution", app, timeout=35)[0]

if not visible:
    # Only read policy messages mentioning this test app. Do not interact with any dialogs.
    pred = ('(process == "syspolicyd" OR process == "CoreServicesUIAgent" OR process == "amfid") '
            'AND eventMessage CONTAINS[c] "AtomHop.app"')
    run("/usr/bin/log", "show", "--last", "75s", "--style", "compact", "--predicate", pred, timeout=12)

checks = {
    "System assessments": policy,
    "Bundle quarantine flags before / after launch": before + " / " + after,
    "Valid ad hoc signature": signature == 0,
    "Launch Services exit status": launch.returncode,
    "Visible main window": visible,
    "Window and normal quit": window == 0,
    "Gatekeeper assessment exit status": assess,
    "Distribution check exit status": distribution,
}
accepted = (policy == "assessments enabled" and before not in ("absent", "") and visible
            and window == launch.returncode == assess == distribution == 0)
outcome = "accepted" if accepted else "not accepted"
with open(env["GITHUB_STEP_SUMMARY"], "a") as summary:
    print(f"### {variant} / {outcome}\n\n| Check | Result |\n|---|---|", file=summary)
    for key, value in checks.items():
        print(f"| {key} | {value} |", file=summary)
        print(key, value)
print("Distribution result", outcome)
(temp / "outcome").write_text(outcome + "\n")
