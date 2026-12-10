#Requires -Version 7.4
[CmdletBinding()]
param([switch]$Check)

$ErrorActionPreference = 'Stop'
if (!$IsWindows) { throw 'Run this script with PowerShell 7 on Windows.' }
$repo = Split-Path $PSScriptRoot
$local = [Environment]::GetFolderPath('LocalApplicationData')
$dest = Join-Path $local 'terminal-dotfiles'
$profileFile = Join-Path (Split-Path $PROFILE.CurrentUserAllHosts) 'Microsoft.PowerShell_profile.ps1'
$loader = '$terminalProfile = Join-Path ([Environment]::GetFolderPath("LocalApplicationData")) "terminal-dotfiles/profile.ps1"; if (Test-Path -LiteralPath $terminalProfile) { . $terminalProfile }'
$vimHome = if ($env:HOME) { $env:HOME } else { $HOME }
$files = [ordered]@{
    'windows/profile.ps1' = Join-Path $dest 'profile.ps1'
    'home/dot_config/starship.toml' = Join-Path $dest 'starship.toml'
    'home/dot_vimrc' = Join-Path $dest 'vimrc'
    'windows/terminal-dotfiles-cursor.vim' = Join-Path $vimHome 'vimfiles/after/plugin/terminal-dotfiles-cursor.vim'
}
$packages = [ordered]@{
    git = 'Git.Git'
    starship = 'Starship.Starship'
    rg = 'BurntSushi.ripgrep.MSVC'
    fd = 'sharkdp.fd'
    bat = 'sharkdp.bat'
    eza = 'eza-community.eza'
    fzf = 'junegunn.fzf'
    zoxide = 'ajeetdsouza.zoxide'
    lazygit = 'JesseDuffield.lazygit'
    zellij = 'Zellij.Zellij'
    vivid = 'sharkdp.vivid'
    vim = 'vim.vim'
}

if ([Runtime.InteropServices.RuntimeInformation]::OSArchitecture -eq 'X86') { $packages.Remove('zellij') }

function Get-ToolPath($name) {
    (Get-Command "$name.exe" -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source
}
function Update-ProcessPath {
    # Keep process-specific entries and pick up paths just registered by an installer.
    $paths = foreach ($scope in 'Process','Machine','User') {
        [Environment]::GetEnvironmentVariable('Path', $scope) -split ';' | Where-Object { $_ }
    }
    $env:Path = ($paths | Select-Object -Unique) -join ';'
}
function Test-ProfileLoader {
    (Test-Path -LiteralPath $profileFile) -and ((Get-Content -LiteralPath $profileFile) -contains $loader)
}

. (Join-Path $PSScriptRoot 'install-portable.ps1')

Update-ProcessPath
if ($Check) {
    $missing = @()
    foreach ($name in $packages.Keys) {
        $path = Get-ToolPath $name
        if (!$path) { $missing += $name }
        '{0,-10} {1}' -f $name, ($path ?? 'missing')
    }
    foreach ($file in $files.GetEnumerator()) {
        $target = $file.Value
        if (!(Test-Path -LiteralPath $target) -or
            (Get-FileHash -LiteralPath $target).Hash -ne (Get-FileHash -LiteralPath (Join-Path $repo $file.Key)).Hash) {
            $missing += $file.Value
        }
    }
    if ($packages.Contains('zellij')) { & (Join-Path $PSScriptRoot 'zellij/install.ps1') -Check }
    & (Join-Path $PSScriptRoot 'zed/install.ps1') -Check
    if (!(Test-ProfileLoader)) { $missing += 'PowerShell profile loader' }
    if ($missing) { throw "Run install-windows.ps1 to install or update: $($missing -join ', ')" }
    'Tools and profile are ready.'
    return
}

foreach ($package in $packages.GetEnumerator()) {
    if (Get-ToolPath $package.Key) { continue }
    Write-Host "Installing $($package.Value)"
    if ($package.Key -in 'vim','zellij') {
        Install-PortableTool $package.Key
        $result = 0
    } else {
        winget install --id $package.Value --exact --scope user --source winget --silent --disable-interactivity --accept-package-agreements --accept-source-agreements
        $result = $LASTEXITCODE
    }
    Update-ProcessPath
    if (!(Get-ToolPath $package.Key)) { throw "$($package.Value): WinGet exit $result, $($package.Key).exe not found on PATH." }
}

if ($packages.Contains('zellij')) { & (Join-Path $PSScriptRoot 'zellij/install.ps1') }

foreach ($file in $files.GetEnumerator()) {
    $source = Join-Path $repo $file.Key
    $target = $file.Value
    if (!(Test-Path -LiteralPath $target) -or (Get-FileHash -LiteralPath $source).Hash -ne (Get-FileHash -LiteralPath $target).Hash) {
        [void][IO.Directory]::CreateDirectory((Split-Path $target))
        Copy-Item -LiteralPath $source -Destination $target
    }
}
& (Join-Path $PSScriptRoot 'zed/install.ps1')
if (!(Test-ProfileLoader)) {
    [void][IO.Directory]::CreateDirectory((Split-Path $profileFile))
    Add-Content -LiteralPath $profileFile -Value ("`n" + $loader)
}
'Open a new PowerShell 7 tab. Use -Check to verify the installation.'
