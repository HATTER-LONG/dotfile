# Linux 和 Windows 终端配置

Linux 用 Zsh，Windows 用 PowerShell 7。两边共用双行 Starship 提示符：第一行显示目录和 Git 状态，SSH 登录时最左边有 `⇄`。命令运行满两秒，耗时显示在第二行输入箭头前。

## 安装

先用自己的账号克隆仓库。已经克隆过的，在仓库目录运行 `git pull --ff-only` 即可。

```sh
git clone --branch terminal-progress https://github.com/HATTER-LONG/dotfile.git dotfile-work
cd dotfile-work
```

**Windows**　在 Windows Terminal 里打开 PowerShell 7.4 或更高版本。有 WinGet 的电脑可以先用 `winget install --id Microsoft.PowerShell --exact` 安装 PowerShell。在仓库目录运行：

```powershell
.\scripts\install-windows.ps1
```

脚本为当前用户安装缺少的工具，并把配置接到 PowerShell profile。常用命令走 WinGet，Vim 和 Zellij 使用官方便携包。新开一个 PowerShell 标签页就能用。运行 `.\scripts\install-windows.ps1 -Check` 可以检查工具和配置。以后拉取更新，再跑一次安装脚本即可。自动化脚本用 `pwsh -NoProfile -NonInteractive -File 脚本.ps1`，可以直接调用 `git`、`rg`、`fd` 等命令。

同一次安装也会同步 Windows Zed 的 Vim 键表、字体和集成终端设置。`jk` 回普通模式，`Space f f` 找文件，`Ctrl+H/J/K/L` 切分屏。更多操作见 [Zed 使用说明](docs/zed.md)。

**Linux**　先让管理员安装系统工具，再用自己的账号部署配置：

```sh
sudo sh scripts/install-zsh.sh --install
sh scripts/setup-user.sh
export PATH="$HOME/.local/bin:$PATH"
chezmoi --source "$PWD" diff
chezmoi --source "$PWD" apply
zsh -l
```

没有 sudo 时，请管理员运行第一步。`setup-user.sh` 会为当前用户安装 Zellij、lazygit 和三个插件。以后更新时，先 `git pull --ff-only`，再运行 `sh scripts/setup-user.sh`、`chezmoi --source "$PWD" apply` 和 `exec zsh`。

**字体**　在打开终端的电脑上安装 [Lilex Nerd Font Mono](font/)，然后在终端的字体设置里选中它。SSH 到服务器时，也在客户端选字体。

## 常用操作

| 操作 | 怎么用 |
| --- | --- |
| 编辑命令 | `Esc` 进入普通模式，`i` 回到输入模式。Linux 也可连按 `jk`。`Ctrl+R` 搜命令历史。 |
| 补全和跳目录 | 在包含 `dotfile-work` 的目录输入 `cd work` 再按 Tab。用 `z 关键词` 跳到去过的目录。 |
| 列目录和搜索 | `l` 看详情，`la` 也列隐藏项。`fd 名字` 找文件，`rg 关键词` 搜内容，`bat 文件` 阅读，`preview` 交互挑文件并预览。 |
| Git 和终端会话 | `gst` 看 Git 状态，`gd` 看差异，`lz` 打开 lazygit，`ze` 启动 Zellij。 |
| Vim 和剪贴板 | `v 文件` 使用仓库的 Vim 配置，`yy` 复制一行，选中文字按 `y`。SSH 到 Linux 时，复制到本机需要客户端允许 OSC 52。 |

## Zellij

Linux 和 Windows 都在项目目录输入 `ze`。底栏左侧显示模式和标签，右侧显示会话名。输入 `ze dev` 打开开发布局：左侧是文件树，右侧是 Vim，下方是终端。在已有会话里运行这两个命令，会新增一个标签。

| 操作 | 按键或命令 |
| --- | --- |
| 选文件 | 在左侧用 `j`、`k` 移动，`Enter` 展开目录或在右侧打开文件。用 Vim 的 `Ctrl+W` 再按 `h` 回到文件树。 |
| 查快捷键、切标签 | Normal 下按 `Ctrl+Y` 搜快捷键，`Ctrl+F` 按名字搜标签，`Enter` 跳转，`Esc` 关闭浮窗。 |
| 把按键交给 Vim 或终端 | `Ctrl+G` 切换 Normal 和 Locked。在 Locked 下使用应用自己的快捷键，再按一次返回。 |
| 看 Git | 在下方终端输入 `lz` 打开 lazygit 浮窗，按 `q` 返回。 |

更新布局后，从 Zellij 外运行 `ze` 加载新键位。插件授权、单独检查布局和配置目录见[Zellij 使用说明](docs/zellij.md)。
