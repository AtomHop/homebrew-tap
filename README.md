# AtomHop Desktop for Homebrew

Build and open [AtomHop for Mac](https://github.com/AtomHop/atomhop-desktop) on Apple Silicon with macOS 14 or later. Start with [Homebrew](https://brew.sh/) on your shell path and up-to-date Apple Command Line Tools. Quit any previous copy of AtomHop first.

```sh
brew install atomhop/tap/atomhop-desktop && atomhop-desktop
```

Homebrew checks the SHA-256 hashes of the Swift source and precompiled Rust library for **0.1.0-alpha.6**. The Apple Command Line Tools compile the Swift interface and link the engine into one app executable. You can install without Rust, Cargo or the full Xcode app. If your Mac lacks the tools, run `xcode-select --install` once and finish the Apple installer.

Homebrew keeps the app and a short launcher script. The launcher asks macOS to open AtomHop and exits. You can close Terminal. The static library is only used at build time.

## Open it again

Run `atomhop-desktop` or keep AtomHop in the Dock after first launch. The app lives at `$(brew --prefix)/opt/atomhop-desktop/libexec/AtomHop.app`. Homebrew manages the bundle in its own directory and leaves `/Applications` alone. The local build uses an ad hoc signature. Leave macOS security settings enabled.

The proxy starts off. Explicit proxying and WARP work without a separate CLI. Only [routing selected apps](https://github.com/AtomHop/atomhop-desktop#route-selected-apps) needs the official ProxyBridge component and macOS approval. You can request its installer in Settings.

## Upgrade or remove

Quit AtomHop before updating or removing it. To update, run `brew update` followed by `brew upgrade --formula atomhop/tap/atomhop-desktop`. To remove the app and its launcher, run `brew uninstall --formula atomhop/tap/atomhop-desktop`. Your profile, WARP identity and any independent ProxyBridge installation remain in place.

**Migrating from the previous cask?** Quit the old app and remove the cask with `brew uninstall --cask atomhop-desktop` before running the installation line above. Avoid running two desktop copies against the same profile.

## Verification

[The Homebrew workflow](https://github.com/AtomHop/homebrew-tap/actions/workflows/test.yml) runs the command above on fresh Apple Silicon Macs. It verifies the installed app path, visible main window, normal quit, relaunch, signature and single executable. It also checks the installed dependencies, tests the same engine with loopback traffic and confirms a clean uninstall without changing system proxy settings.
