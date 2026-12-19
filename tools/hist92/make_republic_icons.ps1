# Draws the focus icons of Ukraine, Belarus and Kazakhstan in 1992-1993 (DOCREP_*, 92x82) in the style of the
# Russia 1991-1992 icons, and writes their sprites to interface/docrep_republics.gfx.
param([string]$Mod = (Join-Path $PSScriptRoot '..\..\chaos_of_decade'), [string]$Preview)
$out = Join-Path $Mod 'gfx\interface\goals\DOCREP'
if (-not (Test-Path $out)) { New-Item -ItemType Directory -Force $out | Out-Null }

. (Join-Path $PSScriptRoot 'icon_lib.ps1')

$ukrB = C '#2a5db0'; $ukrY = C '#f2c230'; $blrR = C '#c8313e'; $kazB = C '#3fb0d9'; $coal = C '#2b2b2b'
function Flag2($g, [float]$x, [float]$y, [float]$w, [float]$h, $cols, [bool]$pole = $true) {
    $n = $cols.Count
    for ($k = 0; $k -lt $n; $k++) { $g.FillRectangle((B $cols[$k]), $x, $y + $k * $h / $n, $w, $h / $n + 0.5) }
    $g.DrawRectangle((P (C '#555555') 0.8), $x, $y, $w, $h)
    if ($pole) { $g.DrawLine((P $woodD 2.4), $x, $y - 2, $x, $y + $h * 2.6) }
}
function UkrFlag($g, $x, $y, $w, $h, $pole = $true) { Flag2 $g $x $y $w $h @($ukrB, $ukrY) $pole }
function BlrFlag($g, $x, $y, $w, $h, $pole = $true) { Flag2 $g $x $y $w $h @($white, $blrR, $white) $pole }
function KazFlag($g, [float]$x, [float]$y, [float]$w, [float]$h, [bool]$pole = $true) {
    $g.FillRectangle((B $kazB), $x, $y, $w, $h); $g.DrawRectangle((P (C '#555555') 0.8), $x, $y, $w, $h)
    $r = $h * 0.22; $cx = $x + $w * 0.55; $cy = $y + $h * 0.42
    for ($k = 0; $k -lt 12; $k++) { $a = $k * 30 * [Math]::PI / 180; $g.DrawLine((P $ukrY 1), $cx + $r * 1.2 * [Math]::Cos($a), $cy + $r * 1.2 * [Math]::Sin($a), $cx + $r * 1.7 * [Math]::Cos($a), $cy + $r * 1.7 * [Math]::Sin($a)) }
    $g.FillEllipse((B $ukrY), $cx - $r, $cy - $r, 2 * $r, 2 * $r)
    $g.FillRectangle((B $ukrY), $x + 2, $y + 2, 2, $h - 4)
    if ($pole) { $g.DrawLine((P $woodD 2.4), $x, $y - 2, $x, $y + $h * 2.6) }
}
function Missile($g, [float]$x, [float]$y, [float]$h, $band) {
    $g.FillRectangle((B (C '#c9ccc4')), $x - 6, $y + 10, 12, $h - 10); Poly $g $red @(($x - 6), ($y + 10), $x, $y, ($x + 6), ($y + 10))
    Poly $g $steelD @(($x - 6), ($y + $h - 10), ($x - 12), ($y + $h), ($x - 6), ($y + $h)); Poly $g $steelD @(($x + 6), ($y + $h - 10), ($x + 12), ($y + $h), ($x + 6), ($y + $h))
    if ($band) { $g.FillRectangle((B $band[0]), $x - 6, $y + 22, 12, 4); $g.FillRectangle((B $band[1]), $x - 6, $y + 26, 12, 4) }
}
function Ship($g, [float]$y) {
    $g.FillRectangle((B (C '#4f84b0')), 2, $y + 14, 88, 12)
    Poly $g (C '#6d7a80') @(8, $y, 84, $y, 76, ($y + 14), 16, ($y + 14))
    $g.FillRectangle((B (C '#8a979d')), 34, $y - 12, 22, 12); $g.FillRectangle((B (C '#8a979d')), 42, $y - 22, 6, 10)
    $g.DrawLine((P $steelD 2), 22, $y - 2, 30, $y - 8); $g.DrawLine((P $steelD 2), 62, $y - 2, 70, $y - 8)
}
function Box($g) {
    $g.FillRectangle((B $wood), 18, 38, 56, 36); $g.DrawRectangle((P $woodD 2), 18, 38, 56, 36); $g.FillRectangle((B $woodD), 14, 34, 64, 6); $g.FillRectangle((B $black), 34, 35, 24, 3)
}
function Book($g, $col) {
    $g.FillRectangle((B $col), 20, 10, 50, 64); $g.FillRectangle((B (C '#00000040')), 20, 10, 6, 64); $g.DrawRectangle((P (C '#3a2a20') 1.5), 20, 10, 50, 64)
    $g.FillRectangle((B $paper), 70, 13, 4, 58)
}
function Rings($g, $cols) {
    $i = 0; foreach ($c in $cols) { $g.DrawEllipse((P $c 5), 10 + $i * 22, 20 + ($i % 2) * 12, 34, 34); $i++ }
}
function Coin($g, [float]$x, [float]$y, [float]$r, [string]$t) {
    $g.FillEllipse((B $gold), $x - $r, $y - $r, 2 * $r, 2 * $r); $g.DrawEllipse((P $goldD 2), $x - $r, $y - $r, 2 * $r, 2 * $r)
    Text $g $t ($x - $r * 0.62) ($y - $r * 0.55) ($r * 0.95) $goldD 'Arial'
}
function Pine($g, [float]$x, [float]$y, [float]$s) {
    Poly $g (C '#2f5a3a') @(($x), ($y - 30 * $s), ($x + 14 * $s), ($y), ($x - 14 * $s), ($y)); $g.FillRectangle((B $woodD), $x - 2 * $s, $y, 4 * $s, 8 * $s)
}

$icons = [ordered]@{}
# ---------- Ukraine ----------
# The blue-and-yellow flag over the Supreme Rada.
$icons['DOCREP_UKR_root'] = { param($g) Building $g 18 44 56 32; UkrFlag $g 48 4 34 22 }
# A helmet and the oath to the people of Ukraine.
$icons['DOCREP_UKR_oath'] = { param($g) Sheet $g 44 8 38 50 6; Helmet $g 10 34 $green $greenD; UkrFlag $g 14 62 22 8 $false }
# A warship with two flags at the masthead.
$icons['DOCREP_UKR_fleet'] = { param($g) Ship $g 50; UkrFlag $g 14 6 24 14; Tricolour $g 56 6 24 14 }
# A missile with a seal hanging on it: the nuclear inheritance.
$icons['DOCREP_UKR_nukes'] = { param($g) Missile $g 40 4 74 @($ukrB, $ukrY); Seal $g 66 56 11; Star $g 66 56 5 $gold }
# A shield carried by three flags: the guarantees.
$icons['DOCREP_UKR_guarantees'] = { param($g)
    Poly $g (C '#5d6b47') @(46, 20, 76, 28, 72, 56, 46, 78, 20, 56, 16, 28); UkrFlag $g 34 38 24 14 $false
    Tricolour $g 6 4 20 12 $false; Flag2 $g 36 2 20 12 @((C '#b22234'), $white, (C '#b22234'), $white, (C '#b22234')) $false; Flag2 $g 66 4 20 12 @((C '#012169'), (C '#c8102e'), (C '#012169')) $false
}
# Coupon sheets instead of rubles.
$icons['DOCREP_UKR_coupons'] = { param($g)
    for ($k = 2; $k -ge 0; $k--) { $g.FillRectangle((B (C '#c7b2d6')), 12 + $k * 4, 18 + $k * 8, 60, 36); $g.DrawRectangle((P (C '#6a5580') 1), 12 + $k * 4, 18 + $k * 8, 60, 36) }
    for ($r = 0; $r -lt 3; $r++) { for ($c = 0; $c -lt 4; $c++) { $g.DrawRectangle((P (C '#6a5580') 1), 14 + $c * 15, 36 + $r * 11, 13, 9) } }
    Text $g 'КУПОН' 22 20 11 (C '#4b3a5c') 'Arial'
}
# The plant director's cabinet: a decree over a factory.
$icons['DOCREP_UKR_kuchma'] = { param($g) Factory $g 8 34; Sheet $g 48 8 34 44 5; Seal $g 70 46 8 }
# A small shop with a new sign.
$icons['DOCREP_UKR_privatization'] = { param($g)
    Poly $g $ukrB @(8, 26, 84, 26, 76, 12, 16, 12); for ($k = 0; $k -lt 4; $k++) { Poly $g $ukrY @((16 + $k * 17), 12, (24 + $k * 17), 12, (22 + $k * 17), 26, (12 + $k * 17), 26) }
    $g.FillRectangle((B $stone), 12, 26, 68, 48); $g.FillRectangle((B (C '#6f93c8')), 18, 34, 26, 22); $g.FillRectangle((B $woodD), 52, 36, 20, 38)
    Tag $g 22 58 'ЧП'
}
# A miner's helmet with a lamp on a heap of coal.
$icons['DOCREP_UKR_strike'] = { param($g)
    Poly $g $coal @(4, 78, 22, 56, 40, 64, 58, 50, 88, 78)
    $g.FillPie((B $ukrY), 22, 14, 48, 44, 180, 180); $g.FillRectangle((B (C '#b8922a')), 18, 34, 56, 6)
    $g.FillEllipse((B $white), 40, 18, 12, 12); $g.DrawEllipse((P (C '#8a7020') 1.5), 40, 18, 12, 12)
}
# Banknotes and a falling price arrow.
$icons['DOCREP_UKR_stabilization'] = { param($g) Banknotes $g 6 44; Arrow $g 58 6 80 34 (C '#2f7a3e') 6; Text $g 'ГРН' 56 46 14 $ink 'Arial' }
# The Crimean mountains over the sea.
$icons['DOCREP_UKR_crimea'] = { param($g) $g.FillRectangle((B (C '#4f84b0')), 2, 62, 88, 16); Mountains $g 64; UkrFlag $g 62 6 22 14 }
# The Commonwealth rings with a blue-and-yellow ribbon.
$icons['DOCREP_UKR_cis'] = { param($g) Rings $g @($triR, $ukrB, (C '#2f7a3e')); $g.FillRectangle((B $ukrB), 30, 70, 32, 4); $g.FillRectangle((B $ukrY), 30, 74, 32, 4) }
# A ring of golden stars around the trident colours.
$icons['DOCREP_UKR_europe'] = { param($g)
    $g.FillEllipse((B (C '#1f3f8a')), 14, 6, 64, 64)
    for ($k = 0; $k -lt 12; $k++) { $a = $k * 30 * [Math]::PI / 180; Star $g (46 + 24 * [Math]::Cos($a)) (38 + 24 * [Math]::Sin($a)) 4 $ukrY }
    UkrFlag $g 34 30 24 14 $false
}
# A ballot box with the blue-and-yellow ballot.
$icons['DOCREP_UKR_elections'] = { param($g)
    $st = $g.Save(); $g.TranslateTransform(46, 18); $g.RotateTransform(-8); $g.FillRectangle((B $paper), -12, -14, 24, 30); $g.FillRectangle((B $ukrB), -12, -14, 24, 6); $g.FillRectangle((B $ukrY), -12, -8, 24, 6); $g.DrawRectangle((P $paperD 1), -12, -14, 24, 30); $g.Restore($st)
    Box $g; Text $g '1994' 30 50 13 $paper 'Arial'
}
# A road to the horizon under the sun.
$icons['DOCREP_UKR_way'] = { param($g)
    $g.FillRectangle((B $ukrY), 2, 44, 88, 34); $g.FillEllipse((B (C '#f6d36a')), 34, 12, 24, 24); $g.FillRectangle((B $ukrB), 2, 4, 88, 0.1)
    Poly $g (C '#6d6a62') @(40, 44, 52, 44, 80, 78, 12, 78); for ($k = 0; $k -lt 4; $k++) { $g.FillRectangle((B $white), 45, 48 + $k * 8, 2, 4) }
    UkrFlag $g 70 18 16 10
}

# ---------- Belarus ----------
# The white-red-white flag over the government house in Minsk.
$icons['DOCREP_BLR_root'] = { param($g) Building $g 14 42 60 34; BlrFlag $g 50 4 32 21 }
# A crossed-out atom: a neutral and nuclear-free country.
$icons['DOCREP_BLR_neutral'] = { param($g)
    foreach ($a in 0, 60, 120) { $st = $g.Save(); $g.TranslateTransform(46, 40); $g.RotateTransform($a); $g.DrawEllipse((P $steelD 3), -30, -11, 60, 22); $g.Restore($st) }
    $g.FillEllipse((B $red), 41, 35, 10, 10); $g.DrawEllipse((P $blrR 6), 12, 6, 68, 68); $g.DrawLine((P $blrR 6), 22, 16, 70, 64)
}
# A launcher truck carrying a missile east.
$icons['DOCREP_BLR_missiles'] = { param($g)
    $g.FillRectangle((B $green), 8, 44, 72, 16); $g.FillRectangle((B $greenD), 64, 34, 18, 14)
    foreach ($x in 14, 28, 42, 56, 70) { $g.FillEllipse((B $black), $x, 56, 12, 12) }
    $g.FillRectangle((B (C '#c9ccc4')), 10, 34, 54, 9); Poly $g $red @(64, 34, 70, 38.5, 64, 43)
    Arrow $g 20 18 74 18 $steelD 4
}
# A helmet with the white-red-white band.
$icons['DOCREP_BLR_army'] = { param($g) Helmet $g 18 24 $green $greenD; BlrFlag $g 26 58 40 12 $false }
# A banknote with a hare: the "zaichik".
$icons['DOCREP_BLR_zaichik'] = { param($g)
    $g.FillRectangle((B (C '#d9cfa4')), 8, 18, 76, 44); $g.DrawRectangle((P (C '#8d7a4a') 1.5), 8, 18, 76, 44)
    $g.FillEllipse((B (C '#8a7a66')), 40, 36, 26, 18); $g.FillEllipse((B (C '#8a7a66')), 58, 30, 12, 12)
    $g.FillEllipse((B (C '#8a7a66')), 60, 16, 5, 18); $g.FillEllipse((B (C '#8a7a66')), 66, 17, 5, 17)
    Text $g '1 РУБ' 12 22 10 $ink 'Arial'
}
# The government of the directors: a factory and a white-red-white ribbon.
$icons['DOCREP_BLR_kebich'] = { param($g) Factory $g 10 30; Gear $g 68 54 12 $steel; BlrFlag $g 12 70 40 8 $false }
# Two coins joined by arrows: one ruble zone with Russia.
$icons['DOCREP_BLR_ruble_union'] = { param($g) Coin $g 26 40 18 'BY'; Coin $g 66 40 18 'RU'; Arrow $g 38 18 56 18 $steelD 3; Arrow $g 56 64 38 64 $steelD 3 }
# A shield with a star: the collective security treaty.
$icons['DOCREP_BLR_tashkent'] = { param($g) Poly $g (C '#5d6b47') @(46, 4, 80, 14, 76, 46, 46, 78, 16, 46, 12, 14); Star $g 46 34 12 $gold; BlrFlag $g 30 54 32 10 $false }
# Pines and a wooden cross: the memory of Kurapaty.
$icons['DOCREP_BLR_kurapaty'] = { param($g) Pine $g 18 66 1.1; Pine $g 74 66 1.1; Pine $g 30 52 0.8; $g.FillRectangle((B $wood), 43, 14, 7, 62); $g.FillRectangle((B $wood), 32, 26, 29, 7); $g.FillRectangle((B (C '#6e7a58')), 2, 74, 88, 4) }
# An open book with the letter Ў.
$icons['DOCREP_BLR_language'] = { param($g)
    Poly $g $paper @(6, 20, 46, 26, 46, 72, 6, 66); Poly $g (C '#d8cfb4') @(86, 20, 46, 26, 46, 72, 86, 66); $g.DrawLine((P $paperD 2), 46, 26, 46, 72)
    Text $g 'Ўў' 12 30 20 $blrR; for ($k = 0; $k -lt 4; $k++) { $g.DrawLine((P (C '#7d735c') 1), 52, 34 + $k * 8, 80, 32 + $k * 8) }
}
# A magnifying glass over the files: the anti-corruption commission.
$icons['DOCREP_BLR_commission'] = { param($g) Sheet $g 8 10 46 60 -6; Sheet $g 22 14 46 60 4; $g.DrawEllipse((P $steelD 5), 44, 24, 30, 30); $g.FillEllipse((B (C '#bfd8e880')), 46, 26, 26, 26); $g.DrawLine((P $woodD 7), 70, 50, 86, 70) }
# The constitution with the white-red-white ribbon.
$icons['DOCREP_BLR_constitution'] = { param($g) Book $g (C '#8a2b22'); $g.FillRectangle((B $white), 20, 56, 50, 4); $g.FillRectangle((B $blrR), 20, 60, 50, 4); $g.FillRectangle((B $white), 20, 64, 50, 4); Text $g '1994' 28 22 13 $gold 'Arial' }

# ---------- Kazakhstan ----------
# The sky-blue flag with the sun over the steppe.
$icons['DOCREP_KAZ_root'] = { param($g) $g.FillRectangle((B (C '#c9b27a')), 2, 66, 88, 12); KazFlag $g 22 6 52 32 }
# A missile in the steppe with a seal: the fourth arsenal.
$icons['DOCREP_KAZ_arsenal'] = { param($g) $g.FillRectangle((B (C '#c9b27a')), 2, 70, 88, 8); Missile $g 34 4 68 @($kazB, $kazB); Seal $g 66 50 11; Star $g 66 50 5 $gold }
# A rocket on its pad under the gantry.
$icons['DOCREP_KAZ_baikonur'] = { param($g)
    $g.FillRectangle((B $stoneD), 8, 70, 76, 8); $g.DrawRectangle((P $red 3), 58, 8, 12, 62); for ($k = 0; $k -lt 6; $k++) { $g.DrawLine((P $red 1.5), 58, 10 + $k * 10, 70, 20 + $k * 10) }
    $g.FillRectangle((B $white), 32, 16, 16, 54); Poly $g $white @(32, 16, 40, 2, 48, 16); Poly $g (C '#c9ccc4') @(32, 56, 24, 70, 32, 70); Poly $g (C '#c9ccc4') @(48, 56, 56, 70, 48, 70)
    $g.FillRectangle((B $kazB), 32, 36, 16, 5)
}
# A helmet with the sky-blue band.
$icons['DOCREP_KAZ_army'] = { param($g) Helmet $g 18 24 $green $greenD; KazFlag $g 30 56 32 18 $false }
# The constitution with a golden sun.
$icons['DOCREP_KAZ_constitution'] = { param($g) Book $g (C '#2f6f8f'); $g.FillEllipse((B $ukrY), 33, 22, 24, 24); for ($k = 0; $k -lt 12; $k++) { $a = $k * 30 * [Math]::PI / 180; $g.DrawLine((P $ukrY 1.5), 45 + 15 * [Math]::Cos($a), 34 + 15 * [Math]::Sin($a), 45 + 21 * [Math]::Cos($a), 34 + 21 * [Math]::Sin($a)) }; Text $g '1993' 29 54 12 $gold 'Arial' }
# A pump jack over the Caspian oil.
$icons['DOCREP_KAZ_tengiz'] = { param($g)
    $g.FillRectangle((B (C '#c9b27a')), 2, 66, 88, 12); $g.FillEllipse((B $coal), 60, 60, 24, 10)
    Poly $g $steelD @(30, 66, 40, 30, 50, 66); $g.DrawLine((P $steelD 5), 10, 34, 74, 22); Poly $g $steelD @(70, 14, 82, 20, 76, 34, 66, 28)
    $g.DrawLine((P $steelD 3), 12, 34, 12, 62); $g.FillEllipse((B $kazB), 34, 22, 12, 12)
}
# Golden coins of the tenge.
$icons['DOCREP_KAZ_tenge'] = { param($g) Coin $g 30 50 20 'ТГ'; Coin $g 58 36 22 'ТГ'; KazFlag $g 8 6 26 16 $false }
# Scales holding the partners in balance.
$icons['DOCREP_KAZ_balance'] = { param($g)
    $g.FillRectangle((B $goldD), 44, 16, 4, 56); $g.FillRectangle((B $goldD), 30, 70, 32, 6); $g.DrawLine((P $goldD 3), 12, 24, 80, 24)
    foreach ($x in 12, 80) { $g.DrawLine((P $goldD 1.5), $x, 24, $x - 10, 48); $g.DrawLine((P $goldD 1.5), $x, 24, $x + 10, 48); $g.FillPie((B $gold), $x - 14, 38, 28, 20, 0, 180) }
    Tricolour $g 4 52 16 10 $false; Flag2 $g 72 52 16 10 @((C '#2f5fa8'), $white, (C '#b22234')) $false
}
# Linked rings over the steppe: the Eurasian union.
$icons['DOCREP_KAZ_eurasian'] = { param($g) $g.FillRectangle((B (C '#c9b27a')), 2, 66, 88, 12); Rings $g @($kazB, $triR, $blrR) }
# A yurt and a crane over the new capital on the Ishim.
$icons['DOCREP_KAZ_akmola'] = { param($g)
    $g.FillRectangle((B (C '#4f84b0')), 2, 70, 88, 8)
    $g.FillPie((B $white), 8, 36, 40, 36, 180, 180); $g.FillRectangle((B $white), 8, 52, 40, 18); $g.DrawRectangle((P $stoneD 1), 8, 52, 40, 18); $g.FillRectangle((B (C '#b25a2c')), 24, 58, 8, 12)
    $g.DrawLine((P $ukrY 3), 66, 70, 66, 10); $g.DrawLine((P $ukrY 3), 50, 14, 88, 14); $g.DrawLine((P $steelD 1), 84, 14, 84, 34); $g.FillRectangle((B $steelD), 80, 34, 8, 6)
}
# A rostrum under the sun: a strong presidency.
$icons['DOCREP_KAZ_strategy'] = { param($g) KazFlag $g 16 6 60 34 $false; $g.FillRectangle((B $wood), 28, 48, 36, 26); $g.FillRectangle((B $woodD), 24, 44, 44, 6); $g.FillEllipse((B $gold), 40, 54, 12, 12) }

$gfx = "spriteTypes = {`n"
foreach ($name in $icons.Keys) {
    $bmp = New-Icon $icons[$name]
    Save-Dds $bmp (Join-Path $out "$name.dds")
    $gfx += "    spriteType = { name = `"GFX_goal_$name`" texturefile = `"gfx/interface/goals/DOCREP/$name.dds`" }`n"
    $gfx += "    spriteType = { name = `"GFX_goal_$($name)_shine`" texturefile = `"gfx/interface/goals/DOCREP/$name.dds`" }`n"
}
$gfx += "}`n"
[IO.File]::WriteAllText((Join-Path $Mod 'interface\docrep_republics.gfx'), $gfx, (New-Object Text.UTF8Encoding $false))

if ($Preview) {
    $n = $icons.Count; $cols = 8; $rows = [int][Math]::Ceiling($n / $cols)
    $sheet = New-Object Drawing.Bitmap (150 * $cols), (140 * $rows)
    $g = [Drawing.Graphics]::FromImage($sheet); $g.Clear((C '#5a5048'))
    $f = New-Object Drawing.Font 'Arial', 8
    $i = 0
    foreach ($name in $icons.Keys) {
        $x = ($i % $cols) * 150; $y = [Math]::Floor($i / $cols) * 140
        $g.DrawImage((Read-Dds (Join-Path $out "$name.dds")), $x + 20, $y + 8, 110, 98); $g.DrawString($name.Replace('DOCREP_', ''), $f, [Drawing.Brushes]::White, $x + 4, $y + 112); $i++
    }
    $sheet.Save($Preview)
}
