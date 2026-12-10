#Requires -Version 7.4
[CmdletBinding()]
param([switch]$Check)

$ErrorActionPreference = 'Stop'
$shared = Join-Path $PSScriptRoot '../../zellij'
$dest = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'terminal-dotfiles/zellij'
$layout = [IO.File]::ReadAllText((Join-Path $shared 'layout.kdl'))
if (!$Check) { [void][IO.Directory]::CreateDirectory($dest) }

foreach ($plugin in (Import-Csv -LiteralPath (Join-Path $shared 'plugins.tsv') -Delimiter "`t")) {
    $file = Join-Path $dest $plugin.File
    $url = 'file:' + $file.Replace('\','/')
    $layout = $layout.Replace("__$($plugin.Key)__", (ConvertTo-Json -Compress $url))
    if ((Test-Path -LiteralPath $file -PathType Leaf) -and (Get-FileHash -LiteralPath $file).Hash -eq $plugin.SHA256) { continue }
    if ($Check) { throw "Re-run install-windows.ps1 to restore $file" }
    $tmp = Join-Path $dest ([guid]::NewGuid().ToString() + '.tmp')
    try {
        Invoke-WebRequest -Uri $plugin.Url -OutFile $tmp
        if ((Get-FileHash -LiteralPath $tmp).Hash -ne $plugin.SHA256) { throw "SHA256 mismatch for $($plugin.File)." }
        [IO.File]::Move($tmp, $file, $true)
    } finally {
        if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp }
    }
}
if ($layout -cmatch '__[a-z]+__') { throw "Unknown Zellij plugin placeholder: $($Matches[0])" }

# Resolve plugin locations before publishing the layout for existing PowerShell sessions.
$picker = (Join-Path $dest 'files.vim').Replace('\','/')
$dev = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'dev-tab.kdl'))
$layouts = [ordered]@{
    'files.vim' = [IO.File]::ReadAllText((Join-Path $shared 'files.vim'))
    'dev-tab.kdl' = $dev.Replace('__PICKER__', (ConvertTo-Json -Compress $picker))
    'layout.kdl' = $layout
}
foreach ($name in $layouts.Keys) {
    $file = Join-Path $dest $name
    if ((Test-Path -LiteralPath $file -PathType Leaf) -and [IO.File]::ReadAllText($file) -ceq $layouts[$name]) { continue }
    if ($Check) { throw "Re-run install-windows.ps1 to update $file" }
    $tmp = Join-Path $dest ([guid]::NewGuid().ToString() + '.tmp')
    try {
        [IO.File]::WriteAllText($tmp, $layouts[$name])
        [IO.File]::Move($tmp, $file, $true)
    } finally {
        if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp }
    }
}
