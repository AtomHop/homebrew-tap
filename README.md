# AtomHop Homebrew Tap

[AtomHop CLI](https://github.com/AtomHop/atomhop-cli) 面向 AI Agent 提供无 TUN 的代理与选路。当前版本为 **0.1.0-alpha.4 预览版**。使用完整包名即可让 Homebrew 找到这个仓库。

## 独立 CLI

```sh
brew install atomhop/tap/atomhop
atomhop version
atomhop check -c "$(brew --prefix atomhop)/share/atomhop/examples/five-nodes.yaml"
```

最后一条命令只检查五种协议的示例，不连接代理服务。示例凭据均为占位符。准备好自己的 YAML 后可运行以下命令。

```sh
atomhop import < ./nodes.yaml
atomhop run
```

默认监听 `127.0.0.1:17897`，按 Ctrl+C 停止。初次导入仅保存节点和本地设置，不沿用订阅里的网络规则。请勿提交含凭据的配置或状态目录。

- **Linux x86-64** 提供独立的[二进制压缩包](https://github.com/AtomHop/atomhop-cli/releases/tag/v0.1.0-alpha.4)。可直接下载、核对同名的 `.sha256`、解压执行，无需安装 Homebrew 或 ProxyBridge。按 UID 与 cgroup v2 接管见 [Linux 指南](https://github.com/AtomHop/atomhop-cli/blob/v0.1.0-alpha.4/docs/linux.md)。
- **Apple Silicon，macOS 13+** 使用显式代理无需额外组件。按应用接管见 [macOS 指南](https://github.com/AtomHop/atomhop-cli/blob/v0.1.0-alpha.4/docs/macos.md)。

更新使用 `brew update` 和 `brew upgrade atomhop/tap/atomhop`。卸载前请先停止实例，然后执行 `brew uninstall atomhop/tap/atomhop`。
