# Zellij 使用说明

## 安装和更新

Linux 用普通账号运行 `sh scripts/setup-user.sh`，再用 chezmoi 应用配置并重新进入 Zsh。Windows 在 PowerShell 7 中运行 `.\scripts\install-windows.ps1`。macOS 运行 `sh scripts/install-macos.sh`。三个安装入口都会下载插件并核对 SHA-256。已经装好的同版本可离线复用。日常启动 `ze` 只读取本地配置。

首次启动时，Zellij 会询问是否授权。底栏 zjstatus 请求读取和修改会话状态、运行命令。快捷键查询 zellij-forgot 和标签搜索 room 请求读取和修改会话状态。Zellij 按当前账号记住选择。

在仓库目录检查已安装的配置：

```sh
# Linux 和 macOS
zsh -f linux/zellij/install.zsh --check
```

```powershell
# Windows
.\scripts\install-windows.ps1 -Check
```

## 启动和切换会话

在项目目录运行 `ze`。每个工作窗格都有完整边框，底栏占一行，左侧显示当前模式和标签，右侧显示会话名。用 `ze list-sessions` 查看会话，`ze attach 会话名` 重新连接。更新布局后，从 Zellij 外的终端运行 `ze` 新建会话。重新连接旧会话会继续使用原布局。

macOS 安装器会把布局放入 `~/.config/zellij/layouts/default.kdl`，使用默认布局的账号直接运行 `zellij` 即可打开。如果已显式选择其他布局，仍可用 `ze` 启动这套配置。

如果还希望直接输入 `zellij` 就打开这套布局，运行 `zellij setup --check` 查看配置文件位置，在该文件里把 `default_layout` 设为已安装的 `layout.kdl` 的绝对路径。Linux 默认装在 `~/.local/share/terminal-dotfiles/zellij/`，Windows 装在 `%LOCALAPPDATA%\terminal-dotfiles\zellij\`。填入实际路径，Windows 路径可以用正斜杠。

## 开发标签页

`ze dev` 在当前目录打开一个标签。顶部是 Vim 的两个窗口，底部是 Zsh 或 PowerShell。项目根目录有 `README.md` 时，右侧先打开它。左侧使用 Vim 自带的 netrw 文件树，按 `Enter` 展开目录或打开文件。连续选文件时会复用右侧窗口，未保存的修改保留在 Vim 缓冲区中。用 `:ls` 查看缓冲区，`:w` 保存当前文件。

| 操作 | 用法 |
| --- | --- |
| 文件树和编辑区之间移动 | 在 Vim 按 `Ctrl+W`，再按 `h` 向左、`l` 向右。也可以用鼠标点窗格。 |
| 编辑器和下方终端之间移动 | Normal 下按 `Alt+↓` 或 `Alt+↑`。 |
| 查一个 Zellij 操作 | `Ctrl+Y` 打开 zellij-forgot，例如输入 `fullscreen`。 |
| 找当前会话中的标签 | `Ctrl+F` 打开 room，输入标签名片段，按 `Enter` 切换。两个插件都可按 `Esc` 关闭。 |
| 使用应用自身的按键 | `Ctrl+G` 切到紫色 Locked，再按一次回到绿色 Normal。 |
| 打开 Git 浮窗 | 在下方终端输入 `lz`，按 `q` 退出。 |

## 配置放在哪里

[zellij](../zellij/) 保存三端共用的状态栏、快捷键、插件版本和 Vim 文件树。[linux/zellij](../linux/zellij/) 负责 macOS 和 Linux 共用的 Zsh 命令、插件下载和布局生成，[windows/zellij](../windows/zellij/) 负责 PowerShell 安装阶段的路径和 Windows 布局。

更新时改仓库里的源文件，再运行对应平台的安装脚本。
