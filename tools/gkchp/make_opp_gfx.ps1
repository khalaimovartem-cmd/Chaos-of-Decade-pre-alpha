param([string]$Mod)
. (Join-Path $PSScriptRoot 'ddsutil.ps1')
$out = "$Mod\gfx\interface\docopp"
function C([string]$h, [int]$a = 255) { $c = [Drawing.ColorTranslator]::FromHtml($h); [Drawing.Color]::FromArgb($a, $c.R, $c.G, $c.B) }
function Pen($c, $w = 1) { New-Object Drawing.Pen $c, $w }
function Brush($c) { New-Object Drawing.SolidBrush $c }

# ---- Panel for the Russian opposition view: header copied from the GKChP panel ----
$src = Read-Dds "$Mod\gfx\interface\DOC132\panel.dds"
$p = New-Object Drawing.Bitmap 960, 700, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [Drawing.Graphics]::FromImage($p)
$g.DrawImage($src, 0, 0)
# Cover the portrait boxes and tab area with the plain body texture from the lower half.
$body = $src.Clone((New-Object Drawing.Rectangle 12, 380, 936, 300), $src.PixelFormat)
$g.DrawImage($body, 12, 64); $g.DrawImage($body, 12, 360)
$g.DrawImage($src.Clone((New-Object Drawing.Rectangle 0, 690, 960, 10), $src.PixelFormat), 0, 690)
$edge = C '#3d5f66'; $card = C '#1b2a31' 220; $well = C '#0b1418'
# summary strip
$g.FillRectangle((Brush $card), 16, 102, 928, 52); $g.DrawRectangle((Pen $edge), 16, 102, 928, 52)
foreach ($x in 246, 476, 696) { $g.DrawLine((Pen $edge), $x, 108, $x, 148) }
# map box
$g.FillRectangle((Brush $well), 16, 160, 624, 240); $g.DrawRectangle((Pen $edge), 16, 160, 624, 240)
# table under the map
$g.FillRectangle((Brush $card), 16, 428, 624, 192); $g.DrawRectangle((Pen $edge), 16, 428, 624, 192)
$g.DrawLine((Pen $edge), 24, 450, 632, 450)
for ($i = 1; $i -lt 8; $i++) { $g.DrawLine((Pen (C '#22343b')), 24, 450 + 21 * $i, 632, 450 + 21 * $i) }
$g.FillRectangle((Brush $card), 16, 626, 624, 64); $g.DrawRectangle((Pen $edge), 16, 626, 624, 64)
# right panel
$g.FillRectangle((Brush $card), 648, 160, 296, 530); $g.DrawRectangle((Pen $edge), 648, 160, 296, 530)
$g.DrawLine((Pen $edge), 656, 322, 936, 322); $g.DrawLine((Pen $edge), 656, 402, 936, 402)
$g.FillRectangle((Brush (C '#8e2b22')), 648, 160, 4, 530)
Save-Dds $p "$out\panel.dds"; $p.Save("$PSScriptRoot\opp_panel.png")

# ---- Warning sign for a regional crisis ----
$b = New-Object Drawing.Bitmap 18, 16, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [Drawing.Graphics]::FromImage($b); $g.SmoothingMode = 'AntiAlias'
$pts = [Drawing.PointF[]]@((New-Object Drawing.PointF 9, 1), (New-Object Drawing.PointF 17, 15), (New-Object Drawing.PointF 1, 15))
$g.FillPolygon((Brush (C '#000000' 120)), [Drawing.PointF[]]@((New-Object Drawing.PointF 9.8, 2), (New-Object Drawing.PointF 17.8, 16), (New-Object Drawing.PointF 1.8, 16)))
$g.FillPolygon((Brush (C '#e0b24a')), $pts); $g.DrawPolygon((Pen (C '#3a2208')), $pts)
$g.FillRectangle((Brush (C '#2a1405')), 8, 5, 2, 6); $g.FillRectangle((Brush (C '#2a1405')), 8, 12, 2, 2)
Save-Dds $b "$out\warning.dds"

# ---- Marker for a region with an active measure: a folder with a seal ----
$b = New-Object Drawing.Bitmap 16, 14, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [Drawing.Graphics]::FromImage($b); $g.SmoothingMode = 'AntiAlias'
$g.FillRectangle((Brush (C '#000000' 110)), 2, 3, 14, 11)
$g.FillRectangle((Brush (C '#d9c79a')), 1, 2, 13, 10); $g.DrawRectangle((Pen (C '#5a4a2a')), 1, 2, 13, 10)
$g.FillRectangle((Brush (C '#d9c79a')), 1, 0, 6, 3)
$g.FillEllipse((Brush (C '#9c2a22')), 8, 6, 5, 5)
Save-Dds $b "$out\marker.dds"

# ---- Legend swatches: 5 frames in the control colours ----
$cols = '#2f6b3d', '#6f8a3c', '#c4a33b', '#c26c2c', '#8a2622'
$b = New-Object Drawing.Bitmap (14 * 5), 14, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [Drawing.Graphics]::FromImage($b)
for ($i = 0; $i -lt 5; $i++) { $g.FillRectangle((Brush (C $cols[$i])), $i * 14 + 1, 1, 12, 12); $g.DrawRectangle((Pen (C '#0b1418')), $i * 14 + 1, 1, 11, 11) }
Save-Dds $b "$out\swatch.dds"
'done'
