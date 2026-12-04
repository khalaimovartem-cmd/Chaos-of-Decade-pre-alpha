# Leader portraits for 1992 (156x210, uncompressed DDS like the mod's other portraits).
# Photos from tools\hist92\portraits are cropped (see $Crops) and fade into the flag of the
# country; a leader without a usable photo gets a neutral silhouette as a placeholder.
param([string]$Mod = (Join-Path $PSScriptRoot '..\..\chaos_of_decade'), [string]$Preview)
. (Join-Path $PSScriptRoot '..\gkchp\ddsutil.ps1')
. (Join-Path $PSScriptRoot 'tga.ps1')
$PW = 156; $PH = 210
$out = Join-Path $Mod 'gfx\leaders\DOC'
$src = Join-Path $PSScriptRoot 'portraits'

function Flag-Background([string]$flag) {
    $f = Read-Tga (Join-Path $Mod "gfx\flags\$flag.tga")
    # The flag is stretched to the portrait height and anchored at the hoist, like the other portraits.
    $w = [int]($f.Width * $PH / $f.Height)
    $bg = New-Object Drawing.Bitmap $PW, $PH, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($bg); $g.InterpolationMode = 'HighQualityBicubic'; $g.PixelOffsetMode = 'HighQuality'
    $g.DrawImage($f, (New-Object Drawing.Rectangle 0, 0, $w, $PH))
    $g.Dispose(); return $bg
}

function Draw-Silhouette($g) {
    $g.SmoothingMode = 'AntiAlias'
    $shadow = New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb(70, 0, 0, 0))
    $suit = New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb(255, 48, 52, 58))
    $skin = New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb(255, 92, 96, 102))
    $shirt = New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb(255, 205, 208, 210))
    $g.FillEllipse($shadow, 44, 42, 76, 96)
    $body = New-Object Drawing.Drawing2D.GraphicsPath
    $body.AddBezier(4, 212, 8, 168, 30, 150, 78, 146); $body.AddBezier(78, 146, 126, 150, 148, 168, 152, 212); $body.CloseFigure()
    $g.FillPath($suit, $body)
    $g.FillPolygon($shirt, [Drawing.Point[]]@((New-Object Drawing.Point 62, 146), (New-Object Drawing.Point 94, 146), (New-Object Drawing.Point 78, 186)))
    $g.FillPolygon((New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb(255, 70, 30, 34))), [Drawing.Point[]]@((New-Object Drawing.Point 74, 152), (New-Object Drawing.Point 82, 152), (New-Object Drawing.Point 84, 190), (New-Object Drawing.Point 78, 198), (New-Object Drawing.Point 72, 190)))
    $g.FillRectangle($skin, 66, 118, 24, 32)
    $g.FillEllipse($skin, 48, 46, 60, 80)
}

# Crops of the photos in tools\hist92\portraits: file, x, y, width, height in source pixels.
# Two crops are placed side by side (the Georgian Military Council). Sources and licences: portraits\selected\README.md.
$Crops = @{
    'DOC192_shevardnadze'    = @(, @('selected\shevardnadze-1988.jpg', 20, 30, 460, 620))
    'DOC192_meri'            = @(, @('selected\meri.jpg', 0, 140, 780, 1050))
    'DOC192_rahmonov'        = @(, @('selected\rahmonov.jpg', 50, 0, 735, 990))
    'DOC192_brazauskas'      = @(, @('selected\brazauskas.jpg', 5, 0, 327, 440))
    'DOC192_georgia_council' = @(@('selected\council-kitovani.jpg', 148, 0, 115, 310, 'gray'), @('council-ioseliani.png', 145, 0, 291, 783, 'gray'))
}

# The photo, cropped to the portrait.
function Photo-Panel($crops) {
    $bmp = New-Object Drawing.Bitmap $PW, $PH, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($bmp); $g.InterpolationMode = 'HighQualityBicubic'; $g.PixelOffsetMode = 'HighQuality'
    $n = $crops.Count; $w = [int]($PW / $n)
    for ($i = 0; $i -lt $n; $i++) {
        $c = $crops[$i]
        $img = [Drawing.Image]::FromFile((Join-Path $src $c[0]))
        $dw = if ($i -eq $n - 1) { $PW - $w * $i } else { $w }
        $attr = New-Object Drawing.Imaging.ImageAttributes
        if ($c.Count -gt 5 -and $c[5] -eq 'gray') {
            # A sixth field "gray" turns a colour photo black-and-white, to match its neighbour.
            $m = New-Object Drawing.Imaging.ColorMatrix
            foreach ($r in 0, 1, 2) { $m[0, $r] = 0.3; $m[1, $r] = 0.59; $m[2, $r] = 0.11 }
            $attr.SetColorMatrix($m)
        }
        $g.DrawImage($img, (New-Object Drawing.Rectangle ($w * $i), 0, $dw, $PH), $c[1], $c[2], $c[3], $c[4], 'Pixel', $attr)
        $img.Dispose()
    }
    if ($n -gt 1) { for ($i = 1; $i -lt $n; $i++) { $g.FillRectangle((New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb(255, 30, 30, 30))), $w * $i - 1, 0, 2, $PH) } }
    $g.Dispose(); return $bmp
}

# The photo fades into the flag towards the edges: face and shoulders stay sharp, the corners show the flag.
function Blend-OnFlag($photo, $flag) {
    $out = New-Object Drawing.Bitmap $PW, $PH, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
    for ($y = 0; $y -lt $PH; $y++) {
        $ry = if ($y -lt 95) { 125.0 } else { 200.0 }
        $dy = ($y - 95) / $ry
        for ($x = 0; $x -lt $PW; $x++) {
            $dx = ($x - 78) / 80.0
            $a = (1.05 - [Math]::Sqrt($dx * $dx + $dy * $dy)) / 0.3
            if ($a -gt 1) { $a = 1 } elseif ($a -lt 0) { $a = 0 }
            $p = $photo.GetPixel($x, $y); $f = $flag.GetPixel($x, $y)
            $out.SetPixel($x, $y, [Drawing.Color]::FromArgb(255,
                [int]($p.R * $a + $f.R * (1 - $a)), [int]($p.G * $a + $f.G * (1 - $a)), [int]($p.B * $a + $f.B * (1 - $a))))
        }
    }
    return $out
}

function Save-Portrait([string]$name, [string]$flag) {
    $bmp = Flag-Background $flag
    if ($Crops.ContainsKey($name)) {
        $bmp = Blend-OnFlag (Photo-Panel $Crops[$name]) $bmp
    } else {
        # No usable photo yet: a neutral silhouette on the flag.
        $g = [Drawing.Graphics]::FromImage($bmp); Draw-Silhouette $g; $g.Dispose()
    }
    Save-Dds $bmp (Join-Path $out "$name.dds")
    return $bmp
}

$made = [ordered]@{}
$made['DOC192_georgia_council'] = Save-Portrait 'DOC192_georgia_council' 'GEO_DOC110_FREE'
$made['DOC192_shevardnadze'] = Save-Portrait 'DOC192_shevardnadze' 'GEO_DOC110_FREE'
$made['DOC192_mammadov'] = Save-Portrait 'DOC192_mammadov' 'AZR_DOC112_FREE'
$made['DOC192_elchibey'] = Save-Portrait 'DOC192_elchibey' 'AZR_DOC112_FREE'
$made['DOC192_nabiyev'] = Save-Portrait 'DOC192_nabiyev' 'TAJ_DOC112_FREE'
$made['DOC192_iskandarov'] = Save-Portrait 'DOC192_iskandarov' 'TAJ_DOC112_FREE'
$made['DOC192_rahmonov'] = Save-Portrait 'DOC192_rahmonov' 'TAJ_DOC192'
$made['DOC192_meri'] = Save-Portrait 'DOC192_meri' 'EST'
$made['DOC192_brazauskas'] = Save-Portrait 'DOC192_brazauskas' 'LIT'

# Yeltsin under the tricolour: the RSFSR flag behind him is replaced pixel by pixel.
$y = Read-Dds (Join-Path $out 'RSR.dds')
$tri = Flag-Background 'RSR_DOC112_FREE'
# Flood fill from the edges through flag-coloured pixels, so the red tie and the face stay untouched.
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
    # The emblem is enclosed by red; allow yellow and dark outline pixels inside the upper-left corner.
    $sat = [Math]::Max($c.R, [Math]::Max($c.G, $c.B)) - [Math]::Min($c.R, [Math]::Min($c.G, $c.B))
    $corner = $px -lt 64 -and $py -lt 72 -and $sat -gt 60
    if (-not ((Is-FlagPixel $c $px $py) -or $corner)) { continue }
    $mask[$px, $py] = $true
    foreach ($d in @(@(1, 0), @(-1, 0), @(0, 1), @(0, -1))) {
        $nx = $px + $d[0]; $ny = $py + $d[1]
        if ($nx -ge 0 -and $ny -ge 0 -and $nx -lt $PW -and $ny -lt $PH) { $queue.Enqueue($nx + $ny * 100000) }
    }
}
# Two passes over the border pixels catch the anti-aliased fringe of red around the hair.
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
Save-Dds $y (Join-Path $out 'DOC192_yeltsin_federation.dds')
$made['DOC192_yeltsin_federation'] = $y

if ($Preview) {
    $sheet = New-Object Drawing.Bitmap (160 * $made.Count), 214
    $g = [Drawing.Graphics]::FromImage($sheet)
    $i = 0; foreach ($k in $made.Keys) { $g.DrawImage($made[$k], $i * 160, 0); $i++ }
    $sheet.Save($Preview)
}
