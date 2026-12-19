# Draws the VPK technology icons as blueprints (150x58) and the folder graphics: the tab, the grid tile
# of the folder background and the divider between the Soviet and the national rows.
param([string]$Mod = (Join-Path $PSScriptRoot '..\..\chaos_of_decade'), [string]$Preview, [string[]]$Only)
# The tab is made from the vanilla tab texture: set HOI4 to the game folder if it is elsewhere.
if (-not $env:HOI4) { $env:HOI4 = 'A:\SteamLibrary\steamapps\common\Hearts of Iron IV' }
. (Join-Path $PSScriptRoot 'blueprint_lib.ps1')
$out = Join-Path $Mod 'gfx\interface\technologies\doc_vpk'
if (-not (Test-Path $out)) { New-Item -ItemType Directory -Force $out | Out-Null }
$Gnd = 192   # ground line on the 600x232 sheet (PowerShell names are case-insensitive: not $G, which is $g)

$icons = [ordered]@{}

# ---------- Small arms and special troops ----------
$icons['doc_vpk_akm'] = @('АКМ', { param($g) Rifle $g 60 100 430 'akm'; DimH $g 60 490 185 '880' })
$icons['doc_vpk_ak74'] = @('АК-74', { param($g) Rifle $g 60 100 430 'ak74'; DimH $g 60 490 185 '943'; Label $g '5,45×39' 70 30 18 })
$icons['doc_vpk_ak74m'] = @('АК-74М', { param($g) Rifle $g 60 100 430 'ak74m'; DimH $g 60 490 185 '943'; Hid | Out-Null; $g.DrawArc((Hid), 40, 80, 80, 80, 180, 90) })
$icons['doc_vpk_vdv'] = @('БМД-1', { param($g)
    $g.DrawArc((Pn 4.5), 210, 18, 180, 90, 180, 180); Line $g 210 63 390 63 2.4
    foreach ($k in 0..6) { $g.DrawLine((Thin 170), [float](215 + $k * 28), 63, 300, 120) }
    IFV $g 220 $Gnd 170 5 50 'bmp1'
})
$icons['doc_vpk_marines'] = @('ПТ-76', { param($g)
    for ($x = 30; $x -lt 470; $x += 40) { $g.DrawArc((Thin 180), [float]$x, 150, 40, 18, 0, 180) }
    Tank $g 80 ($Gnd - 12) 330 6 110 34 120 @()
    Label $g 'КВЛ' 40 128 16
})
$icons['doc_vpk_mountain'] = @('1983', { param($g)
    foreach ($k in 0..5) { $g.DrawEllipse((Thin (210 - $k * 22)), [float](160 - $k * 22), [float](70 - $k * 10), [float](190 + $k * 44), [float](70 + $k * 22)) }
    foreach ($k in 0..3) { $g.DrawEllipse((Thin (160 - $k * 25)), [float](410 - $k * 14), [float](40 - $k * 6), [float](90 + $k * 28), [float](50 + $k * 12)) }
    $a = Pn 4 230; $a.DashPattern = [single[]]@(8, 5); $a.CustomEndCap = New-Object Drawing.Drawing2D.AdjustableArrowCap 5, 6
    $g.DrawCurve($a, (Pts @(40, 200, 120, 160, 230, 150, 300, 110, 360, 70)))
    Label $g '3240' 265 96 16
})

# ---------- Infantry fighting vehicles and trucks ----------
$icons['doc_vpk_bmp1'] = @('БМП-1', { param($g) IFV $g 50 $Gnd 400 6 90 'bmp1'; DimH $g 50 450 214 '6735' })
$icons['doc_vpk_ural'] = @('УРАЛ-4320', { param($g) Truck $g 40 $Gnd 420 'bed'; DimH $g 40 460 214 '7366' })
$icons['doc_vpk_bmp2'] = @('БМП-2', { param($g) IFV $g 50 $Gnd 400 6 120 'bmp2'; DimH $g 50 450 214 '6735' })
$icons['doc_vpk_btr80'] = @('БТР-80', { param($g) APC $g 50 $Gnd 400 'btr80'; DimH $g 50 450 214 '7650' })
$icons['doc_vpk_bmp3'] = @('БМП-3', { param($g) IFV $g 50 $Gnd 400 6 110 'bmp3'; DimH $g 50 450 214 '7140' })

# ---------- Tanks ----------
$icons['doc_vpk_t64'] = @('Т-64', { param($g) Tank $g 40 $Gnd 330 6 136 36 170 @(); DimH $g 40 370 214 '6540' })
$icons['doc_vpk_t72'] = @('Т-72', { param($g) Tank $g 40 $Gnd 330 6 140 38 170 @(); DimH $g 40 370 214 '6950' })
$icons['doc_vpk_t80'] = @('Т-80', { param($g) Tank $g 40 $Gnd 330 6 136 36 170 @('turbine'); DimH $g 40 370 214 '7010'; Label $g 'ГТД-1000' 46 24 16 })
$icons['doc_vpk_kontakt'] = @('КОНТАКТ-1', { param($g)
    Shape $g @(170, 190, 150, 120, 200, 70, 400, 70, 450, 120, 430, 190) 4.5 30
    foreach ($r in 0..3) { foreach ($c in 0..7) { Rect $g (178 + $c * 32 + ($r % 2) * 10) (84 + $r * 24) 28 20 2.4 55 } }
    Circle $g 300 104 12 3 50
    DimV $g 120 70 190 '250'
})
$icons['doc_vpk_t80u'] = @('Т-80У', { param($g) Tank $g 40 $Gnd 330 6 140 38 172 @('era', 'turbine'); DimH $g 40 370 214 '7012' })

# ---------- Artillery ----------
$icons['doc_vpk_d30'] = @('Д-30', { param($g)
    Shape $g @(170, 170, 250, 120, 280, 128, 196, 178) 4 30
    Line $g 250 140 120 198 4.5; Line $g 260 140 390 198 4.5; Line $g 255 140 255 200 4.5
    Shape $g @(235, 110, 300, 100, 300, 150, 230, 156) 4 40
    Shape $g @(280, 118, 500, 40, 504, 50, 286, 130) 4 40
    Rect $g 496 34 18 22 3 40; Wheel $g 205 180 20; Wheel $g 300 180 20
    Ground $g 60 520 $Gnd
})
$icons['doc_vpk_grad'] = @('БМ-21', { param($g) Truck $g 40 $Gnd 420 'grad'; DimH $g 40 460 214 '7350' })
$icons['doc_vpk_uragan'] = @('9К57', { param($g) Truck $g 30 $Gnd 440 'uragan'; DimH $g 30 470 214 '9630' })
$icons['doc_vpk_smerch'] = @('9К58', { param($g) Truck $g 30 $Gnd 440 'smerch'; DimH $g 30 470 214 '12100' })
$icons['doc_vpk_msta'] = @('2С19', { param($g) Tank $g 50 $Gnd 320 6 170 60 220 @(); DimH $g 50 370 214 '6040' })

# ---------- Air defence and anti-tank ----------
$icons['doc_vpk_zu23'] = @('ЗУ-23-2', { param($g)
    Shape $g @(160, 170, 380, 170, 360, 150, 180, 150) 4 30; Wheel $g 200 176 18; Wheel $g 340 176 18
    Shape $g @(240, 150, 250, 110, 300, 110, 310, 150) 4 40
    Line $g 270 118 470 40 4.5; Line $g 270 132 470 54 4.5; Rect $g 466 34 14 26 3 40
    Shape $g @(250, 110, 255, 92, 300, 92, 300, 110) 3 20
    Ground $g 120 520 $Gnd
})
$icons['doc_vpk_fagot'] = @('9К111', { param($g)
    Line $g 260 120 180 198 4; Line $g 270 120 350 198 4; Line $g 265 120 265 198 4
    Shape $g @(160, 102, 440, 96, 440, 116, 160, 120) 4 40; Rect $g 230 120 50 24 3 30
    Circle $g 440 106 10 3 30; Ground $g 120 500 $Gnd
    $a = Thin 170; $a.DashPattern = [single[]]@(6, 6); $g.DrawLine($a, 450, 106, 570, 100)
})
$icons['doc_vpk_tunguska'] = @('2К22', { param($g)
    Tracks $g 50 $Gnd 380 6 44
    Shape $g @(54, 158, 50, 128, 400, 128, 430, 150, 424, 160) 4 30
    Shape $g @(170, 128, 180, 84, 320, 84, 330, 128) 4 40
    Line $g 320 100 470 92 3.6; Line $g 320 112 470 104 3.6
    Rect $g 186 58 40 26 3 20; Rect $g 290 62 30 22 3 20
    $g.DrawArc((Pn 4), 230, 30, 60, 40, 200, 140); Line $g 260 50 260 84 3
})

# ---------- Command and industry ----------
$icons['doc_vpk_comms'] = @('Р-159', { param($g)
    Rect $g 180 90 160 100 4.5 34; Rect $g 196 104 60 30 2.6 0; foreach ($k in 0..3) { Circle $g (280 + $k * 14) 116 5 2.2 0 }
    Line $g 320 90 380 20 3.5; Line $g 380 20 384 16 3
    Shape $g @(360, 150, 380, 140, 400, 150, 400, 190, 360, 190) 3 20
    $g.DrawBezier((Thin 200), 340, 160, 350, 170, 352, 160, 360, 160)
    DimV $g 140 90 190 '230'
})
$icons['doc_vpk_asu'] = @('МАНЁВР', { param($g)
    $nodes = @(@(300, 40), @(160, 110), @(300, 110), @(440, 110), @(100, 180), @(220, 180), @(380, 180), @(500, 180))
    foreach ($e in @(@(0, 1), @(0, 2), @(0, 3), @(1, 4), @(1, 5), @(2, 5), @(2, 6), @(3, 6), @(3, 7))) { Line $g $nodes[$e[0]][0] $nodes[$e[0]][1] $nodes[$e[1]][0] $nodes[$e[1]][1] 2.4 }
    $k = 0; foreach ($n in $nodes) { Rect $g ($n[0] - 34) ($n[1] - 14) 68 28 3.5 $(if ($k -eq 0) { 70 } else { 30 }); $k++ }
})
$icons['doc_vpk_conversion'] = @('1988', { param($g)
    $cx = 220; $cy = 112; $n = 14
    $pts = New-Object 'Collections.Generic.List[double]'
    for ($k = 0; $k -lt $n * 4; $k++) { $a = 2 * [Math]::PI * $k / ($n * 4); $r = if (($k % 4) -lt 2) { 78 } else { 62 }; $pts.Add($cx + $r * [Math]::Cos($a)); $pts.Add($cy + $r * [Math]::Sin($a)) }
    Shape $g $pts.ToArray() 4 30; Circle $g $cx $cy 26 3.5 0; Cross $g $cx $cy 26
    DimH $g 142 298 204 '156'
    Rect $g 360 70 150 90 4 30; Rect $g 380 86 60 60 2.6 0; Circle $g 410 116 22 2.6 0; Rect $g 455 90 40 10 2.4 0
})

# ---------- Russia ----------
$icons['doc_vpk_ru_peace'] = @('МС', { param($g)
    $g.DrawArc((Pn 4.5), 180, 50, 220, 170, 180, 180); Line $g 170 135 410 135 4.5; Line $g 180 150 400 150 2.6
    Label $g 'МС' 290 84 34 'Center'
    DimH $g 180 400 206 '280'
})
$icons['doc_vpk_ru_contract'] = @('КОНТРАКТ', { param($g)
    Rect $g 160 30 200 170 4 30; foreach ($k in 0..6) { Line $g 180 (60 + $k * 18) (340 - ($k % 3) * 30) (60 + $k * 18) 2.2 }
    $g.DrawBezier((Pn 3.5), 250, 186, 270, 160, 290, 200, 330, 176)
    Rect $g 380 60 120 90 3.5 20; Circle $g 440 105 26 3 0
})
$icons['doc_vpk_ru_an94'] = @('АН-94', { param($g) Rifle $g 60 100 430 'an94'; DimH $g 60 490 185 '943' })
$icons['doc_vpk_ru_t90'] = @('Т-90', { param($g) Tank $g 40 $Gnd 330 6 142 40 172 @('era', 'eyes'); DimH $g 40 370 214 '6860' })
$icons['doc_vpk_ru_tos'] = @('ТОС-1', { param($g)
    Tracks $g 40 $Gnd 340 6
    Shape $g @(46, 156, 42, 132, 300, 132, 380, 148, 374, 160) 4 30
    Shape $g @(130, 132, 150, 70, 380, 26, 400, 60, 190, 132) 4.5 40
    foreach ($k in 1..4) { Line $g (150 + $k * 42) (124 - $k * 9) (150 + $k * 42 + 40) (124 - $k * 9 - 64) 2 }
})

# ---------- Ukraine ----------
$icons['doc_vpk_ua_guard'] = @('НГУ', { param($g)
    $p = New-Object Drawing.Drawing2D.GraphicsPath
    $p.AddLine(220, 30, 380, 30); $p.AddLine(380, 30, 380, 120); $p.AddBezier(380, 120, 380, 170, 330, 196, 300, 206); $p.AddBezier(300, 206, 270, 196, 220, 170, 220, 120); $p.CloseFigure()
    $g.FillPath((New-Object Drawing.SolidBrush (BF 30)), $p); $g.DrawPath((Pn 4.5), $p)
    Line $g 250 60 350 170 5; Line $g 350 60 250 170 5
    Rect $g 238 52 14 20 2.4 30; Rect $g 348 52 14 20 2.4 30
})
$icons['doc_vpk_ua_kharkiv'] = @('КБ МОРОЗОВА', { param($g)
    Shape $g @(60, 196, 60, 110, 110, 80, 110, 110, 160, 80, 160, 110, 210, 80, 210, 196) 4 26
    Rect $g 230 60 40 136 3.5 20
    Circle $g 400 110 70 4 24; Circle $g 400 110 30 2.6 0; Line $g 400 110 560 92 4.5; Cross $g 400 110 70
})
$icons['doc_vpk_ua_t84'] = @('Т-84', { param($g) Tank $g 40 $Gnd 330 6 142 40 172 @('era', 'welded'); DimH $g 40 370 214 '7080' })
$icons['doc_vpk_ua_btr94'] = @('БТР-94', { param($g) APC $g 50 $Gnd 400 'btr94'; DimH $g 50 450 214 '7650' })

# ---------- Belarus ----------
$icons['doc_vpk_by_mzkt'] = @('МЗКТ-7930', { param($g) Truck $g 30 $Gnd 440 'mzkt'; DimH $g 30 470 214 '12000' })
$icons['doc_vpk_by_repair'] = @('РЕМЗАВОД', { param($g)
    Wheel $g 220 112 72; foreach ($k in 0..7) { $a = $k * [Math]::PI / 4; Circle $g (220 + 50 * [Math]::Cos($a)) (112 + 50 * [Math]::Sin($a)) 7 2.4 0 }
    Shape $g @(330, 180, 480, 60, 500, 46, 520, 60, 506, 80, 350, 196) 4 34; Circle $g 500 58 16 3 0
})
$icons['doc_vpk_by_peleng'] = @('ПЕЛЕНГ', { param($g)
    Shape $g @(120, 150, 120, 70, 200, 70, 200, 40, 420, 40, 420, 90, 460, 90, 460, 150) 4 26
    foreach ($x in 160, 260, 340) { $g.DrawEllipse((Pn 3), [float]($x - 10), 50, 20, 80) }
    Shape $g @(410, 96, 450, 96, 450, 136, 410, 136) 3 50; Line $g 410 96 450 136 2.4
    $a = Thin 180; $a.DashPattern = [single[]]@(10, 6); $g.DrawLine($a, 60, 90, 430, 90); $g.DrawLine($a, 430, 116, 430, 200)
})

# ---------- Kazakhstan ----------
$icons['doc_vpk_kz_baikonur'] = @('БАЙКОНУР', { param($g)
    Shape $g @(270, 30, 290, 60, 290, 180, 250, 180, 250, 60) 4 34
    Shape $g @(250, 150, 226, 190, 250, 180) 3 30; Shape $g @(290, 150, 314, 190, 290, 180) 3 30
    Line $g 340 200 340 40 4; foreach ($k in 0..7) { Line $g 340 (60 + $k * 18) 370 (50 + $k * 18) 2.2; Line $g 370 (50 + $k * 18) 370 (68 + $k * 18) 2.2 }
    Line $g 290 80 340 80 2.4; Ground $g 160 460 200
})
$icons['doc_vpk_kz_steppe'] = @('САРЫ-ШАГАН', { param($g)
    Ground $g 40 560 170
    foreach ($r in 20, 40, 60) { $g.DrawEllipse((Pn 3), [float](430 - $r), [float](110 - $r), [float](2 * $r), [float](2 * $r)) }
    Cross $g 430 110 60
    $g.DrawArc((Pn 4), 80, 70, 90, 70, 200, 140); Line $g 125 76 125 168 3.5; Line $g 100 168 150 168 3.5
    $a = Thin 180; $a.DashPattern = [single[]]@(8, 6); $a.CustomEndCap = New-Object Drawing.Drawing2D.AdjustableArrowCap 5, 6; $g.DrawBezier($a, 160, 100, 250, 40, 330, 40, 400, 100)
})

# ---------- National armies ----------
$icons['doc_vpk_nat_army'] = @('1992', { param($g)
    foreach ($cx in 180, 300, 420) {
        Circle $g $cx 60 18 3.5 30
        Shape $g @(($cx - 34), 84, ($cx + 34), 84, ($cx + 30), 140, ($cx + 16), 140, ($cx + 14), 200, ($cx - 14), 200, ($cx - 16), 140, ($cx - 30), 140) 3.5 30
        Line $g ($cx + 38) 80 ($cx + 38) 190 3
    }
    Ground $g 100 500 200
})
$icons['doc_vpk_nat_officers'] = @('ФУРАЖКА', { param($g)
    Shape $g @(160, 120, 180, 70, 300, 50, 440, 70, 460, 120) 4.5 34
    Shape $g @(160, 120, 460, 120, 460, 150, 160, 150) 4 50
    Shape $g @(160, 150, 120, 168, 200, 172, 240, 150) 4 30
    Circle $g 310 134 12 3 60; DimH $g 160 460 200 '560'
})
$icons['doc_vpk_nat_territorial'] = @('ТЕРРОБОРОНА', { param($g)
    Shape $g @(80, 60, 200, 30, 330, 50, 470, 40, 520, 110, 460, 190, 300, 200, 160, 180, 70, 130) 4 24
    foreach ($x in 160, 260, 360, 460) { $g.DrawLine((Dash), [float]$x, 30, [float]$x, 200) }
    foreach ($y in 80, 140) { $g.DrawLine((Dash), 70, [float]$y, 520, [float]$y) }
    foreach ($p in @(@(150, 110), @(300, 90), @(400, 160), @(230, 160))) { Circle $g $p[0] $p[1] 9 3 80 }
})

# ---------- Mountain wars ----------
$icons['doc_vpk_mt_volunteers'] = @('1992', { param($g)
    Shape $g @(40, 200, 160, 70, 240, 140, 320, 50, 470, 200) 3.5 20
    Circle $g 330 100 14 3 30; Shape $g @(312, 118, 350, 118, 346, 160, 316, 160) 3 30; Line $g 322 160 316 196 3; Line $g 340 160 346 196 3
    Line $g 300 140 380 104 4
})
$icons['doc_vpk_mt_war'] = @('2Б14', { param($g)
    Shape $g @(40, 200, 200, 90, 300, 140, 430, 60, 570, 200) 3 16
    Line $g 220 186 330 70 6; Shape $g @(196, 190, 250, 190, 240, 178, 206, 178) 3 40
    Line $g 290 112 250 186 3; Line $g 290 112 320 186 3
    $a = Thin 170; $a.DashPattern = [single[]]@(6, 6); $g.DrawBezier($a, 330, 70, 400, 0, 480, 20, 540, 110)
})

# ---------- The Baltic states ----------
$icons['doc_vpk_bl_defence'] = @('1991', { param($g)
    foreach ($x in 90, 200, 420, 520) { Shape $g @($x, 40, ($x + 40), 120, ($x + 20), 120, ($x + 50), 180, ($x - 50), 180, ($x - 20), 120, ($x - 40), 120) 3.5 24; Line $g $x 180 $x 200 3 }
    Circle $g 310 80 14 3 30; Shape $g @(292, 98, 328, 98, 324, 150, 296, 150) 3 30; Line $g 300 150 296 196 3; Line $g 320 150 324 196 3
    Line $g 280 120 360 86 4
})
$icons['doc_vpk_bl_nato'] = @('STANAG', { param($g)
    $cx = 300; $cy = 112
    Shape $g @($cx, ($cy - 96), ($cx + 18), ($cy - 18), ($cx + 96), $cy, ($cx + 18), ($cy + 18), $cx, ($cy + 96), ($cx - 18), ($cy + 18), ($cx - 96), $cy, ($cx - 18), ($cy - 18)) 4 34
    Circle $g $cx $cy 60 2.6 0; Circle $g $cx $cy 14 3 40
})

foreach ($name in $icons.Keys) {
    if ($Only -and -not ($Only -contains $name)) { continue }
    $bmp = New-Blueprint $icons[$name][0] $icons[$name][1]
    Save-Dds $bmp (Join-Path $out "$name.dds")
}

# ---------- Folder graphics ----------
$tt = Join-Path $Mod 'gfx\interface\techtree'
if (-not (Test-Path $tt)) { New-Item -ItemType Directory -Force $tt | Out-Null }
# The tab: the vanilla industry tab (two frames of 91x61) with its factory replaced by a tank in the same gold.
$tab = Read-Dds (Join-Path $env:HOI4 'gfx\interface\techtree\techtree_industry_tab.dds')
$g = [Drawing.Graphics]::FromImage($tab); $g.SmoothingMode = 'AntiAlias'
foreach ($f in 0, 1) {
    $ox = $f * 91
    # Remove the factory: each gold pixel takes the carbon texture from a clean pixel a few periods to the side.
    $orig = $tab.Clone()
    for ($y = 10; $y -lt 52; $y++) { for ($x = $ox + 20; $x -lt $ox + 72; $x++) {
        $c = $orig.GetPixel($x, $y)
        if (($c.R - $c.B) -lt 30) { continue }
        foreach ($d in -24, -28, -32, -20, 24, 28, 32) {
            $sx = $x + $d
            if ($sx -lt $ox + 9 -or $sx -gt $ox + 82) { continue }
            $s2 = $orig.GetPixel($sx, $y)
            if (($s2.R - $s2.B) -lt 20) { $tab.SetPixel($x, $y, $s2); break }
        }
    } }
    $gold = New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb(255, 214, 160, 58))
    $cx = $ox + 45; $by = 37
    $g.FillPolygon($gold, [Drawing.PointF[]]@((PF ($cx - 15) $by), (PF ($cx - 17) ($by - 6)), (PF ($cx + 14) ($by - 6)), (PF ($cx + 18) ($by - 2)), (PF ($cx + 15) $by)))
    $g.FillEllipse($gold, $cx - 16, $by - 2, 32, 6)
    $g.FillPie($gold, $cx - 9, $by - 14, 16, 16, 180, 180)
    $g.FillRectangle($gold, $cx + 5, $by - 10, 15, 2)
}
$g.Dispose(); Save-Dds $tab (Join-Path $tt 'doc_vpk_tab.dds')
# The grid of the drawing sheet: minor lines every 14 px, major every 70 px, the size of a tech slot.
$tile = New-Object Drawing.Bitmap 140, 140, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [Drawing.Graphics]::FromImage($tile); $g.Clear([Drawing.Color]::FromArgb(255, 13, 38, 29))
for ($k = 0; $k -lt 140; $k += 14) {
    $a = if ($k % 70 -eq 0) { 90 } else { 34 }
    $pen = New-Object Drawing.Pen ([Drawing.Color]::FromArgb($a, 120, 200, 160)), 1
    $g.DrawLine($pen, $k, 0, $k, 139); $g.DrawLine($pen, 0, $k, 139, $k)
}
$g.Dispose(); Save-Dds $tile (Join-Path $tt 'doc_vpk_grid.dds')
# The divider between 1991 and 1992.
$div = New-Object Drawing.Bitmap 1660, 6, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [Drawing.Graphics]::FromImage($div); $g.Clear([Drawing.Color]::Transparent)
$pen = New-Object Drawing.Pen ([Drawing.Color]::FromArgb(220, 196, 242, 210)), 2; $pen.DashPattern = [single[]]@(12, 4, 3, 4)
$g.DrawLine($pen, 0, 3, 1660, 3); $g.Dispose(); Save-Dds $div (Join-Path $tt 'doc_vpk_divider.dds')
if ($Preview) {
    $names = @($icons.Keys | Where-Object { -not $Only -or $Only -contains $_ })
    $cols = 6; $rows = [int][Math]::Ceiling($names.Count / $cols)
    $sheet = New-Object Drawing.Bitmap (160 * $cols), (66 * $rows)
    $g = [Drawing.Graphics]::FromImage($sheet); $g.Clear([Drawing.Color]::FromArgb(255, 40, 40, 40))
    $i = 0
    foreach ($name in $names) { $g.DrawImage((Read-Dds (Join-Path $out "$name.dds")), ($i % $cols) * 160 + 5, [Math]::Floor($i / $cols) * 66 + 4); $i++ }
    $sheet.Save($Preview)
}
