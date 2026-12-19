# Draws the republic flags of 1991-1992 that the scenario switches to after the Union.
# Each flag is drawn at 10x scale and reduced to the three sizes HOI4 uses (82x52, 41x26, 10x7).
param([string]$Mod = (Join-Path $PSScriptRoot '..\..\chaos_of_decade'), [string]$Preview)
. (Join-Path $PSScriptRoot 'tga.ps1')
$W = 820; $H = 520
function C([string]$h) { [Drawing.ColorTranslator]::FromHtml($h) }
function B($c) { New-Object Drawing.SolidBrush $c }
function PT([double]$x, [double]$y) { New-Object Drawing.PointF ([float]$x), ([float]$y) }
function Star($g, [double]$cx, [double]$cy, [double]$r, $col) {
    $pts = New-Object 'Collections.Generic.List[Drawing.PointF]'
    for ($k = 0; $k -lt 10; $k++) {
        $a = [Math]::PI / 2 + $k * [Math]::PI / 5; $rr = if ($k % 2) { $r * 0.4 } else { $r }
        $pts.Add((PT ($cx + $rr * [Math]::Cos($a)) ($cy - $rr * [Math]::Sin($a))))
    }
    $g.FillPolygon((B $col), $pts.ToArray())
}
function Rays($g, [double]$cx, [double]$cy, [double]$r0, [double]$r1, [int]$n, [double]$half, $col) {
    for ($k = 0; $k -lt $n; $k++) {
        $a = 2 * [Math]::PI * $k / $n
        $p = [Drawing.PointF[]]@(
            (PT ($cx + $r0 * [Math]::Cos($a - $half)) ($cy + $r0 * [Math]::Sin($a - $half))),
            (PT ($cx + $r1 * [Math]::Cos($a)) ($cy + $r1 * [Math]::Sin($a))),
            (PT ($cx + $r0 * [Math]::Cos($a + $half)) ($cy + $r0 * [Math]::Sin($a + $half))))
        $g.FillPolygon((B $col), $p)
    }
}
function New-Flag([scriptblock]$draw) {
    $b = New-Object Drawing.Bitmap $W, $H, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($b); $g.SmoothingMode = 'AntiAlias'
    & $draw $g
    $g.Dispose(); return $b
}

$flags = [ordered]@{}

# Kazakhstan, 4 June 1992: sky blue, golden sun and steppe eagle, ornament at the hoist.
$flags['KAZ_DOC192'] = New-Flag { param($g)
    $blue = C '#00abc2'; $gold = C '#fec50c'
    $g.Clear($blue)
    # Ornament: mirrored ram's-horn curls stacked along the hoist.
    $pen = New-Object Drawing.Pen $gold, 9
    $x0 = 38; $bw = 62; $step = 74
    for ($y = 12; $y -lt $H - 20; $y += $step) {
        $g.DrawArc($pen, $x0, $y, $bw / 2, $step / 2, 90, 270)
        $g.DrawArc($pen, $x0 + $bw / 2, $y, $bw / 2, $step / 2, 180, 270)
        $g.DrawLine($pen, $x0 + $bw / 2, $y + $step / 2, $x0 + $bw / 2, $y + $step)
        $g.DrawArc($pen, $x0 + 4, $y + $step / 2, $bw / 2 - 4, $step / 2 - 6, 0, -200)
        $g.DrawArc($pen, $x0 + $bw / 2, $y + $step / 2, $bw / 2 - 4, $step / 2 - 6, 180, 200)
    }
    $cx = 445; $cy = 200
    Rays $g $cx $cy 78 128 32 0.06 $gold
    $g.FillEllipse((B $gold), $cx - 72, $cy - 72, 144, 144)
    # Steppe eagle: a body and two long swept wings under the sun.
    $ey = 345
    $wing = [Drawing.PointF[]]@((PT ($cx - 10) ($ey - 8)), (PT ($cx - 90) ($ey - 50)), (PT ($cx - 190) ($ey - 52)), (PT ($cx - 250) ($ey - 30)),
        (PT ($cx - 190) ($ey - 26)), (PT ($cx - 215) ($ey - 6)), (PT ($cx - 150) ($ey - 10)), (PT ($cx - 170) ($ey + 12)), (PT ($cx - 90) ($ey + 4)), (PT ($cx - 20) ($ey + 22)))
    $g.FillPolygon((B $gold), $wing)
    $wingR = [Drawing.PointF[]]($wing | ForEach-Object { PT (2 * $cx - $_.X) $_.Y })
    $g.FillPolygon((B $gold), $wingR)
    $body = [Drawing.PointF[]]@((PT ($cx - 22) ($ey - 18)), (PT ($cx - 10) ($ey - 44)), (PT ($cx + 14) ($ey - 50)), (PT ($cx + 30) ($ey - 40)), (PT ($cx + 14) ($ey - 30)),
        (PT ($cx + 22) ($ey + 30)), (PT ($cx + 30) ($ey + 70)), (PT $cx ($ey + 58)), (PT ($cx - 30) ($ey + 70)), (PT ($cx - 22) ($ey + 30)))
    $g.FillPolygon((B $gold), $body)
}

# Kyrgyzstan, 3 March 1992: red field, golden sun of forty rays, the red tunduk.
$flags['KYR_DOC192'] = New-Flag { param($g)
    $red = C '#e8112d'; $gold = C '#ffef00'
    $g.Clear($red)
    $cx = $W / 2; $cy = $H / 2
    Rays $g $cx $cy 92 158 40 0.055 $gold
    $g.FillEllipse((B $gold), $cx - 96, $cy - 96, 192, 192)
    $pen = New-Object Drawing.Pen $red, 13
    $g.DrawEllipse($pen, $cx - 58, $cy - 58, 116, 116)
    $clip = New-Object Drawing.Drawing2D.GraphicsPath; $clip.AddEllipse($cx - 58, $cy - 58, 116, 116)
    $g.SetClip($clip)
    $lp = New-Object Drawing.Pen $red, 9
    foreach ($d in -30, 0, 30) {
        $g.DrawBezier($lp, (PT ($cx + $d) ($cy - 70)), (PT ($cx + $d * 1.6) ($cy - 20)), (PT ($cx + $d * 1.6) ($cy + 20)), (PT ($cx + $d) ($cy + 70)))
        $g.DrawBezier($lp, (PT ($cx - 70) ($cy + $d)), (PT ($cx - 20) ($cy + $d * 1.6)), (PT ($cx + 20) ($cy + $d * 1.6)), (PT ($cx + 70) ($cy + $d)))
    }
    $g.ResetClip()
}

# Turkmenistan, 19 February 1992: green field, carpet band with five guls, crescent and five stars.
$flags['TMS_DOC192'] = New-Flag { param($g)
    $green = C '#1d8c4a'; $maroon = C '#a5262e'; $white = [Drawing.Color]::White
    $g.Clear($green)
    $x0 = 70; $bw = 120
    $g.FillRectangle((B $maroon), $x0, 0, $bw, $H)
    $g.FillRectangle((B (C '#e0a94a')), $x0, 0, 6, $H); $g.FillRectangle((B (C '#e0a94a')), $x0 + $bw - 6, 0, 6, $H)
    for ($k = 0; $k -lt 5; $k++) {
        $cy = 52 + $k * 104; $cx = $x0 + $bw / 2
        $oct = [Drawing.PointF[]](0..7 | ForEach-Object { $a = [Math]::PI / 8 + $_ * [Math]::PI / 4; PT ($cx + 48 * [Math]::Cos($a)) ($cy + 44 * [Math]::Sin($a)) })
        $g.FillPolygon((B (C '#f3e6c8')), $oct)
        $in = [Drawing.PointF[]](0..7 | ForEach-Object { $a = [Math]::PI / 8 + $_ * [Math]::PI / 4; PT ($cx + 36 * [Math]::Cos($a)) ($cy + 32 * [Math]::Sin($a)) })
        $g.FillPolygon((B (C '#d8742c')), $in)
        $g.FillRectangle((B (C '#1b1b1b')), $cx - 30, $cy - 3, 60, 6); $g.FillRectangle((B (C '#1b1b1b')), $cx - 3, $cy - 26, 6, 52)
        $g.FillRectangle((B $white), $cx - 12, $cy - 10, 24, 20)
        $g.FillRectangle((B $maroon), $cx - 6, $cy - 5, 12, 10)
    }
    # White crescent opening towards the stars.
    $g.FillEllipse((B $white), 245, 40, 130, 130)
    $g.FillEllipse((B $green), 278, 32, 128, 128)
    foreach ($s in @(@(372, 62), @(402, 102), @(372, 142), @(342, 102), @(398, 182))) { Star $g $s[0] $s[1] 20 $white }
}

# Tajikistan, 24 November 1992: red, white and green; golden crown under seven stars.
$flags['TAJ_DOC192'] = New-Flag { param($g)
    $red = C '#cc0000'; $green = C '#006600'; $gold = C '#f8c300'
    $g.Clear([Drawing.Color]::White)
    $g.FillRectangle((B $red), 0, 0, $W, $H * 2 / 7)
    $g.FillRectangle((B $green), 0, $H * 5 / 7, $W, $H * 2 / 7 + 1)
    $cx = $W / 2; $cy = $H / 2
    $crown = [Drawing.PointF[]]@((PT ($cx - 56) ($cy + 44)), (PT ($cx - 60) ($cy + 2)), (PT ($cx - 34) ($cy + 20)), (PT ($cx - 18) ($cy - 10)), (PT ($cx) ($cy + 14)),
        (PT ($cx + 18) ($cy - 10)), (PT ($cx + 34) ($cy + 20)), (PT ($cx + 60) ($cy + 2)), (PT ($cx + 56) ($cy + 44)))
    $g.FillPolygon((B $gold), $crown)
    $g.FillRectangle((B (C '#d9a400')), $cx - 56, $cy + 34, 112, 10)
    for ($k = 0; $k -lt 7; $k++) {
        $a = [Math]::PI * (0.15 + 0.7 * $k / 6)
        Star $g ($cx - 92 * [Math]::Cos($a)) ($cy + 20 - 92 * [Math]::Sin($a)) 13 $gold
    }
}

# Georgia, 14 November 1990 - 2004: dark cherry field, black over white in the canton.
$flags['GEO_DOC110_FREE'] = New-Flag { param($g)
    $g.Clear((C '#8b1a2c'))
    $g.FillRectangle((B (C '#111111')), 0, 0, $W * 0.36, $H * 0.165)
    $g.FillRectangle((B (C '#f4f4f4')), 0, $H * 0.165, $W * 0.36, $H * 0.17)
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

# Tajikistan, September 1991 - November 1992: the flag of the Tajik SSR without hammer, sickle and star.
foreach ($s in $sizes) {
    $dir = Join-Path $Mod 'gfx\flags'
    if ($s[0]) { $dir = Join-Path $dir $s[0] }
    $src = Read-Tga (Join-Path $dir 'TAJ.tga')
    $red = $src.GetPixel($src.Width - 2, 1)
    $g = [Drawing.Graphics]::FromImage($src)
    # The emblem sits in the red band above the white stripe; repaint that band.
    $band = 0
    while ($band -lt $src.Height -and ($src.GetPixel([int]($src.Width / 2), $band).G -lt 150)) { $band++ }
    $g.FillRectangle((B $red), 0, 0, $src.Width, $band)
    $g.Dispose()
    foreach ($suf in $suffixes) { Save-Tga $src (Join-Path $dir "TAJ_DOC112_FREE$suf.tga") }
}

if ($Preview) {
    $sheet = New-Object Drawing.Bitmap 860, 300
    $g = [Drawing.Graphics]::FromImage($sheet); $g.Clear([Drawing.Color]::Gray); $g.InterpolationMode = 'NearestNeighbor'
    $i = 0
    foreach ($name in @($flags.Keys) + 'TAJ_DOC112_FREE') {
        $img = Read-Tga (Join-Path $Mod "gfx\flags\$name.tga")
        $g.DrawImage($img, 10 + ($i % 3) * 280, 10 + [Math]::Floor($i / 3) * 140, 246, 156 * 0 + 124)
        $i++
    }
    $sheet.Save($Preview)
}
