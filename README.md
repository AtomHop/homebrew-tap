# AtomHop Homebrew tap

[AtomHop](https://github.com/AtomHop/atomhop-cli) is a native, TUN-free network layer for AI agents. The current preview is **0.1.0-alpha.5**. Use the fully qualified package names below to install directly from this tap.

| Package | Platform | What you get |
|---|---|---|
| `atomhop/tap/atomhop-local` | Apple Silicon, macOS 14+ | Locally compiled Swift app with the verified CLI inside |
| `atomhop/tap/atomhop-desktop` | Apple Silicon, macOS 14+ | Prebuilt app and the separately signed ProxyBridge dependency |
| `atomhop/tap/atomhop` | Linux x86-64 or Apple Silicon, macOS 13+ | Standalone Rust CLI |

## Mac desktop

Manage nodes, routing and traffic in [AtomHop for Mac](https://github.com/AtomHop/atomhop-desktop). Both desktop packages include the CLI. The app starts with the proxy stopped and leaves the system proxy unchanged. Pick one desktop package at a time.

### Recommended local build

The downloadable preview has an ad hoc signature. It lacks Developer ID signing and Apple notarization and failed our Gatekeeper distribution assessment. Keep Gatekeeper enabled. For a local build, use Xcode Command Line Tools that match your macOS version.

```sh
brew install atomhop/tap/atomhop-local
atomhop-local
```

Homebrew compiles the Swift app from a pinned source archive and embeds the checksum-verified CLI. If Homebrew reports outdated Command Line Tools, update the toolchain or follow the [desktop source build instructions](https://github.com/AtomHop/atomhop-desktop#build-and-test).

### Direct download

```sh
brew install --cask atomhop/tap/atomhop-desktop
```

The cask verifies the SHA-256 of the [desktop preview ZIP](https://github.com/AtomHop/atomhop-desktop/releases/tag/v0.1.0-alpha.5). It also installs the official [ProxyBridge cask](https://formulae.brew.sh/cask/proxybridge), which may require administrator approval. Avoid forcing a replacement if you already installed ProxyBridge manually. [macOS may still block the downloaded AtomHop app](https://support.apple.com/en-us/102445) after Homebrew verifies the archive.

### App routing

- The explicit proxy works without a system extension. The local build offers the official ProxyBridge installer in Settings when you need app routing.
- Manage routes in AtomHop. Selected apps use the [official ProxyBridge CLI](https://proxybridge.interceptsuite.com/docs/macos-cli/) in `/Applications/ProxyBridge.app`, version 4.3 or later in the 4.x series. macOS requires separate approval for its system extension and network configuration. Its signature covers only its own components.
- Stop the proxy before choosing apps. Start with a 30-second trial on an independent connection. If another network client provides essential connectivity, keep using the explicit proxy. See [app routing and cleanup](https://github.com/AtomHop/atomhop-desktop#route-selected-apps).

Quit the desktop app before upgrading or uninstalling. Run `brew uninstall atomhop/tap/atomhop-local` or `brew uninstall --cask atomhop/tap/atomhop-desktop`. Your private profile, WARP identity and independent ProxyBridge installation remain in place.

## Standalone CLI

```sh
brew install atomhop/tap/atomhop
atomhop version
atomhop check -c "$(brew --prefix atomhop)/share/atomhop/examples/five-nodes.yaml"
```

The last command validates a five-protocol example offline. The sample credentials are placeholders. To use your own YAML file, run the following commands.

```sh
atomhop import < ./nodes.yaml
atomhop run
```

The proxy listens on `127.0.0.1:17897` by default. Press Control-C to stop it. Import keeps valid nodes and local settings and ignores the subscription's routing rules. Keep credentials and state out of source control.

- **Linux x86-64** can also use the [standalone archive](https://github.com/AtomHop/atomhop-cli/releases/tag/v0.1.0-alpha.5). Check the matching `.sha256` file and extract the CLI. It runs without Homebrew or ProxyBridge. See [native UID and cgroup v2 routing](https://github.com/AtomHop/atomhop-cli/blob/v0.1.0-alpha.5/docs/linux.md).
- **Apple Silicon, macOS 13+** can run the explicit proxy with the CLI alone. See the [macOS guide](https://github.com/AtomHop/atomhop-cli/blob/v0.1.0-alpha.5/docs/macos.md) for app routing.

Use `brew update` and `brew upgrade atomhop/tap/atomhop` to upgrade. Stop the running instance before uninstalling with `brew uninstall atomhop/tap/atomhop`.

## Maintenance and validation

Pin both CLI archives, the desktop ZIP and the matching desktop source archive to their upstream SHA-256 digests. The local formula must use the same CLI digest as the standalone Mac formula. Verify the original release files before updating this tap.

CI installs the exact tap commit on Linux and macOS, tests the CLI and examples and uninstalls them. The Mac job assesses the official installer without running it, installs the desktop cask in a temporary app directory with dependency installation skipped, verifies code integrity and compares the embedded CLI with the standalone one. It also builds and checks the local formula. These tests leave system extension approval to the user.
