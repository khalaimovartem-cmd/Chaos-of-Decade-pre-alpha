# Division template icons of the Soviet army and its successors: minimal geometric signs embossed like the
# vanilla ones. Large 76x42 (designer, army lists), small 30x12 (map counters). Numbers 122-146 follow the
# vanilla icons (0-121), so the division designer lists them after the built-in ones.
param([string]$Mod = (Join-Path $PSScriptRoot '..\..\chaos_of_decade'), [string]$Preview)
. (Join-Path $PSScriptRoot '..\gkchp\ddsutil.ps1')
$large = Join-Path $Mod 'gfx\interface\counters\division_templates_large'
$small = Join-Path $Mod 'gfx\interface\counters\division_templates_small'
foreach ($d in $large, $small) { if (-not (Test-Path $d)) { New-Item -ItemType Directory -Force $d | Out-Null } }

function PF([double]$x, [double]$y) { New-Object Drawing.PointF ([float]$x), ([float]$y) }
# Every sign is a GraphicsPath on a 100x56 design grid.
function P-Poly([double[]]$xy) { $p = New-Object Drawing.Drawing2D.GraphicsPath; $l = New-Object 'Collections.Generic.List[Drawing.PointF]'; for ($k = 0; $k -lt $xy.Count; $k += 2) { $l.Add((PF $xy[$k] $xy[$k + 1])) }; $p.AddPolygon($l.ToArray()); , $p }
function Star-Path([double]$cx, [double]$cy, [double]$r) {
    $xy = New-Object 'Collections.Generic.List[double]'
    for ($k = 0; $k -lt 10; $k++) { $a = [Math]::PI / 2 + $k * [Math]::PI / 5; $rr = if ($k % 2) { $r * 0.42 } else { $r }; $xy.Add($cx + $rr * [Math]::Cos($a)); $xy.Add($cy - $rr * [Math]::Sin($a)) }
    P-Poly $xy.ToArray()
}
function Ring([double]$cx, [double]$cy, [double]$r, [double]$w) { $p = New-Object Drawing.Drawing2D.GraphicsPath; $p.AddEllipse([float]($cx - $r), [float]($cy - $r), [float](2 * $r), [float](2 * $r)); $p.AddEllipse([float]($cx - $r + $w), [float]($cy - $r + $w), [float](2 * ($r - $w)), [float](2 * ($r - $w))); $p.FillMode = 'Alternate'; , $p }
function Bar([double]$x, [double]$y, [double]$w, [double]$h) { $p = New-Object Drawing.Drawing2D.GraphicsPath; $p.AddRectangle((New-Object Drawing.RectangleF ([float]$x), ([float]$y), ([float]$w), ([float]$h))); , $p }
function Thick-Line([double]$x1, [double]$y1, [double]$x2, [double]$y2, [double]$w) { $p = New-Object Drawing.Drawing2D.GraphicsPath; $p.AddLine([float]$x1, [float]$y1, [float]$x2, [float]$y2); $p.Widen((New-Object Drawing.Pen ([Drawing.Color]::Black), ([float]$w))); , $p }
function Arc-Band([double]$cx, [double]$cy, [double]$r, [double]$w, [double]$start, [double]$sweep) { $p = New-Object Drawing.Drawing2D.GraphicsPath; $p.AddArc([float]($cx - $r), [float]($cy - $r), [float](2 * $r), [float](2 * $r), [float]$start, [float]$sweep); $pen = New-Object Drawing.Pen ([Drawing.Color]::Black), ([float]$w); $p.Widen($pen); , $p }

# Embossing: a dark shadow down-right, a gradient body, a light rim up-left - the finish of the vanilla icons.
function Emboss([object[]]$paths, [int]$W, [int]$H, [double]$scale, [double]$ox, [double]$oy) {
    $S = 4
    $big = New-Object Drawing.Bitmap ($W * $S), ($H * $S), ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($big); $g.SmoothingMode = 'AntiAlias'; $g.Clear([Drawing.Color]::Transparent)
    $m = New-Object Drawing.Drawing2D.Matrix; $m.Translate([float]($ox * $S), [float]($oy * $S)); $m.Scale([float]($scale * $S), [float]($scale * $S))
    $all = New-Object Drawing.Drawing2D.GraphicsPath
    foreach ($p in $paths) { $c = $p.Clone(); $c.Transform($m); $all.AddPath($c, $false) }
    $all.FillMode = 'Winding'
    $sh = $all.Clone(); $t = New-Object Drawing.Drawing2D.Matrix; $t.Translate([float](1.2 * $S), [float](1.2 * $S)); $sh.Transform($t)
    $g.FillPath((New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb(190, 12, 16, 12))), $sh)
    $grad = New-Object Drawing.Drawing2D.LinearGradientBrush (New-Object Drawing.Rectangle 0, 0, ($W * $S), ($H * $S)), ([Drawing.Color]::FromArgb(255, 132, 160, 122)), ([Drawing.Color]::FromArgb(255, 72, 98, 70)), 90
    $g.FillPath($grad, $all)
    $g.SetClip($all)
    $hl = $all.Clone(); $t2 = New-Object Drawing.Drawing2D.Matrix; $t2.Translate([float](0.8 * $S), [float](0.8 * $S)); $hl.Transform($t2)
    $g.DrawPath((New-Object Drawing.Pen ([Drawing.Color]::FromArgb(150, 205, 222, 196)), ([float](1.4 * $S))), $all)
    $g.FillPath($grad, $hl)
    $g.ResetClip()
    $g.DrawPath((New-Object Drawing.Pen ([Drawing.Color]::FromArgb(150, 30, 42, 30)), ([float](0.5 * $S))), $all)
    $g.Dispose()
    $out = New-Object Drawing.Bitmap $W, $H, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($out); $g.InterpolationMode = 'HighQualityBicubic'; $g.PixelOffsetMode = 'HighQuality'
    $g.DrawImage($big, (New-Object Drawing.Rectangle 0, 0, $W, $H)); $g.Dispose(); $big.Dispose()
    return $out
}

$signs = [ordered]@{}
# 122 Motor rifles: the low wedge of a fighting vehicle under a small turret.
$signs['122'] = @('motor_rifle', { @((P-Poly @(18, 40, 26, 26, 70, 26, 84, 34, 80, 40)), (P-Poly @(42, 26, 46, 18, 60, 18, 62, 26)), (Thick-Line 60 21 82 19 3), (Ring 30 44 5 2.5), (Ring 50 44 5 2.5), (Ring 70 44 5 2.5)) })
# 123 Tanks: the loop of a track with a long gun.
$signs['123'] = @('tank', { @((Arc-Band 30 36 10 5 90 180), (Arc-Band 70 36 10 5 270 180), (Bar 30 24 40 5), (Bar 30 43.5 40 5), (P-Poly @(36, 24, 42, 14, 60, 14, 66, 24)), (Thick-Line 62 18 92 16 3.4)) })
# 124 Airborne: a canopy whose lines meet at a star.
$signs['124'] = @('airborne', { @((Arc-Band 50 30 22 5 180 180), (Thick-Line 30 31 47 47 2), (Thick-Line 70 31 53 47 2), (Thick-Line 50 30 50 44 2), (Star-Path 50 47 7)) })
# 125 Naval infantry: an anchor reduced to a line, a ring and an arc.
$signs['125'] = @('naval', { @((Ring 50 10 5 2.6), (Thick-Line 50 15 50 50 4), (Bar 40 21 20 4), (Arc-Band 50 30 20 4.5 20 140)) })
# 126 Machine-gun artillery: the slot of a pillbox.
$signs['126'] = @('fortified', { @((P-Poly @(16, 46, 26, 18, 74, 18, 84, 46)), (Bar 34 28 32 5), (Bar 10 46 80 5)) })
# 127 Artillery: a trajectory over the barrel.
$signs['127'] = @('artillery', { @((Arc-Band 50 46 34 4 200 140), (Thick-Line 18 46 40 30 6), (Ring 84 40 5 5), (Bar 12 46 30 4)) })
# 128 Rocket artillery: three rockets in a row.
$signs['128'] = @('rockets', { foreach ($k in 0..2) { Thick-Line (24 + $k * 16) 48 (52 + $k * 16) 12 4.6 }; foreach ($k in 0..2) { P-Poly @((48 + $k * 16), 10, (56 + $k * 16), 8, (54 + $k * 16), 16) } })
# 129 Air defence: a dish facing the sky.
$signs['129'] = @('air_defence', { @((Arc-Band 50 22 20 5 20 140), (Thick-Line 50 30 50 48 4), (Bar 36 46 28 5), (Thick-Line 50 8 50 18 2.4), (Thick-Line 38 10 42 18 2), (Thick-Line 62 10 58 18 2)) })
# 130 Interior troops: a shield with a star.
$signs['130'] = @('interior', { $p = New-Object Drawing.Drawing2D.GraphicsPath; $p.AddLine(30, 6, 70, 6); $p.AddLine(70, 6, 70, 28); $p.AddBezier(70, 28, 70, 40, 58, 48, 50, 52); $p.AddBezier(50, 52, 42, 48, 30, 40, 30, 28); $p.CloseFigure(); $s = Star-Path 50 26 11; $s.Reverse(); $p.AddPath($s, $false); $p.FillMode = 'Alternate'; , @($p) })
# 131 Border troops: a striped border post.
$signs['131'] = @('border', { @((Bar 44 6 12 6), (Bar 44 18 12 6), (Bar 44 30 12 6), (Bar 44 42 12 6), (Bar 38 4 24 2.5), (Bar 30 50 40 4)) })
# 132 Mountain troops: a peak and a ridge.
$signs['132'] = @('mountain', { @((P-Poly @(10, 50, 40, 10, 58, 34, 68, 22, 90, 50)), (Bar 8 50 84 3)) })
# 133 Cadre division: a star drawn by its outline only - kept at reduced strength.
$signs['133'] = @('cadre', { $o = Star-Path 50 29 24; $i = Star-Path 50 30.5 15; $i.Reverse(); $o.AddPath($i, $false); $o.FillMode = 'Alternate'; , @($o) })
# 134 Guards: the ribbon of the Guards badge under a star.
$signs['134'] = @('guards', { @((P-Poly @(28, 24, 72, 24, 72, 50, 64, 44, 56, 50, 56, 32, 44, 32, 44, 50, 36, 44, 28, 50)), (Star-Path 50 13 11)) })
# 135 Territorial defence: a pin on the land.
$signs['135'] = @('territorial', { $p = New-Object Drawing.Drawing2D.GraphicsPath; $p.AddArc(36, 4, 28, 28, 150, 240); $p.AddLine(62, 25, 50, 46); $p.AddLine(50, 46, 38, 25); $p.CloseFigure(); $p.AddEllipse(45, 13, 10, 10); $p.FillMode = 'Alternate'; @($p, (Bar 14 48 72 4)) })

# ---------- The United States, the UN mandate force and Iraq (tools/army/make_armies.ps1) ----------
# 136 US armour: the NATO sign of armour (a track loop) under a star.
$signs['136'] = @('us_armor', { @((Arc-Band 32 36 11 5 90 180), (Arc-Band 68 36 11 5 270 180), (Bar 32 24.5 36 5), (Bar 32 42.5 36 5), (Star-Path 50 10 8)) })
# 137 US mechanised infantry: the track loop with the cross of infantry inside.
$signs['137'] = @('us_mech', { @((Arc-Band 30 30 13 5 90 180), (Arc-Band 70 30 13 5 270 180), (Bar 30 16 40 5), (Bar 30 39 40 5), (Thick-Line 34 20 66 40 3.6), (Thick-Line 34 40 66 20 3.6)) })
# 138 US airborne: a canopy between two wings.
$signs['138'] = @('us_airborne', { @((Arc-Band 50 32 15 4.5 180 180), (Thick-Line 50 32 50 50 3), (P-Poly @(6, 30, 32, 24, 36, 32, 12, 36)), (P-Poly @(94, 30, 68, 24, 64, 32, 88, 36))) })
# 139 Air assault: the rotor of a helicopter seen from above.
$signs['139'] = @('air_assault', { @((Thick-Line 12 14 88 46 4.4), (Thick-Line 12 46 88 14 4.4), (Ring 50 30 9 4.5)) })
# 140 Light infantry: the cross of infantry over a bar.
$signs['140'] = @('light_infantry', { @((Thick-Line 28 8 72 44 6), (Thick-Line 28 44 72 8 6), (Bar 18 50 64 4)) })
# 141 Marines: a globe on an anchor.
$signs['141'] = @('marines', { @((Ring 50 24 15 3.6), (Thick-Line 36 24 64 24 2.4), (Thick-Line 50 4 50 54 3.6), (Arc-Band 50 34 18 3.6 20 140), (Bar 40 6 20 3)) })
# 142 Cavalry: two crossed sabres.
$signs['142'] = @('cavalry', { @((Thick-Line 18 50 78 8 4), (Thick-Line 82 50 22 8 4), (Bar 18 40 14 4), (Bar 68 40 14 4)) })
# 143 The UN mandate force and the coalition: a globe in a wreath.
$signs['143'] = @('un', { @((Ring 50 27 13 3), (Thick-Line 37 27 63 27 2), (Thick-Line 50 14 50 40 2), (Arc-Band 50 27 22 3.4 95 80), (Arc-Band 50 27 22 3.4 5 80)) })
# 144 The Iraqi army: a stepped ziggurat.
$signs['144'] = @('ziggurat', { , @(P-Poly @(12, 50, 88, 50, 88, 42, 78, 42, 78, 34, 66, 34, 66, 26, 34, 26, 34, 34, 22, 34, 22, 42, 12, 42)) })
# 145 The Republican Guard: the ziggurat under a star.
$signs['145'] = @('republican_guard', { @((P-Poly @(18, 52, 82, 52, 82, 45, 72, 45, 72, 38, 60, 38, 60, 31, 40, 31, 40, 38, 28, 38, 28, 45, 18, 45)), (Star-Path 50 14 11)) })
# 146 Iraqi infantry: two crossed rifles.
$signs['146'] = @('iraqi_infantry', { @((Thick-Line 20 50 76 10 4), (Thick-Line 80 50 24 10 4), (P-Poly @(14, 46, 24, 54, 28, 48, 20, 42)), (P-Poly @(86, 46, 76, 54, 72, 48, 80, 42))) })
$made = [ordered]@{}
foreach ($n in $signs.Keys) {
    $paths = & $signs[$n][1]
    $L = Emboss $paths 76 42 0.74 1 0.5
    $s = Emboss $paths 30 12 0.2 5 0.4
    Save-Dds $L (Join-Path $large ("custom_template_{0:000}.dds" -f [int]$n))
    Save-Dds $s (Join-Path $small ("custom_template_{0:000}.dds" -f [int]$n))
    $made[$n] = @($L, $s)
}

if ($Preview) {
    $sheet = New-Object Drawing.Bitmap (2 * 90 * 7), (2 * 70 * 4)
    $g = [Drawing.Graphics]::FromImage($sheet); $g.Clear([Drawing.Color]::FromArgb(255, 58, 62, 56)); $g.InterpolationMode = 'NearestNeighbor'
    $i = 0
    foreach ($n in $made.Keys) {
        $x = ($i % 7) * 180; $y = [Math]::Floor($i / 7) * 140
        $g.DrawImage($made[$n][0], $x + 6, $y + 6, 152, 84); $g.DrawImage($made[$n][1], $x + 50, $y + 100, 60, 24); $i++
    }
    $sheet.Save($Preview)
}
