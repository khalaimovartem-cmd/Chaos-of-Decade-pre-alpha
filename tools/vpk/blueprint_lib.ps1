# Blueprint drawing helpers for the VPK technology icons: a green drawing sheet with a grid,
# pale line work, centre lines, dimension lines and a title block. Everything is drawn at four times
# the final size (600x232 for a 150x58 card) and reduced with bicubic filtering.
. (Join-Path $PSScriptRoot '..\gkchp\ddsutil.ps1')

$script:K = 4
$script:CW = 150; $script:CH = 58
# Palettes: green (Soviet, default), blue (cyanotype: Western), sand (export arms), steel (shared technologies). Each colour is R,G,B.
$script:Palettes = @{
    green = @{ line = @(196, 242, 210); fill = @(150, 220, 180); bg1 = @(18, 58, 43); bg2 = @(11, 40, 30); grid = @(120, 200, 160); title = @(14, 46, 34); tile = @(13, 38, 29) }
    blue  = @{ line = @(222, 236, 255); fill = @(160, 200, 255); bg1 = @(20, 58, 120); bg2 = @(12, 36, 84); grid = @(130, 172, 236); title = @(14, 42, 96); tile = @(13, 38, 86) }
    steel = @{ line = @(232, 236, 240); fill = @(190, 198, 208); bg1 = @(56, 62, 70); bg2 = @(36, 40, 47); grid = @(150, 160, 172); title = @(42, 47, 54); tile = @(38, 42, 49) }
    sand  = @{ line = @(252, 238, 206); fill = @(232, 204, 152); bg1 = @(96, 72, 40); bg2 = @(66, 49, 26); grid = @(222, 192, 140); title = @(72, 54, 29); tile = @(60, 45, 25) }
}
$script:Pal = $script:Palettes.green
function Set-Palette([string]$name) { $script:Pal = $script:Palettes[$name] }
function PC([string]$key, [int]$a = 255) { $c = $script:Pal[$key]; [Drawing.Color]::FromArgb($a, $c[0], $c[1], $c[2]) }
function BC([int]$a = 255) { PC line $a }
function BF([int]$a = 34) { PC fill $a }
function Pn([float]$w = 4.5, [int]$a = 255) { $p = New-Object Drawing.Pen (BC $a), $w; $p.LineJoin = 'Round'; $p.StartCap = 'Round'; $p.EndCap = 'Round'; $p }
function Thin([int]$a = 200) { Pn 2.2 $a }
function Dash([int]$a = 170) { $p = Pn 2 $a; $p.DashPattern = [single[]]@(10, 4, 2, 4); $p }
function Hid([int]$a = 170) { $p = Pn 2.4 $a; $p.DashPattern = [single[]]@(6, 4); $p }
function PF([double]$x, [double]$y) { New-Object Drawing.PointF ([float]$x), ([float]$y) }
function Pts([double[]]$xy) { $l = New-Object 'Collections.Generic.List[Drawing.PointF]'; for ($k = 0; $k -lt $xy.Count; $k += 2) { $l.Add((PF $xy[$k] $xy[$k + 1])) }; , $l.ToArray() }
function Shape($g, [double[]]$xy, [float]$w = 4.5, [int]$fill = 34) {
    $p = Pts $xy
    if ($fill -gt 0) { $g.FillPolygon((New-Object Drawing.SolidBrush (BF $fill)), $p) }
    $g.DrawPolygon((Pn $w), $p)
}
function Line($g, [double]$x1, [double]$y1, [double]$x2, [double]$y2, [float]$w = 4.5) { $g.DrawLine((Pn $w), [float]$x1, [float]$y1, [float]$x2, [float]$y2) }
function Circle($g, [double]$cx, [double]$cy, [double]$r, [float]$w = 4.5, [int]$fill = 34) {
    if ($fill -gt 0) { $g.FillEllipse((New-Object Drawing.SolidBrush (BF $fill)), [float]($cx - $r), [float]($cy - $r), [float](2 * $r), [float](2 * $r)) }
    $g.DrawEllipse((Pn $w), [float]($cx - $r), [float]($cy - $r), [float](2 * $r), [float](2 * $r))
}
function Rect($g, [double]$x, [double]$y, [double]$w, [double]$h, [float]$pw = 4.5, [int]$fill = 34) { Shape $g @($x, $y, ($x + $w), $y, ($x + $w), ($y + $h), $x, ($y + $h)) $pw $fill }
function Cross($g, [double]$cx, [double]$cy, [double]$r) {
    $g.DrawLine((Dash), [float]($cx - $r * 1.3), [float]$cy, [float]($cx + $r * 1.3), [float]$cy)
    $g.DrawLine((Dash), [float]$cx, [float]($cy - $r * 1.3), [float]$cx, [float]($cy + $r * 1.3))
}
function Wheel($g, [double]$cx, [double]$cy, [double]$r) { Circle $g $cx $cy $r 4 20; Circle $g $cx $cy ($r * 0.42) 2.6 0; Cross $g $cx $cy $r }
function Label($g, [string]$text, [double]$x, [double]$y, [float]$size = 18, [string]$align = 'Near') {
    $f = New-Object Drawing.Font 'Arial', $size, ([Drawing.FontStyle]::Bold), ([Drawing.GraphicsUnit]::Pixel)
    $sf = New-Object Drawing.StringFormat; $sf.Alignment = $align
    $g.DrawString($text, $f, (New-Object Drawing.SolidBrush (BC 215)), [float]$x, [float]$y, $sf)
}
# A horizontal dimension line with arrows and a figure above it.
function DimH($g, [double]$x1, [double]$x2, [double]$y, [string]$txt) {
    $p = Thin 190
    $g.DrawLine($p, [float]$x1, [float]($y - 10), [float]$x1, [float]($y + 10)); $g.DrawLine($p, [float]$x2, [float]($y - 10), [float]$x2, [float]($y + 10))
    $a = Thin 190; $a.CustomStartCap = New-Object Drawing.Drawing2D.AdjustableArrowCap 4, 6; $a.CustomEndCap = New-Object Drawing.Drawing2D.AdjustableArrowCap 4, 6
    $g.DrawLine($a, [float]($x1 + 2), [float]$y, [float]($x2 - 2), [float]$y)
    if ($txt) { Label $g $txt (($x1 + $x2) / 2) ($y - 24) 16 'Center' }
}
function DimV($g, [double]$x, [double]$y1, [double]$y2, [string]$txt) {
    $p = Thin 190
    $g.DrawLine($p, [float]($x - 10), [float]$y1, [float]($x + 10), [float]$y1); $g.DrawLine($p, [float]($x - 10), [float]$y2, [float]($x + 10), [float]$y2)
    $a = Thin 190; $a.CustomStartCap = New-Object Drawing.Drawing2D.AdjustableArrowCap 4, 6; $a.CustomEndCap = New-Object Drawing.Drawing2D.AdjustableArrowCap 4, 6
    $g.DrawLine($a, [float]$x, [float]($y1 + 2), [float]$x, [float]($y2 - 2))
    if ($txt) { Label $g $txt ($x + 8) (($y1 + $y2) / 2 - 9) 16 }
}
function Ground($g, [double]$x1, [double]$x2, [double]$y) {
    $g.DrawLine((Thin 160), [float]$x1, [float]$y, [float]$x2, [float]$y)
    for ($x = $x1; $x -lt $x2; $x += 14) { $g.DrawLine((Thin 90), [float]$x, [float]($y + 2), [float]($x - 8), [float]($y + 10)) }
}

# ---------- Vehicles ----------

# A tracked hull with road wheels, sprocket and idler. Returns nothing; the deck is at $gy - 62.
function Tracks($g, [double]$x, [double]$gy, [double]$len, [int]$n, [double]$h = 46) {
    $r = [Math]::Min(18, ($len - 70) / (2 * $n) - 2)
    $y = $gy - $r
    $path = New-Object Drawing.Drawing2D.GraphicsPath
    $path.AddArc([float]($x + 4), [float]($gy - $h), [float]$h, [float]$h, 90, 180)
    $path.AddArc([float]($x + $len - 4 - $h), [float]($gy - $h), [float]$h, [float]$h, 270, 180)
    $path.CloseFigure()
    $g.FillPath((New-Object Drawing.SolidBrush (BF 18)), $path); $g.DrawPath((Pn 4), $path)
    $step = ($len - 2 * $r - 40) / [Math]::Max(1, $n - 1)
    for ($k = 0; $k -lt $n; $k++) { Wheel $g ($x + 20 + $r + $k * $step) $y $r }
    Circle $g ($x + 4 + $h / 2) ($gy - $h / 2) ($h * 0.3) 3 0
    Circle $g ($x + $len - 4 - $h / 2) ($gy - $h / 2) ($h * 0.28) 3 0
}
# A main battle tank: hull, tracks, turret, gun. Options: era (reactive bricks), eyes (Shtora), turbine (exhaust grille).
function Tank($g, [double]$x, [double]$gy, [double]$len, [int]$n, [double]$tw, [double]$th, [double]$gun, [string[]]$opt = @()) {
    $deck = $gy - 60
    Shape $g @(($x + 6), ($gy - 34), ($x + 2), ($deck), ($x + $len * 0.8), ($deck), ($x + $len), ($deck + 16), ($x + $len - 6), ($gy - 30))
    Tracks $g $x $gy $len $n
    $tx = $x + $len * 0.42
    $dome = New-Object Drawing.Drawing2D.GraphicsPath
    $dome.AddLine([float]($tx - $tw * 0.55), [float]$deck, [float]($tx + $tw * 0.5), [float]$deck)
    $dome.AddBezier([float]($tx + $tw * 0.5), [float]$deck, [float]($tx + $tw * 0.48), [float]($deck - $th * 0.8), [float]($tx + $tw * 0.2), [float]($deck - $th), [float]($tx - $tw * 0.1), [float]($deck - $th))
    $dome.AddBezier([float]($tx - $tw * 0.1), [float]($deck - $th), [float]($tx - $tw * 0.45), [float]($deck - $th), [float]($tx - $tw * 0.6), [float]($deck - $th * 0.6), [float]($tx - $tw * 0.55), [float]$deck)
    $g.FillPath((New-Object Drawing.SolidBrush (BF 40)), $dome); $g.DrawPath((Pn 4.5), $dome)
    $gy0 = $deck - $th * 0.5
    Shape $g @(($tx + $tw * 0.45), ($gy0 - 5), ($tx + $tw * 0.45 + $gun), ($gy0 - 3), ($tx + $tw * 0.45 + $gun), ($gy0 + 3), ($tx + $tw * 0.45), ($gy0 + 5)) 3.5 40
    Rect $g ($tx + $tw * 0.45 + $gun * 0.45) ($gy0 - 7) ($gun * 0.12) 14 3 30
    Rect $g ($tx - $tw * 0.2) ($deck - $th - 10) ($tw * 0.25) 10 3 20
    if ($opt -contains 'era') {
        for ($k = 0; $k -lt 4; $k++) { Rect $g ($tx + $tw * 0.12 + $k * 9) ($deck - $th * 0.75 + $k * 6) 9 12 2.4 50 }
        for ($k = 0; $k -lt 4; $k++) { Rect $g ($x + $len * 0.82 + $k * 11) ($deck + 2 + $k * 4) 10 9 2.4 50 }
    }
    if ($opt -contains 'eyes') { Rect $g ($tx + $tw * 0.2) ($deck - $th * 0.6) 14 10 2.6 70; Rect $g ($tx + $tw * 0.2) ($deck - $th * 0.35) 14 10 2.6 70 }
    if ($opt -contains 'turbine') { for ($k = 0; $k -lt 5; $k++) { Line $g ($x + 12 + $k * 8) ($deck + 6) ($x + 12 + $k * 8) ($deck + 18) 2.2 } }
    if ($opt -contains 'welded') { Line $g ($tx - $tw * 0.5) ($deck - $th * 0.45) ($tx + $tw * 0.45) ($deck - $th * 0.45) 2.4 }
}
# A tracked infantry fighting vehicle (BMP family): low hull, ribbed nose, small turret.
function IFV($g, [double]$x, [double]$gy, [double]$len, [int]$n, [double]$gun, [string]$kind = 'bmp1') {
    $deck = $gy - 64
    Shape $g @(($x + 4), ($gy - 30), ($x + 2), ($deck), ($x + $len * 0.55), ($deck), ($x + $len * 0.78), ($deck + 8), ($x + $len), ($gy - 34), ($x + $len - 10), ($gy - 24))
    Tracks $g $x $gy $len $n 40
    $tx = $x + $len * 0.5
    if ($kind -eq 'bmp3') { Shape $g @(($tx - 46), $deck, ($tx - 40), ($deck - 26), ($tx + 30), ($deck - 26), ($tx + 42), $deck) 4 40; $gy0 = $deck - 15 }
    else { Shape $g @(($tx - 34), $deck, ($tx - 26), ($deck - 22), ($tx + 22), ($deck - 22), ($tx + 32), $deck) 4 40; $gy0 = $deck - 12 }
    Line $g ($tx + 24) $gy0 ($tx + 24 + $gun) ($gy0 - 2) 4.5
    if ($kind -eq 'bmp1') { Shape $g @(($tx + 4), ($deck - 22), ($tx + 10), ($deck - 34), ($tx + 34), ($deck - 34), ($tx + 30), ($deck - 22)) 2.6 30 }
    if ($kind -eq 'bmp2') { Line $g ($tx + 24) ($gy0 + 4) ($tx + 24 + $gun * 0.55) ($gy0 + 3) 3; Rect $g ($tx - 18) ($deck - 34) 26 10 2.6 30 }
    if ($kind -eq 'bmp3') { Line $g ($tx + 30) ($gy0 + 7) ($tx + 30 + $gun * 0.45) ($gy0 + 6) 3 }
    for ($k = 0; $k -lt 5; $k++) { Line $g ($x + $len * 0.8 + $k * 6) ($deck + 10 + $k * 3) ($x + $len * 0.8 + $k * 6 + 6) ($deck + 22 + $k * 3) 2 }
}
# An eight-wheeled armoured carrier (BTR-80 family).
function APC($g, [double]$x, [double]$gy, [double]$len, [string]$kind = 'btr80') {
    $top = $gy - 78
    Shape $g @(($x + 10), ($gy - 30), ($x), ($top + 26), ($x + 30), ($top + 10), ($x + $len * 0.72), ($top + 10), ($x + $len * 0.9), ($top + 22), ($x + $len), ($top + 44), ($x + $len - 18), ($gy - 30))
    $r = 19
    foreach ($fx in 0.14, 0.32, 0.62, 0.8) { Wheel $g ($x + $len * $fx) ($gy - $r) $r }
    $tx = $x + $len * 0.38
    if ($kind -eq 'btr94') { Shape $g @(($tx - 30), ($top + 10), ($tx - 22), ($top - 20), ($tx + 34), ($top - 20), ($tx + 42), ($top + 10)) 4 40; Line $g ($tx + 40) ($top - 8) ($tx + 140) ($top - 10) 3.6; Line $g ($tx + 40) ($top - 2) ($tx + 140) ($top - 4) 3.6 }
    else { Shape $g @(($tx - 18), ($top + 10), ($tx - 14), ($top - 10), ($tx + 18), ($top - 10), ($tx + 22), ($top + 10)) 4 40; Line $g ($tx + 20) ($top) ($tx + 110) ($top - 2) 3.6 }
    foreach ($k in 0..2) { Rect $g ($x + $len * 0.48 + $k * 22) ($top + 20) 12 10 2.2 0 }
}
# A three-axle truck (Ural-4320) with a load: bed, grad, uragan (four axles), smerch (four axles), mzkt (heavy chassis).
function Truck($g, [double]$x, [double]$gy, [double]$len, [string]$load = 'bed') {
    $r = 20; $axles = @(0.14, 0.62, 0.8); if ($load -in 'uragan', 'smerch', 'mzkt') { $axles = @(0.12, 0.28, 0.66, 0.84) }
    $cab = $x + $len * 0.78
    Shape $g @($cab, ($gy - 40), $cab, ($gy - 104), ($cab + $len * 0.13), ($gy - 104), ($x + $len), ($gy - 70), ($x + $len), ($gy - 40))
    Rect $g ($cab + 8) ($gy - 98) ($len * 0.1) 26 2.6 0
    Shape $g @($x, ($gy - 40), $x, ($gy - 52), ($cab - 4), ($gy - 52), ($cab - 4), ($gy - 40)) 3.5 30
    foreach ($a in $axles) { Wheel $g ($x + $len * $a) ($gy - $r) $r }
    switch ($load) {
        'bed' { Shape $g @(($x + 4), ($gy - 52), ($x + 4), ($gy - 104), ($x + 14), ($gy - 112), ($cab - 12), ($gy - 112), ($cab - 8), ($gy - 104), ($cab - 8), ($gy - 52)) 4 24; foreach ($k in 1..3) { Line $g ($x + $k * ($cab - $x) / 4) ($gy - 110) ($x + $k * ($cab - $x) / 4) ($gy - 54) 2 } }
        'grad' { foreach ($k in 0..4) { Line $g ($x + 10) ($gy - 64 - $k * 8) ($cab - 30) ($gy - 92 - $k * 8) 5 }; Line $g ($x + 40) ($gy - 52) ($x + 60) ($gy - 76) 3 }
        'uragan' { foreach ($k in 0..3) { Line $g ($x + 6) ($gy - 64 - $k * 11) ($cab - 20) ($gy - 100 - $k * 11) 8 } }
        'smerch' { foreach ($k in 0..2) { Line $g ($x + 2) ($gy - 66 - $k * 15) ($cab - 14) ($gy - 102 - $k * 15) 12 } }
        'mzkt' { Shape $g @(($x + 6), ($gy - 52), ($x + 6), ($gy - 64), ($cab - 10), ($gy - 64), ($cab - 10), ($gy - 52)) 3 30; foreach ($k in 0..6) { Circle $g ($x + 24 + $k * ($cab - $x - 40) / 6) ($gy - 58) 4 2 0 } }
    }
}
# A Kalashnikov in side view. Kinds: akm (wooden stock), ak74 (muzzle brake, groove), ak74m (folding stock), an94.
function Rifle($g, [double]$x, [double]$y, [double]$s, [string]$kind = 'akm') {
    $u = $s / 100.0
    # Stock
    if ($kind -eq 'ak74m') { Shape $g @($x, ($y - 1 * $u), ($x + 30 * $u), ($y - 3 * $u), ($x + 30 * $u), ($y + 5 * $u), ($x + 5 * $u), ($y + 11 * $u), ($x), ($y + 11 * $u)) 3.5 30; Shape $g @(($x + 6 * $u), ($y + 1 * $u), ($x + 24 * $u), ($y), ($x + 24 * $u), ($y + 3 * $u), ($x + 8 * $u), ($y + 7 * $u)) 2.2 0 }
    elseif ($kind -eq 'an94') { Shape $g @($x, ($y - 2 * $u), ($x + 30 * $u), ($y - 3 * $u), ($x + 30 * $u), ($y + 5 * $u), ($x + 6 * $u), ($y + 10 * $u), ($x), ($y + 10 * $u)) 3.5 30 }
    else { Shape $g @($x, ($y - 1 * $u), ($x + 30 * $u), ($y - 3 * $u), ($x + 30 * $u), ($y + 5 * $u), ($x + 5 * $u), ($y + 11 * $u), ($x), ($y + 11 * $u)) 3.5 30 }
    # Receiver, grip, magazine
    Shape $g @(($x + 30 * $u), ($y - 4 * $u), ($x + 66 * $u), ($y - 4 * $u), ($x + 68 * $u), ($y + 4 * $u), ($x + 30 * $u), ($y + 8 * $u)) 4 40
    Shape $g @(($x + 34 * $u), ($y + 7 * $u), ($x + 40 * $u), ($y + 7 * $u), ($x + 36 * $u), ($y + 20 * $u), ($x + 30 * $u), ($y + 19 * $u)) 3 30
    $mag = New-Object Drawing.Drawing2D.GraphicsPath
    $mag.AddBezier([float]($x + 46 * $u), [float]($y + 6 * $u), [float]($x + 46 * $u), [float]($y + 14 * $u), [float]($x + 48 * $u), [float]($y + 22 * $u), [float]($x + 54 * $u), [float]($y + 26 * $u))
    $mag.AddLine([float]($x + 54 * $u), [float]($y + 26 * $u), [float]($x + 60 * $u), [float]($y + 23 * $u))
    $mag.AddBezier([float]($x + 60 * $u), [float]($y + 23 * $u), [float]($x + 55 * $u), [float]($y + 18 * $u), [float]($x + 54 * $u), [float]($y + 12 * $u), [float]($x + 54 * $u), [float]($y + 6 * $u))
    $mag.CloseFigure(); $g.FillPath((New-Object Drawing.SolidBrush (BF 34)), $mag); $g.DrawPath((Pn 3.5), $mag)
    # Handguard, gas tube, barrel, front sight, muzzle
    Shape $g @(($x + 66 * $u), ($y - 4 * $u), ($x + 82 * $u), ($y - 4 * $u), ($x + 82 * $u), ($y + 4 * $u), ($x + 68 * $u), ($y + 4 * $u)) 3 30
    Line $g ($x + 66 * $u) ($y - 6 * $u) ($x + 86 * $u) ($y - 6 * $u) 3
    Line $g ($x + 82 * $u) ($y) ($x + 98 * $u) ($y) 3.5
    Line $g ($x + 92 * $u) ($y - 6 * $u) ($x + 92 * $u) ($y) 3
    if ($kind -eq 'akm') { Rect $g ($x + 97 * $u) ($y - 2 * $u) (3 * $u) (4 * $u) 2.6 40 } else { Rect $g ($x + 97 * $u) ($y - 3 * $u) (7 * $u) (6 * $u) 2.6 40 }
    if ($kind -eq 'an94') { Rect $g ($x + 56 * $u) ($y - 10 * $u) (14 * $u) (6 * $u) 2.4 20 }
}
# The drawing sheet: grid, frame and the title block with the model name.
function New-Blueprint([string]$title, [scriptblock]$draw) {
    $W = $script:CW * $script:K; $H = $script:CH * $script:K
    $b = New-Object Drawing.Bitmap $W, $H, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($b); $g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAliasGridFit'
    $bg = New-Object Drawing.Drawing2D.LinearGradientBrush (New-Object Drawing.Rectangle 0, 0, $W, $H), (PC bg1), (PC bg2), 60
    $g.FillRectangle($bg, 0, 0, $W, $H)
    for ($x = 0; $x -lt $W; $x += 24) { $g.DrawLine((New-Object Drawing.Pen (PC grid $(if ($x % 120 -eq 0) { 70 } else { 32 })), 1.5), $x, 0, $x, $H) }
    for ($y = 0; $y -lt $H; $y += 24) { $g.DrawLine((New-Object Drawing.Pen (PC grid $(if ($y % 120 -eq 0) { 70 } else { 32 })), 1.5), 0, $y, $W, $y) }
    & $draw $g
    $g.DrawRectangle((Pn 4 230), 6, 6, $W - 13, $H - 13)
    $g.DrawRectangle((Thin 150), 14, 14, $W - 29, $H - 29)
    if ($title) {
        $f = New-Object Drawing.Font 'Arial', 30, ([Drawing.FontStyle]::Bold), ([Drawing.GraphicsUnit]::Pixel)
        $tw = [Math]::Ceiling($g.MeasureString($title, $f).Width) + 18
        $g.FillRectangle((New-Object Drawing.SolidBrush (PC title 235)), $W - 14 - $tw, $H - 56, $tw, 42)
        $g.DrawRectangle((Pn 3 230), $W - 14 - $tw, $H - 56, $tw, 42)
        $g.DrawString($title, $f, (New-Object Drawing.SolidBrush (BC 245)), [float]($W - 14 - $tw + 9), [float]($H - 52))
    }
    $g.Dispose()
    $out = New-Object Drawing.Bitmap $script:CW, $script:CH, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($out); $g.InterpolationMode = 'HighQualityBicubic'; $g.PixelOffsetMode = 'HighQuality'
    $g.DrawImage($b, (New-Object Drawing.Rectangle 0, 0, $script:CW, $script:CH)); $g.Dispose(); $b.Dispose()
    return $out
}
