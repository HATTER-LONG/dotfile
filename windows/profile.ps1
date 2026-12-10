# Loaded by the PowerShell 7 ConsoleHost profile.
if ($PSVersionTable.PSVersion -lt [version]'7.4' -or $Host.Name -ne 'ConsoleHost' -or [Console]::IsInputRedirected -or [Console]::IsOutputRedirected) { return }
$cliArgs = [Environment]::GetCommandLineArgs()
if ($cliArgs -match '^-noni' -or
    (($cliArgs -match '^-(?:c|command|commandwithargs|e|ec|enc|encodedcommand|f|file)$') -and
     !($cliArgs -match '^-(?:noe|noexit)$'))) { return }

# A tab in an already running terminal can inherit the PATH from before installation.
if (!(Get-Command starship.exe -ErrorAction SilentlyContinue) -or !(Get-Command vim.exe -ErrorAction SilentlyContinue)) {
    $env:Path += ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
}
# Redraws in PSReadLine and native tools must agree on UTF-8 (including on CP936 systems).
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$global:OutputEncoding = [Console]::OutputEncoding
Import-Module PSReadLine
$env:STARSHIP_CONFIG = Join-Path $PSScriptRoot 'starship.toml'
$env:BAT_THEME ??= 'Nord'
$env:FZF_DEFAULT_COMMAND ??= 'fd --type f'
if (!$env:NO_COLOR -and !$env:LS_COLORS -and (Get-Command vivid.exe -ErrorAction SilentlyContinue)) {
    $env:LS_COLORS = vivid.exe generate one-dark
}

function Invoke-Starship-PreCommand {
    # PowerShell's table formatter already leaves a blank row after its output.
    # Reuse that row for Starship's leading newline when the host exposes its buffer.
    try {
        $ui = $Host.UI.RawUI
        $cursor = $ui.CursorPosition
        if (!$global:TerminalRedrawingPrompt -and $cursor.X -eq 0 -and $cursor.Y -gt 0) {
            $row = $cursor.Y - 1
            $rect = [Management.Automation.Host.Rectangle]::new(0, $row, $ui.BufferSize.Width - 1, $row)
            $cells = $ui.GetBufferContents($rect)
            if ((-join $cells.Character).Trim(' ', [char]0).Length -eq 0) {
                $ui.CursorPosition = [Management.Automation.Host.Coordinates]::new(0, $row)
            }
        }
    } catch [Management.Automation.Host.HostException], [NotImplementedException], [NotSupportedException] { }
    if ($PWD.Provider.Name -eq 'FileSystem' -and $PWD.ProviderPath -ne $global:TerminalZoxideLastDirectory) {
        zoxide.exe add -- $PWD.ProviderPath
        $global:TerminalZoxideLastDirectory = $PWD.ProviderPath
    }
    $display = $PWD.Path
    if ($display -eq $HOME) { $display = '~' }
    elseif ($display.StartsWith("$HOME\", [StringComparison]::OrdinalIgnoreCase)) {
        $display = '~' + $display.Substring($HOME.Length)
    }
    $parts = $display -split '\\'
    if ($parts.Count -gt 3) { $display = '…\' + ($parts[-3..-1] -join '\') }
    $width = $Host.UI.RawUI.WindowSize.Width
    $limit = [Math]::Max(6, [Math]::Min(48, [Math]::Min([int]($width / 2), $width - 34)))
    if ($Host.UI.RawUI.LengthInBufferCells($display) -gt $limit) {
        while ($display -and $Host.UI.RawUI.LengthInBufferCells($display) -gt $limit - 1) {
            $display = $display.Substring([Globalization.StringInfo]::GetNextTextElementLength($display))
        }
        $display = '…' + $display
    }
    $env:TERMINAL_PROMPT_PATH = $display
    if (![Microsoft.PowerShell.PSConsoleReadLine]::InViCommandMode()) { [Console]::Write("`e[6 q") }
}

Invoke-Expression (& starship.exe init powershell | Out-String)
# Keep Starship as the single prompt so a failed command retains its error color.
Invoke-Expression (& zoxide.exe init powershell --hook none | Out-String)

Set-PSReadLineOption -EditMode Vi -ViModeIndicator Script -ViModeChangeHandler {
    param($mode)
    [Console]::Write($(if ($mode -eq 'Command') { "`e[2 q" } else { "`e[6 q" }))
    $global:TerminalRedrawingPrompt = $true
    try { [Microsoft.PowerShell.PSConsoleReadLine]::InvokePrompt() }
    finally { $global:TerminalRedrawingPrompt = $false }
}
Set-PSReadLineKeyHandler -ViMode Insert -Key Tab -Function MenuComplete
Set-PSReadLineKeyHandler -ViMode Insert -Chord Ctrl+r -Function ReverseSearchHistory
Set-PSReadLineKeyHandler -ViMode Insert -Chord Ctrl+e -Function AcceptSuggestion

Set-PSReadLineKeyHandler -ViMode Insert -Chord Ctrl+v -Function Paste

Register-ArgumentCompleter -CommandName Set-Location -ParameterName Path -ScriptBlock {
    param($commandName, $parameterName, $wordToComplete)
    $native = [Management.Automation.CompletionCompleters]
    $matches = @($native::CompleteFilename($wordToComplete) | Where-Object ResultType -eq ProviderContainer)
    if ($matches) { return $matches }
    # Retain PowerShell's escaping, provider handling and quoting of paths with spaces.
    if ($wordToComplete -and $wordToComplete -notmatch '[*?]') {
        $pattern = $wordToComplete -replace '([^/\\:''"]+)([''"]?)$', '*$1$2'
        $native::CompleteFilename($pattern) | Where-Object ResultType -eq ProviderContainer
    }
}

function l    { eza.exe --group-directories-first --icons=auto -l --header --git @args }
function la   { eza.exe --group-directories-first --icons=auto -la --header --git @args }
function gst  { git.exe status @args }
function ga   { git.exe add @args }
function gd   { git.exe diff @args }
function gco  { git.exe checkout @args }
function glog { git.exe log --oneline --decorate --graph @args }
function lz {
    if ($env:ZELLIJ -and !$args.Count) {
        zellij.exe run --floating --name lazygit --close-on-exit --width '90%' --height '85%' --cwd (Get-Location -PSProvider FileSystem).ProviderPath -- lazygit.exe
    } else { lazygit.exe @args }
}
if (Get-Command zellij.exe -ErrorAction SilentlyContinue) {
    function ze {
        $previousShell = $env:SHELL
        try {
            $env:SHELL = Join-Path $PSHOME 'pwsh.exe'
            $development = $args.Count -eq 1 -and $args[0] -eq 'dev'
            if ($args.Count -and !$development) {
                zellij.exe @args
                return
            }

            $directory = Get-Location -PSProvider FileSystem
            $tabName = [IO.DirectoryInfo]::new($directory.ProviderPath).Name
            $layoutDir = Join-Path $PSScriptRoot 'zellij'
            $layout = Get-Content -Raw -LiteralPath (Join-Path $layoutDir 'layout.kdl')
            $tab = 'tab name=__TAB_NAME__ { pane; }'
            if ($development) {
                $tab = Get-Content -Raw -LiteralPath (Join-Path $layoutDir 'dev-tab.kdl')
                $tabName += ' · dev'
            }
            $vimrc = (Join-Path $PSScriptRoot 'vimrc').Replace('\','/')
            $layout = $layout.Replace('// INITIAL_TAB', $tab.TrimEnd()).
                Replace('__VIMRC__', (ConvertTo-Json -Compress $vimrc)).
                Replace('__TAB_NAME__', (ConvertTo-Json -Compress $tabName))
            if ($env:ZELLIJ) {
                zellij.exe action new-tab --cwd $directory.ProviderPath --layout-string $layout
            } else {
                zellij.exe --layout-string $layout
            }
        } finally { $env:SHELL = $previousShell }
    }
}
function v    { vim.exe -u (Join-Path $PSScriptRoot 'vimrc') @args }
function preview {
    fd.exe --type f | fzf.exe --height=70% --layout=reverse --preview 'bat --color=always --paging=never --style=numbers --line-range=:250 -- {}' @args
}
