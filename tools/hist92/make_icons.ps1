# Draws the focus icons of Russia 1991-1992 (92x82, the size of the mod's goal icons).
param([string]$Mod = (Join-Path $PSScriptRoot '..\..\chaos_of_decade'), [string]$Preview)
. (Join-Path $PSScriptRoot '..\gkchp\ddsutil.ps1')
$out = Join-Path $Mod 'gfx\interface\goals\DOC192'
if (-not (Test-Path $out)) { New-Item -ItemType Directory -Force $out | Out-Null }

function C([string]$h, [int]$a = 255) { $c = [Drawing.ColorTranslator]::FromHtml($h); [Drawing.Color]::FromArgb($a, $c.R, $c.G, $c.B) }
function B($c) { New-Object Drawing.SolidBrush $c }
function P($c, [float]$w = 1.5) { $p = New-Object Drawing.Pen $c, $w; $p.LineJoin = 'Round'; $p.StartCap = 'Round'; $p.EndCap = 'Round'; $p }
function PT([double]$x, [double]$y) { New-Object Drawing.PointF ([float]$x), ([float]$y) }
function Poly($g, $col, [double[]]$xy) {
    $pts = New-Object 'Collections.Generic.List[Drawing.PointF]'
    for ($k = 0; $k -lt $xy.Count; $k += 2) { $pts.Add((PT $xy[$k] $xy[$k + 1])) }
    $g.FillPolygon((B $col), $pts.ToArray())
}
function RR([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
    $g = New-Object Drawing.Drawing2D.GraphicsPath
    $g.AddArc($x, $y, $r, $r, 180, 90); $g.AddArc($x + $w - $r, $y, $r, $r, 270, 90)
    $g.AddArc($x + $w - $r, $y + $h - $r, $r, $r, 0, 90); $g.AddArc($x, $y + $h - $r, $r, $r, 90, 90); $g.CloseFigure(); $g
}
$paper = C '#e4dcc4'; $paperD = C '#b9ad8c'; $ink = C '#3a3328'; $red = C '#a3322a'; $redD = C '#6e1f1a'
$gold = C '#d8b45a'; $goldD = C '#8f7330'; $steel = C '#6d7f86'; $steelD = C '#3e4a50'; $wood = C '#7a5634'; $woodD = C '#4d3520'
$green = C '#5b6b3a'; $greenD = C '#38431f'; $blue = C '#3d5a8a'; $blueL = C '#6f93c8'; $white = C '#f2f2f2'
$triR = C '#b8312a'; $triB = C '#2f5fa8'; $stone = C '#b9b2a0'; $stoneD = C '#857d6a'; $black = C '#22262a'

function New-Icon([scriptblock]$draw) {
    $b = New-Object Drawing.Bitmap 92, 82, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($b); $g.SmoothingMode = 'AntiAlias'; $g.Clear([Drawing.Color]::Transparent)
    $s = New-Object Drawing.Bitmap 92, 82, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $gs = [Drawing.Graphics]::FromImage($s); $gs.SmoothingMode = 'AntiAlias'
    & $draw $gs
    $ia = New-Object Drawing.Imaging.ImageAttributes
    $cm = New-Object Drawing.Imaging.ColorMatrix
    $cm.Matrix00 = 0; $cm.Matrix11 = 0; $cm.Matrix22 = 0; $cm.Matrix33 = 0.45
    $ia.SetColorMatrix($cm)
    $g.DrawImage($s, (New-Object Drawing.Rectangle 3, 3, 92, 82), 0, 0, 92, 82, 'Pixel', $ia)
    & $draw $g
    return $b
}
function Sheet($g, [float]$x, [float]$y, [float]$w, [float]$h, [float]$rot, [bool]$lines = $true) {
    $st = $g.Save(); $g.TranslateTransform($x + $w / 2, $y + $h / 2); $g.RotateTransform($rot)
    $g.FillRectangle((B $paper), - $w / 2, - $h / 2, $w, $h); $g.DrawRectangle((P $paperD 1), - $w / 2, - $h / 2, $w, $h)
    if ($lines) { for ($k = 0; $k -lt 5; $k++) { $yy = - $h / 2 + 8 + $k * ($h - 14) / 5; $g.DrawLine((P (C '#7d735c') 1), - $w / 2 + 5, $yy, $w / 2 - 6 - ($k % 2) * 6, $yy) } }
    $g.Restore($st)
}
function Seal($g, [float]$x, [float]$y, [float]$r) {
    $g.FillEllipse((B $red), $x - $r, $y - $r, 2 * $r, 2 * $r); $g.DrawEllipse((P $redD 1.5), $x - $r, $y - $r, 2 * $r, 2 * $r)
    $g.DrawEllipse((P (C '#e2a08f') 1), $x - $r * 0.6, $y - $r * 0.6, 1.2 * $r, 1.2 * $r)
}
function Star($g, [float]$cx, [float]$cy, [float]$r, $col) {
    $pts = New-Object 'Collections.Generic.List[Drawing.PointF]'
    for ($k = 0; $k -lt 10; $k++) { $a = [Math]::PI / 2 + $k * [Math]::PI / 5; $rr = if ($k % 2) { $r * 0.42 } else { $r }; $pts.Add((PT ($cx + $rr * [Math]::Cos($a)) ($cy - $rr * [Math]::Sin($a)))) }
    $g.FillPolygon((B $col), $pts.ToArray())
}
function Tricolour($g, [float]$x, [float]$y, [float]$w, [float]$h, [bool]$pole = $true) {
    $g.FillRectangle((B $white), $x, $y, $w, $h / 3); $g.FillRectangle((B $triB), $x, $y + $h / 3, $w, $h / 3); $g.FillRectangle((B $triR), $x, $y + 2 * $h / 3, $w, $h / 3)
    $g.DrawRectangle((P (C '#555555') 0.8), $x, $y, $w, $h)
    if ($pole) { $g.DrawLine((P $woodD 2.4), $x, $y - 2, $x, $y + $h * 2.6) }
}
function Building($g, [float]$x, [float]$y, [float]$w, [float]$h, $col = $stone) {
    $g.FillRectangle((B $col), $x, $y + $h * 0.28, $w, $h * 0.72)
    Poly $g (C '#9b937f') @(($x - 3), ($y + $h * 0.3), ($x + $w / 2), $y, ($x + $w + 3), ($y + $h * 0.3))
    for ($k = 0; $k -lt 5; $k++) { $g.FillRectangle((B $stoneD), $x + 4 + $k * ($w - 8) / 4.6, $y + $h * 0.36, 4, $h * 0.56) }
    $g.FillRectangle((B (C '#6f6857')), $x - 3, $y + $h - 4, $w + 6, 4)
}
function WhiteHouse($g, [float]$x, [float]$y, [float]$s) {
    $g.FillRectangle((B (C '#e8e4da')), $x, $y + 18 * $s, 60 * $s, 22 * $s)
    $g.FillRectangle((B (C '#f2efe7')), $x + 16 * $s, $y, 28 * $s, 22 * $s)
    for ($k = 0; $k -lt 6; $k++) { $g.DrawLine((P (C '#9aa3ab') 1), $x + 3 * $s, $y + (21 + $k * 3) * $s, $x + 57 * $s, $y + (21 + $k * 3) * $s) }
    for ($k = 0; $k -lt 6; $k++) { $g.DrawLine((P (C '#9aa3ab') 1), $x + 18 * $s, $y + (3 + $k * 3) * $s, $x + 42 * $s, $y + (3 + $k * 3) * $s) }
    $g.FillRectangle((B (C '#c9a14a')), $x + 25 * $s, $y - 4 * $s, 10 * $s, 4 * $s)
}
function Kremlin($g, [float]$x, [float]$y) {
    $g.FillRectangle((B (C '#a43a2c')), $x, $y + 22, 34, 18)
    for ($k = 0; $k -lt 6; $k++) { $g.FillRectangle((B (C '#a43a2c')), $x + $k * 6, $y + 19, 4, 4) }
    $g.FillRectangle((B (C '#b54434')), $x + 11, $y + 6, 12, 18)
    Poly $g (C '#3f6e4a') @(($x + 9), ($y + 7), ($x + 17), ($y - 6), ($x + 25), ($y + 7))
    Star $g ($x + 17) ($y - 9) 4 $red
}
function Banknotes($g, [float]$x, [float]$y) {
    for ($k = 2; $k -ge 0; $k--) {
        $g.FillRectangle((B (C '#8ea67a')), $x + $k * 3, $y - $k * 4, 42, 22); $g.DrawRectangle((P (C '#4e6440') 1), $x + $k * 3, $y - $k * 4, 42, 22)
    }
    $g.DrawEllipse((P (C '#4e6440') 1.2), $x + 14, $y + 4, 14, 14)
}
function Factory($g, [float]$x, [float]$y) {
    $g.FillRectangle((B (C '#8a8274')), $x, $y + 14, 50, 26)
    Poly $g (C '#8a8274') @($x, ($y + 14), ($x + 12), ($y + 4), ($x + 12), ($y + 14), ($x + 24), ($y + 4), ($x + 24), ($y + 14), ($x + 36), ($y + 4), ($x + 36), ($y + 14))
    $g.FillRectangle((B (C '#6d665a')), $x + 40, $y - 10, 7, 26)
    for ($k = 0; $k -lt 4; $k++) { $g.FillRectangle((B (C '#d8c27a')), $x + 5 + $k * 11, $y + 22, 6, 7) }
}
function Gear($g, [float]$cx, [float]$cy, [float]$r, $col) {
    for ($k = 0; $k -lt 8; $k++) { $a = $k * 45; $st = $g.Save(); $g.TranslateTransform($cx, $cy); $g.RotateTransform($a); $g.FillRectangle((B $col), - $r * 0.18, - $r * 1.25, $r * 0.36, $r * 0.5); $g.Restore($st) }
    $g.FillEllipse((B $col), $cx - $r, $cy - $r, 2 * $r, 2 * $r); $g.FillEllipse((B (C '#2c2c2c')), $cx - $r * 0.35, $cy - $r * 0.35, $r * 0.7, $r * 0.7)
}
function Helmet($g, [float]$x, [float]$y, $col, $colD) {
    $g.FillPie((B $col), $x, $y, 50, 44, 180, 180); $g.FillRectangle((B $colD), $x - 4, $y + 20, 58, 6)
}
function Mountains($g, [float]$y) {
    Poly $g (C '#6e7a80') @(2, $y, 26, ($y - 34), 44, ($y - 12), 60, ($y - 40), 90, $y)
    Poly $g $white @(20, ($y - 28), 26, ($y - 34), 32, ($y - 27), 26, ($y - 24))
    Poly $g $white @(54, ($y - 33), 60, ($y - 40), 67, ($y - 32), 60, ($y - 30))
}
function Tag($g, [float]$x, [float]$y, [string]$text) {
    Poly $g (C '#e9d9a6') @($x, ($y + 10), ($x + 10), $y, ($x + 50), $y, ($x + 50), ($y + 26), ($x + 10), ($y + 26), $x, ($y + 16))
    $g.DrawPolygon((P $goldD 1.2), [Drawing.PointF[]]@((PT $x ($y + 10)), (PT ($x + 10) $y), (PT ($x + 50) $y), (PT ($x + 50) ($y + 26)), (PT ($x + 10) ($y + 26)), (PT $x ($y + 16))))
    $g.FillEllipse((B $ink), $x + 7, $y + 11, 4, 4)
    $f = New-Object Drawing.Font 'Georgia', 10, ([Drawing.FontStyle]::Bold), ([Drawing.GraphicsUnit]::Pixel)
    $g.DrawString($text, $f, (B $ink), $x + 14, $y + 6)
}
function Arrow($g, [float]$x1, [float]$y1, [float]$x2, [float]$y2, $col, [float]$w = 4) {
    $p = P $col $w; $p.CustomEndCap = New-Object Drawing.Drawing2D.AdjustableArrowCap 3, 3
    $g.DrawLine($p, $x1, $y1, $x2, $y2)
}
function Pen($g, [float]$x1, [float]$y1, [float]$x2, [float]$y2) {
    $g.DrawLine((P (C '#1f2a40') 4), $x1, $y1, $x2, $y2); $g.DrawLine((P $gold 4), $x1 + ($x2 - $x1) * 0.88, $y1 + ($y2 - $y1) * 0.88, $x2, $y2)
}
function Text($g, [string]$t, [float]$x, [float]$y, [float]$size, $col, [string]$font = 'Georgia') {
    $f = New-Object Drawing.Font $font, $size, ([Drawing.FontStyle]::Bold), ([Drawing.GraphicsUnit]::Pixel)
    $g.DrawString($t, $f, (B $col), $x, $y)
}

$icons = [ordered]@{}
# The White House under the tricolour.
$icons['DOC192_victory'] = { param($g) WhiteHouse $g 16 34 1.0; Tricolour $g 52 6 26 16 }
# The sealed doors of the Central Committee.
$icons['DOC192_party'] = { param($g)
    $g.FillRectangle((B (C '#7b5a3c')), 20, 10, 52, 64); $g.DrawRectangle((P $woodD 2), 20, 10, 52, 64); $g.DrawLine((P $woodD 2), 46, 10, 46, 74)
    $g.DrawLine((P (C '#c9c2ad') 3), 18, 30, 74, 52); Seal $g 46 41 9
    $g.FillRectangle((B (C '#c9a14a')), 28, 16, 36, 8)
}
# Folders of the Union ministries tied with a tricolour ribbon.
$icons['DOC192_ministries'] = { param($g)
    for ($k = 0; $k -lt 3; $k++) { $g.FillRectangle((B (C '#c8b583')), 14 + $k * 4, 50 - $k * 14, 58, 14); $g.DrawRectangle((P (C '#8d7a4a') 1), 14 + $k * 4, 50 - $k * 14, 58, 14) }
    $g.FillRectangle((B $white), 44, 20, 5, 46); $g.FillRectangle((B $triB), 49, 20, 5, 46); $g.FillRectangle((B $triR), 54, 20, 5, 46)
}
# A shield divided into three services.
$icons['DOC192_kgb'] = { param($g)
    Poly $g (C '#7d8a6a') @(46, 6, 78, 16, 74, 48, 46, 76, 18, 48, 14, 16)
    $g.DrawLine((P $paper 3), 46, 8, 46, 74); $g.DrawLine((P $paper 3), 46, 40, 76, 30); $g.DrawLine((P $paper 3), 46, 40, 16, 30)
    Star $g 46 26 7 $red
}
# A decree with a golden seal: the special powers of the Congress.
$icons['DOC192_powers'] = { param($g) Sheet $g 20 8 46 62 -4; Seal $g 56 60 10; Star $g 56 60 5 $gold; Pen $g 66 72 86 40 }
# A fork of two roads: the choice of the economic course.
$icons['DOC192_course'] = { param($g)
    Poly $g (C '#b9ad8c') @(40, 78, 52, 78, 50, 46, 44, 46)
    Arrow $g 47 50 20 14 $triR 6; Arrow $g 47 50 74 14 $blue 6
    $g.FillEllipse((B $paper), 38, 40, 18, 18); $g.DrawEllipse((P $paperD 1.5), 38, 40, 18, 18)
}
# Mountains of the North Caucasus and a soldier's helmet.
$icons['DOC192_chechnya'] = { param($g) Mountains $g 66; Helmet $g 22 44 (C '#5d6b47') (C '#3e4a2c') }
# Pines of the Belovezhskaya forest and three signatures.
$icons['DOC192_belavezha'] = { param($g)
    foreach ($x in 10, 30, 52) { Poly $g (C '#2f5a3a') @(($x + 14), 4, ($x + 28), 40, $x, 40); Poly $g (C '#3b6e47') @(($x + 14), 14, ($x + 30), 52, ($x - 2), 52); $g.FillRectangle((B $woodD), $x + 11, 52, 6, 8) }
    Sheet $g 22 56 50 22 0 $false
    foreach ($k in 0, 1, 2) { $g.DrawBezier((P $blue 1.5), (PT (28 + $k * 15) 70), (PT (32 + $k * 15) 62), (PT (36 + $k * 15) 74), (PT (40 + $k * 15) 66)) }
}
# A globe and the chair of a permanent member.
$icons['DOC192_heir'] = { param($g)
    $g.FillEllipse((B (C '#5f88b8')), 10, 8, 56, 56); $g.DrawEllipse((P (C '#2e4d73') 2), 10, 8, 56, 56)
    $g.DrawEllipse((P $white 1.5), 24, 8, 28, 56); $g.DrawLine((P $white 1.5), 10, 36, 66, 36)
    $g.FillRectangle((B $wood), 56, 40, 26, 6); $g.FillRectangle((B $wood), 76, 18, 6, 28); $g.FillRectangle((B $woodD), 58, 46, 4, 26); $g.FillRectangle((B $woodD), 76, 46, 4, 26)
    Tricolour $g 60 20 14 10 $false
}
# A price tag and a steep arrow.
$icons['DOC192_prices'] = { param($g) Tag $g 8 40 '1992'; Arrow $g 40 72 78 10 $triR 6 }
# A street stall with goods.
$icons['DOC192_trade'] = { param($g)
    Poly $g (C '#c24b3a') @(8, 26, 84, 26, 76, 12, 16, 12); for ($k = 0; $k -lt 4; $k++) { Poly $g $white @((16 + $k * 17), 12, (24 + $k * 17), 12, (22 + $k * 17), 26, (12 + $k * 17), 26) }
    $g.FillRectangle((B $wood), 12, 50, 68, 22); $g.FillRectangle((B $woodD), 12, 46, 68, 6)
    foreach ($x in 18, 32, 46, 60) { $g.FillEllipse((B (C '#d0812f')), $x, 36, 12, 12) }
    $g.DrawLine((P $woodD 3), 14, 26, 14, 50); $g.DrawLine((P $woodD 3), 78, 26, 78, 50)
}
# Scissors over the budget.
$icons['DOC192_budget'] = { param($g)
    Banknotes $g 10 40
    $st = $g.Save(); $g.TranslateTransform(60, 34); $g.RotateTransform(-35)
    $g.FillRectangle((B $steel), -4, -30, 8, 34); $g.FillRectangle((B $steelD), 6, -30, 8, 34)
    $g.DrawEllipse((P $red 4), -10, 4, 14, 16); $g.DrawEllipse((P $red 4), 6, 4, 14, 16); $g.Restore($st)
}
# A bank with columns and a dollar sign.
$icons['DOC192_imf'] = { param($g)
    Poly $g (C '#b8b2a2') @(8, 26, 46, 6, 84, 26); $g.FillRectangle((B (C '#cfc9b8')), 12, 26, 68, 6)
    foreach ($x in 16, 30, 44, 58, 72) { $g.FillRectangle((B (C '#cfc9b8')), $x - 3, 32, 8, 32) }
    $g.FillRectangle((B (C '#a59f8f')), 8, 64, 76, 8)
    Text $g '$' 38 8 18 (C '#3c6b3c')
}
# A factory with a sale tag.
$icons['DOC192_privatization'] = { param($g) Factory $g 8 30; Tag $g 40 50 'АО' }
# The voucher: a privatisation cheque for ten thousand rubles.
$icons['DOC192_vouchers'] = { param($g)
    $st = $g.Save(); $g.TranslateTransform(46, 42); $g.RotateTransform(-8)
    $g.FillRectangle((B (C '#cfe0c6')), -38, -24, 76, 48); $g.DrawRectangle((P (C '#5f7d55') 2), -38, -24, 76, 48)
    $g.DrawRectangle((P (C '#5f7d55') 1), -34, -20, 68, 40)
    Text $g '10 000' -30 -14 15 (C '#3f5a38'); Text $g 'рублей' -18 4 10 (C '#3f5a38')
    $g.Restore($st)
}
# A coin split along a border.
$icons['DOC192_ruble_zone'] = { param($g)
    $g.FillEllipse((B $gold), 14, 10, 62, 62); $g.DrawEllipse((P $goldD 2), 14, 10, 62, 62); Text $g 'руб' 26 30 18 $goldD
    $g.DrawLines((P (C '#22262a') 3), [Drawing.PointF[]]@((PT 46 4), (PT 40 24), (PT 52 40), (PT 42 58), (PT 48 78)))
}
# A chart line that bends down and levels.
$icons['DOC192_stabilization'] = { param($g)
    Sheet $g 12 8 68 66 0 $false
    $g.DrawLine((P $paperD 1), 20, 66, 74, 66); $g.DrawLine((P $paperD 1), 20, 66, 20, 14)
    $g.DrawLines((P $triR 3), [Drawing.PointF[]]@((PT 22 18), (PT 34 26), (PT 44 44), (PT 56 52), (PT 72 54)))
}
# A tag on a staircase: prices freed step by step.
$icons['DOC192_G_prices'] = { param($g)
    for ($k = 0; $k -lt 4; $k++) { $g.FillRectangle((B (C '#b9ad8c')), 8 + $k * 18, 64 - $k * 12, 20, 12 + $k * 12) }
    Tag $g 34 8 'цена'
}
# A factory and a handshake: the red directors.
$icons['DOC192_G_directors'] = { param($g)
    Factory $g 6 8
    $g.FillPath((B (C '#2f3a3e')), (RR 14 54 34 14 6)); $g.FillPath((B (C '#4b5560')), (RR 44 54 34 14 6)); $g.FillEllipse((B (C '#c79a7a')), 38, 52, 18, 16)
}
# Chain links of the economic union.
$icons['DOC192_G_union'] = { param($g)
    foreach ($k in 0, 1, 2) { $g.DrawEllipse((P (C '#8f8a7c') 6), 6 + $k * 24, 26, 34, 24) }
    Star $g 46 14 8 $gold
}
# Banknotes and a gear: credits to industry.
$icons['DOC192_G_credits'] = { param($g) Banknotes $g 8 44; Gear $g 62 30 16 (C '#7d7363') }
# A key over a factory: lease with the right to buy.
$icons['DOC192_G_leasing'] = { param($g)
    Factory $g 6 14
    $g.DrawEllipse((P $gold 5), 50, 50, 18, 18); $g.DrawLine((P $gold 5), 66, 59, 88, 59); $g.DrawLine((P $gold 4), 82, 59, 82, 68); $g.DrawLine((P $gold 4), 76, 59, 76, 66)
}
# The Kremlin and the White House facing each other.
$icons['DOC192_soviet'] = { param($g) Kremlin $g 6 34; WhiteHouse $g 46 40 0.72; $g.DrawLine((P $paperD 2), 42, 30, 50, 30) }
# A general's cap: the Vice-President, a pilot and an Afghan veteran.
$icons['DOC192_rutskoy'] = { param($g)
    $g.FillEllipse((B (C '#56603f')), 10, 22, 72, 30); $g.FillRectangle((B (C '#4a5236')), 22, 40, 48, 18)
    $g.FillRectangle((B $red), 22, 50, 48, 6); $g.FillPie((B (C '#22261a')), 18, 50, 56, 20, 0, 180)
    Star $g 46 36 7 $gold; $g.DrawLine((P $gold 2), 26, 48, 66, 48)
}
# A hard hat and a briefcase: the industrial lobby.
$icons['DOC192_industrialists'] = { param($g)
    $g.FillPie((B (C '#e0a92e')), 16, 8, 48, 44, 180, 180); $g.FillRectangle((B (C '#b8831e')), 10, 28, 60, 6)
    $g.FillPath((B $wood), (RR 30 40 52 34 6)); $g.DrawArc((P $woodD 3), 46, 32, 20, 14, 180, 180); $g.FillRectangle((B $gold), 52, 52, 8, 6)
}
# Three overlapping rings: the Civic Union.
$icons['DOC192_civic_union'] = { param($g)
    $g.DrawEllipse((P $triR 6), 10, 30, 36, 36); $g.DrawEllipse((P $blue 6), 30, 10, 36, 36); $g.DrawEllipse((P $green 6), 46, 30, 36, 36)
}
# The draft constitution and a gavel.
$icons['DOC192_constitution'] = { param($g)
    $g.FillPath((B (C '#7a2b25')), (RR 12 8 50 64 6)); $g.FillRectangle((B (C '#e4dcc4')), 56, 12, 6, 56)
    Text $g 'ОСН.' 18 20 12 $gold; Star $g 37 50 9 $gold
    $st = $g.Save(); $g.TranslateTransform(70, 50); $g.RotateTransform(-35)
    $g.FillRectangle((B $wood), -14, -8, 28, 14); $g.FillRectangle((B $woodD), -3, 6, 6, 28); $g.Restore($st)
}
# A megaphone and a torn poster: the National Salvation Front.
$icons['DOC192_salvation'] = { param($g)
    Sheet $g 40 8 44 54 8
    $g.FillRectangle((B $black), 52, 18, 26, 10); $g.FillRectangle((B (C '#e0c040')), 52, 28, 26, 10)
    Poly $g (C '#9aa1a6') @(8, 44, 22, 44, 50, 28, 50, 76, 22, 60, 8, 60); $g.FillRectangle((B $steelD), 4, 42, 8, 20)
}
# A microphone: the appeal to the citizens.
$icons['DOC192_appeal'] = { param($g)
    $g.FillPath((B (C '#2f3a3e')), (RR 34 6 24 40 12)); for ($k = 0; $k -lt 5; $k++) { $g.DrawLine((P (C '#7d8a90') 1), 36, 12 + $k * 7, 56, 12 + $k * 7) }
    $g.DrawArc((P $steelD 4), 26, 18, 40, 38, 0, 180); $g.FillRectangle((B $steelD), 43, 56, 6, 12); $g.FillRectangle((B $steelD), 30, 68, 32, 6)
    Tricolour $g 64 10 18 12 $false
}
# A calendar page for the last day of 1992.
$icons['DOC192_year_end'] = { param($g)
    $g.FillRectangle((B $white), 18, 12, 56, 62); $g.DrawRectangle((P $paperD 1.5), 18, 12, 56, 62); $g.FillRectangle((B $triR), 18, 12, 56, 16)
    Text $g '31' 30 32 26 $ink; Text $g '1992' 30 16 11 $white
    foreach ($x in 28, 46, 64) { $g.FillEllipse((B $steelD), $x - 3, 8, 6, 8) }
}
# A star with the colours of several republics: the joint command.
$icons['DOC192_cis_forces'] = { param($g)
    Star $g 46 42 34 (C '#5d6b47')
    foreach ($a in 0, 72, 144, 216, 288) { $r = [Math]::PI * $a / 180; $g.FillEllipse((B (C '#d9c27a')), 46 + 20 * [Math]::Sin($r) - 4, 42 - 20 * [Math]::Cos($r) - 4, 8, 8) }
}
# A warship and an anchor: the Black Sea Fleet.
$icons['DOC192_black_sea'] = { param($g)
    $g.FillRectangle((B (C '#3e6f99')), 4, 56, 84, 22)
    Poly $g (C '#7c868c') @(8, 50, 84, 50, 76, 62, 14, 62); $g.FillRectangle((B (C '#5f686e')), 34, 36, 22, 14); $g.FillRectangle((B (C '#5f686e')), 42, 22, 6, 14)
    $g.DrawLine((P (C '#5f686e') 2), 24, 44, 34, 44); $g.DrawLine((P (C '#5f686e') 2), 56, 44, 70, 42)
    $g.FillRectangle((B $white), 60, 8, 14, 4); $g.FillRectangle((B $triB), 60, 12, 14, 4); $g.DrawLine((P $woodD 1.5), 60, 8, 60, 22)
}
# A helmet with the tricolour: the Armed Forces of Russia.
$icons['DOC192_army'] = { param($g) Helmet $g 18 22 (C '#5d6b47') (C '#3e4a2c'); Tricolour $g 58 50 24 15 $false; Star $g 43 36 7 $red }
# A train taking tanks east.
$icons['DOC192_withdrawal'] = { param($g)
    $g.FillRectangle((B (C '#5b5b5b')), 4, 66, 84, 3)
    foreach ($x in 6, 46) { $g.FillRectangle((B (C '#6a5a44')), $x, 54, 38, 10); foreach ($w in 6, 26) { $g.FillEllipse((B $black), $x + $w, 60, 8, 8) }
        $g.FillRectangle((B (C '#5d6b47')), $x + 4, 42, 30, 12); $g.FillRectangle((B (C '#4a5638')), $x + 12, 36, 14, 8); $g.DrawLine((P (C '#4a5638') 3), $x + 26, 39, $x + 40, 37) }
    Arrow $g 10 18 80 18 $triR 5
}
# A shield over a handshake: the Collective Security Treaty.
$icons['DOC192_tashkent'] = { param($g)
    Poly $g (C '#5d6b47') @(46, 4, 80, 14, 76, 46, 46, 78, 16, 46, 12, 14)
    $g.FillPath((B (C '#2f3a3e')), (RR 16 34 34 14 6)); $g.FillPath((B (C '#4b5560')), (RR 42 34 34 14 6)); $g.FillEllipse((B (C '#c79a7a')), 37, 32, 18, 16)
    Star $g 46 20 7 $gold
}
# A river with a bridge and a blue peacekeeper's helmet.
$icons['DOC192_dniester'] = { param($g)
    $g.FillRectangle((B (C '#4f84b0')), 4, 48, 84, 20); $g.FillRectangle((B $stoneD), 4, 40, 84, 6)
    foreach ($x in 18, 46, 74) { $g.FillRectangle((B $stoneD), $x - 3, 46, 6, 22) }
    Helmet $g 22 6 (C '#4d86c9') (C '#2f5e95')
}
# Mountains and a blue helmet: the peacekeepers of 1992.
$icons['DOC192_ossetia'] = { param($g) Mountains $g 76; Helmet $g 20 8 (C '#4d86c9') (C '#2f5e95') }
# A checkpoint barrier in the mountains.
$icons['DOC192_caucasus'] = { param($g)
    Mountains $g 60
    $g.FillRectangle((B $woodD), 14, 50, 6, 26); $g.FillRectangle((B $woodD), 72, 50, 6, 26)
    for ($k = 0; $k -lt 7; $k++) { $c = if ($k % 2) { $white } else { $triR }; $g.FillRectangle((B $c), 16 + $k * 8.5, 56, 8.5, 7) }
}
# A burning house: civil strife in the former republics.
$icons['DOC192_war'] = { param($g)
    Poly $g (C '#e2702b') @(30, 40, 22, 18, 36, 26, 44, 6, 52, 24, 64, 14, 60, 40)
    Poly $g (C '#f3c13a') @(36, 40, 34, 26, 44, 30, 50, 18, 56, 40)
    $g.FillRectangle((B (C '#7d7465')), 20, 40, 52, 34); Poly $g (C '#4f4a40') @(14, 42, 46, 24, 78, 42)
    $g.FillRectangle((B $black), 32, 52, 10, 10); $g.FillRectangle((B $black), 52, 52, 10, 22)
}

foreach ($name in $icons.Keys) {
    $bmp = New-Icon $icons[$name]
    Save-Dds $bmp (Join-Path $out "$name.dds")
}

if ($Preview) {
    $n = $icons.Count; $cols = 10; $rows = [int][Math]::Ceiling($n / $cols)
    $sheet = New-Object Drawing.Bitmap (100 * $cols), (100 * $rows)
    $g = [Drawing.Graphics]::FromImage($sheet); $g.Clear((C '#5a5048'))
    $i = 0
    foreach ($name in $icons.Keys) { $g.DrawImage((Read-Dds (Join-Path $out "$name.dds")), ($i % $cols) * 100 + 4, [Math]::Floor($i / $cols) * 100 + 8); $i++ }
    $sheet.Save($Preview)
}
