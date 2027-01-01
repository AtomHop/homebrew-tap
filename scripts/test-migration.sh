#!/bin/bash
# Exercise an actual old keg on a disposable GitHub Mac without changing a public tag.
set -euo pipefail
test "$RUNNER_ENVIRONMENT" = github-hosted
test "$GITHUB_ACTIONS" = true
test "$(uname -m)" = arm64
test "$PWD" = "$GITHUB_WORKSPACE"
prefix="$(brew --prefix)"
if command -v atomhop || command -v atomhop-desktop; then exit 1; fi
if brew tap | grep -Fxq atomhop/tap; then exit 1; fi
test ! -e "$prefix/opt/atomhop-desktop"
test ! -e "$prefix/opt/atomhop"
test ! -e "$HOME/Library/Application Support/AtomHop"
scutil --proxy > "$RUNNER_TEMP/proxy.before"
xcrun swiftc -swift-version 5 -warnings-as-errors -parse-as-library scripts/window.swift -o "$RUNNER_TEMP/window"

fixture="$RUNNER_TEMP/legacy"
mkdir -p "$fixture/Formula"
previous=${1:-atomhop-desktop}
old="$fixture/Formula/$previous.rb"
case "$previous" in
  atomhop)
    git show 1bc8c6ffba222fa9cbf950dbb6461103a473fd5c:Formula/atomhop.rb > "$old"
    cp formula_renames.json "$fixture/"
    ;;
  atomhop-desktop)
    git show 6fb9bc16b41a26c54f3db961950b4c5241bba8c7:Formula/atomhop-desktop.rb > "$old"
    # The case change in the repository name changed the archive root.
    sed -i '' -e 's|/AtomHop/atomhop/|/AtomHop/AtomHop/|g' \
      -e 's/bcf019800f7703f9da5c7eecc68323a7e302ed7e6cc3ab3c337f6864080f9b42/770a18bfafdbf982d2131f0ea673a134e264646f1d234230b164fe2449f66d47/' "$old"
    ;;
  *) exit 2 ;;
esac

commit_fixture() {
  git -C "$fixture" add --all
  git -C "$fixture" -c user.name=atomhop -c user.email=dev@atomhop.io commit -m "$1"
}
git -C "$fixture" init --initial-branch=main
commit_fixture "Previous desktop formula"
brew tap atomhop/tap "$fixture"
brew install "atomhop/tap/$previous"
test "$(command -v "$previous")" = "$prefix/bin/$previous"
test -x "$prefix/opt/$previous/libexec/AtomHop.app/Contents/MacOS/AtomHop"
if [[ "$previous" == atomhop-desktop ]]; then test ! -e "$prefix/bin/atomhop"; fi
before_version=$(plutil -extract AtomHopRelease raw -o - "$prefix/opt/$previous/libexec/AtomHop.app/Contents/Info.plist")

mv "$old" "$RUNNER_TEMP/before.rb"
cp Formula/atomhop.rb "$fixture/Formula/"
cp formula_renames.json "$fixture/"
commit_fixture "Current desktop formula"
git -C "$(brew --repo atomhop/tap)" pull --ff-only
if [[ "$previous" == atomhop-desktop ]]; then
  # The old formula's trust entry does not cover a renamed formula.
  brew trust --formula atomhop/tap/atomhop
  brew migrate --formula atomhop/tap/atomhop
fi
brew upgrade --formula atomhop/tap/atomhop
after_version=$(plutil -extract AtomHopRelease raw -o - "$prefix/opt/atomhop/libexec/AtomHop.app/Contents/Info.plist")
test "$before_version" != "$after_version"
echo "Upgraded $previous from $before_version to $after_version"
test "$(command -v atomhop)" = "$prefix/bin/atomhop"
test ! -e "$prefix/bin/atomhop-desktop"
test ! -L "$prefix/bin/atomhop-desktop"
atomhop
"$RUNNER_TEMP/window" "$prefix/opt/atomhop/libexec/AtomHop.app"
brew test atomhop/tap/atomhop

# A standalone CLI already on disk must survive a link conflict byte for byte.
brew unlink atomhop/tap/atomhop
target="$prefix/bin/atomhop"
test ! -e "$target"
test ! -L "$target"
printf '#!/bin/sh\necho standalone\n' > "$RUNNER_TEMP/standalone"
(set -C; cat "$RUNNER_TEMP/standalone" > "$target")
chmod 755 "$target"
if brew link atomhop/tap/atomhop > "$RUNNER_TEMP/link.log" 2>&1; then exit 1; fi
grep -Fq 'bin/atomhop' "$RUNNER_TEMP/link.log"
grep -Fq 'already exists' "$RUNNER_TEMP/link.log"
test ! -L "$target"
cmp "$RUNNER_TEMP/standalone" "$target"
test "$("$target")" = standalone
mv "$target" "$RUNNER_TEMP/preserved"
brew link atomhop/tap/atomhop
test -L "$target"
# Some runners retain the previous revision after an upgrade.
brew cleanup atomhop/tap/atomhop
test -x "$prefix/opt/atomhop/libexec/AtomHop.app/Contents/MacOS/AtomHop"
brew uninstall --formula atomhop/tap/atomhop
test ! -L "$target"
test ! -e "$target"
brew untap atomhop/tap
scutil --proxy | diff -u "$RUNNER_TEMP/proxy.before" -
echo "Verified formula migration, launcher, command conflict and removal"
