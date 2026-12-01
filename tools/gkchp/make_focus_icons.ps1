# Draws the focus icons of the new GKChP branches (92x82, the size of the mod's goal icons).
param([string]$Mod = (Join-Path $PSScriptRoot '..\..\chaos_of_decade'), [string]$Preview)
. (Join-Path $PSScriptRoot 'ddsutil.ps1')
$out = Join-Path $Mod 'gfx\interface\goals\DOC133'
if (-not (Test-Path $out)) { New-Item -ItemType Directory -Force $out | Out-Null }
function C([string]$h, [int]$a = 255) { $c = [Drawing.ColorTranslator]::FromHtml($h); [Drawing.Color]::FromArgb($a, $c.R, $c.G, $c.B) }
function B($c) { New-Object Drawing.SolidBrush $c }
function P($c, [float]$w = 1.5) { $p = New-Object Drawing.Pen $c, $w; $p.LineJoin = 'Round'; $p }
function RR([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
    $g = New-Object Drawing.Drawing2D.GraphicsPath
    $g.AddArc($x, $y, $r, $r, 180, 90); $g.AddArc($x + $w - $r, $y, $r, $r, 270, 90)
    $g.AddArc($x + $w - $r, $y + $h - $r, $r, $r, 0, 90); $g.AddArc($x, $y + $h - $r, $r, $r, 90, 90); $g.CloseFigure(); $g
}
$paper = C '#e4dcc4'; $paperD = C '#b9ad8c'; $ink = C '#3a3328'; $red = C '#a3322a'; $redD = C '#6e1f1a'
$gold = C '#d8b45a'; $steel = C '#6d7f86'; $steelD = C '#3e4a50'; $wood = C '#7a5634'; $woodD = C '#4d3520'
$green = C '#5b6b3a'; $blue = C '#3d5a8a'

function New-Icon([scriptblock]$draw) {
    $b = New-Object Drawing.Bitmap 92, 82, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($b); $g.SmoothingMode = 'AntiAlias'; $g.Clear([Drawing.Color]::Transparent)
    # Shadow pass: draw in translucent black, offset, then the real pass.
    $s = New-Object Drawing.Bitmap 92, 82, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $gs = [Drawing.Graphics]::FromImage($s); $gs.SmoothingMode = 'AntiAlias'
    & $draw $gs $true
    $ia = New-Object Drawing.Imaging.ImageAttributes
    $cm = New-Object Drawing.Imaging.ColorMatrix
    $cm.Matrix00 = 0; $cm.Matrix11 = 0; $cm.Matrix22 = 0; $cm.Matrix33 = 0.45
    $ia.SetColorMatrix($cm)
    $g.DrawImage($s, (New-Object Drawing.Rectangle 3, 3, 92, 82), 0, 0, 92, 82, 'Pixel', $ia)
    & $draw $g $false
    return $b
}
function Sheet($g, [float]$x, [float]$y, [float]$w, [float]$h, [float]$rot, [bool]$lines = $true) {
    $st = $g.Save(); $g.TranslateTransform($x + $w / 2, $y + $h / 2); $g.RotateTransform($rot)
    $g.FillRectangle((B $paper), - $w / 2, - $h / 2, $w, $h); $g.DrawRectangle((P $paperD 1), - $w / 2, - $h / 2, $w, $h)
    if ($lines) { for ($k = 0; $k -lt 5; $k++) { $yy = - $h / 2 + 7 + $k * ($h - 12) / 5; $g.DrawLine((P (C '#7d735c') 1), - $w / 2 + 5, $yy, $w / 2 - 6 - ($k % 2) * 6, $yy) } }
    $g.Restore($st)
}
function Seal($g, [float]$x, [float]$y, [float]$r) {
    $g.FillEllipse((B $red), $x - $r, $y - $r, 2 * $r, 2 * $r); $g.DrawEllipse((P $redD 1.5), $x - $r, $y - $r, 2 * $r, 2 * $r)
    $g.DrawEllipse((P (C '#e2a08f') 1), $x - $r * 0.6, $y - $r * 0.6, 1.2 * $r, 1.2 * $r)
}
function Star($g, [float]$cx, [float]$cy, [float]$r, $col) {
    $pts = New-Object 'Collections.Generic.List[Drawing.PointF]'
    for ($k = 0; $k -lt 10; $k++) { $a = [Math]::PI / 2 + $k * [Math]::PI / 5; $rr = if ($k % 2) { $r * 0.42 } else { $r }; $pts.Add((New-Object Drawing.PointF ($cx + $rr * [Math]::Cos($a)), ($cy - $rr * [Math]::Sin($a)))) }
    $g.FillPolygon((B $col), $pts.ToArray())
}
function Building($g, [float]$x, [float]$y, [float]$w, [float]$h) {
    $g.FillRectangle((B (C '#b9b2a0')), $x, $y + $h * 0.28, $w, $h * 0.72)
    $roof = [Drawing.PointF[]]@((New-Object Drawing.PointF ($x - 3), ($y + $h * 0.3)), (New-Object Drawing.PointF ($x + $w / 2), $y), (New-Object Drawing.PointF ($x + $w + 3), ($y + $h * 0.3)))
    $g.FillPolygon((B (C '#9b937f')), $roof)
    for ($k = 0; $k -lt 5; $k++) { $g.FillRectangle((B (C '#857d6a')), $x + 4 + $k * ($w - 8) / 4.6, $y + $h * 0.36, 4, $h * 0.56) }
    $g.FillRectangle((B (C '#6f6857')), $x - 3, $y + $h - 4, $w + 6, 4)
}

$icons = [ordered]@{}
# Heirs of the Leningrad group: leaflets and a small Russian tricolour.
$icons['DOC133_Y_heirs'] = { param($g, $sh)
    Sheet $g 14 18 36 46 -12; Sheet $g 40 14 36 46 9; Sheet $g 27 26 34 42 -2
    $g.FillRectangle((B (C '#f2f2f2')), 56, 50, 22, 6); $g.FillRectangle((B $blue), 56, 56, 22, 6); $g.FillRectangle((B (C '#b8312a')), 56, 62, 22, 6)
    $g.DrawLine((P $woodD 2.2), 56, 48, 56, 78)
}
# Russia must stay united: the RSFSR silhouette from the game map under a seal.
$icons['DOC133_Y_united'] = { param($g, $sh)
    $map = Read-Dds (Join-Path $Mod 'gfx\interface\docopp\map_bg.dds')
    $mask = New-Object Drawing.Bitmap 84, 32
    for ($y = 0; $y -lt 32; $y++) { for ($x = 0; $x -lt 84; $x++) {
        $px = $map.GetPixel([int]($x * $map.Width / 84), [int]($y * $map.Height / 32))
        if ($px.R -lt 40 -and $px.G -gt 30 -and $px.G -lt 50) { $mask.SetPixel($x, $y, (C '#8a2622')) } } }
    $g.DrawImage($mask, 4, 22, 84, 32)
    Seal $g 66 60 10; Star $g 66 60 5 $gold
}
# Find a common language: a rotary telephone and a note.
$icons['DOC133_Y_common'] = { param($g, $sh)
    Sheet $g 52 14 30 38 8
    $g.FillPath((B (C '#2f3a3e')), (RR 10 40 50 30 10)); $g.FillEllipse((B (C '#c9c3b0')), 22 , 44, 26, 22); $g.DrawEllipse((P (C '#2f3a3e') 2), 27, 48, 16, 14)
    $g.FillPath((B (C '#2f3a3e')), (RR 6 28 58 12 8))
}
# Emergency envoys: a briefcase with a seal.
$icons['DOC133_Y_envoys'] = { param($g, $sh)
    $g.DrawArc((P $woodD 4), 34, 14, 24, 18, 180, 180)
    $g.FillPath((B $wood), (RR 12 24 68 46 8)); $g.DrawPath((P $woodD 2), (RR 12 24 68 46 8))
    $g.DrawLine((P $woodD 2), 12, 40, 80, 40); $g.FillRectangle((B $gold), 42, 36, 8, 8)
    Seal $g 64 58 8
}
# The last reserves of the state: an open safe with a few bundles of notes.
$icons['DOC133_Y_reserves'] = { param($g, $sh)
    $g.FillPath((B $steel), (RR 14 12 60 62 6)); $g.DrawPath((P $steelD 2), (RR 14 12 60 62 6))
    $g.FillRectangle((B (C '#1c2326')), 22, 20, 44, 46)
    $g.FillRectangle((B (C '#7e9a6a')), 28, 52, 30, 8); $g.DrawRectangle((P (C '#4e6440') 1), 28, 52, 30, 8)
    $g.FillRectangle((B (C '#7e9a6a')), 32, 46, 22, 6)
    $g.FillPath((B $steelD), (RR 68 18 16 50 4)); $g.FillEllipse((B $gold), 72, 38, 8, 8)
}
# We can still fix everything: a report with ticks and a pen.
$icons['DOC133_Y_fix'] = { param($g, $sh)
    Sheet $g 18 10 46 62 -4 $false
    for ($k = 0; $k -lt 4; $k++) { $yy = 22 + $k * 12; $g.DrawLine((P (C '#7d735c') 1.2), 36, $yy, 58, $yy)
        if ($k -lt 2) { $g.DrawLines((P (C '#3c6b3c') 2.2), [Drawing.PointF[]]@((New-Object Drawing.PointF 24, $yy), (New-Object Drawing.PointF 27, ($yy + 3)), (New-Object Drawing.PointF 32, ($yy - 4)))) }
        else { $g.DrawRectangle((P (C '#7d735c') 1.2), 24, $yy - 4, 7, 7) } }
    $g.DrawLine((P (C '#1f2a40') 4), 60, 70, 84, 40); $g.DrawLine((P $gold 4), 82, 42, 86, 37)
}
# It was better under Gorbachev: an empty chairman's chair before a pale portrait frame.
$icons['DOC133_Y_gorbachev'] = { param($g, $sh)
    $g.FillRectangle((B (C '#cfc6ae' 200)), 26, 6, 40, 30); $g.DrawRectangle((P $wood 3), 26, 6, 40, 30)
    $g.FillEllipse((B (C '#a89f88' 160)), 38, 11, 16, 16)
    $g.FillPath((B $redD), (RR 28 34 36 32 8)); $g.FillPath((B $red), (RR 24 54 44 12 4))
    $g.FillRectangle((B $woodD), 28, 66, 4, 12); $g.FillRectangle((B $woodD), 60, 66, 4, 12)
}
# Civil administration: an administrative building with a star.
$icons['DOC133_Z_civil'] = { param($g, $sh)
    Building $g 14 20 64 52; Star $g 46 29 6 $red
}
# Under the protection of the state: a shield with a star.
$icons['DOC133_Z_under'] = { param($g, $sh)
    $sp = New-Object Drawing.Drawing2D.GraphicsPath
    $sp.AddLines([Drawing.PointF[]]@((New-Object Drawing.PointF 46, 6), (New-Object Drawing.PointF 76, 16), (New-Object Drawing.PointF 72, 48), (New-Object Drawing.PointF 46, 76), (New-Object Drawing.PointF 20, 48), (New-Object Drawing.PointF 16, 16))); $sp.CloseFigure()
    $g.FillPath((B $green), $sp); $g.DrawPath((P (C '#33401f') 3), $sp)
    Star $g 46 38 16 $red
}
# Continuity of government: linked nodes, like a chart of state bodies.
$icons['DOC133_K_continuity'] = { param($g, $sh)
    $nodes = @(@(46, 14), @(20, 40), @(46, 40), @(72, 40), @(30, 68), @(62, 68))
    foreach ($e in @(@(0, 1), @(0, 2), @(0, 3), @(1, 4), @(2, 4), @(2, 5), @(3, 5))) { $a = $nodes[$e[0]]; $b2 = $nodes[$e[1]]; $g.DrawLine((P $steelD 3), $a[0], $a[1], $b2[0], $b2[1]) }
    foreach ($n in $nodes) { $g.FillRectangle((B $paper), $n[0] - 9, $n[1] - 6, 18, 12); $g.DrawRectangle((P $steelD 1.5), $n[0] - 9, $n[1] - 6, 18, 12) }
    $g.FillRectangle((B $red), 37, 8, 18, 12)
}
# Control restored: a stamped folder.
$icons['DOC133_K_control'] = { param($g, $sh)
    $g.FillPath((B (C '#c9a96b')), (RR 10 20 70 54 4)); $g.FillPath((B (C '#c9a96b')), (RR 10 14 28 10 3))
    $g.DrawPath((P (C '#7a6238') 2), (RR 10 20 70 54 4))
    $g.FillRectangle((B $paper), 18, 28, 54, 6)
    $st = $g.Save(); $g.TranslateTransform(54, 54); $g.RotateTransform(-14)
    $g.DrawRectangle((P $red 3), -22, -10, 44, 20); $g.DrawLine((P $red 2), -16, 0, 16, 0); $g.Restore($st)
}
# Militia and local soviets: a militia cap in front of a council building.
$icons['DOC133_P_soviets'] = { param($g, $sh)
    Building $g 30 8 52 44
    $g.FillEllipse((B (C '#3b4a6b')), 8, 40, 56, 22); $g.FillRectangle((B (C '#3b4a6b')), 14, 50, 44, 14)
    $g.FillRectangle((B (C '#a8302a')), 14, 58, 44, 6); $g.FillPath((B (C '#1a1f2a')), (RR 6 62 60 8 4)); Star $g 36 50 4 $gold
}
# One law for everyone: a bound code with scales.
$icons['DOC133_P_law'] = { param($g, $sh)
    $g.FillPath((B (C '#5e2a24')), (RR 14 22 48 54 4)); $g.FillRectangle((B $paper), 58, 26, 6, 46)
    $g.DrawPath((P (C '#3a1814') 2), (RR 14 22 48 54 4)); Star $g 38 40 8 $gold
    $g.DrawLine((P $gold 2.5), 70, 8, 70, 46); $g.DrawLine((P $gold 2.5), 56, 16, 84, 16)
    $g.DrawArc((P $gold 2), 52, 16, 10, 10, 0, 180); $g.DrawArc((P $gold 2), 78, 16, 10, 10, 0, 180)
}

$sheet = New-Object Drawing.Bitmap (92 * $icons.Count), 82
$gs = [Drawing.Graphics]::FromImage($sheet); $gs.Clear((C '#2a2a2a')); $i = 0
foreach ($k in $icons.Keys) {
    $bmp = New-Icon $icons[$k]
    Save-Dds $bmp (Join-Path $out "$k.dds")
    $gs.DrawImage($bmp, 92 * $i, 0); $i++
}
if ($Preview) { $sheet.Save($Preview) }
"$($icons.Count) icons"
