# Event picture helpers shared by the scripts of 1992, 1993 and the world events: documents (204x165) and news cards (528x255).
# A caller sets $out (the folder for the DDS files) and $Mod before calling Document or Card.
. (Join-Path $PSScriptRoot '..\gkchp\ddsutil.ps1')
. (Join-Path $PSScriptRoot 'tga.ps1')
function C([string]$h) { [Drawing.ColorTranslator]::FromHtml($h) }
function B($c) { New-Object Drawing.SolidBrush $c }
function F([string]$name, [float]$size, [string]$style = 'Regular') { New-Object Drawing.Font $name, $size, ([Drawing.FontStyle]::$style), ([Drawing.GraphicsUnit]::Pixel) }
$ink = C '#2e2a22'; $inkL = C '#6b6250'; $rule = C '#8f856c'

function New-Paper([int]$w, [int]$h) {
    $b = New-Object Drawing.Bitmap $w, $h, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($b); $g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAliasGridFit'
    $lg = New-Object Drawing.Drawing2D.LinearGradientBrush (New-Object Drawing.Rectangle 0, 0, $w, $h), (C '#ece5cf'), (C '#d9cfb2'), 60
    $g.FillRectangle($lg, 0, 0, $w, $h)
    $rnd = New-Object Random 7
    for ($k = 0; $k -lt 900; $k++) { $g.FillRectangle((B ([Drawing.Color]::FromArgb(18, 90, 70, 40))), $rnd.Next($w), $rnd.Next($h), 1, 1) }
    $g.DrawRectangle((New-Object Drawing.Pen (C '#a89c7c'), 2), 1, 1, $w - 3, $h - 3)
    return @($b, $g)
}
function Wrap($g, [string]$text, $font, $brush, [float]$x, [float]$y, [float]$w) {
    $sf = New-Object Drawing.StringFormat
    $size = $g.MeasureString($text, $font, [int]$w, $sf)
    $g.DrawString($text, $font, $brush, (New-Object Drawing.RectangleF $x, $y, $w, $size.Height), $sf)
    return $y + $size.Height
}

# A document: header in small capitals, title, subject and place with date.
function Document([string]$name, [string]$header, [string]$title, [string]$subject, [string]$place) {
    $pg = New-Paper 204 165; $b = $pg[0]; $g = $pg[1]
    $y = Wrap $g $header.ToUpper() (F 'Courier New' 7.5) (B $inkL) 12 10 180
    $g.DrawLine((New-Object Drawing.Pen $rule, 1), 12, $y + 2, 192, $y + 2)
    $y = Wrap $g $title (F 'Georgia' 13 'Bold') (B $ink) 12 ($y + 7) 180
    $y = Wrap $g $subject (F 'Georgia' 9.5) (B $ink) 12 ($y + 4) 180
    $g.DrawLine((New-Object Drawing.Pen $rule, 1), 12, $y + 5, 192, $y + 5)
    [void](Wrap $g $place (F 'Courier New' 8) (B $inkL) 12 ($y + 10) 180)
    $g.Dispose(); Save-Dds $b (Join-Path $out "$name.dds"); return $b
}

# News cards: the flag of the republic, the city, the date and a line of the headline.
function Card([int]$id, [string]$flag, [string]$city, [string]$day, [string]$year, [string]$line) {
    $b = New-Object Drawing.Bitmap 528, 255, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($b); $g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAliasGridFit'
    $g.Clear((C '#1e2f33'))
    $g.DrawRectangle((New-Object Drawing.Pen (C '#3d5a5f'), 2), 8, 8, 511, 238)
    $f = Read-Tga (Join-Path $Mod "gfx\flags\$flag.tga")
    $g.InterpolationMode = 'HighQualityBicubic'; $g.PixelOffsetMode = 'HighQuality'
    $g.FillRectangle((B (C '#0f1a1d')), 26, 44, 244, 158)
    $g.DrawImage($f, (New-Object Drawing.Rectangle 28, 46, 240, 154))
    $g.DrawLine((New-Object Drawing.Pen (C '#3d5a5f'), 2), 296, 40, 296, 214)
    $g.DrawString($city.ToUpper(), (F 'Arial' 15 'Bold'), (B (C '#9fb6b8')), 316, 52)
    # A long date is set smaller so that it fits the 200 px to the right edge.
    $size = 30; while ($size -gt 18 -and $g.MeasureString($day.ToUpper(), (F 'Arial' $size 'Bold')).Width -gt 204) { $size-- }
    $g.DrawString($day.ToUpper(), (F 'Arial' $size 'Bold'), (B (C '#eef2f2')), 312, (80 + (30 - $size) / 2))
    $g.DrawString($year, (F 'Arial' 20), (B (C '#c9d5d6')), 316, 124)
    $y = Wrap $g $line (F 'Georgia' 15) (B (C '#e0c98a')) 316 160 196
    $g.Dispose(); Save-Dds $b (Join-Path $out "news_$id.dds"); return $b
}
