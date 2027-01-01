# AtomHop Desktop for Homebrew

Install [AtomHop for Mac](https://github.com/AtomHop/atomhop-desktop) on Apple Silicon with macOS 14 or later. This tap contains a single cask for the **0.1.0-alpha.6** preview.

```sh
brew install --cask atomhop/tap/atomhop-desktop
```

Homebrew verifies the checksum of the [prebuilt ZIP](https://github.com/AtomHop/atomhop-desktop/releases/tag/v0.1.0-alpha.6) and installs `AtomHop.app`. The app starts with the proxy off. The Rust engine runs in the app process. You can use the explicit proxy and WARP without a separate CLI. Only [routing selected apps](https://github.com/AtomHop/atomhop-desktop#route-selected-apps) needs the official ProxyBridge installation and macOS approval. You can request its installer from Settings.

**Signing limitation.** This preview has an ad hoc signature and lacks Apple notarization. macOS may block launch after installation. Keep Gatekeeper enabled. See [local build instructions](https://github.com/AtomHop/atomhop-desktop#build-and-test) for a source build on your Mac.

## Update or remove

Quit the app first. To update, run the following commands.

```sh
brew update
brew upgrade --cask atomhop/tap/atomhop-desktop
```

To remove the app, run `brew uninstall --cask atomhop/tap/atomhop-desktop`. Your profile, WARP identity and any separate ProxyBridge installation remain in place.

If you used a previous formula, quit it before switching. The new cask leaves existing command-line installations alone. Avoid running two copies of the desktop app against the same profile.

## Looking for the command line?

Get the standalone [AtomHop CLI archives](https://github.com/AtomHop/atomhop-cli/releases/tag/v0.1.0-alpha.6) for Linux x86-64 or Apple Silicon. Linux uses embedded eBPF on cgroup v2 for UID and cgroup selection and has no ProxyBridge dependency.
