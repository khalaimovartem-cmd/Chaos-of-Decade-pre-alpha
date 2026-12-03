# Bakes the elevation code for the paper-map contour lines into the alpha of the terrain colormap.
# Re-run after any change to map/heightmap.bmp (for example a new generated map).
# Line density, width and colour, and the hillshade, are tuned in gfx/FX/constants.fxh (DOC_*).
#
#   powershell -File tools\map_style\bake_relief.ps1
#   powershell -File tools\map_style\bake_relief.ps1 -Heightmap <mod>\map\heightmap.bmp -BaseColormap <mod>\map\terrain\colormap_rgb_cityemissivemask_a.dds
param(
    [string]$Heightmap = "A:\SteamLibrary\steamapps\common\Hearts of Iron IV\map\heightmap.bmp",
    [string]$BaseColormap = "A:\SteamLibrary\steamapps\common\Hearts of Iron IV\map\terrain\colormap_rgb_cityemissivemask_a.dds",
    [string]$Out = (Join-Path $PSScriptRoot "..\..\chaos_of_decade\map\terrain\colormap_rgb_cityemissivemask_a.dds"),
    [string]$Preview = "",
    [int]$Blur = 4                 # smoothing radius in map pixels: more = calmer, rounder contour lines
)
$ErrorActionPreference = 'Stop'
Add-Type -Path (Join-Path $PSScriptRoot 'relief.cs') -ReferencedAssemblies System.Drawing
$Out = [IO.Path]::GetFullPath($Out)
[Relief]::Bake($Heightmap, $BaseColormap, $Out, $Preview, $Blur)
"written: $Out"
