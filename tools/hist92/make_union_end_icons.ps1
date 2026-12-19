# Draws the focus icons of the Union's last months after the failed coup (DOC130_H_*), in the style of the Russia
# 1991-1992 icons (92x82). They replace the earlier vanilla collages in gfx/interface/DOC130.
param([string]$Mod = (Join-Path $PSScriptRoot '..\..\chaos_of_decade'), [string]$Preview)
$out = Join-Path $Mod 'gfx\interface\DOC130'

. (Join-Path $PSScriptRoot 'icon_lib.ps1')

$sovR = C '#b5281f'; $sovRD = C '#7c1a14'
function SovietFlag($g, [float]$x, [float]$y, [float]$w, [float]$h, [bool]$pole = $true) {
    $g.FillRectangle((B $sovR), $x, $y, $w, $h); $g.DrawRectangle((P $sovRD 0.8), $x, $y, $w, $h)
    Star $g ($x + $w * 0.2) ($y + $h * 0.28) ($h * 0.14) $gold
    if ($pole) { $g.DrawLine((P $woodD 2.4), $x, $y - 2, $x, $y + $h * 2.6) }
}
function Stripes($g, [float]$x, [float]$y, [float]$w, [float]$h, $cols, [bool]$pole = $true) {
    $n = $cols.Count
    for ($k = 0; $k -lt $n; $k++) { $g.FillRectangle((B $cols[$k]), $x, $y + $k * $h / $n, $w, $h / $n + 0.5) }
    $g.DrawRectangle((P (C '#444444') 0.8), $x, $y, $w, $h)
    if ($pole) { $g.DrawLine((P $woodD 2.2), $x, $y - 2, $x, $y + $h * 2.8) }
}
$ukrB = C '#2a5db0'; $ukrY = C '#f2c230'

$icons = [ordered]@{}
# The plane from Crimea lands in Moscow at night.
$icons['DOC130_H_return'] = { param($g)
    $g.FillEllipse((B (C '#e9e2c4')), 62, 6, 18, 18); Star $g 18 12 3 (C "#e9e2c4"); Star $g 34 6 2.5 (C "#e9e2c4")
    $g.FillRectangle((B (C '#4a4f58')), 4, 66, 84, 10); for ($k = 0; $k -lt 6; $k++) { $g.FillRectangle((B $white), 8 + $k * 14, 70, 8, 2) }
    $st = $g.Save(); $g.TranslateTransform(44, 38); $g.RotateTransform(14)
    $g.FillPath((B (C '#d9dde2')), (RR -36 -5 70 11 9)); $g.FillRectangle((B $blue), -30, -1, 58, 2)
    Poly $g (C '#b8bec6') @(-6, 2, 10, 2, -12, 22, -20, 22); Poly $g (C '#b8bec6') @(-6, -3, 8, -3, -10, -16, -16, -16)
    Poly $g (C '#b8bec6') @(-34, -4, -26, -4, -36, -18, -40, -18)
    for ($k = 0; $k -lt 6; $k++) { $g.FillEllipse((B $steelD), -18 + $k * 7, -3, 3, 3) }
    $g.Restore($st)
}
# The rostrum of the Congress of People's Deputies under the Soviet emblem.
$icons['DOC130_H_congress'] = { param($g)
    $g.FillRectangle((B (C '#8a2b22')), 6, 4, 80, 50)
    $g.FillEllipse((B $gold), 34, 8, 24, 24); $g.FillEllipse((B $sovR), 38, 12, 16, 16); Star $g 46 20 5 $gold
    $g.FillRectangle((B $wood), 26, 40, 40, 26); $g.FillRectangle((B $woodD), 22, 36, 48, 6); $g.FillRectangle((B $woodD), 26, 62, 40, 4)
    $g.DrawLine((P $black 1.5), 46, 36, 46, 28); $g.FillEllipse((B $black), 44, 25, 4, 4)
    for ($k = 0; $k -lt 7; $k++) { $g.FillEllipse((B (C '#3a3530')), 4 + $k * 12.5, 68, 10, 10) }
}
# The flags of Estonia, Latvia and Lithuania raised side by side.
$icons['DOC130_H_baltic'] = { param($g)
    Stripes $g 8 10 24 16 @((C '#3a75c4'), $black, $white)
    Stripes $g 36 18 24 16 @((C '#9e3039'), (C '#9e3039'), $white, (C '#9e3039'), (C '#9e3039'))
    Stripes $g 64 26 22 16 @((C '#f3c22b'), (C '#2f7a3e'), (C '#c1272d'))
    $g.FillRectangle((B $stoneD), 2, 72, 88, 6)
}
# The State Council: a round table seen from above, with the papers of the republics.
$icons['DOC130_H_transition'] = { param($g)
    for ($k = 0; $k -lt 10; $k++) { $a = $k * 36 * [Math]::PI / 180; $g.FillEllipse((B $woodD), 40 + 34 * [Math]::Cos($a), 34 + 30 * [Math]::Sin($a), 12, 12) }
    $g.FillEllipse((B (C '#3f6a4c')), 14, 8, 64, 64); $g.DrawEllipse((P (C '#25402e') 2), 14, 8, 64, 64)
    for ($k = 0; $k -lt 10; $k++) { $a = ($k * 36 + 18) * [Math]::PI / 180; $st = $g.Save(); $g.TranslateTransform(46 + 24 * [Math]::Cos($a), 40 + 24 * [Math]::Sin($a)); $g.RotateTransform($k * 36 + 108); $g.FillRectangle((B $paper), -4, -5, 8, 10); $g.Restore($st) }
    Star $g 46 40 8 $gold
}
# Gears joined by a chain: one economy for all the republics.
$icons['DOC130_H_trade'] = { param($g)
    Gear $g 26 30 14 $steel; Gear $g 64 30 14 $steel; Gear $g 45 58 11 (C '#8a9aa1')
    $g.DrawLine((P $goldD 3), 26, 30, 64, 30); $g.DrawLine((P $goldD 3), 26, 30, 45, 58); $g.DrawLine((P $goldD 3), 64, 30, 45, 58)
    foreach ($p in @(@(26, 30), @(64, 30), @(45, 58))) { $g.FillEllipse((B $gold), $p[0] - 4, $p[1] - 4, 8, 8) }
}
# Twelve sovereign states around an empty centre.
$icons['DOC130_H_sovereigns'] = { param($g)
    $g.DrawEllipse((P $goldD 2), 16, 10, 60, 60)
    $cols = @($sovR, $ukrB, (C '#2f7a3e'), $ukrY, (C '#3a75c4'), (C '#c1272d'), (C '#1f9a8a'), $white, (C '#8a2b22'), (C '#2f5fa8'), (C '#5aa0d8'), (C '#d08a2a'))
    for ($k = 0; $k -lt 12; $k++) { $a = $k * 30 * [Math]::PI / 180; $x = 46 + 30 * [Math]::Cos($a); $y = 40 + 30 * [Math]::Sin($a)
        $g.FillEllipse((B $cols[$k]), $x - 6, $y - 6, 12, 12); $g.DrawEllipse((P $ink 1), $x - 6, $y - 6, 12, 12) }
    $g.FillEllipse((B $paper), 34, 28, 24, 24); $g.DrawEllipse((P $paperD 1.5), 34, 28, 24, 24)
}
# The draft treaty with its signature lines still empty.
$icons['DOC130_H_attempt'] = { param($g)
    Sheet $g 16 4 52 72 -3 $false
    Text $g 'ДОГОВОР' 21 11 8.5 $ink 'Arial'
    for ($k = 0; $k -lt 4; $k++) { $g.DrawLine((P (C '#7d735c') 1), 22, 28 + $k * 6, 60, 28 + $k * 6) }
    for ($k = 0; $k -lt 3; $k++) { $g.DrawLine((P $ink 1.2), 22 + $k * 14, 66, 32 + $k * 14, 66) }
    Pen $g 60 74 86 44
}
# The ballot box of the Ukrainian referendum of 1 December 1991.
$icons['DOC130_H_kyiv'] = { param($g)
    $st = $g.Save(); $g.TranslateTransform(46, 16); $g.RotateTransform(-8)
    $g.FillRectangle((B $paper), -12, -12, 24, 30); $g.FillRectangle((B $ukrB), -12, -12, 24, 6); $g.FillRectangle((B $ukrY), -12, -6, 24, 6)
    $g.DrawRectangle((P $paperD 1), -12, -12, 24, 30); $g.DrawRectangle((P $ink 1.5), -6, 4, 6, 6); $g.DrawLine((P $red 2), -5, 7, -3, 10); $g.DrawLine((P $red 2), -3, 10, 2, 2)
    $g.Restore($st)
    $g.FillRectangle((B $wood), 18, 34, 56, 40); $g.DrawRectangle((P $woodD 2), 18, 34, 56, 40); $g.FillRectangle((B $woodD), 14, 30, 64, 6); $g.FillRectangle((B $black), 34, 31, 24, 3)
    $g.FillRectangle((B $ukrB), 30, 48, 32, 7); $g.FillRectangle((B $ukrY), 30, 55, 32, 7)
}
# A puzzle of the Union with the Ukrainian piece pulled out.
$icons['DOC130_H_without_ukraine'] = { param($g)
    foreach ($r in 0, 1) { foreach ($c in 0, 1, 2) { if (-not ($r -eq 1 -and $c -eq 0)) { $g.FillRectangle((B $sovR), 18 + $c * 22, 14 + $r * 22, 21, 21); $g.DrawRectangle((P $sovRD 1.5), 18 + $c * 22, 14 + $r * 22, 21, 21) } } }
    $g.DrawRectangle((P (C '#888888') 1), 18, 36, 21, 21)
    $st = $g.Save(); $g.TranslateTransform(22, 64); $g.RotateTransform(-14)
    $g.FillRectangle((B $ukrB), -11, -11, 22, 11); $g.FillRectangle((B $ukrY), -11, 0, 22, 11); $g.DrawRectangle((P $ink 1.2), -11, -11, 22, 22)
    $g.Restore($st)
    Text $g '?' 66 44 26 $ink
}
# A red star broken into pieces.
$icons['DOC130_H_fragments'] = { param($g)
    $parts = @(@(0, -2, -3), @(72, 3, -2), @(144, 4, 3), @(216, -3, 4), @(288, -5, 0))
    foreach ($p in $parts) {
        $a0 = ($p[0] + 90) * [Math]::PI / 180; $a1 = ($p[0] + 90 - 36) * [Math]::PI / 180; $a2 = ($p[0] + 90 + 36) * [Math]::PI / 180
        $cx = 46 + $p[1] + 6 * [Math]::Cos($a0); $cy = 42 + $p[2] - 6 * [Math]::Sin($a0)
        Poly $g $sovR @($cx, $cy, ($cx + 13 * [Math]::Cos($a1)), ($cy - 13 * [Math]::Sin($a1)), ($cx + 34 * [Math]::Cos($a0)), ($cy - 34 * [Math]::Sin($a0)), ($cx + 13 * [Math]::Cos($a2)), ($cy - 13 * [Math]::Sin($a2)))
        $g.DrawLine((P $sovRD 1), $cx, $cy, ($cx + 34 * [Math]::Cos($a0)), ($cy - 34 * [Math]::Sin($a0)))
    }
    $g.FillEllipse((B $goldD), 43, 39, 6, 6)
}
# The televised address of 25 December: a TV set with the desk and the microphone.
$icons['DOC130_H_resignation'] = { param($g)
    $g.FillPath((B (C '#5a4634')), (RR 8 6 76 58 10)); $g.FillPath((B (C '#2c3a44')), (RR 14 12 54 46 12))
    $g.FillRectangle((B (C '#3c5566')), 18, 16, 46, 38)
    $g.FillEllipse((B (C '#c99d80')), 35, 20, 12, 13); $g.FillPie((B $black), 27, 32, 28, 26, 180, 180); $g.FillRectangle((B $wood), 20, 44, 42, 10)
    $g.FillEllipse((B $steel), 72, 18, 7, 7); $g.FillEllipse((B $steel), 72, 30, 7, 7)
    $g.DrawLine((P $woodD 3), 22, 64, 16, 76); $g.DrawLine((P $woodD 3), 70, 64, 76, 76)
}
# The red flag coming down over the Kremlin and the tricolour going up.
$icons['DOC130_H_end'] = { param($g)
    $g.FillRectangle((B (C '#a43a2c')), 4, 56, 84, 22); for ($k = 0; $k -lt 14; $k++) { $g.FillRectangle((B (C '#a43a2c')), 4 + $k * 6, 52, 4, 5) }
    Poly $g (C '#3f6e4a') @(36, 56, 46, 36, 56, 56); $g.FillRectangle((B (C '#b54434')), 38, 44, 16, 14)
    $g.DrawLine((P $steelD 2.4), 46, 2, 46, 38)
    $g.FillRectangle((B $sovR), 47, 22, 26, 14); Star $g 52 26 2.6 $gold
    Arrow $g 80 22 80 36 $sovRD 2.5
    Tricolour $g 47 4 22 12 $false
    Arrow $g 76 16 76 4 $triB 2.5
}

foreach ($name in $icons.Keys) {
    $bmp = New-Icon $icons[$name]
    Save-Dds $bmp (Join-Path $out "$name.dds")
}

if ($Preview) {
    $n = $icons.Count; $cols = 6; $rows = [int][Math]::Ceiling($n / $cols)
    $sheet = New-Object Drawing.Bitmap (200 * $cols), (200 * $rows)
    $g = [Drawing.Graphics]::FromImage($sheet); $g.Clear((C '#5a5048')); $g.InterpolationMode = 'NearestNeighbor'
    $i = 0
    foreach ($name in $icons.Keys) { $g.DrawImage((Read-Dds (Join-Path $out "$name.dds")), ($i % $cols) * 200 + 8, [Math]::Floor($i / $cols) * 200 + 16, 184, 164); $i++ }
    $sheet.Save($Preview)
}
