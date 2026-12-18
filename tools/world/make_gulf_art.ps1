# Pictures of the Gulf War of 1991 (events/docgulf_war.txt): three news cards, the document of Resolution 678 and a
# drawn portrait of General Norman Schwarzkopf for the UN mandate force (UNM). The portrait is a placeholder drawn
# with GDI: replace gfx/leaders/DOC/DOCG_schwarzkopf.dds with a credited photograph when one is chosen.
param([string]$Mod = (Join-Path $PSScriptRoot '..\..\chaos_of_decade'), [string]$Preview)
$Mod = (Resolve-Path $Mod).Path
$out = Join-Path $Mod 'gfx\event_pictures\docw'
if (-not (Test-Path $out)) { New-Item -ItemType Directory -Force $out | Out-Null }
. (Join-Path $PSScriptRoot '..\hist92\picture_lib.ps1')

$made = [ordered]@{}
$made['ultimatum'] = Document 'docg_ultimatum' 'Совет Безопасности ООН' 'Резолюция 678' 'Ирак должен вывести войска из Кувейта до 15 января 1991 года. После этого государства-члены вправе использовать все необходимые средства.' 'Нью-Йорк, 29 ноября 1990 года'
$made['news_101'] = Card 101 'IRQ' 'Эль-Кувейт' '15 января' '1991' 'Иракские войска уходят из Кувейта'
$made['news_102'] = Card 102 'UNM' 'Эр-Рияд' '17 января' '1991' 'Армия мандата ООН входит в Кувейт'
$made['news_103'] = Card 103 'IRQ' 'Багдад' 'Перемирие' '1991' 'Кувейт остаётся девятнадцатой провинцией Ирака'

# ---------- The portrait: 156x210, drawn at three times the size ----------
$S = 3; $W = 156 * $S; $H = 210 * $S
$b = New-Object Drawing.Bitmap $W, $H, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [Drawing.Graphics]::FromImage($b); $g.SmoothingMode = 'AntiAlias'; $g.InterpolationMode = 'HighQualityBicubic'
$bg = New-Object Drawing.Drawing2D.LinearGradientBrush (New-Object Drawing.Rectangle 0, 0, $W, $H), (C '#3b86c6'), (C '#0d3762'), 90
$g.FillRectangle($bg, 0, 0, $W, $H)
# The emblem of the United Nations, faint behind the head.
$flag = [Drawing.Image]::FromFile((Join-Path $PSScriptRoot 'photos\un_flag.png'))
$cm = New-Object Drawing.Imaging.ColorMatrix; $cm.Matrix33 = 0.22
$ia = New-Object Drawing.Imaging.ImageAttributes; $ia.SetColorMatrix($cm)
$g.DrawImage($flag, (New-Object Drawing.Rectangle (-60 * $S), (-10 * $S), (276 * $S), (181 * $S)), 0, 0, $flag.Width, $flag.Height, 'Pixel', $ia)
$flag.Dispose()
function P([double]$x, [double]$y) { New-Object Drawing.PointF ([float]($x * $S)), ([float]($y * $S)) }
function Fill($col, [double[]]$xy) { $pts = for ($k = 0; $k -lt $xy.Count; $k += 2) { P $xy[$k] $xy[$k + 1] }; $g.FillPolygon((B $col), [Drawing.PointF[]]$pts) }
function Ell($col, [double]$x, [double]$y, [double]$w, [double]$h) { $g.FillEllipse((B $col), [float]($x * $S), [float]($y * $S), [float]($w * $S), [float]($h * $S)) }
$khaki = C '#b49a6a'; $khakiD = C '#8a7448'; $skin = C '#d8a882'; $skinD = C '#b9876a'; $grey = C '#e4e2dc'
# Shoulders in the desert uniform, collar and the name tape.
Fill $khaki @(6, 210, 14, 168, 40, 150, 62, 146, 94, 146, 116, 150, 142, 168, 150, 210)
Fill $khakiD @(62, 146, 78, 176, 94, 146, 88, 160, 78, 170, 68, 160)
Fill $khakiD @(14, 180, 40, 160, 44, 210, 20, 210); Fill $khakiD @(142, 180, 116, 160, 112, 210, 136, 210)
$g.FillRectangle((B (C '#1c1c1c')), [float](96 * $S), [float](180 * $S), [float](30 * $S), [float](6 * $S))
foreach ($k in 0..3) { $g.FillRectangle((B (C '#1c1c1c')), [float]((28 + $k * 6) * $S), [float](166 * $S), [float](4 * $S), [float](4 * $S)) }
# Neck and head.
Fill $skinD @(64, 150, 66, 128, 90, 128, 92, 150, 78, 160)
Ell $skin 50 62 56 74
Ell $skinD 48 96 8 16; Ell $skinD 100 96 8 16
# Glasses, moustache, mouth.
$pen = New-Object Drawing.Pen (C '#2a2a2a'), ([float](1.6 * $S))
$g.DrawEllipse($pen, [float](58 * $S), [float](94 * $S), [float](16 * $S), [float](11 * $S)); $g.DrawEllipse($pen, [float](82 * $S), [float](94 * $S), [float](16 * $S), [float](11 * $S))
$g.DrawLine($pen, [float](74 * $S), [float](98 * $S), [float](82 * $S), [float](98 * $S))
Fill $grey @(62, 118, 78, 114, 94, 118, 92, 124, 78, 121, 64, 124)
$g.DrawLine((New-Object Drawing.Pen $skinD, ([float](1.4 * $S))), [float](70 * $S), [float](128 * $S), [float](86 * $S), [float](128 * $S))
# The patrol cap of the desert uniform with the four stars of a general.
Fill $khaki @(46, 82, 48, 50, 56, 44, 100, 44, 108, 50, 110, 82)
Fill $khakiD @(40, 84, 116, 84, 112, 92, 44, 92)
foreach ($k in 0..3) {
    $cx = 60 + $k * 12; $cy = 64
    $pts = for ($i = 0; $i -lt 10; $i++) { $a = -[Math]::PI / 2 + $i * [Math]::PI / 5; $r = if ($i % 2) { 1.8 } else { 4.4 }; P ($cx + $r * [Math]::Cos($a)) ($cy + $r * [Math]::Sin($a)) }
    $g.FillPolygon((B (C '#1c1c1c')), [Drawing.PointF[]]$pts)
}
$g.Dispose()
$p = New-Object Drawing.Bitmap 156, 210, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [Drawing.Graphics]::FromImage($p); $g.InterpolationMode = 'HighQualityBicubic'; $g.PixelOffsetMode = 'HighQuality'
$g.DrawImage($b, (New-Object Drawing.Rectangle 0, 0, 156, 210)); $g.Dispose(); $b.Dispose()
$leaders = Join-Path $Mod 'gfx\leaders\DOC'
Save-Dds $p (Join-Path $leaders 'DOCG_schwarzkopf.dds')
$made['portrait'] = $p

if ($Preview) {
    $sheet = New-Object Drawing.Bitmap 1120, 560
    $g = [Drawing.Graphics]::FromImage($sheet); $g.Clear([Drawing.Color]::Gray)
    $g.DrawImage($made['news_101'], 0, 0); $g.DrawImage($made['news_102'], 540, 0); $g.DrawImage($made['news_103'], 0, 270)
    $g.DrawImage($made['ultimatum'], 540, 270); $g.DrawImage($made['portrait'], 760, 270)
    $sheet.Save($Preview)
}
