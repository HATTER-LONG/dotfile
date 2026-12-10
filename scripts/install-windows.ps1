#Requires -Version 7.4
[CmdletBinding()]
param([switch]$Check)

& (Join-Path $PSScriptRoot '../windows/install.ps1') @PSBoundParameters
