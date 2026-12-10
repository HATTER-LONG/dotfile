#Requires -Version 7.4
[CmdletBinding()]
param(
    [switch]$Check,
    [string]$ConfigDir = (Join-Path ([Environment]::GetFolderPath('ApplicationData')) 'Zed')
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'merge-settings.ps1')
$jsonOptions = [Text.Json.JsonDocumentOptions]::new()
$jsonOptions.CommentHandling = 'Skip'
$jsonOptions.AllowTrailingCommas = $true
$jsonTrivia = [regex]'\G(?:\s+|,|//[^\r\n]*|/\*[\s\S]*?\*/)*'
$changes = @()
foreach ($name in 'settings.json','keymap.json') {
    $path = Join-Path $ConfigDir $name
    $source = [IO.File]::ReadAllText((Join-Path $PSScriptRoot $name))
    $managed = [Text.Json.JsonDocument]::Parse($source, $jsonOptions)
    $exists = [IO.File]::Exists($path)
    $previous = $null
    $next = $source
    if ($exists) {
        $previous = [IO.File]::ReadAllText($path)
        if ($name -eq 'settings.json') {
            $local = [Text.Json.JsonDocument]::Parse($previous, $jsonOptions)
            if ($local.RootElement.ValueKind -ne 'Object') { throw "Expected a JSON object in $path" }
            $newline = if ($previous.Contains("`r`n")) { "`r`n" } else { "`n" }
            $start = $jsonTrivia.Match($previous, 0).Length
            $root = $local.RootElement
            $next = $previous.Substring(0, $start) + (Merge-ZedSettingsObject $root $managed.RootElement) +
                $previous.Substring($start + $root.GetRawText().Length)
            $local.Dispose()
        }
    }
    $managed.Dispose()
    if (!$exists -or $previous -cne $next) {
        $changes += [pscustomobject]@{ Name = $name; Path = $path; Exists = $exists; Previous = $previous; Next = $next }
    }
}
if (!$changes.Count) { return }
if ($Check) { throw "Re-run install-windows.ps1 to sync Zed: $($changes.Name -join ', ')" }

[void][IO.Directory]::CreateDirectory($ConfigDir)
$backup = Join-Path $ConfigDir ('dotfile-backups/' + [DateTime]::UtcNow.ToString('yyyyMMddTHHmmssfffffffZ') + '-' + [guid]::NewGuid().ToString('N').Substring(0,8))
foreach ($item in $changes) {
    $tmp = Join-Path $ConfigDir ([guid]::NewGuid().ToString() + '.tmp')
    try {
        [IO.File]::WriteAllText($tmp, $item.Next)
        if ($item.Exists) {
            if ([IO.File]::ReadAllText($item.Path) -cne $item.Previous) { throw "Zed changed $($item.Name) during installation. Re-run the installer." }
            [void][IO.Directory]::CreateDirectory($backup)
            [IO.File]::Replace($tmp, $item.Path, (Join-Path $backup $item.Name))
        } else {
            [IO.File]::Move($tmp, $item.Path)
        }
    } finally {
        if ([IO.File]::Exists($tmp)) { [IO.File]::Delete($tmp) }
    }
}
if ([IO.Directory]::Exists($backup)) { Write-Host "Previous Zed configuration: $backup" }
