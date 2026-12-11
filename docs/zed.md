# Zed 配置

Windows 在仓库目录运行 `.\scripts\install-windows.ps1`。脚本会把 [Vim 键表](../windows/zed/keymap.json) 和[编辑器设置](../windows/zed/settings.json)同步到当前用户的 `%APPDATA%\Zed`。只同步 Zed 时运行 `.\windows\zed\install.ps1`，加 `-Check` 可检查是否一致。Zed 会自动重新加载配置。

macOS 运行 `sh scripts/install-macos.sh --zed-only`。键表和编辑器设置与 Windows 共用，内置终端使用 Zsh。已有配置中的 SSH 连接、模型和本机专用设置按字段保留。替换前的原文件在安装器打印的备份目录。运行 `sh scripts/install-macos.sh --zed-only --check` 可核对。

## Vim 操作

| 场景 | 按键 |
| --- | --- |
| 编辑文件 | 普通、插入和可视模式都可用 `Ctrl+A` 全选、`Ctrl+S` 保存、`Ctrl+C/X/V` 复制／剪切／粘贴、`Ctrl+F` 搜当前文件、`Ctrl+Y` 撤销。 |
| 输入文字 | `i` 进入插入模式，连按 `jk` 返回普通模式。插入模式下 `Ctrl+J/K` 分别右移、左移，`Ctrl+O` 打开文件。 |
| 移动与替换 | 普通或可视模式下，`H` 到首个非空字符，`L` 到行尾。`s` / `S` 输入两个字符向前 / 向后查找。可视模式按 `p` 替换选区，剪贴板内原来的内容可继续粘贴。 |
| 分屏与标签 | 普通模式下 `Ctrl+H/J/K/L` 切到左、下、上、右分屏，`Alt+H/L` 切上一个、下一个标签，`Shift+Q` 关闭当前标签。 |
| 文件与项目 | `Space f f` 找文件（普通模式或项目树），`Space e` 在项目树中显示当前文件，`Space /` 搜项目，`Space g` 打开 Git 面板。 |
| 浏览代码 | `g d` 跳到定义，`g D` 分屏打开定义，`g h` 查实现，`g t` 查类型，`g r` 查引用，`Ctrl+O` 返回。`Space r` 重命名，`Space c a` 看代码操作，`Space x x` 查看诊断。 |
| 诊断和 Git 改动 | 普通模式下，`g ]` / `g [` 跳到下一处 / 上一处诊断，`] h` / `[ h` 跳到下一处 / 上一处 Git 改动，`Space d f` 打开项目差异。 |
| 项目树 | `a` 新建文件，`A` 新建目录，`r` 重命名，`d` 删除，`x/c/p` 剪切、复制、粘贴。重命名输入框保留正常打字。 |
| 终端与调试 | 普通模式下 `Ctrl+\` 打开终端，终端内再按一次收起。停在断点时 `F5` 继续、`F10` 单步越过、`F11` 进入、`Shift+F11` 跳出。`Ctrl+Shift+F11` 切换全屏。 |

普通模式用 `u` 撤销、`Ctrl+R` 重做。内置终端保留 shell 的 `Ctrl+H/J/K/L`。在 Zed 的命令面板运行 `zed: open keymap` 可以查看当前生效的绑定。

## 改配置

日常改仓库里的两个 JSON 文件，然后重新运行安装脚本。键表整份同步。设置按字段合并，SSH 连接、代理、模型和其他本机设置继续留在本机。Windows 替换已有文件时，原件保存在 `%APPDATA%\Zed\dotfile-backups\` 下以时间命名的目录中。配置一致时再次运行不会改文件。
