# Rebuild the six glTF files and the standalone preview; no installation or network required.
[CmdletBinding()]
param([switch]$ViewerOnly)
$ErrorActionPreference = 'Stop'
$node = (Get-Command node -CommandType Application).Source
$arguments = @(Join-Path $PSScriptRoot 'build.cjs')
if ($ViewerOnly) { $arguments += '--html' }
& $node @arguments
if ($LASTEXITCODE) { throw 'Armor generation failed.' }
& $node (Join-Path $PSScriptRoot 'check.cjs')
if ($LASTEXITCODE) { throw 'Armor check failed.' }
