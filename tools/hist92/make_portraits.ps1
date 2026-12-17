# Leader portraits for 1991-1993. See CREDITS.html for sources and licences.
param([string]$Mod = (Join-Path $PSScriptRoot '..\..\chaos_of_decade'), [string]$Preview)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '..\gkchp\ddsutil.ps1')
. (Join-Path $PSScriptRoot 'tga.ps1')
$PW = 156; $PH = 210
$out = Join-Path $Mod 'gfx\leaders\DOC'
$src = Join-Path $PSScriptRoot 'portraits'

function Flag-Background([string]$flag) {
    $f = Read-Tga (Join-Path $Mod "gfx\flags\$flag.tga")
    $w = [int]($f.Width * $PH / $f.Height)
    $bg = New-Object Drawing.Bitmap $PW, $PH, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($bg); $g.InterpolationMode = 'HighQualityBicubic'; $g.PixelOffsetMode = 'HighQuality'
    $g.DrawImage($f, (New-Object Drawing.Rectangle 0, 0, $w, $PH))
    $g.Dispose(); return $bg
}
function Col([int]$r, [int]$g, [int]$b, [int]$a = 255) { [Drawing.Color]::FromArgb($a, $r, $g, $b) }
function Brush($c) { New-Object Drawing.SolidBrush $c }

# Source, x, y, width, height in pixels (156:210), optional gamma.
# See portraits/README.md and CREDITS.html.
$Crops = [ordered]@{
    'DOC192_shevardnadze' = @('selected\shevardnadze-1988.jpg', 20, 30, 460, 620)
    'DOC192_meri'         = @('selected\meri.jpg', 0, 140, 780, 1050)
    'DOC192_rahmonov'     = @('selected\rahmonov.jpg', 50, 0, 735, 990)
    'DOC192_brazauskas'   = @('selected\brazauskas.jpg', 5, 0, 327, 440)
    'DOC192_nabiyev'      = @('nabiyev.jpg', 40, 0, 340, 458)
    'DOC192_mammadov'     = @('leaders\mammadov.jpg', 8, 0, 133, 179)
    'DOC192_elchibey'     = @('leaders\elchibey.jpg', 0, 0, 980, 1319)
    'DOC192_iskandarov'   = @('leaders\iskandarov.jpg', 270, 0, 431, 580)
    'DOC193_aliyev'       = @('leaders\aliyev.jpg', 80, 0, 2119, 2852)
    'DOC193_ulmanis'      = @('leaders\ulmanis.jpg', 1350, 596, 289, 389)
    'DOC193_rutskoy_president' = @('leaders\rutskoy.jpg', 0, 0, 350, 471)
    'DOCW_clinton'        = @('leaders\clinton.jpg', 0, 0, 2184, 2940)
    'DOCW_kucan'          = @('leaders\kucan.jpg', 0, 0, 884, 1190)
    'DOCW_tudjman'        = @('leaders\tudjman.jpg', 0, 0, 773, 1041)
    'DOCW_izetbegovic'    = @('leaders\izetbegovic.jpg', 0, 0, 755, 1016)
    'DOCW_gligorov'       = @('leaders\gligorov.jpg', 199, 8, 511, 688)
    'DOCW_meciar'         = @('leaders\meciar.png', 155, 32, 177, 238)
    'DOCW_afwerki'        = @('leaders\afwerki.jpg', 1435, 120, 605, 814, 0.78)
    'BAN'                 = @('leaders\BAN.jpg', 14, 6, 56, 75)
    'CAM'                 = @('leaders\CAM.jpg', 10, 0, 500, 673)
    'CHA'                 = @('leaders\CHA.jpg', 39, 7, 129, 174, 0.80)
    'MRT'                 = @('leaders\MRT.jpg', 13, 0, 156, 210)
    'PNG'                 = @('leaders\PNG.png', 20, 0, 422, 568, 0.92)
    'TUV'                 = @('leaders\TUV.png', 217, 0, 256, 345, 0.91)
}

function Photo-Portrait($c) {
    $bmp = New-Object Drawing.Bitmap $PW, $PH, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($bmp); $g.InterpolationMode = 'HighQualityBicubic'; $g.PixelOffsetMode = 'HighQuality'
    $img = [Drawing.Image]::FromFile((Join-Path $src $c[0]))
    $attr = New-Object Drawing.Imaging.ImageAttributes; $attr.SetWrapMode('TileFlipXY')
    if ($c[1] + $c[3] -gt $img.Width -or $c[2] + $c[4] -gt $img.Height) { throw "Crop outside $($c[0])" }
    if ($c.Count -gt 5) { $attr.SetGamma($c[5]) }
    $g.DrawImage($img, (New-Object Drawing.Rectangle 0, 0, $PW, $PH), $c[1], $c[2], $c[3], $c[4], 'Pixel', $attr)
    $attr.Dispose(); $img.Dispose(); $g.Dispose()
    return $bmp
}

# The Military Council of Georgia: Rustaveli Avenue in January 1992, the Government House in smoke,
# an armoured carrier and three armed men seen from behind. Drawn at three times the size, then reduced.
function Council-Scene {
    $S = 3; $W = $PW * $S; $H = $PH * $S
    $big = New-Object Drawing.Bitmap $W, $H, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($big); $g.SmoothingMode = 'AntiAlias'
    $sky = New-Object Drawing.Drawing2D.LinearGradientBrush (New-Object Drawing.Rectangle 0, 0, $W, 260), (Col 70 68 66), (Col 206 178 140), 90
    $g.FillRectangle($sky, 0, 0, $W, 262)
    $rnd = New-Object Random 1992
    # Two plumes of smoke drift up and to the left from the burning wing.
    foreach ($src in @(@(330, 250, 1.0), @(130, 240, 0.6))) {
        for ($k = 0; $k -lt 160; $k++) {
            $t = $k / 160.0
            $cx = $src[0] - $t * 260 * $src[2] + 30 * [Math]::Sin($t * 9 + $src[0]) + $rnd.Next(-18, 18)
            $cy = $src[1] - $t * 290 + $rnd.Next(-12, 12)
            $r = (10 + $t * 55 + $rnd.Next(0, 16)) * (0.6 + 0.4 * $src[2])
            $a = [int]((46 - $t * 26) * (0.5 + 0.5 * $src[2]))
            $sh = 30 + $rnd.Next(0, 24)
            $g.FillEllipse((Brush (Col $sh ($sh - 2) ($sh - 3) $a)), [float]($cx - $r), [float]($cy - $r * 0.75), [float](2 * $r), [float](1.5 * $r))
        }
    }
    # The Government House: a long block with an arcade of tall arches.
    $wall = Col 52 49 46; $dark = Col 34 32 31
    $g.FillRectangle((Brush $wall), 0, 232, $W, 200)
    $g.FillRectangle((Brush $dark), 0, 226, $W, 10)
    $g.FillRectangle((Brush (Col 74 70 64)), 96, 196, 276, 36)
    $g.FillRectangle((Brush $dark), 90, 190, 288, 8)
    for ($k = 0; $k -lt 7; $k++) {
        $ax = 34 + $k * 60; $aw = 36
        $arch = New-Object Drawing.Drawing2D.GraphicsPath
        $arch.AddArc([float]$ax, 262, [float]$aw, [float]$aw, 180, 180); $arch.AddLine([float]($ax + $aw), 280, [float]($ax + $aw), 430); $arch.AddLine([float]($ax + $aw), 430, [float]$ax, 430); $arch.CloseFigure()
        # Fire behind two of the arches, darkness behind the rest.
        $inside = if ($k -eq 4 -or $k -eq 5) { Col 176 104 54 } else { Col 30 28 27 }
        $g.FillPath((Brush $inside), $arch)
        if ($k -eq 4 -or $k -eq 5) {
            $gl = New-Object Drawing.Drawing2D.GraphicsPath; $gl.AddEllipse([float]($ax - 30), 250, [float]($aw + 60), 200)
            $pg = New-Object Drawing.Drawing2D.PathGradientBrush $gl; $pg.CenterColor = (Col 210 130 60 90); $pg.SurroundColors = @((Col 210 130 60 0))
            $g.FillPath($pg, $gl)
        }
    }
    for ($k = 0; $k -lt 14; $k++) { $g.FillRectangle((Brush (Col 52 49 46)), 6 + $k * 34, 240, 18, 12) }
    # The avenue.
    $road = New-Object Drawing.Drawing2D.LinearGradientBrush (New-Object Drawing.Rectangle 0, 428, $W, 210), (Col 78 72 64), (Col 26 25 24), 90
    $g.FillRectangle($road, 0, 428, $W, $H - 428)
    $g.FillRectangle((Brush (Col 46 44 42)), 0, 428, $W, 6)
    # An armoured carrier, side on, in the middle distance.
    $btr = Brush (Col 33 34 32)
    $g.FillPolygon($btr, [Drawing.PointF[]]@((New-Object Drawing.PointF 18, 452), (New-Object Drawing.PointF 34, 430), (New-Object Drawing.PointF 168, 430), (New-Object Drawing.PointF 186, 446), (New-Object Drawing.PointF 184, 470), (New-Object Drawing.PointF 22, 470)))
    $g.FillRectangle($btr, 92, 416, 30, 16); $g.FillRectangle($btr, 120, 421, 46, 4)
    foreach ($wx in 38, 76, 118, 156) { $g.FillEllipse((Brush (Col 22 22 22)), $wx - 13, 458, 26, 26) }
    # Three men with rifles, seen from behind.
    function Draw-Gunman($g, [float]$x, [float]$base, [float]$h, [int]$shade, [int]$rifle) {
        $c = Brush (Col $shade $shade ($shade - 1))
        $u = $h / 100.0
        $g.FillEllipse($c, $x - 7 * $u, $base - 100 * $u, 14 * $u, 15 * $u)
        $torso = New-Object Drawing.Drawing2D.GraphicsPath
        $torso.AddBezier($x - 17 * $u, $base - 50 * $u, $x - 19 * $u, $base - 78 * $u, $x - 14 * $u, $base - 86 * $u, $x, $base - 87 * $u)
        $torso.AddBezier($x, $base - 87 * $u, $x + 14 * $u, $base - 86 * $u, $x + 19 * $u, $base - 78 * $u, $x + 17 * $u, $base - 50 * $u)
        $torso.CloseFigure(); $g.FillPath($c, $torso)
        $g.FillPolygon($c, [Drawing.PointF[]]@((New-Object Drawing.PointF ($x - 14 * $u), ($base - 52 * $u)), (New-Object Drawing.PointF ($x + 14 * $u), ($base - 52 * $u)), (New-Object Drawing.PointF ($x + 11 * $u), $base), (New-Object Drawing.PointF ($x + 3 * $u), $base), (New-Object Drawing.PointF $x, ($base - 30 * $u)), (New-Object Drawing.PointF ($x - 3 * $u), $base), (New-Object Drawing.PointF ($x - 11 * $u), $base)))
        $pen = New-Object Drawing.Pen (Col ($shade - 6) ($shade - 6) ($shade - 6)), (3.2 * $u); $pen.StartCap = 'Round'; $pen.EndCap = 'Round'
        if ($rifle -eq 1) { $g.DrawLine($pen, $x + 10 * $u, $base - 58 * $u, $x + 24 * $u, $base - 112 * $u) }
        elseif ($rifle -eq 2) { $g.DrawLine($pen, $x - 22 * $u, $base - 66 * $u, $x + 6 * $u, $base - 80 * $u) }
        else { $g.DrawLine($pen, $x - 15 * $u, $base - 84 * $u, $x - 26 * $u, $base - 40 * $u) }
    }
    Draw-Gunman $g 236 548 150 40 2
    Draw-Gunman $g 372 600 205 24 1
    Draw-Gunman $g 110 630 240 16 3
    $g.Dispose()
    $bmp = New-Object Drawing.Bitmap $PW, $PH, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($bmp); $g.InterpolationMode = 'HighQualityBicubic'; $g.PixelOffsetMode = 'HighQuality'
    $g.DrawImage($big, (New-Object Drawing.Rectangle 0, 0, $PW, $PH)); $g.Dispose()
    # A muted photographic tone, grain and a soft vignette.
    $rnd = New-Object Random 11
    for ($y = 0; $y -lt $PH; $y++) { for ($x = 0; $x -lt $PW; $x++) {
        $p = $bmp.GetPixel($x, $y)
        $l = 0.3 * $p.R + 0.59 * $p.G + 0.11 * $p.B
        $r = 0.55 * $p.R + 0.45 * $l; $gg = 0.55 * $p.G + 0.45 * $l; $b = 0.55 * $p.B + 0.45 * $l
        $dx = ($x - 78) / 95.0; $dy = ($y - 100) / 125.0; $d = [Math]::Sqrt($dx * $dx + $dy * $dy)
        $q = [Math]::Max(0.0, [Math]::Min(1.0, ($d - 0.45) / 0.9)); $v = 1.0 - 0.38 * $q * $q * (3.0 - 2.0 * $q)
        $n = $rnd.Next(-9, 10)
        $bmp.SetPixel($x, $y, (Col ([Math]::Max(0, [Math]::Min(255, [int]($r * $v + $n)))) ([Math]::Max(0, [Math]::Min(255, [int]($gg * $v + $n)))) ([Math]::Max(0, [Math]::Min(255, [int]($b * $v + $n))))))
    } }
    return $bmp
}

$made = [ordered]@{}
function Put([string]$name, $bmp) { Save-Dds $bmp (Join-Path $out "$name.dds"); $made[$name] = $bmp }
Put 'DOC192_georgia_council' (Council-Scene)
# Keep the shipped game crop if an archive original is not distributed with the mod.
$archiveOnly = 'DOC192_mammadov', 'DOC192_elchibey', 'DOC192_iskandarov'
foreach ($n in $Crops.Keys) {
    $crop = $Crops[$n]
    if ($n -in $archiveOnly -and !(Test-Path -LiteralPath (Join-Path $src $crop[0]))) {
        $made[$n] = Read-Dds (Join-Path $out "$n.dds")
    } else {
        Put $n (Photo-Portrait $crop)
    }
}

# Yeltsin under the tricolour: the RSFSR flag behind him is replaced pixel by pixel.
$y = Read-Dds (Join-Path $out 'RSR.dds')
$tri = Flag-Background 'RSR_DOC112_FREE'
function Is-FlagPixel($c, [int]$px, [int]$py) {
    if (($c.R - $c.G) -gt 85 -and ($c.R - $c.B) -gt 70) { return $true }
    if ($px -lt 24 -and ($c.B - $c.R) -gt 50) { return $true }
    if ($px -lt 64 -and $py -lt 72 -and $c.R -gt 150 -and $c.G -gt 90 -and $c.B -lt 110) { return $true }
    return $false
}
$mask = New-Object 'bool[,]' $PW, $PH
$queue = New-Object 'Collections.Generic.Queue[int]'
for ($px = 0; $px -lt $PW; $px++) { $queue.Enqueue($px); $queue.Enqueue($px + ($PH - 1) * 100000) }
for ($py = 0; $py -lt $PH; $py++) { $queue.Enqueue($py * 100000); $queue.Enqueue(($PW - 1) + $py * 100000) }
while ($queue.Count -gt 0) {
    $v = $queue.Dequeue(); $px = $v % 100000; $py = [Math]::Floor($v / 100000)
    if ($px -lt 0 -or $py -lt 0 -or $px -ge $PW -or $py -ge $PH -or $mask[$px, $py]) { continue }
    $c = $y.GetPixel($px, $py)
    $sat = [Math]::Max($c.R, [Math]::Max($c.G, $c.B)) - [Math]::Min($c.R, [Math]::Min($c.G, $c.B))
    $corner = $px -lt 64 -and $py -lt 72 -and $sat -gt 60
    if (-not ((Is-FlagPixel $c $px $py) -or $corner)) { continue }
    $mask[$px, $py] = $true
    foreach ($d in @(@(1, 0), @(-1, 0), @(0, 1), @(0, -1))) {
        $nx = $px + $d[0]; $ny = $py + $d[1]
        if ($nx -ge 0 -and $ny -ge 0 -and $nx -lt $PW -and $ny -lt $PH) { $queue.Enqueue($nx + $ny * 100000) }
    }
}
for ($pass = 0; $pass -lt 2; $pass++) {
    $grow = New-Object 'Collections.Generic.List[int]'
    for ($py = 1; $py -lt $PH - 1; $py++) { for ($px = 1; $px -lt $PW - 1; $px++) {
        if ($mask[$px, $py]) { continue }
        if (-not ($mask[($px + 1), $py] -or $mask[($px - 1), $py] -or $mask[$px, ($py + 1)] -or $mask[$px, ($py - 1)])) { continue }
        $c = $y.GetPixel($px, $py)
        if (($c.R - $c.G) -gt 45 -and ($c.R - $c.B) -gt 35) { $grow.Add($px + $py * 100000) }
    } }
    foreach ($v in $grow) { $mask[($v % 100000), ([Math]::Floor($v / 100000))] = $true }
}
for ($py = 0; $py -lt $PH; $py++) { for ($px = 0; $px -lt $PW; $px++) {
    if ($mask[$px, $py]) { $y.SetPixel($px, $py, $tri.GetPixel($px, $py)) }
} }
Put 'DOC192_yeltsin_federation' $y

if ($Preview) {
    $labels = @{}
    Get-ChildItem (Join-Path $Mod 'localisation\russian') -Filter '*.yml' | Select-String -Encoding UTF8 -Pattern '^\s*(DOC\w+):\d*\s+"([^"]+)"' | ForEach-Object {
        $match = $_.Matches[0]
        $labels[$match.Groups[1].Value] = $match.Groups[2].Value
    }
    $cols = 7
    $rows = [int][Math]::Ceiling($made.Count / $cols)
    $sheet = New-Object Drawing.Bitmap ($cols * 174 + 10), ($rows * 250 + 16)
    $g = [Drawing.Graphics]::FromImage($sheet)
    $g.Clear((Col 28 33 34))
    $g.TextRenderingHint = 'AntiAliasGridFit'
    $font = New-Object Drawing.Font 'Segoe UI', 10, ([Drawing.FontStyle]::Regular)
    $format = New-Object Drawing.StringFormat
    $format.Alignment = 'Center'
    $i = 0
    foreach ($n in $made.Keys) {
        $x = 14 + 174 * ($i % $cols)
        $y = 14 + 250 * [int][Math]::Floor($i / $cols)
        $g.DrawImageUnscaled($made[$n], $x, $y)
        $key = if ($n.Length -eq 3) { "DOC_$($n)_1991_NAME" } elseif ($n -eq 'DOC192_yeltsin_federation') { 'DOC_RSR_leader' } else { $n }
        $label = $labels[$key]
        if (!$label) { $label = $n }
        $g.DrawString($label, $font, [Drawing.Brushes]::WhiteSmoke, (New-Object Drawing.RectangleF ($x - 7), ($y + 214), 170, 36), $format)
        $i++
    }
    if (($made.Count % $cols) -eq ($cols - 2)) {
        $heading = New-Object Drawing.Font 'Segoe UI', 22, ([Drawing.FontStyle]::Bold)
        $gold = Brush (Col 215 179 106)
        $g.FillRectangle($gold, ($x + 196), ($y + 70), 52, 3)
        $g.DrawString('CHAOS OF DECADE', $heading, [Drawing.Brushes]::WhiteSmoke, ($x + 192), ($y + 85))
        $g.DrawString('1991   /   1992   /   1993', $font, $gold, ($x + 194), ($y + 133))
        $gold.Dispose(); $heading.Dispose()
    }
    $format.Dispose(); $font.Dispose(); $g.Dispose()
    Save-Preview $sheet $Preview
    $sheet.Dispose()
}
foreach ($bmp in $made.Values) { $bmp.Dispose() }
