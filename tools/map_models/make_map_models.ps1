# Generate engine-ready assets from the project's own GLBs. No external converter.
[CmdletBinding()]
param([switch]$RebuildSources, [string]$Preview)
$ErrorActionPreference = 'Stop'
$node = (Get-Command node -CommandType Application).Source
if ($RebuildSources) {
    & (Join-Path $PSScriptRoot '..\armor\make_models.ps1')
    & (Join-Path $PSScriptRoot '..\infantry\make_infantry.ps1')
}
& $node (Join-Path $PSScriptRoot 'build.cjs')
if ($LASTEXITCODE) { throw 'Native unit export failed.' }
& $node (Join-Path $PSScriptRoot 'check.cjs')
if ($LASTEXITCODE) { throw 'Native unit check failed.' }
if ($Preview) {
    & $node (Join-Path $PSScriptRoot 'proof.cjs') $Preview
    if ($LASTEXITCODE) { throw 'Native unit preview failed.' }
}
