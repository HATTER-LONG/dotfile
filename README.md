# 跨平台终端配置

macOS 和 Linux 用 Zsh，Windows 用 PowerShell 7。三端都用 Starship 显示当前目录和 Git 分支，SSH 登录时最左侧有 `⇄`。命令运行满两秒，输入箭头前会显示耗时。

## 安装

用自己的账号克隆仓库，再按系统选择下面的步骤。

```sh
git clone --branch terminal-progress https://github.com/HATTER-LONG/dotfile.git dotfile-work
cd dotfile-work
```

### Windows

在 Windows Terminal 里打开 PowerShell 7.4 或更高版本。如果还没装 PowerShell 7，可用 `winget install --id Microsoft.PowerShell --exact` 安装。

```powershell
.\scripts\install-windows.ps1
```

装好后新开一个 PowerShell 标签页。运行 `.\scripts\install-windows.ps1 -Check` 可以检查工具和配置。安装脚本也会同步 Zed 的字体、内置终端和 [Vim 快捷键](docs/zed.md)。运行自动化脚本可用 `pwsh -NoProfile -NonInteractive -File 脚本.ps1`。

### macOS

先装好 [Homebrew](https://brew.sh/)，在仓库里用平时登录的账号运行：

```sh
sh scripts/install-macos.sh
sh scripts/install-macos.sh --check
```

新开一个 kitty 窗口即可使用配置。若账号平时登录其他 shell，输入 `zsh -l` 即可试用。安装器会补齐命令行工具，部署 Zsh、Vim、Zellij、字体、Zed 和 kitty 配置。Zed 内置终端使用 `/bin/zsh`，单独同步 Zed 和字体可加 `--zed-only`。机器专用的环境变量放在 `~/.config/terminal-dotfiles/local.zsh`。首次配置 chezmoi 后，可用 `chezmoi diff` 预览改动。已有其他源目录时，用 `chezmoi --source "$PWD" diff` 指定当前仓库。被替换的终端配置保存在安装时打印的 `~/.local/state/terminal-backups/macos-*` 目录，按原文件的绝对路径存放。

### Linux

第一条命令安装系统工具，需要 sudo。没有 sudo 时请管理员代跑。其余命令由平时登录的用户执行。

```sh
sudo sh scripts/install-zsh.sh --install
sh scripts/setup-user.sh
export PATH="$HOME/.local/bin:$PATH"
chezmoi --source "$PWD" diff
chezmoi --source "$PWD" apply
zsh -l
```

要显示目录和 Git 图标，在打开终端的电脑上安装并选用 [Lilex Nerd Font Mono](font/)。通过 SSH 登录时也在本机选字体。

## 更新

在仓库目录运行 `git pull --ff-only`。macOS 再运行 `sh scripts/install-macos.sh` 并新开终端。Windows 再运行 `.\scripts\install-windows.ps1`，新开 PowerShell 标签页。Linux 依次运行 `sh scripts/setup-user.sh`、`chezmoi --source "$PWD" apply` 和 `exec zsh`。

## 常用命令和快捷键

| 想做什么 | 怎么用 |
| --- | --- |
| 编辑上一条命令 | 按 ↑ 调出命令，`Esc` 进入普通模式，`i` 回到输入模式。macOS 和 Linux 也可连按 `jk` 进入普通模式。 |
| 搜历史、跳目录 | `Ctrl+R` 搜命令历史，`z 关键词` 跳到去过的目录。输入 `cd work` 再按 Tab，可以补全为 `dotfile-work`。 |
| 找文件、看内容 | `l` 列详情，`la` 包含隐藏项。用 `fd 名字` 找文件，`rg 关键词` 搜内容，`bat 文件` 阅读，`preview` 交互预览。 |
| 看 Git | `gst` 看状态，`gd` 看差异，`lz` 打开 lazygit。在 Zellij 里它会显示为浮窗，按 `q` 返回。 |
| 用 Vim 复制 | `v 文件` 打开 Vim，`yy` 复制一行，可视模式按 `y` 复制选区。通过 SSH 复制到本机时，客户端需允许 OSC 52。 |

## Zellij

在项目目录运行 `ze` 打开终端会话，运行 `ze dev` 打开左侧文件树、右侧 Vim 和下方终端。在会话内运行这两个命令，会新增一个标签。

| 想做什么 | 怎么用 |
| --- | --- |
| 打开文件 | 在文件树用 `j`、`k` 移动，`Enter` 展开目录或打开文件。在编辑区按 `Ctrl+W` 再按 `h` 回到文件树。 |
| 切换窗格 | Normal 模式下按 `Alt+↑` 或 `Alt+↓` 在编辑器和下方终端之间移动。 |
| 查快捷键、找标签 | Normal 模式下按 `Ctrl+Y` 搜快捷键，`Ctrl+F` 搜标签名。选好标签按 `Enter` 切换，`Esc` 关闭浮窗。 |
| 把按键交给当前程序 | `Ctrl+G` 切到 Locked，再按一次回到 Normal。 |

查看和重连会话、设置默认布局见 [Zellij 使用说明](docs/zellij.md)。
