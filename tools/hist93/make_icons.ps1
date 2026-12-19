# Draws the focus icons of Russia in 1993 (92x82, the size of the mod's goal icons) in the style of 1992.
param([string]$Mod = (Join-Path $PSScriptRoot '..\..\chaos_of_decade'), [string]$Preview)
$out = Join-Path $Mod 'gfx\interface\goals\DOC193'
if (-not (Test-Path $out)) { New-Item -ItemType Directory -Force $out | Out-Null }
. (Join-Path $PSScriptRoot '..\hist92\icon_lib.ps1')
$inkL = C '#6b6250'

function BallotBox($g, [float]$x, [float]$y, [float]$w, [float]$h, $col, $colD) {
    $g.FillRectangle((B $col), $x, $y, $w, $h); $g.DrawRectangle((P $colD 1.5), $x, $y, $w, $h)
    Poly $g $colD @($x, $y, ($x + 6), ($y - 6), ($x + $w + 6), ($y - 6), ($x + $w), $y)
    Poly $g $colD @(($x + $w), $y, ($x + $w + 6), ($y - 6), ($x + $w + 6), ($y + $h - 6), ($x + $w), ($y + $h))
    $g.FillRectangle((B $black), $x + $w / 2 - 9, $y - 4, 18, 3)
}
function Smoke($g, [float]$x, [float]$y, [int]$n) {
    for ($k = 0; $k -lt $n; $k++) { $g.FillEllipse((B (C '#2b2b2b' 170)), $x + $k * 5 - $k * $k * 0.3, $y - $k * 6, 10 + $k * 2, 8 + $k) }
}

$icons = [ordered]@{}
# A folder of the Council of Ministers with the tricolour and a pen.
$icons['DOC193_cabinet'] = { param($g)
    $g.FillPath((B (C '#6d4c2f')), (RR 10 14 60 56 6)); $g.FillRectangle((B $paper), 16, 20, 48, 44); $g.DrawRectangle((P $paperD 1), 16, 20, 48, 44)
    for ($k = 0; $k -lt 4; $k++) { $g.DrawLine((P (C '#7d735c') 1), 22, 34 + $k * 7, 58 - ($k % 2) * 8, 34 + $k * 7) }
    Tricolour $g 22 23 18 8 $false
    Pen $g 54 74 86 36
}
# A ballot slipping into a box: "yes".
$icons['DOC193_referendum'] = { param($g)
    BallotBox $g 14 38 54 36 (C '#a8b0b4') $steelD
    $st = $g.Save(); $g.TranslateTransform(42, 22); $g.RotateTransform(-8)
    $g.FillRectangle((B $white), -16, -18, 32, 28); $g.DrawRectangle((P $paperD 1), -16, -18, 32, 28)
    Text $g 'ДА' -11 -14 13 $blue; $g.DrawLine((P $triR 2.5), 4, -2, 9, 4); $g.DrawLine((P $triR 2.5), 9, 4, 15, -8)
    $g.Restore($st)
}
# The hemicycle of the Congress split in two.
$icons['DOC193_deputies'] = { param($g)
    for ($r = 0; $r -lt 4; $r++) {
        $rad = 18 + $r * 9
        for ($k = 0; $k -lt 7 + $r * 2; $k++) {
            $a = [Math]::PI * ($k + 0.5) / (7 + $r * 2)
            $x = 46 - $rad * [Math]::Cos($a); $y = 70 - $rad * [Math]::Sin($a)
            $col = if ($x -lt 46) { $triR } else { $blue }
            $g.FillEllipse((B $col), $x - 3, $y - 3, 6, 6)
        }
    }
    $g.DrawLines((P $paper 3), [Drawing.PointF[]]@((PT 46 72), (PT 43 56), (PT 49 44), (PT 44 30), (PT 47 16)))
    $g.FillRectangle((B $woodD), 30, 70, 32, 6)
}
# A round table with a draft in the middle.
$icons['DOC193_conference'] = { param($g)
    $g.FillEllipse((B (C '#7a5634')), 10, 18, 72, 50); $g.FillEllipse((B (C '#8f6a44')), 14, 22, 64, 42)
    foreach ($a in 0, 45, 90, 135, 180, 225, 270, 315) { $r = [Math]::PI * $a / 180; $g.FillEllipse((B (C '#3e4a50')), 46 + 41 * [Math]::Cos($r) - 5, 43 + 30 * [Math]::Sin($r) - 5, 10, 10) }
    Sheet $g 34 30 24 26 -6; Seal $g 52 50 4
}
# Pieces of a federation that do not quite fit.
$icons['DOC193_regions'] = { param($g)
    Poly $g (C '#b8a46a') @(8, 20, 40, 12, 44, 38, 26, 46, 10, 40)
    Poly $g (C '#8fa077') @(46, 12, 84, 18, 80, 40, 48, 38)
    Poly $g (C '#c58f5a') @(12, 46, 28, 50, 46, 42, 50, 74, 16, 72)
    Poly $g (C '#7f97ad') @(52, 44, 82, 46, 78, 74, 54, 72)
    Star $g 46 40 7 $red
}
# A general's shoulder board with a large star.
$icons['DOC193_army_loyalty'] = { param($g)
    $st = $g.Save(); $g.TranslateTransform(46, 42); $g.RotateTransform(-20)
    $g.FillPath((B (C '#c9a14a')), (RR -34 -14 68 28 12)); $g.DrawPath((P $goldD 1.5), (RR -34 -14 68 28 12))
    for ($k = 0; $k -lt 8; $k++) { $g.DrawLine((P $goldD 1), -26 + $k * 7, -10, -30 + $k * 7, 10) }
    Star $g -6 0 11 (C '#e9e2c8'); $g.FillEllipse((B $goldD), 24, -4, 8, 8)
    $g.Restore($st)
    Tricolour $g 64 54 20 12 $false
}
# Decree No. 1400.
$icons['DOC193_decree'] = { param($g) Sheet $g 16 8 50 66 -3 $false; Text $g '№ 1400' 20 22 11 $ink; for ($k = 0; $k -lt 3; $k++) { $g.DrawLine((P (C '#7d735c') 1), 22, 46 + $k * 6, 58, 46 + $k * 6) }; Seal $g 60 62 11; Star $g 60 62 6 $gold }
# Scales in balance under a zero.
$icons['DOC193_zero_option'] = { param($g)
    $g.DrawLine((P $steelD 3), 46, 26, 46, 72); $g.FillRectangle((B $steelD), 30, 70, 32, 5)
    $g.DrawLine((P $steelD 3), 16, 34, 76, 34)
    foreach ($x in 16, 76) { $g.DrawLine((P $steelD 1.5), $x, 34, $x - 9, 54); $g.DrawLine((P $steelD 1.5), $x, 34, $x + 9, 54); $g.FillPie((B $gold), $x - 12, 46, 24, 16, 0, 180) }
    $g.DrawEllipse((P $triR 4), 36, 4, 20, 24)
}
# The White House in smoke and a tank.
$icons['DOC193_october'] = { param($g)
    WhiteHouse $g 14 26 1.05
    $g.FillRectangle((B (C '#232323' 200)), 31, 26, 30, 12); Smoke $g 40 22 7
    $tk = B (C '#3d4636')
    Poly $g (C '#3d4636') @(2, 70, 8, 62, 40, 62, 46, 70, 42, 76, 6, 76); $g.FillEllipse($tk, 14, 54, 20, 12); $g.DrawLine((P (C '#3d4636') 3), 30, 58, 50, 52)
}
# Two calendar pages: December and June.
$icons['DOC193_simultaneous'] = { param($g)
    foreach ($p in @(@(8, 16, '12', 'XII'), @(44, 26, '12', 'VI'))) {
        $g.FillRectangle((B $white), $p[0], $p[1], 40, 46); $g.DrawRectangle((P $paperD 1.5), $p[0], $p[1], 40, 46); $g.FillRectangle((B $triR), $p[0], $p[1], 40, 11)
        Text $g $p[2] ($p[0] + 8) ($p[1] + 14) 18 $ink; Text $g $p[3] ($p[0] + 10) ($p[1] + 32) 10 $inkL
    }
}
# A ballot box with the tricolour band and many ballots.
$icons['DOC193_duma'] = { param($g)
    BallotBox $g 16 34 56 40 (C '#d7d3c8') $steelD
    $g.FillRectangle((B $white), 16, 50, 56, 5); $g.FillRectangle((B $triB), 16, 55, 56, 5); $g.FillRectangle((B $triR), 16, 60, 56, 5)
    $cols = @('#d9c27a', '#9fc1e0', '#e2a08f', '#b6d3a2')
    for ($k = 0; $k -lt 4; $k++) { $st = $g.Save(); $g.TranslateTransform(30 + $k * 10, 20 - ($k % 2) * 6); $g.RotateTransform(-20 + $k * 12); $g.FillRectangle((B (C $cols[$k])), -6, -10, 12, 18); $g.Restore($st) }
}
# The Constitution of 1993: a white book with the tricolour.
$icons['DOC193_constitution'] = { param($g)
    $g.FillPath((B (C '#efece4')), (RR 18 6 52 70 6)); $g.DrawPath((P (C '#9b968a') 1.5), (RR 18 6 52 70 6)); $g.FillRectangle((B (C '#cfcabd')), 64, 10, 6, 62)
    $g.FillRectangle((B $white), 26, 48, 34, 5); $g.FillRectangle((B $triB), 26, 53, 34, 5); $g.FillRectangle((B $triR), 26, 58, 34, 5)
    for ($k = 0; $k -lt 2; $k++) { $g.DrawLine((P (C '#9b968a') 1.5), 28, 14 + $k * 5, 58, 14 + $k * 5) }
    $g.FillEllipse((B $gold), 36, 26, 16, 16); $g.DrawEllipse((P $goldD 1), 36, 26, 16, 16)
}
# Banknotes squeezed in a clamp.
$icons['DOC193_fedorov'] = { param($g)
    Banknotes $g 14 34
    $g.FillRectangle((B $steelD), 6, 16, 8, 50); $g.FillRectangle((B $steelD), 6, 16, 54, 8); $g.FillRectangle((B $steelD), 6, 58, 20, 8)
    $g.FillRectangle((B $steel), 52, 24, 8, 12); $g.FillRectangle((B $steel), 44, 36, 24, 6); $g.DrawLine((P $steelD 3), 56, 8, 56, 24)
    Arrow $g 74 14 74 50 $triR 4
}
# A treasury bill with coupons.
$icons['DOC193_gko'] = { param($g)
    $st = $g.Save(); $g.TranslateTransform(46, 40); $g.RotateTransform(-6)
    $g.FillRectangle((B (C '#e5dcc0')), -36, -26, 72, 52); $g.DrawRectangle((P (C '#8d7a4a') 2), -36, -26, 72, 52)
    Text $g 'ГКО' -28 -22 18 (C '#4e6440'); Text $g '1993' -28 2 11 $inkL
    $pen = P (C '#8d7a4a') 1; $pen.DashStyle = 'Dash'; $g.DrawLine($pen, 14, -26, 14, 26)
    for ($k = 0; $k -lt 3; $k++) { $g.DrawEllipse((P (C '#4e6440') 1.5), 18, -20 + $k * 15, 12, 10) }
    $g.Restore($st)
}
# A missile under a red circle.
$icons['DOC193_start2'] = { param($g)
    $st = $g.Save(); $g.TranslateTransform(46, 42); $g.RotateTransform(35)
    $g.FillRectangle((B (C '#cfd3d6')), -6, -30, 12, 50); Poly $g (C '#9aa3ab') @(-6, -30, 0, -42, 6, -30)
    Poly $g (C '#6d7f86') @(-6, 14, -14, 26, -6, 22); Poly $g (C '#6d7f86') @(6, 14, 14, 26, 6, 22); $g.FillRectangle((B $red), -6, -10, 12, 4)
    $g.Restore($st)
    $g.DrawEllipse((P $triR 5), 12, 8, 68, 68); $g.DrawLine((P $triR 5), 22, 18, 70, 66)
}
# A border post on the Panj.
$icons['DOC193_border'] = { param($g)
    Mountains $g 50
    $g.FillRectangle((B (C '#4f84b0')), 0, 62, 92, 12)
    for ($k = 0; $k -lt 6; $k++) { $c = if ($k % 2) { $green } else { $triR }; $g.FillRectangle((B $c), 60, 14 + $k * 8, 8, 8) }
    $g.DrawRectangle((P $black 1), 60, 14, 8, 48); $g.FillRectangle((B $gold), 56, 10, 16, 6)
}
# A shield over an open book: the doctrine.
$icons['DOC193_doctrine'] = { param($g)
    Poly $g (C '#5d6b47') @(46, 4, 78, 14, 74, 44, 46, 70, 18, 44, 14, 14)
    Poly $g $paper @(18, 52, 46, 58, 46, 78, 18, 72); Poly $g (C '#d3caae') @(46, 58, 74, 52, 74, 72, 46, 78)
    for ($k = 0; $k -lt 3; $k++) { $g.DrawLine((P (C '#7d735c') 1), 22, 60 + $k * 4, 42, 64 + $k * 4); $g.DrawLine((P (C '#7d735c') 1), 50, 64 + $k * 4, 70, 60 + $k * 4) }
    Star $g 46 30 10 $red
}
# Concentric rings around Moscow: the near abroad.
$icons['DOC193_near_abroad'] = { param($g)
    $g.FillEllipse((B (C '#cfc6a8')), 8, 4, 76, 76)
    foreach ($r in 34, 24, 14) { $g.DrawEllipse((P (C '#8d7a4a') 1.5), 46 - $r, 42 - $r, 2 * $r, 2 * $r) }
    foreach ($a in 20, 80, 140, 200, 260, 320) { $rr = [Math]::PI * $a / 180; $g.FillEllipse((B (C '#7d8a6a')), 46 + 28 * [Math]::Cos($rr) - 5, 42 + 28 * [Math]::Sin($rr) - 5, 10, 10) }
    Star $g 46 42 9 $red
}

foreach ($name in $icons.Keys) {
    $bmp = New-Icon $icons[$name]
    Save-Dds $bmp (Join-Path $out "$name.dds")
}

if ($Preview) {
    $n = $icons.Count; $cols = 9; $rows = [int][Math]::Ceiling($n / $cols)
    $sheet = New-Object Drawing.Bitmap (100 * $cols), (100 * $rows)
    $g = [Drawing.Graphics]::FromImage($sheet); $g.Clear((C '#5a5048'))
    $i = 0
    foreach ($name in $icons.Keys) { $g.DrawImage((Read-Dds (Join-Path $out "$name.dds")), ($i % $cols) * 100 + 4, [Math]::Floor($i / $cols) * 100 + 8); $i++ }
    $sheet.Save($Preview)
}
