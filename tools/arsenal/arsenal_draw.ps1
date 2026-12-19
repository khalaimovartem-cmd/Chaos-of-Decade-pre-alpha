# Drawings for the US arsenal and export arms blueprints. Uses the primitives of tools/vpk/blueprint_lib.ps1
# (dot-source that first). The sheet is 600x232; the ground line is usually at y = 192.

# A Western rifle in side view. Kinds: m14 (wooden stock, long barrel), m16 (carry handle), m16a2, m4 (short, telescopic stock).
function RifleW($g, [double]$x, [double]$y, [double]$s, [string]$kind = 'm16') {
    $u = $s / 100.0
    if ($kind -eq 'm14') {
        Shape $g @($x, ($y - 2 * $u), ($x + 64 * $u), ($y - 4 * $u), ($x + 66 * $u), ($y + 3 * $u), ($x + 34 * $u), ($y + 6 * $u), ($x + 24 * $u), ($y + 12 * $u), ($x), ($y + 12 * $u)) 3.5 30
        Line $g ($x + 40 * $u) ($y - 6 * $u) ($x + 70 * $u) ($y - 6 * $u) 3
        Line $g ($x + 66 * $u) ($y - 1 * $u) ($x + 100 * $u) ($y - 1 * $u) 3.5
        Rect $g ($x + 44 * $u) ($y + 4 * $u) (7 * $u) (12 * $u) 2.6 30
        Rect $g ($x + 98 * $u) ($y - 3 * $u) (4 * $u) (5 * $u) 2.4 40
        return
    }
    $short = $kind -eq 'm4'
    $bx = if ($short) { $x + 14 * $u } else { $x }
    # Stock
    if ($short) { Shape $g @($bx, ($y - 2 * $u), ($bx + 18 * $u), ($y - 2 * $u), ($bx + 18 * $u), ($y + 7 * $u), ($bx), ($y + 10 * $u)) 3 30; Line $g ($bx + 18 * $u) ($y + 1 * $u) ($bx + 26 * $u) ($y + 1 * $u) 3 }
    else { Shape $g @($bx, ($y - 2 * $u), ($bx + 28 * $u), ($y - 1 * $u), ($bx + 28 * $u), ($y + 6 * $u), ($bx + 4 * $u), ($y + 12 * $u), ($bx), ($y + 12 * $u)) 3.5 30 }
    $rx = $bx + 26 * $u
    # Receiver, grip, straight magazine, carry handle
    Shape $g @($rx, ($y - 4 * $u), ($rx + 32 * $u), ($y - 4 * $u), ($rx + 32 * $u), ($y + 5 * $u), ($rx), ($y + 6 * $u)) 4 40
    Shape $g @(($rx + 4 * $u), ($y + 6 * $u), ($rx + 10 * $u), ($y + 6 * $u), ($rx + 7 * $u), ($y + 18 * $u), ($rx + 1 * $u), ($y + 17 * $u)) 3 30
    Shape $g @(($rx + 16 * $u), ($y + 5 * $u), ($rx + 24 * $u), ($y + 5 * $u), ($rx + 26 * $u), ($y + 22 * $u), ($rx + 18 * $u), ($y + 23 * $u)) 3 30
    if ($short) { Rect $g ($rx + 6 * $u) ($y - 9 * $u) (18 * $u) (4 * $u) 2.4 20 }
    else { Shape $g @(($rx + 4 * $u), ($y - 4 * $u), ($rx + 8 * $u), ($y - 12 * $u), ($rx + 26 * $u), ($y - 12 * $u), ($rx + 28 * $u), ($y - 4 * $u)) 3 20 }
    # Handguard, barrel, front sight
    $hl = if ($short) { 20 } else { 28 }
    Shape $g @(($rx + 32 * $u), ($y - 4 * $u), ($rx + (32 + $hl) * $u), ($y - 3 * $u), ($rx + (32 + $hl) * $u), ($y + 4 * $u), ($rx + 32 * $u), ($y + 5 * $u)) 3 30
    if ($kind -ne 'm16') { foreach ($k in 1..3) { Line $g ($rx + (32 + $k * $hl / 4) * $u) ($y - 3 * $u) ($rx + (32 + $k * $hl / 4) * $u) ($y + 4 * $u) 2 } }
    $bl = if ($short) { 16 } else { 24 }
    Line $g ($rx + (32 + $hl) * $u) ($y) ($rx + (32 + $hl + $bl) * $u) ($y) 3.5
    Shape $g @(($rx + (32 + $hl) * $u), ($y - 3 * $u), ($rx + (35 + $hl) * $u), ($y - 11 * $u), ($rx + (38 + $hl) * $u), ($y - 3 * $u)) 2.4 30
}

# A Western main battle tank: flat angular turret. Kinds: m60 (tall turret and cupola), m1 (wedge), t55 handled by Tank.
function TankW($g, [double]$x, [double]$gy, [double]$len, [int]$n, [double]$gun, [string]$kind = 'm1') {
    $deck = $gy - 60
    Shape $g @(($x + 6), ($gy - 34), ($x + 2), ($deck + 4), ($x + 14), ($deck), ($x + $len * 0.86), ($deck), ($x + $len), ($deck + 20), ($x + $len - 8), ($gy - 30))
    Tracks $g $x $gy $len $n
    $tx = $x + $len * 0.4
    if ($kind -eq 'm60') {
        Shape $g @(($tx - 70), $deck, ($tx - 62), ($deck - 34), ($tx - 20), ($deck - 44), ($tx + 40), ($deck - 40), ($tx + 62), ($deck - 18), ($tx + 66), $deck) 4.5 40
        Shape $g @(($tx - 14), ($deck - 43), ($tx - 10), ($deck - 60), ($tx + 22), ($deck - 60), ($tx + 26), ($deck - 41)) 3.5 30
        $gy0 = $deck - 22
    } else {
        Shape $g @(($tx - 84), $deck, ($tx - 84), ($deck - 26), ($tx - 40), ($deck - 36), ($tx + 52), ($deck - 36), ($tx + 82), ($deck - 22), ($tx + 82), $deck) 4.5 40
        Rect $g ($tx - 30) ($deck - 46) 26 10 3 20
        Line $g ($tx - 74) ($deck - 18) ($tx + 70) ($deck - 18) 2.2
        $gy0 = $deck - 20
    }
    $gx = if ($kind -eq 'm60') { $tx + 62 } else { $tx + 82 }
    Shape $g @($gx, ($gy0 - 5), ($gx + $gun), ($gy0 - 3), ($gx + $gun), ($gy0 + 3), $gx, ($gy0 + 5)) 3.5 40
    Rect $g ($gx + $gun * 0.42) ($gy0 - 7) ($gun * 0.1) 14 3 30
    for ($k = 0; $k -lt 4; $k++) { Line $g ($x + 30 + $k * ($len * 0.2)) ($deck + 4) ($x + 30 + $k * ($len * 0.2)) ($gy - 40) 1.8 }
}
# A boxy tracked carrier. Kinds: m113 (plain box), bradley (turret with the TOW box), vulcan (gatling), mlrs (launcher box), aav (amphibious).
function BoxTracked($g, [double]$x, [double]$gy, [double]$len, [int]$n, [string]$kind = 'm113') {
    $top = $gy - 100
    if ($kind -eq 'aav') { $top = $gy - 116 }
    Shape $g @(($x + 4), ($gy - 34), ($x), ($top + 12), ($x + 10), $top, ($x + $len * 0.7), $top, ($x + $len), ($top + 30), ($x + $len - 6), ($gy - 34))
    Tracks $g $x $gy $len $n 40
    switch ($kind) {
        'bradley' {
            $tx = $x + $len * 0.5
            Shape $g @(($tx - 40), $top, ($tx - 34), ($top - 28), ($tx + 30), ($top - 28), ($tx + 40), $top) 4 40
            Line $g ($tx + 34) ($top - 16) ($tx + 130) ($top - 18) 4
            Rect $g ($tx - 64) ($top - 34) 30 18 3 50
        }
        'vulcan' {
            $tx = $x + $len * 0.45
            Shape $g @(($tx - 30), $top, ($tx - 24), ($top - 24), ($tx + 24), ($top - 24), ($tx + 30), $top) 4 40
            foreach ($k in 0..2) { Line $g ($tx + 20) ($top - 18 + $k * 5) ($tx + 120) ($top - 46 + $k * 5) 3 }
            Circle $g ($tx - 8) ($top - 36) 12 3 20
        }
        'mlrs' {
            Shape $g @(($x + 10), ($top - 6), ($x + $len * 0.6), ($top - 74), ($x + $len * 0.62), ($top - 40), ($x + 30), ($top + 6)) 4.5 40
            foreach ($k in 1..3) { Line $g ($x + 10 + $k * 38) ($top - 6 - $k * 16) ($x + 34 + $k * 38) ($top + 2 - $k * 13) 2 }
            Rect $g ($x + $len * 0.72) ($top - 20) 60 20 3 30
        }
        'aav' {
            for ($xx = $x - 40; $xx -lt $x + $len + 40; $xx += 40) { $g.DrawArc((Thin 180), [float]$xx, [float]($gy - 18), 40, 18, 0, 180) }
            Rect $g ($x + $len * 0.7) ($top - 22) 34 22 3 30
        }
        default { Rect $g ($x + $len * 0.18) ($top - 14) 30 14 3 20; Line $g ($x + $len * 0.18 + 30) ($top - 8) ($x + $len * 0.18 + 70) ($top - 8) 2.6 }
    }
}
# A light four-wheeled vehicle (HMMWV): kinds plain, avenger (missile pods), tow.
function Hmmwv($g, [double]$x, [double]$gy, [double]$len, [string]$kind = 'plain') {
    $r = 22
    Shape $g @(($x + 4), ($gy - 30), ($x), ($gy - 64), ($x + $len * 0.18), ($gy - 70), ($x + $len * 0.3), ($gy - 100), ($x + $len * 0.62), ($gy - 100), ($x + $len * 0.7), ($gy - 72), ($x + $len), ($gy - 64), ($x + $len - 4), ($gy - 30))
    Rect $g ($x + $len * 0.34) ($gy - 94) ($len * 0.12) 18 2.4 0; Rect $g ($x + $len * 0.48) ($gy - 94) ($len * 0.12) 18 2.4 0
    Wheel $g ($x + $len * 0.18) ($gy - $r) $r; Wheel $g ($x + $len * 0.8) ($gy - $r) $r
    if ($kind -eq 'avenger') { Rect $g ($x + $len * 0.3) ($gy - 150) ($len * 0.22) 44 4 40; foreach ($k in 0..3) { Circle $g ($x + $len * 0.33 + $k * 22) ($gy - 128) 7 2.4 0 }; Line $g ($x + $len * 0.42) ($gy - 106) ($x + $len * 0.42) ($gy - 100) 3 }
    if ($kind -eq 'tow') { Line $g ($x + $len * 0.46) ($gy - 100) ($x + $len * 0.46) ($gy - 122) 3; Shape $g @(($x + $len * 0.2), ($gy - 128), ($x + $len * 0.8), ($gy - 132), ($x + $len * 0.8), ($gy - 118), ($x + $len * 0.2), ($gy - 116)) 3.5 40 }
}
# A tracked self-propelled howitzer with a big box turret.
function SPHowitzer($g, [double]$x, [double]$gy, [double]$len, [double]$gun) {
    $deck = $gy - 62
    Shape $g @(($x + 6), ($gy - 34), ($x + 2), $deck, ($x + $len), $deck, ($x + $len - 4), ($gy - 34))
    Tracks $g $x $gy $len 7 42
    Shape $g @(($x + $len * 0.08), $deck, ($x + $len * 0.1), ($deck - 58), ($x + $len * 0.62), ($deck - 58), ($x + $len * 0.7), ($deck - 30), ($x + $len * 0.7), $deck) 4.5 40
    $gy0 = $deck - 34
    Shape $g @(($x + $len * 0.7), ($gy0 - 6), ($x + $len * 0.7 + $gun), ($gy0 - 4), ($x + $len * 0.7 + $gun), ($gy0 + 4), ($x + $len * 0.7), ($gy0 + 6)) 3.5 40
    Rect $g ($x + $len * 0.7 + $gun - 14) ($gy0 - 8) 14 16 3 40
    Rect $g ($x + $len * 0.2) ($deck - 72) 28 14 3 20
}
# A towed howitzer with split trails: kinds long (M198, GHN-45) and d30 (three trails).
function TowedGun($g, [double]$x, [double]$gy, [double]$len, [string]$kind = 'long') {
    if ($kind -eq 'd30') {
        Shape $g @(170, 170, 250, 120, 280, 128, 196, 178) 4 30
        Line $g 250 140 120 198 4.5; Line $g 260 140 390 198 4.5; Line $g 255 140 255 200 4.5
        Shape $g @(235, 110, 300, 100, 300, 150, 230, 156) 4 40
        Shape $g @(280, 118, 500, 40, 504, 50, 286, 130) 4 40
        Rect $g 496 34 18 22 3 40; Wheel $g 205 180 20; Wheel $g 300 180 20
        Ground $g 60 520 $gy
        return
    }
    $px = $x + $len * 0.42; $py = $gy - 60
    Line $g $px $py ($x) ($gy - 4) 5; Line $g $px $py ($x + 40) ($gy - 2) 4
    Shape $g @(($px - 40), ($py + 10), ($px - 20), ($py - 28), ($px + 34), ($py - 34), ($px + 40), ($py + 4)) 4 40
    Shape $g @(($px + 10), ($py - 26), ($x + $len), ($py - 96), ($x + $len + 4), ($py - 84), ($px + 20), ($py - 12)) 4 40
    Rect $g ($x + $len - 8) ($py - 104) 20 24 3 40
    Wheel $g ($px - 10) ($gy - 24) 24; Wheel $g ($px + 40) ($gy - 24) 24
    Ground $g ($x - 20) ($x + $len + 40) $gy
}
# A tripod missile launcher: kinds tow (big tube, sight box) and konkurs (thin tube).
function Tripod($g, [double]$cx, [double]$gy, [string]$kind = 'tow') {
    $hy = $gy - 82
    Line $g $cx $hy ($cx - 80) $gy 4; Line $g $cx $hy ($cx + 80) $gy 4; Line $g $cx $hy $cx $gy 4
    if ($kind -eq 'tow') { Shape $g @(($cx - 130), ($hy - 26), ($cx + 170), ($hy - 34), ($cx + 170), ($hy - 6), ($cx - 130), ($hy + 2)) 4.5 40; Rect $g ($cx - 40) ($hy - 4) 60 30 3 30; Rect $g ($cx - 20) ($hy - 56) 50 22 3 20 }
    else { Shape $g @(($cx - 110), ($hy - 18), ($cx + 170), ($hy - 24), ($cx + 170), ($hy - 4), ($cx - 110), ($hy)) 4 40; Rect $g ($cx - 30) ($hy) 50 24 3 30 }
    Ground $g ($cx - 160) ($cx + 220) $gy
}
# A standing soldier; kinds: plain, tube (MANPADS or Javelin on the shoulder), beret.
function Soldier($g, [double]$cx, [double]$gy, [double]$h, [string]$kind = 'plain') {
    $u = $h / 100.0
    Circle $g $cx ($gy - 90 * $u) (9 * $u) 3 30
    Shape $g @(($cx - 14 * $u), ($gy - 78 * $u), ($cx + 14 * $u), ($gy - 78 * $u), ($cx + 12 * $u), ($gy - 40 * $u), ($cx - 12 * $u), ($gy - 40 * $u)) 3 30
    Line $g ($cx - 6 * $u) ($gy - 40 * $u) ($cx - 10 * $u) $gy 3.5; Line $g ($cx + 6 * $u) ($gy - 40 * $u) ($cx + 10 * $u) $gy 3.5
    if ($kind -eq 'tube') { Shape $g @(($cx - 50 * $u), ($gy - 76 * $u), ($cx + 60 * $u), ($gy - 100 * $u), ($cx + 62 * $u), ($gy - 90 * $u), ($cx - 48 * $u), ($gy - 66 * $u)) 3 40 }
    elseif ($kind -eq 'beret') { Shape $g @(($cx - 10 * $u), ($gy - 98 * $u), ($cx + 14 * $u), ($gy - 102 * $u), ($cx + 12 * $u), ($gy - 94 * $u)) 2.4 60 }
    else { Line $g ($cx + 12 * $u) ($gy - 72 * $u) ($cx + 30 * $u) ($gy - 30 * $u) 3 }
}
# A helicopter (UH-60) in side view.
function Helicopter($g, [double]$x, [double]$y, [double]$len) {
    $u = $len / 100.0
    Shape $g @(($x + 30 * $u), ($y + 8 * $u), ($x + 36 * $u), ($y - 8 * $u), ($x + 64 * $u), ($y - 10 * $u), ($x + 72 * $u), ($y + 2 * $u), ($x + 70 * $u), ($y + 14 * $u), ($x + 36 * $u), ($y + 16 * $u)) 4 40
    Shape $g @(($x), ($y - 4 * $u), ($x + 32 * $u), ($y), ($x + 32 * $u), ($y + 6 * $u), ($x + 2 * $u), ($y + 2 * $u)) 3 30
    Shape $g @(($x), ($y - 4 * $u), ($x - 4 * $u), ($y - 14 * $u), ($x + 4 * $u), ($y - 14 * $u), ($x + 6 * $u), ($y - 3 * $u)) 2.6 30
    Line $g ($x + 50 * $u) ($y - 10 * $u) ($x + 50 * $u) ($y - 16 * $u) 3
    Line $g ($x + 6 * $u) ($y - 16 * $u) ($x + 96 * $u) ($y - 16 * $u) 3.5
    Line $g ($x + 40 * $u) ($y + 16 * $u) ($x + 40 * $u) ($y + 22 * $u) 2.4; Line $g ($x + 62 * $u) ($y + 14 * $u) ($x + 62 * $u) ($y + 22 * $u) 2.4
    Line $g ($x + 34 * $u) ($y + 22 * $u) ($x + 70 * $u) ($y + 22 * $u) 2.6
}
# A parachute over a load.
function Parachute($g, [double]$cx, [double]$top, [double]$w) {
    $g.DrawArc((Pn 4.5), [float]($cx - $w / 2), [float]$top, [float]$w, [float]($w / 2), 180, 180); Line $g ($cx - $w / 2) ($top + $w / 4) ($cx + $w / 2) ($top + $w / 4) 2.4
    foreach ($k in 0..6) { $g.DrawLine((Thin 170), [float]($cx - $w / 2 + $k * $w / 6), [float]($top + $w / 4), [float]$cx, [float]($top + $w / 4 + 60)) }
}
# A wide-body aircraft with a radar canoe (JSTARS) or plain.
function Aircraft($g, [double]$x, [double]$y, [double]$len, [string]$kind = 'jstars') {
    $u = $len / 100.0
    Shape $g @(($x), ($y), ($x + 8 * $u), ($y - 6 * $u), ($x + 92 * $u), ($y - 6 * $u), ($x + 100 * $u), ($y), ($x + 92 * $u), ($y + 5 * $u), ($x + 8 * $u), ($y + 5 * $u)) 4 40
    Shape $g @(($x + 40 * $u), ($y), ($x + 62 * $u), ($y + 26 * $u), ($x + 70 * $u), ($y + 26 * $u), ($x + 58 * $u), ($y)) 3.5 30
    Shape $g @(($x + 4 * $u), ($y - 4 * $u), ($x + 1 * $u), ($y - 15 * $u), ($x + 8 * $u), ($y - 15 * $u), ($x + 16 * $u), ($y - 6 * $u)) 3 30
    if ($kind -eq 'jstars') { Shape $g @(($x + 20 * $u), ($y + 5 * $u), ($x + 24 * $u), ($y + 11 * $u), ($x + 44 * $u), ($y + 11 * $u), ($x + 48 * $u), ($y + 5 * $u)) 3 50 }
}
# A satellite with two panels and its orbit.
function Satellite($g, [double]$cx, [double]$cy) {
    $g.DrawEllipse((Hid), [float]($cx - 250), [float]($cy - 60), 500, 120)
    Rect $g ($cx - 22) ($cy - 22) 44 44 4 40
    foreach ($s in -1, 1) { Rect $g ($cx + $s * 30 - 60 * [int]($s -lt 0) - 0) ($cy - 16) 60 32 3 30; foreach ($k in 1..3) { Line $g ($cx + $s * 30 + $s * $k * 15 - 0) ($cy - 16) ($cx + $s * 30 + $s * $k * 15) ($cy + 16) 2 } }
    Line $g $cx ($cy + 22) $cx ($cy + 40) 3; $g.DrawArc((Pn 3), [float]($cx - 14), [float]($cy + 36), 28, 20, 0, 180)
}
# Stacked supply crates with stencils.
function Crates($g, [double]$x, [double]$gy) {
    foreach ($c in @(@(0, 0), @(80, 0), @(160, 0), @(40, 60), @(120, 60))) { Rect $g ($x + $c[0]) ($gy - 60 - $c[1]) 76 56 4 30; Line $g ($x + $c[0]) ($gy - 60 - $c[1]) ($x + $c[0] + 76) ($gy - 4 - $c[1]) 2; Line $g ($x + $c[0] + 76) ($gy - 60 - $c[1]) ($x + $c[0]) ($gy - 4 - $c[1]) 2 }
    Ground $g ($x - 20) ($x + 260) $gy
}
# A missile on an eight-wheeled launcher (Scud) or a box launcher truck (Astros).
function MissileTruck($g, [double]$x, [double]$gy, [double]$len, [string]$kind = 'scud') {
    $r = 18
    $cab = $x + $len * 0.8
    Shape $g @($cab, ($gy - 40), $cab, ($gy - 96), ($x + $len), ($gy - 80), ($x + $len), ($gy - 40)) 4 30
    Shape $g @($x, ($gy - 40), $x, ($gy - 54), ($cab - 4), ($gy - 54), ($cab - 4), ($gy - 40)) 3.5 30
    foreach ($a in 0.1, 0.26, 0.56, 0.72) { Wheel $g ($x + $len * $a) ($gy - $r) $r }
    if ($kind -eq 'scud') {
        Shape $g @(($x - 10), ($gy - 70), ($x + 20), ($gy - 82), ($cab - 30), ($gy - 82), ($cab - 10), ($gy - 74), ($cab - 30), ($gy - 66), ($x + 20), ($gy - 66)) 4.5 40
        Shape $g @(($x - 10), ($gy - 70), ($x - 22), ($gy - 86), ($x + 4), ($gy - 80)) 2.6 40; Shape $g @(($x - 10), ($gy - 70), ($x - 22), ($gy - 54), ($x + 4), ($gy - 60)) 2.6 40
    } else {
        Shape $g @(($x + 6), ($gy - 54), ($x + 14), ($gy - 120), ($cab - 30), ($gy - 132), ($cab - 24), ($gy - 64)) 4.5 40
        foreach ($k in 0..3) { foreach ($m in 0..1) { Circle $g ($x + 50 + $k * 52) ($gy - 112 + $m * 30 - $k * 3) 9 2.4 0 } }
    }
}
# A self-propelled anti-aircraft gun with four barrels and a radar dish (Shilka).
function Shilka($g, [double]$x, [double]$gy, [double]$len) {
    Tracks $g $x $gy $len 6 40
    Shape $g @(($x + 4), ($gy - 34), ($x), ($gy - 70), ($x + $len), ($gy - 70), ($x + $len - 4), ($gy - 34)) 4 30
    $tx = $x + $len * 0.45
    Shape $g @(($tx - 60), ($gy - 70), ($tx - 50), ($gy - 108), ($tx + 50), ($gy - 108), ($tx + 60), ($gy - 70)) 4.5 40
    foreach ($k in 0..3) { Line $g ($tx + 40) ($gy - 96 + ($k % 2) * 8) ($tx + 170) ($gy - 150 + ($k % 2) * 8 + [int]($k / 2) * 14) 3 }
    Line $g ($tx - 30) ($gy - 108) ($tx - 30) ($gy - 124) 3; $g.DrawArc((Pn 4), [float]($tx - 60), [float]($gy - 150), 60, 40, 200, 140)
}
