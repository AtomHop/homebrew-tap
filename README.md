# AtomHop for Homebrew

Build and open [AtomHop for Mac](https://github.com/AtomHop/AtomHop) on Apple Silicon with macOS 14 or later. Start with [Homebrew](https://brew.sh/) on your shell path and up-to-date Apple Command Line Tools. Quit any previous copy of AtomHop first.

```sh
brew install atomhop/tap/atomhop && atomhop
```

The app follows the system language by default. Choose English or Simplified Chinese under **Configuration → Language**. Use **Configuration → Proxy Coverage → Advanced Settings** for optional local rules that apply to System Route and dedicated agents.

Homebrew checks the SHA-256 hashes of the Swift source and precompiled Rust library for **0.1.0-alpha.10**. The Apple Command Line Tools compile the Swift interface and link the engine into one app executable. You can install without Rust, Cargo or the full Xcode app. If your Mac lacks the tools, run `xcode-select --install` once and finish the Apple installer.

Homebrew keeps the app and a short launcher script. The launcher asks macOS to open AtomHop and exits. You can close Terminal. The static library is only used at build time.

If you also use the [standalone CLI](https://github.com/AtomHop/atomhop-cli), keep it in its own directory and run `./atomhop` there. Check `command -v atomhop` before installing. If it points to an older CLI, move that command off your shell path first. For the discontinued CLI formula, save a separate copy of the CLI and uninstall the old formula first. Avoid overwriting an existing executable.

## Open it again

Run `atomhop` or keep AtomHop in the Dock after first launch. The app lives at `$(brew --prefix)/opt/atomhop/libexec/AtomHop.app`. Homebrew manages the bundle in its own directory and leaves `/Applications` alone. The local build uses an ad hoc signature. Leave macOS security settings enabled.

## First launch

Quit other proxy clients before approving network access. AtomHop requires the [Cloudflare Application Terms](https://www.cloudflare.com/application/terms/) and macOS network approval. Declining closes the app. Reopen it to try again.

AtomHop can reuse a signed ProxyBridge 4.1.3 installation or a compatible 4.x release from 4.3 onward. If the provider is missing, AtomHop offers the original signed installer included in the bundle. Homebrew never runs that installer. Keep the ProxyBridge window closed.

Routing starts off. Import servers from YAML and add at least one to System Route. The first routing session prepares the WARP identity. An agent without its own pool follows System Route. An assigned agent blocks public requests if all its servers fail. See the [Mac guide](https://github.com/AtomHop/AtomHop#first-launch-on-this-branch) for details.

## Upgrade or remove

**Already using the `atomhop` Mac app formula?** Quit AtomHop, then update and reopen it in one step.

```sh
brew update && brew upgrade --formula atomhop/tap/atomhop && atomhop
```

**Upgrading from the `atomhop-desktop` formula?** Quit the app first. Homebrew tracks permission by formula name. Review the [renamed formula](Formula/atomhop.rb), then trust only that formula and upgrade.

```sh
brew update && brew trust --formula atomhop/tap/atomhop && \
  brew migrate --formula atomhop/tap/atomhop && \
  brew upgrade --formula atomhop/tap/atomhop && atomhop
```

**Migrating from the previous cask?** Quit the old app and remove the cask with `brew uninstall --cask atomhop-desktop` before running the installation line above. Avoid running two desktop copies against the same profile.

**Removing the app?** Quit AtomHop, then run the following command to remove the app, launcher and older revisions. Your profile, WARP identity and any separate ProxyBridge installation stay in place.

```sh
brew cleanup atomhop/tap/atomhop && brew uninstall --formula atomhop/tap/atomhop
```

## Verification

[The Homebrew workflow](https://github.com/AtomHop/homebrew-tap/actions/workflows/test.yml) runs the install and launch command on fresh Apple Silicon Macs. It verifies the installed app path, visible main window, normal quit, relaunch, signature and single executable. It also checks the installed dependencies, tests the same engine with loopback traffic and confirms a clean uninstall without changing system proxy settings.

Two more jobs upgrade an existing Mac app. One starts with `atomhop`, the other with the older `atomhop-desktop` formula. Both open the upgraded app and check that a conflicting standalone CLI remains intact.
