# Drawing helpers shared by the focus icon scripts (92x82 icons, the size of the mod's goal icons).
. (Join-Path $PSScriptRoot '..\gkchp\ddsutil.ps1')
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

