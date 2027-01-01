# AtomHop Desktop for Homebrew

Build and open [AtomHop for Mac](https://github.com/AtomHop/atomhop-desktop) on Apple Silicon with macOS 14 or later. Start with [Homebrew](https://brew.sh/) on your shell path and up-to-date Apple Command Line Tools. Quit any previous copy of AtomHop first.

```sh
brew install atomhop/tap/atomhop-desktop && atomhop-desktop
```

Homebrew verifies both source archives for **0.1.0-alpha.6** and supplies the Rust compiler. The first build downloads the dependencies pinned by Cargo and can take several minutes. Swift links the engine into one app executable. The launcher asks macOS to open the local build and exits. You can close Terminal.

## Open it again

Run `atomhop-desktop` or keep AtomHop in the Dock after first launch. The app lives at `$(brew --prefix)/opt/atomhop-desktop/libexec/AtomHop.app`. Homebrew manages the bundle in its own directory and leaves `/Applications` alone. The local build uses an ad hoc signature. Leave macOS security settings enabled.

The proxy starts off. Explicit proxying and WARP work without a separate CLI. Only [routing selected apps](https://github.com/AtomHop/atomhop-desktop#route-selected-apps) needs the official ProxyBridge component and macOS approval. You can request its installer in Settings.

## Upgrade or remove

Quit AtomHop before updating or removing it. To update, run `brew update` followed by `brew upgrade --formula atomhop/tap/atomhop-desktop`. To remove the app and its launcher, run `brew uninstall --formula atomhop/tap/atomhop-desktop`. Your profile, WARP identity and any independent ProxyBridge installation remain in place.

**Migrating from the previous cask?** Quit the old app and remove the cask with `brew uninstall --cask atomhop-desktop` before running the installation line above. Avoid running two desktop copies against the same profile.

## Verification

[The Homebrew workflow](https://github.com/AtomHop/homebrew-tap/actions/workflows/test.yml) runs the command above on fresh Apple Silicon Macs. It checks the exact app path and visible main window, requests a normal quit, launches it again and verifies the signature, version and uninstall.
