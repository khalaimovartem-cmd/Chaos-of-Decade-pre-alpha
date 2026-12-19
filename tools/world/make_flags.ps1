# Flags of the states that appear through the world events of 1991-1993, in their versions of those years.
# Each flag is drawn at 10x scale and reduced to the three sizes HOI4 uses (82x52, 41x26, 10x7).
param([string]$Mod = (Join-Path $PSScriptRoot '..\..\chaos_of_decade'), [string]$Preview)
. (Join-Path $PSScriptRoot '..\hist92\tga.ps1')
$W = 820; $H = 520
function C([string]$h) { [Drawing.ColorTranslator]::FromHtml($h) }
function B($c) { New-Object Drawing.SolidBrush $c }
function PT([double]$x, [double]$y) { New-Object Drawing.PointF ([float]$x), ([float]$y) }
function Poly($g, $col, [double[]]$xy) {
    $pts = New-Object 'Collections.Generic.List[Drawing.PointF]'
    for ($k = 0; $k -lt $xy.Count; $k += 2) { $pts.Add((PT $xy[$k] $xy[$k + 1])) }
    $g.FillPolygon((B $col), $pts.ToArray())
}
function Stripes($g, $cols) { $h = $H / $cols.Count; for ($k = 0; $k -lt $cols.Count; $k++) { $g.FillRectangle((B (C $cols[$k])), 0, [float]($k * $h), $W, [float]($h + 1)) } }
function Shield([double]$x, [double]$y, [double]$w, [double]$h) {
    $p = New-Object Drawing.Drawing2D.GraphicsPath
    $p.AddLine([float]$x, [float]$y, [float]($x + $w), [float]$y)
    $p.AddLine([float]($x + $w), [float]$y, [float]($x + $w), [float]($y + $h * 0.55))
    $p.AddBezier([float]($x + $w), [float]($y + $h * 0.55), [float]($x + $w), [float]($y + $h * 0.85), [float]($x + $w * 0.7), [float]($y + $h * 0.95), [float]($x + $w / 2), [float]($y + $h))
    $p.AddBezier([float]($x + $w / 2), [float]($y + $h), [float]($x + $w * 0.3), [float]($y + $h * 0.95), [float]$x, [float]($y + $h * 0.85), [float]$x, [float]($y + $h * 0.55))
    $p.CloseFigure(); return $p
}
function Star6($g, [double]$cx, [double]$cy, [double]$r, $col) {
    $pts = New-Object 'Collections.Generic.List[Drawing.PointF]'
    for ($k = 0; $k -lt 12; $k++) { $a = [Math]::PI / 2 + $k * [Math]::PI / 6; $rr = if ($k % 2) { $r * 0.5 } else { $r }; $pts.Add((PT ($cx + $rr * [Math]::Cos($a)) ($cy - $rr * [Math]::Sin($a)))) }
    $g.FillPolygon((B $col), $pts.ToArray())
}
function Lily($g, [double]$cx, [double]$cy, [double]$s, $col) {
    $b = B $col
    $g.FillEllipse($b, [float]($cx - $s * 0.18), [float]($cy - $s), [float]($s * 0.36), [float]($s * 1.1))
    $g.FillPie($b, [float]($cx - $s * 0.9), [float]($cy - $s * 0.75), [float]($s * 0.9), [float]($s * 1.1), 270, 180)
    $g.FillPie($b, [float]$cx, [float]($cy - $s * 0.75), [float]($s * 0.9), [float]($s * 1.1), 90, 180)
    $g.FillRectangle($b, [float]($cx - $s * 0.55), [float]($cy + $s * 0.05), [float]($s * 1.1), [float]($s * 0.16))
    $g.FillPolygon($b, [Drawing.PointF[]]@((PT ($cx - $s * 0.18) ($cy + $s * 0.2)), (PT ($cx + $s * 0.18) ($cy + $s * 0.2)), (PT $cx ($cy + $s * 0.75))))
}
function New-Flag([scriptblock]$draw) {
    $b = New-Object Drawing.Bitmap $W, $H, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($b); $g.SmoothingMode = 'AntiAlias'
    & $draw $g
    $g.Dispose(); return $b
}

$flags = [ordered]@{}

# Slovenia, 1991: white, blue and red with the arms - Triglav, two wavy lines, three golden stars.
$flags['SLV'] = New-Flag { param($g)
    Stripes $g @('#ffffff', '#0050a0', '#ed1c24')
    $x = 170; $y = 70; $w = 150; $h = 190
    $sh = Shield $x $y $w $h
    $g.FillPath((B (C '#ed1c24')), $sh)
    $in = Shield ($x + 10) ($y + 10) ($w - 20) ($h - 22)
    $g.FillPath((B (C '#0050a0')), $in)
    $g.SetClip($in)
    Poly $g (C '#ffffff') @(($x + 14), ($y + 140), ($x + 46), ($y + 100), ($x + 60), ($y + 112), ($x + 75), ($y + 72), ($x + 90), ($y + 112), ($x + 104), ($y + 100), ($x + 136), ($y + 140), ($x + 136), ($y + 200), ($x + 14), ($y + 200))
    $pen = New-Object Drawing.Pen (C '#0050a0'), 9
    foreach ($dy in 152, 172) {
        $pts = New-Object 'Collections.Generic.List[Drawing.PointF]'
        for ($k = 0; $k -le 20; $k++) { $pts.Add((PT ($x + 10 + $k * 6.5) ($y + $dy + 6 * [Math]::Sin($k * 0.9)))) }
        $g.DrawCurve($pen, $pts.ToArray())
    }
    $g.ResetClip()
    Star6 $g ($x + 52) ($y + 38) 13 (C '#ffd700'); Star6 $g ($x + 98) ($y + 38) 13 (C '#ffd700'); Star6 $g ($x + 75) ($y + 58) 13 (C '#ffd700')
}

# Croatia, 1990: red, white and blue with the chequered shield and its crown of five small arms.
$flags['CRO'] = New-Flag { param($g)
    Stripes $g @('#ff0000', '#ffffff', '#171796')
    $cx = 410; $top = 150; $s = 30
    $sh = Shield ($cx - 2.5 * $s) $top (5 * $s) (6.2 * $s)
    $g.SetClip($sh)
    for ($r = 0; $r -lt 7; $r++) { for ($c = 0; $c -lt 5; $c++) {
        $col = if (($r + $c) % 2 -eq 0) { C '#ff0000' } else { C '#ffffff' }
        $g.FillRectangle((B $col), [float]($cx - 2.5 * $s + $c * $s), [float]($top + $r * $s), [float]$s, [float]$s)
    } }
    $g.ResetClip()
    $g.DrawPath((New-Object Drawing.Pen (C '#ff0000'), 4), $sh)
    $cols = @('#0093dd', '#171796', '#0093dd', '#171796', '#0093dd')
    for ($k = 0; $k -lt 5; $k++) {
        $bx = $cx - 2.5 * $s + $k * $s; $lift = @(10, 22, 28, 22, 10)[$k]
        $p = New-Object Drawing.Drawing2D.GraphicsPath
        $p.AddLine([float]($bx + 2), [float]($top - 4), [float]($bx + 2), [float]($top - 34 - $lift)); $p.AddArc([float]($bx + 2), [float]($top - 50 - $lift), [float]($s - 4), 30, 180, 180); $p.AddLine([float]($bx + $s - 2), [float]($top - 34 - $lift), [float]($bx + $s - 2), [float]($top - 4)); $p.CloseFigure()
        $g.FillPath((B (C $cols[$k])), $p); $g.DrawPath((New-Object Drawing.Pen (C '#ff0000'), 2), $p)
    }
}

# Bosnia and Herzegovina, 1992: white with the blue arms - a diagonal band and six golden lilies.
$flags['BOS'] = New-Flag { param($g)
    $g.Clear((C '#ffffff'))
    $x = 300; $y = 110; $w = 220; $h = 290
    $sh = Shield $x $y $w $h
    $g.FillPath((B (C '#002f6c')), $sh)
    $g.SetClip($sh)
    Poly $g (C '#ffffff') @(($x - 10), ($y + 40), ($x + 30), ($y - 10), ($x + $w + 10), ($y + $h - 40), ($x + $w - 30), ($y + $h + 10))
    $g.ResetClip()
    $g.DrawPath((New-Object Drawing.Pen (C '#ffd700'), 6), $sh)
    foreach ($p in @(@(80, 60), @(150, 60), @(190, 120), @(40, 170), @(80, 230), @(150, 230))) {
        if (($p[0] -lt 110 -and $p[1] -lt 150) -or ($p[0] -gt 110 -and $p[1] -gt 150)) { }
        Lily $g ($x + $p[0] * $w / 220) ($y + $p[1] * $h / 290) 22 (C '#ffd700')
    }
}

# Macedonia, 1992: the golden sun of Vergina on red.
$flags['MAC'] = New-Flag { param($g)
    $g.Clear((C '#d20000'))
    $cx = $W / 2; $cy = $H / 2; $gold = B (C '#ffe600')
    for ($k = 0; $k -lt 16; $k++) {
        $a = 2 * [Math]::PI * $k / 16; $half = 0.07
        $g.FillPolygon($gold, [Drawing.PointF[]]@((PT ($cx + 70 * [Math]::Cos($a - $half)) ($cy + 70 * [Math]::Sin($a - $half))), (PT ($cx + 220 * [Math]::Cos($a)) ($cy + 220 * [Math]::Sin($a))), (PT ($cx + 70 * [Math]::Cos($a + $half)) ($cy + 70 * [Math]::Sin($a + $half)))))
    }
    $g.FillEllipse($gold, $cx - 66, $cy - 66, 132, 132)
    $g.DrawEllipse((New-Object Drawing.Pen (C '#d20000'), 6), $cx - 52, $cy - 52, 104, 104)
}

# Slovakia, 1992: white, blue and red with the double cross on three blue hills, near the hoist.
$flags['SLO'] = New-Flag { param($g)
    Stripes $g @('#ffffff', '#0b4ea2', '#ee1c25')
    $x = 150; $y = 90; $w = 200; $h = 300
    $sh = Shield $x $y $w $h
    $g.FillPath((B (C '#ffffff')), $sh)
    $in = Shield ($x + 8) ($y + 8) ($w - 16) ($h - 16)
    $g.FillPath((B (C '#ee1c25')), $in)
    $g.SetClip($in)
    $blue = B (C '#0b4ea2')
    $g.FillEllipse($blue, $x + 60, $y + 205, 80, 70); $g.FillEllipse($blue, $x - 10, $y + 225, 100, 80); $g.FillEllipse($blue, $x + 110, $y + 225, 100, 80)
    $g.FillRectangle($blue, $x, $y + 255, $w, 60)
    $g.ResetClip()
    $wh = B (C '#ffffff')
    $g.FillRectangle($wh, $x + 92, $y + 40, 16, 180)
    $g.FillRectangle($wh, $x + 60, $y + 80, 80, 16); $g.FillRectangle($wh, $x + 45, $y + 125, 110, 18)
}

# Eritrea, 1993: a red triangle from the hoist between green and blue, with the golden olive wreath.
$flags['ERI'] = New-Flag { param($g)
    Poly $g (C '#12ad2b') @(0, 0, $W, 0, $W, ($H / 2))
    Poly $g (C '#4189dd') @(0, $H, $W, $H, $W, ($H / 2))
    Poly $g (C '#ea0437') @(0, 0, $W, ($H / 2), 0, $H)
    $gold = C '#ffc726'; $cx = 210; $cy = $H / 2
    $pen = New-Object Drawing.Pen $gold, 8
    $g.DrawArc($pen, $cx - 90, $cy - 90, 180, 180, 120, 300)
    $g.DrawLine($pen, $cx, $cy + 40, $cx, $cy - 100)
    for ($k = 0; $k -lt 14; $k++) {
        $a = (120 + $k * 21) * [Math]::PI / 180; $px = $cx + 90 * [Math]::Cos($a); $py = $cy + 90 * [Math]::Sin($a)
        $st = $g.Save(); $g.TranslateTransform([float]$px, [float]$py); $g.RotateTransform([float]($k * 21 + 120 + 60))
        $g.FillEllipse((B $gold), -6, -20, 12, 24); $g.Restore($st)
    }
    foreach ($k in 0..5) { $yy = $cy - 90 + $k * 22; $g.FillEllipse((B $gold), $cx - 22, $yy, 18, 10); $g.FillEllipse((B $gold), $cx + 4, $yy + 8, 18, 10) }
}

# The UN mandate force of the Gulf War (UNM): the flag of the United Nations from photos/un_flag.png.
$flags['UNM'] = New-Flag { param($g)
    $g.InterpolationMode = 'HighQualityBicubic'
    $src = [Drawing.Image]::FromFile((Join-Path $PSScriptRoot 'photos\un_flag.png'))
    $g.DrawImage($src, (New-Object Drawing.Rectangle 0, 0, $W, $H)); $src.Dispose()
}
$sizes = @(@('', 82, 52), @('medium', 41, 26), @('small', 10, 7))
$suffixes = @('', '_communism', '_democratic', '_fascism', '_neutrality')
foreach ($name in $flags.Keys) {
    foreach ($s in $sizes) {
        $img = Resize-Bitmap $flags[$name] $s[1] $s[2]
        $dir = Join-Path $Mod 'gfx\flags'
        if ($s[0]) { $dir = Join-Path $dir $s[0] }
        foreach ($suf in $suffixes) { Save-Tga $img (Join-Path $dir "$name$suf.tga") }
    }
}

# The Czech Republic keeps the flag of Czechoslovakia: the cosmetic tag reuses it.
foreach ($s in $sizes) {
    $dir = Join-Path $Mod 'gfx\flags'
    if ($s[0]) { $dir = Join-Path $dir $s[0] }
    foreach ($suf in $suffixes) {
        $from = Join-Path $dir "CZE$suf.tga"
        if (-not (Test-Path $from)) { $from = Join-Path $dir 'CZE.tga' }
        Copy-Item $from (Join-Path $dir "CZE_DOCW$suf.tga") -Force
    }
}

if ($Preview) {
    $sheet = New-Object Drawing.Bitmap 860, 300
    $g = [Drawing.Graphics]::FromImage($sheet); $g.Clear([Drawing.Color]::Gray)
    $i = 0
    foreach ($name in @($flags.Keys) + 'CZE_DOCW') {
        $img = Read-Tga (Join-Path $Mod "gfx\flags\$name.tga")
        $g.DrawImage($img, 10 + ($i % 4) * 210, 10 + [Math]::Floor($i / 4) * 140, 164, 104)
        $i++
    }
    $sheet.Save($Preview)
}
