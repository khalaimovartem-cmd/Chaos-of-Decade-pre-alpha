# Rebuild the six animated GLBs and standalone WebGL preview with the local Node.js.
[CmdletBinding()]
param([switch]$ViewerOnly)
$ErrorActionPreference = 'Stop'
$node = (Get-Command node -CommandType Application).Source
$arguments = @(Join-Path $PSScriptRoot 'build.cjs')
if ($ViewerOnly) { $arguments += '--html' }
& $node @arguments
if ($LASTEXITCODE) { throw 'Infantry generation failed.' }
& $node (Join-Path $PSScriptRoot 'check.cjs')
if ($LASTEXITCODE) { throw 'Infantry check failed.' }
