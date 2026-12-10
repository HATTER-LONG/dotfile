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

$pluginDir = Join-Path $dest 'zellij'
$plugins = @{}
$updateLayout = $false
if ($packages.Contains('zellij')) {
    $plugins = Import-PowerShellDataFile -LiteralPath (Join-Path $repo 'windows/zellij/plugins.psd1')
    $files['windows/zellij/dev-tab.kdl'] = Join-Path $pluginDir 'dev-tab.kdl'
    $layoutPath = Join-Path $pluginDir 'layout.kdl'
    $layout = [IO.File]::ReadAllText((Join-Path $repo 'windows/zellij/layout.kdl'))
    # Already-open shells can read this layout without knowing which plugins it uses.
    foreach ($key in $plugins.Keys) {
        $url = 'file:' + (Join-Path $pluginDir $plugins[$key].File).Replace('\','/')
        $layout = $layout.Replace("__${key}__", (ConvertTo-Json -Compress $url))
    }
    if ($layout -cmatch '__[a-z]+__') { throw "Unknown Zellij plugin placeholder: $($Matches[0])" }
    $updateLayout = !(Test-Path -LiteralPath $layoutPath) -or [IO.File]::ReadAllText($layoutPath) -cne $layout
}

function Test-ZellijPlugin($plugin) {
    $path = Join-Path $pluginDir $plugin.File
    (Test-Path -LiteralPath $path -PathType Leaf) -and (Get-FileHash -LiteralPath $path).Hash -eq $plugin.SHA256
}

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

# Use official ZIPs for the two tools whose ordinary installers can request elevation.
function Install-PortableTool($name) {
    $arch = [Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString().ToLowerInvariant()
    if ($name -eq 'vim') {
        $version = '9.2.1470'
        $hash = @{
            x64 = 'f0da620194ed1a5b4dd6ddc599f6bf47628ab33ee7345e17ead581a28289d62e'
            arm64 = '2140e149ba7d2bace96da2124d421b3c85c57d4ef8b7fd085a35c99029fea685'
            x86 = '435104f64977e9f2bedf3123d7a7099cc2cc9c4a2149d7676f0bc5f496f92ef2'
        }[$arch]
        $url = "https://github.com/vim/vim-win32-installer/releases/download/v$version/gvim_${version}_$arch.zip"
    } else {
        $version = '0.46.1'
        if ($arch -notin 'x64','arm64') { throw 'The upstream Zellij build requires x64 support.' }
        $hash = 'a2fe1b52ba8cd08d75a3a7ee8b9ecf66d8a8bbaf65ed6096a506f65a69a2c77b'
        $url = "https://github.com/zellij-org/zellij/releases/download/v$version/zellij-x86_64-pc-windows-msvc.zip"
    }
    if (!$hash) { throw "No $name archive for $arch." }
    $toolsDir = Join-Path $dest 'tools'
    $target = Join-Path $toolsDir "$name-$version-$arch"
    if (!(Test-Path -LiteralPath $target)) {
        $stage = Join-Path $toolsDir ([guid]::NewGuid().ToString())
        [void][IO.Directory]::CreateDirectory($stage)
        try {
            $zip = Join-Path $stage 'package.zip'
            Invoke-WebRequest -Uri $url -OutFile $zip -ErrorAction Stop
            if ((Get-FileHash -LiteralPath $zip).Hash -ne $hash) { throw "SHA256 mismatch for $name." }
            $unpacked = Join-Path $stage 'unpacked'
            Expand-Archive -LiteralPath $zip -DestinationPath $unpacked
            if (!(Get-ChildItem -LiteralPath $unpacked -Filter "$name.exe" -Recurse -File)) { throw "$name.exe missing in archive." }
            [IO.Directory]::Move($unpacked, $target)
        } finally {
            if ((Get-Item -LiteralPath $stage).Parent.FullName -eq $toolsDir) { Remove-Item -LiteralPath $stage -Recurse -Force }
        }
    }
    $exe = Get-ChildItem -LiteralPath $target -Filter "$name.exe" -Recurse -File | Select-Object -First 1
    if (!$exe) { throw "$name.exe missing from $target." }
    $userPath = [Environment]::GetEnvironmentVariable('Path','User')
    if ($exe.DirectoryName -notin ($userPath -split ';')) {
        [Environment]::SetEnvironmentVariable('Path', (@(($userPath -split ';') | Where-Object { $_ }) + $exe.DirectoryName) -join ';', 'User')
    }
}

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
    if ($updateLayout) {
        $missing += $layoutPath
    }
    foreach ($plugin in $plugins.Values) {
        if (!(Test-ZellijPlugin $plugin)) { $missing += $plugin.File }
    }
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

foreach ($plugin in $plugins.Values) {
    if (Test-ZellijPlugin $plugin) { continue }
    [void][IO.Directory]::CreateDirectory($pluginDir)
    $download = Join-Path $pluginDir ([guid]::NewGuid().ToString() + '.tmp')
    try {
        Invoke-WebRequest -Uri $plugin.Url -OutFile $download
        if ((Get-FileHash -LiteralPath $download).Hash -ne $plugin.SHA256) { throw "SHA256 mismatch for $($plugin.File)." }
        [IO.File]::Move($download, (Join-Path $pluginDir $plugin.File), $true)
    } finally {
        if (Test-Path -LiteralPath $download) { Remove-Item -LiteralPath $download }
    }
}

foreach ($file in $files.GetEnumerator()) {
    $source = Join-Path $repo $file.Key
    $target = $file.Value
    if (!(Test-Path -LiteralPath $target) -or (Get-FileHash -LiteralPath $source).Hash -ne (Get-FileHash -LiteralPath $target).Hash) {
        [void][IO.Directory]::CreateDirectory((Split-Path $target))
        Copy-Item -LiteralPath $source -Destination $target
    }
}
if ($updateLayout) {
    $stagedLayout = Join-Path $pluginDir ([guid]::NewGuid().ToString() + '.tmp')
    try {
        [IO.File]::WriteAllText($stagedLayout, $layout)
        [IO.File]::Move($stagedLayout, $layoutPath, $true)
    } finally {
        if (Test-Path -LiteralPath $stagedLayout) { Remove-Item -LiteralPath $stagedLayout }
    }
}
if (!(Test-ProfileLoader)) {
    [void][IO.Directory]::CreateDirectory((Split-Path $profileFile))
    Add-Content -LiteralPath $profileFile -Value ("`n" + $loader)
}
'Open a new PowerShell 7 tab. Use -Check to verify the installation.'
