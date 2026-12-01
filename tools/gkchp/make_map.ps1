param([string]$Out, [string]$Preview, [int]$W = 640, [int]$H = 240)
. (Join-Path $PSScriptRoot 'ddsutil.ps1')
$sp = $PSScriptRoot
if (-not ('MapData' -as [type])) {
    Add-Type -Path "$sp\mapdata.cs", "$sp\maprender.cs" -ReferencedAssemblies System.Drawing
}
$V = 'A:\SteamLibrary\steamapps\common\Hearts of Iron IV\map'
[MapData]::Load("$V\provinces.bmp", "$V\definition.csv", (Join-Path $PSScriptRoot '..\..\chaos_of_decade\history\states'))
$sea = New-Object 'System.Collections.Generic.HashSet[int]'
foreach ($l in Get-Content "$V\definition.csv") { $p = $l.Split(';'); if ($p.Count -gt 4 -and ($p[4] -eq 'sea' -or $p[4] -eq 'lake')) { [void]$sea.Add([int]$p[0]) } }
$regionOfState = New-Object 'System.Collections.Generic.Dictionary[int,int]'
foreach ($l in Get-Content "$sp\regions.tsv") { $r, $ids = $l.Split("`t"); foreach ($s in $ids.Split(' ')) { $regionOfState[[int]$s] = [int]$r } }
[MapRender]::Build($regionOfState, $sea, $W, $H, 200)
"source box x $([MapRender]::X0)-$([MapRender]::X1) y $([MapRender]::Y0)-$([MapRender]::Y1)"

function C([string]$h) { [Drawing.ColorTranslator]::FromHtml($h) }
# Control colours from the spec: 80-100, 60-79, 40-59, 20-39, 0-19.
$palette = @((C '#2f6b3d'), (C '#6f8a3c'), (C '#c4a33b'), (C '#c26c2c'), (C '#8a2622'))
$bg = [MapRender]::Background((C '#0f1c22'), (C '#2a3338'), (C '#1c262b'), 3)
Save-Dds $bg "$Out\map_bg.dds"
$comp = New-Object Drawing.Bitmap $bg
$g = [Drawing.Graphics]::FromImage($comp)
$info = @()
for ($r = 1; $r -le 8; $r++) {
    for ($k = 0; $k -lt 5; $k++) {
        $f = [MapRender]::Fill($r, $palette[$k], 10 * $r + $k)
        Save-Dds $f "$Out\r${r}_c$($k + 1).dds"
        if ($k -eq (($r + 1) % 5)) { $g.DrawImage($f, [MapRender]::BX0[$r], [MapRender]::BY0[$r]) }
    }
    $s = [MapRender]::Selection($r, (C '#f0d27a'))
    Save-Dds $s "$Out\r${r}_sel.dds"
    if ($r -eq 6) { $g.DrawImage($s, [MapRender]::BX0[$r], [MapRender]::BY0[$r]) }
    $info += "{0}`t{1}`t{2}`t{3}`t{4}`t{5:0}`t{6:0}" -f $r, [MapRender]::BX0[$r], [MapRender]::BY0[$r], ([MapRender]::BX1[$r] - [MapRender]::BX0[$r] + 1), ([MapRender]::BY1[$r] - [MapRender]::BY0[$r] + 1), [MapRender]::CX[$r], [MapRender]::CY[$r]
}
$comp.Save($Preview, [Drawing.Imaging.ImageFormat]::Png)
$info -join "`n" | Set-Content "$sp\region_boxes.tsv" -Encoding ascii
$info
