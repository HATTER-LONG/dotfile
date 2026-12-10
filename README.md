# Linux 终端配置

Zsh 支持 Vi 编辑和路径补全。Starship 的第一行显示目录和 Git 状态，SSH 登录时前面有 `⇄`。命令运行满两秒，耗时会显示在第二行的输入箭头前。

## 安装

用平时登录的账号克隆仓库。

```sh
git clone --branch terminal-progress https://github.com/HATTER-LONG/dotfile.git dotfile-work
cd dotfile-work
```

有 sudo 权限时，运行下面的命令安装系统工具。没有 sudo 权限时，请管理员在仓库目录运行 `sh scripts/install-zsh.sh --install`。

```sh
sudo sh scripts/install-zsh.sh --install
```

再用自己的账号准备用户工具，用 chezmoi 预览并应用配置。

```sh
sh scripts/setup-user.sh
export PATH="$HOME/.local/bin:$PATH"
chezmoi --source "$PWD" diff
chezmoi --source "$PWD" apply
zsh -l
```

在打开终端的电脑上安装 [Lilex Nerd Font Mono](font/LilexNerdFontMono-Regular.ttf)，然后在终端外观设置里选中这个字体。粗体、斜体等字形也在 [font 目录](font/)。

## 常用操作

| 想做什么 | 怎么用 |
| --- | --- |
| 编辑命令 | `Esc` 或连按 `jk` 进入普通模式，`i` 回到输入模式。 |
| 补全和跳目录 | 在家目录输入 `cd work` 再按 Tab，可补出 `dotfile-work/`。用 `z 关键词` 跳到去过的目录。 |
| 找文件和历史 | `l`、`la` 列文件，`bat 文件` 看内容，`preview` 用 fzf 搜文件并预览，`Ctrl+R` 搜命令历史。 |
| 用 Git 和 Zellij | `gst` 看 Git 状态，`lz` 打开 lazygit，`ze` 启动 Zellij。 |
| 复制到本机 | Vim 里用 `yy` 复制一行，选中文字按 `y`。通过 SSH 复制需要客户端允许 OSC 52。 |

更新时，在仓库目录运行 `git pull --ff-only`，再用上面的两条 chezmoi 命令预览并应用。改了 Zsh 配置，执行 `exec zsh` 生效。

配置文件在 [home/](home/)，更多快捷键见[旧配置对照](docs/旧配置待选.md)。
