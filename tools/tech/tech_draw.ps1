# More drawings for the modern technology tree (tools/tech/make_techtree.ps1): jets, bombers, ships, submarines,
# drones, radars, computers, factories, rigs and plants. Uses tools/vpk/blueprint_lib.ps1 and tools/arsenal/arsenal_draw.ps1.

# A jet in side view. Kinds: fighter (delta or swept wing, one fin), twin (two fins, F-15/Su-27 style), stealth (faceted).
function Jet($g, [double]$x, [double]$y, [double]$len, [string]$kind = 'fighter') {
    $u = $len / 100.0
    if ($kind -eq 'stealth') {
        Shape $g @(($x), ($y), ($x + 18 * $u), ($y - 7 * $u), ($x + 70 * $u), ($y - 9 * $u), ($x + 100 * $u), ($y - 2 * $u), ($x + 100 * $u), ($y + 3 * $u), ($x + 18 * $u), ($y + 6 * $u)) 4 40
        Shape $g @(($x + 6 * $u), ($y - 5 * $u), ($x + 2 * $u), ($y - 22 * $u), ($x + 14 * $u), ($y - 22 * $u), ($x + 24 * $u), ($y - 7 * $u)) 3 30
        Shape $g @(($x + 30 * $u), ($y + 2 * $u), ($x + 52 * $u), ($y + 16 * $u), ($x + 66 * $u), ($y + 16 * $u), ($x + 62 * $u), ($y + 2 * $u)) 3 30
        Shape $g @(($x + 72 * $u), ($y - 8 * $u), ($x + 78 * $u), ($y - 13 * $u), ($x + 88 * $u), ($y - 12 * $u), ($x + 92 * $u), ($y - 5 * $u)) 2.4 60
        return
    }
    Shape $g @(($x), ($y - 2 * $u), ($x + 10 * $u), ($y - 6 * $u), ($x + 74 * $u), ($y - 6 * $u), ($x + 88 * $u), ($y - 3 * $u), ($x + 100 * $u), ($y), ($x + 88 * $u), ($y + 3 * $u), ($x + 10 * $u), ($y + 5 * $u)) 4 40
    Shape $g @(($x + 72 * $u), ($y - 6 * $u), ($x + 76 * $u), ($y - 11 * $u), ($x + 86 * $u), ($y - 10 * $u), ($x + 89 * $u), ($y - 4 * $u)) 2.4 60
    Shape $g @(($x + 4 * $u), ($y - 6 * $u), ($x - 2 * $u), ($y - 26 * $u), ($x + 8 * $u), ($y - 26 * $u), ($x + 22 * $u), ($y - 6 * $u)) 3 30
    if ($kind -eq 'twin') { Shape $g @(($x + 14 * $u), ($y - 6 * $u), ($x + 10 * $u), ($y - 22 * $u), ($x + 18 * $u), ($y - 22 * $u), ($x + 30 * $u), ($y - 6 * $u)) 2.6 20 }
    Shape $g @(($x + 26 * $u), ($y + 3 * $u), ($x + 52 * $u), ($y + 18 * $u), ($x + 64 * $u), ($y + 18 * $u), ($x + 60 * $u), ($y + 3 * $u)) 3 30
    Shape $g @(($x + 2 * $u), ($y + 3 * $u), ($x + 8 * $u), ($y + 12 * $u), ($x + 16 * $u), ($y + 12 * $u), ($x + 16 * $u), ($y + 4 * $u)) 2.6 30
    Rect $g ($x - 4 * $u) ($y - 3 * $u) (4 * $u) (6 * $u) 2.4 60
}
# A heavy aircraft: kinds bomber (swept wings, four engines), swing (variable sweep, Tu-160/B-1), flying (flying wing), tanker, awacs.
function Heavy($g, [double]$x, [double]$y, [double]$len, [string]$kind = 'bomber') {
    $u = $len / 100.0
    if ($kind -eq 'flying') {
        Shape $g @(($x), ($y + 6 * $u), ($x + 30 * $u), ($y - 4 * $u), ($x + 50 * $u), ($y - 8 * $u), ($x + 70 * $u), ($y - 4 * $u), ($x + 100 * $u), ($y + 6 * $u), ($x + 88 * $u), ($y + 10 * $u), ($x + 76 * $u), ($y + 6 * $u), ($x + 62 * $u), ($y + 10 * $u), ($x + 50 * $u), ($y + 6 * $u), ($x + 38 * $u), ($y + 10 * $u), ($x + 24 * $u), ($y + 6 * $u), ($x + 12 * $u), ($y + 10 * $u)) 4 40
        return
    }
    Shape $g @(($x), ($y), ($x + 8 * $u), ($y - 5 * $u), ($x + 90 * $u), ($y - 5 * $u), ($x + 100 * $u), ($y), ($x + 90 * $u), ($y + 5 * $u), ($x + 8 * $u), ($y + 5 * $u)) 4 40
    Shape $g @(($x + 4 * $u), ($y - 4 * $u), ($x - 2 * $u), ($y - 22 * $u), ($x + 8 * $u), ($y - 22 * $u), ($x + 18 * $u), ($y - 5 * $u)) 3 30
    if ($kind -eq 'swing') { Shape $g @(($x + 40 * $u), ($y + 4 * $u), ($x + 66 * $u), ($y + 20 * $u), ($x + 74 * $u), ($y + 20 * $u), ($x + 62 * $u), ($y + 4 * $u)) 3 30; Circle $g ($x + 60 * $u) ($y + 3 * $u) (2 * $u) 2.4 40 }
    else { Shape $g @(($x + 36 * $u), ($y + 4 * $u), ($x + 54 * $u), ($y + 24 * $u), ($x + 64 * $u), ($y + 24 * $u), ($x + 58 * $u), ($y + 4 * $u)) 3 30; foreach ($k in 0..1) { Rect $g ($x + (44 + $k * 7) * $u) ($y + (10 + $k * 7) * $u) (8 * $u) (3 * $u) 2.2 50 } }
    if ($kind -eq 'awacs') { Shape $g @(($x + 34 * $u), ($y - 14 * $u), ($x + 60 * $u), ($y - 14 * $u), ($x + 62 * $u), ($y - 10 * $u), ($x + 32 * $u), ($y - 10 * $u)) 3 60; Line $g ($x + 42 * $u) ($y - 10 * $u) ($x + 42 * $u) ($y - 5 * $u) 2.4; Line $g ($x + 52 * $u) ($y - 10 * $u) ($x + 52 * $u) ($y - 5 * $u) 2.4 }
    if ($kind -eq 'tanker') { $a = Thin 180; $a.DashPattern = [single[]]@(6, 4); $g.DrawLine($a, [float]($x + 4 * $u), [float]($y + 4 * $u), [float]($x - 20 * $u), [float]($y + 24 * $u)) }
}
# A warship in side view. Kinds: dd (destroyer/frigate), cg (missile cruiser), cv (carrier), lhd (dock), ssn (submarine), ssbn (missile submarine), mcm (minesweeper).
function Ship($g, [double]$x, [double]$wy, [double]$len, [string]$kind = 'dd') {
    $u = $len / 100.0
    for ($xx = $x - 20; $xx -lt $x + $len + 20; $xx += 36) { $g.DrawArc((Thin 160), [float]$xx, [float]($wy - 4), 36, 12, 0, 180) }
    if ($kind -in 'ssn', 'ssbn') {
        $p = New-Object Drawing.Drawing2D.GraphicsPath
        $p.AddArc([float]$x, [float]($wy - 14 * $u), [float](16 * $u), [float](20 * $u), 90, 180); $p.AddLine([float]($x + 8 * $u), [float]($wy - 14 * $u), [float]($x + 88 * $u), [float]($wy - 12 * $u)); $p.AddLine([float]($x + 88 * $u), [float]($wy - 12 * $u), [float]($x + 100 * $u), [float]($wy - 4 * $u)); $p.AddLine([float]($x + 100 * $u), [float]($wy - 4 * $u), [float]($x + 88 * $u), [float]($wy + 6 * $u)); $p.CloseFigure()
        $g.FillPath((New-Object Drawing.SolidBrush (BF 34)), $p); $g.DrawPath((Pn 4), $p)
        Shape $g @(($x + 26 * $u), ($wy - 14 * $u), ($x + 30 * $u), ($wy - 28 * $u), ($x + 42 * $u), ($wy - 28 * $u), ($x + 44 * $u), ($wy - 14 * $u)) 3.5 40
        Shape $g @(($x + 94 * $u), ($wy - 8 * $u), ($x + 98 * $u), ($wy - 18 * $u), ($x + 100 * $u), ($wy - 8 * $u)) 2.4 40
        if ($kind -eq 'ssbn') { foreach ($k in 0..5) { Rect $g ($x + (48 + $k * 6) * $u) ($wy - 18 * $u) (4 * $u) (4 * $u) 2 60 } }
        return
    }
    $deck = $wy - 12 * $u
    if ($kind -in 'cv', 'lhd') {
        Shape $g @(($x), ($wy - 6 * $u), ($x + 6 * $u), ($wy + 4 * $u), ($x + 92 * $u), ($wy + 4 * $u), ($x + 100 * $u), ($wy - 6 * $u)) 4 34
        Shape $g @(($x - 4 * $u), ($wy - 6 * $u), ($x + 104 * $u), ($wy - 6 * $u), ($x + 104 * $u), ($wy - 10 * $u), ($x - 4 * $u), ($wy - 10 * $u)) 3.5 50
        Shape $g @(($x + 60 * $u), ($wy - 10 * $u), ($x + 62 * $u), ($wy - 24 * $u), ($x + 74 * $u), ($wy - 24 * $u), ($x + 76 * $u), ($wy - 10 * $u)) 3.5 40
        Line $g ($x + 68 * $u) ($wy - 24 * $u) ($x + 68 * $u) ($wy - 34 * $u) 2.6
        if ($kind -eq 'cv') { Jet $g ($x + 14 * $u) ($wy - 16 * $u) (18 * $u) 'fighter'; Jet $g ($x + 36 * $u) ($wy - 16 * $u) (18 * $u) 'fighter' }
        else { Rect $g ($x + 84 * $u) ($wy - 4 * $u) (14 * $u) (6 * $u) 2.4 0 }
        return
    }
    Shape $g @(($x), ($deck), ($x + 6 * $u), ($wy + 4 * $u), ($x + 90 * $u), ($wy + 4 * $u), ($x + 100 * $u), ($deck - 4 * $u), ($x + 96 * $u), ($deck)) 4 34
    $mid = if ($kind -eq 'mcm') { 0.45 } else { 0.42 }
    Shape $g @(($x + 28 * $u), ($deck), ($x + 30 * $u), ($deck - 12 * $u), ($x + 60 * $u), ($deck - 12 * $u), ($x + 64 * $u), ($deck)) 3.5 40
    Shape $g @(($x + 40 * $u), ($deck - 12 * $u), ($x + 42 * $u), ($deck - 22 * $u), ($x + 52 * $u), ($deck - 22 * $u), ($x + 54 * $u), ($deck - 12 * $u)) 3 30
    Line $g ($x + 47 * $u) ($deck - 22 * $u) ($x + 47 * $u) ($deck - 34 * $u) 2.6; Line $g ($x + 43 * $u) ($deck - 30 * $u) ($x + 51 * $u) ($deck - 30 * $u) 2.2
    if ($kind -eq 'mcm') { Line $g ($x + 6 * $u) ($deck) ($x - 10 * $u) ($wy + 14 * $u) 2.2; return }
    Rect $g ($x + 76 * $u) ($deck - 5 * $u) (8 * $u) (5 * $u) 2.6 40; Line $g ($x + 84 * $u) ($deck - 3 * $u) ($x + 94 * $u) ($deck - 4 * $u) 2.6
    if ($kind -eq 'cg') { foreach ($k in 0..3) { Rect $g ($x + (12 + $k * 4) * $u) ($deck - 4 * $u) (3 * $u) (4 * $u) 2 60 }; Rect $g ($x + 66 * $u) ($deck - 8 * $u) (8 * $u) (8 * $u) 2.6 50 }
    if ($kind -eq 'aegis') { Shape $g @(($x + 44 * $u), ($deck - 14 * $u), ($x + 52 * $u), ($deck - 14 * $u), ($x + 52 * $u), ($deck - 20 * $u), ($x + 44 * $u), ($deck - 20 * $u)) 2.4 70; foreach ($k in 0..2) { Rect $g ($x + (16 + $k * 4) * $u) ($deck - 3 * $u) (3 * $u) (3 * $u) 2 60 } }
}
# A drone: kinds recon (straight wing, pusher prop), male (long wings, V-tail), loiter (small cruciform).
function Drone($g, [double]$x, [double]$y, [double]$len, [string]$kind = 'male') {
    $u = $len / 100.0
    if ($kind -eq 'loiter') {
        Shape $g @(($x), ($y), ($x + 80 * $u), ($y - 4 * $u), ($x + 100 * $u), ($y), ($x + 80 * $u), ($y + 4 * $u)) 4 40
        Shape $g @(($x + 40 * $u), ($y), ($x + 48 * $u), ($y - 24 * $u), ($x + 54 * $u), ($y - 24 * $u), ($x + 54 * $u), ($y)) 3 30; Shape $g @(($x + 40 * $u), ($y), ($x + 48 * $u), ($y + 24 * $u), ($x + 54 * $u), ($y + 24 * $u), ($x + 54 * $u), ($y)) 3 30
        Shape $g @(($x + 4 * $u), ($y), ($x + 8 * $u), ($y - 12 * $u), ($x + 12 * $u), ($y - 12 * $u), ($x + 14 * $u), ($y)) 2.4 30
        return
    }
    $wing = if ($kind -eq 'male') { 46 } else { 30 }
    Shape $g @(($x), ($y), ($x + 70 * $u), ($y - 6 * $u), ($x + 96 * $u), ($y - 2 * $u), ($x + 100 * $u), ($y + 2 * $u), ($x + 70 * $u), ($y + 6 * $u)) 4 40
    Shape $g @(($x + 46 * $u), ($y - 3 * $u), ($x + 52 * $u), ($y - $wing * 0.5 * $u), ($x + 58 * $u), ($y - $wing * 0.5 * $u), ($x + 58 * $u), ($y)) 3 30
    Shape $g @(($x + 46 * $u), ($y + 3 * $u), ($x + 52 * $u), ($y + $wing * 0.5 * $u), ($x + 58 * $u), ($y + $wing * 0.5 * $u), ($x + 58 * $u), ($y)) 3 30
    Line $g ($x + 6 * $u) ($y) ($x - 2 * $u) ($y - 12 * $u) 3; Line $g ($x + 6 * $u) ($y) ($x - 2 * $u) ($y + 12 * $u) 3
    Line $g ($x - 4 * $u) ($y - 8 * $u) ($x - 4 * $u) ($y + 8 * $u) 2.6
    if ($kind -eq 'male') { foreach ($s in -1, 1) { Rect $g ($x + 60 * $u) ($y + $s * 12 * $u - 2 * $u) (14 * $u) (4 * $u) 2 50 } }
}
# A radar: kinds dish (rotating dish on a mast), array (flat phased array), oth (over-the-horizon antenna field).
function Radar($g, [double]$cx, [double]$gy, [string]$kind = 'dish') {
    if ($kind -eq 'oth') { foreach ($k in 0..9) { Line $g (100 + $k * 44) $gy (100 + $k * 44) ($gy - 80 - ($k % 3) * 20) 3; Line $g (100 + $k * 44) ($gy - 60) (122 + $k * 44) ($gy - 60) 2 }; Ground $g 60 560 $gy; return }
    Line $g $cx $gy $cx ($gy - 70) 4; Line $g ($cx - 40) $gy $cx ($gy - 40) 3; Line $g ($cx + 40) $gy $cx ($gy - 40) 3
    if ($kind -eq 'array') { Shape $g @(($cx - 60), ($gy - 150), ($cx + 60), ($gy - 130), ($cx + 60), ($gy - 60), ($cx - 60), ($gy - 80)) 4 40; foreach ($k in 1..3) { Line $g ($cx - 60 + $k * 30) ($gy - 150 + $k * 5) ($cx - 60 + $k * 30) ($gy - 80 + $k * 5) 2 } }
    else { $g.DrawArc((Pn 4.5), [float]($cx - 80), [float]($gy - 170), 160, 120, 200, 140); Line $g ($cx - 70) ($gy - 128) ($cx + 70) ($gy - 128) 2.4; Line $g $cx ($gy - 128) $cx ($gy - 70) 3 }
    foreach ($r in 30, 50, 70) { $g.DrawArc((Thin 150), [float]($cx + 60), [float]($gy - 150 - $r / 2), [float]$r, [float]$r, 300, 120) }
    Ground $g ($cx - 120) ($cx + 200) $gy
}
# Computers: kinds mainframe (cabinets with tape reels), pc (monitor and keyboard), net (laptop and network), chip.
function Computer($g, [string]$kind = 'pc') {
    switch ($kind) {
        'mainframe' { foreach ($k in 0..3) { Rect $g (90 + $k * 110) 40 90 150 4 30; Circle $g (115 + $k * 110) 80 16 3 0; Circle $g (155 + $k * 110) 80 16 3 0; foreach ($j in 0..3) { Line $g (100 + $k * 110) (120 + $j * 14) (170 + $k * 110) (120 + $j * 14) 2 } } }
        'pc' { Rect $g 180 30 220 140 4.5 30; Rect $g 196 44 188 110 2.6 0; Rect $g 270 170 40 16 3 30; Shape $g @(150, 200, 430, 200, 420, 186, 160, 186) 3.5 30; foreach ($j in 0..4) { Line $g (210) (60 + $j * 18) (320 - $j * 10) (60 + $j * 18) 2 } }
        'net' { Shape $g @(120, 190, 300, 190, 280, 170, 140, 170) 3.5 30; Rect $g 140 80 140 90 4 30; $n = @(@(400, 60), @(480, 110), @(400, 160), @(520, 50), @(530, 170)); foreach ($e in @(@(0, 1), @(1, 2), @(0, 3), @(1, 4), @(1, 3))) { Line $g $n[$e[0]][0] $n[$e[0]][1] $n[$e[1]][0] $n[$e[1]][1] 2.2 }; foreach ($p in $n) { Circle $g $p[0] $p[1] 10 3 50 }; Line $g 280 120 400 110 2.2 }
        'chip' { Rect $g 220 50 160 130 4.5 40; Rect $g 260 85 80 60 2.6 0; foreach ($k in 0..6) { Line $g (232 + $k * 22) 50 (232 + $k * 22) 30 3; Line $g (232 + $k * 22) 180 (232 + $k * 22) 200 3 }; foreach ($k in 0..4) { Line $g 220 (66 + $k * 24) 200 (66 + $k * 24) 3; Line $g 380 (66 + $k * 24) 400 (66 + $k * 24) 3 } }
    }
}
# Industry: kinds factory (sawtooth roof), robot (arm), rig (offshore platform), pipe, plant (cooling towers and reactor), wind, crane, container.
function Industry($g, [string]$kind = 'factory') {
    switch ($kind) {
        'factory' { Shape $g @(80, 192, 80, 110, 140, 70, 140, 110, 200, 70, 200, 110, 260, 70, 260, 110, 320, 70, 320, 192) 4 26; Rect $g 360 40 30 152 3.5 20; foreach ($k in 0..2) { Rect $g (100 + $k * 70) 140 40 30 2.4 0 }; Ground $g 40 560 192 }
        'robot' { Rect $g 200 170 120 22 3.5 30; Line $g 260 170 260 120 8; Line $g 260 120 360 70 7; Line $g 360 70 430 110 6; Circle $g 260 120 12 3 40; Circle $g 360 70 12 3 40; Shape $g @(430, 110, 450, 100, 460, 120, 440, 128) 3 40; Rect $g 420 150 90 40 3 20; Ground $g 160 560 192 }
        'rig' { for ($xx = 40; $xx -lt 560; $xx += 40) { $g.DrawArc((Thin 160), [float]$xx, 176, 40, 14, 0, 180) }; foreach ($k in 0..3) { Line $g (180 + $k * 60) 200 (200 + $k * 40) 110 4 }; Rect $g 170 90 260 22 4 30; Line $g 340 90 360 20 4; Line $g 380 90 360 20 4; foreach ($k in 1..4) { Line $g (344 + $k * 1) (90 - $k * 16) (376 - $k * 1) (90 - $k * 16) 2 }; Rect $g 200 60 80 30 3 20 }
        'pipe' { Shape $g @(40, 120, 560, 100, 560, 130, 40, 150) 4 30; foreach ($k in 0..5) { Rect $g (80 + $k * 80) (108 - $k * 3) 14 46 2.6 40; Line $g (87 + $k * 80) (154 - $k * 3) (87 + $k * 80) 192 3 }; Ground $g 20 580 192 }
        'plant' { foreach ($cx in 140, 260) { $p = New-Object Drawing.Drawing2D.GraphicsPath; $p.AddBezier([float]($cx - 50), 192, [float]($cx - 30), 130, [float]($cx - 30), 90, [float]($cx - 40), 50); $p.AddLine([float]($cx - 40), 50, [float]($cx + 40), 50); $p.AddBezier([float]($cx + 40), 50, [float]($cx + 30), 90, [float]($cx + 30), 130, [float]($cx + 50), 192); $p.CloseFigure(); $g.FillPath((New-Object Drawing.SolidBrush (BF 26)), $p); $g.DrawPath((Pn 4), $p) }; $g.DrawArc((Pn 4), 360, 80, 120, 120, 180, 180); Rect $g 360 140 120 52 4 30; Ground $g 40 560 192 }
        'wind' { foreach ($cx in 180, 380) { Line $g $cx 192 $cx 70 4; foreach ($a in 0, 120, 240) { $r = [Math]::PI * $a / 180; Line $g $cx 70 ($cx + 70 * [Math]::Sin($r)) (70 - 70 * [Math]::Cos($r)) 3.5 }; Circle $g $cx 70 8 3 50 }; Ground $g 60 540 192 }
        'crane' { Line $g 150 192 150 30 5; Line $g 100 40 460 40 5; Line $g 150 40 110 70 3; Line $g 420 40 420 110 2.4; Rect $g 400 110 40 30 3 30; foreach ($k in 0..2) { Rect $g (220 + $k * 70) (150 - $k * 30) 60 (42 + $k * 30) 3 20 }; Ground $g 60 540 192 }
        'container' { foreach ($k in 0..2) { foreach ($j in 0..1) { Rect $g (120 + $k * 120) (150 - $j * 50) 116 46 3.5 30; foreach ($m in 1..5) { Line $g (120 + $k * 120 + $m * 19) (152 - $j * 50) (120 + $k * 120 + $m * 19) (194 - $j * 50) 1.8 } } }; Ground $g 80 540 196 }
    }
}
# A ballistic missile on a launcher or a missile in flight.
function Missile($g, [double]$x, [double]$y, [double]$len, [double]$angle = 0) {
    $st = $g.Save(); $g.TranslateTransform([float]$x, [float]$y); $g.RotateTransform([float]$angle)
    $u = $len / 100.0
    Shape $g @(0, 0, (14 * $u), (-5 * $u), (90 * $u), (-5 * $u), (100 * $u), 0, (90 * $u), (5 * $u), (14 * $u), (5 * $u)) 4 40
    Shape $g @(0, (-5 * $u), (-6 * $u), (-12 * $u), (8 * $u), (-5 * $u)) 2.4 40; Shape $g @(0, (5 * $u), (-6 * $u), (12 * $u), (8 * $u), (5 * $u)) 2.4 40
    Line $g (40 * $u) (-5 * $u) (40 * $u) (5 * $u) 2
    $g.Restore($st)
}
