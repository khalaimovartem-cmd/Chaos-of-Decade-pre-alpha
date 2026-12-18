# Starting technologies, tank designs and orders of battle of the US arsenal and the export arms folders
# (tools/arsenal/make_arsenal.ps1) in history/countries. Each file gets one block between
# "# DOC_ARSENAL BEGIN" and "# DOC_ARSENAL END", replaced on a rerun. The files are written with a BOM
# because the Iraqi, Syrian and other designs have Cyrillic names.
param([string]$Mod = (Join-Path $PSScriptRoot '..\..\chaos_of_decade'))
$ErrorActionPreference = 'Stop'
$Mod = (Resolve-Path $Mod).Path
$bom = New-Object Text.UTF8Encoding $true

function Variant([string]$name, [string]$gun, [string]$armor, [string]$engine, [string[]]$spec, [int]$eng, [int]$arm) {
    $s = "create_equipment_variant = {`n`tname = `"$name`"`n`ttype = modern_tank_chassis_1`n`tparent_version = 0`n`tmodules = {`n"
    if ($name -in 'M1A1 Abrams','M1A1HA Abrams') {
        $s = $s.Replace('type = modern_tank_chassis_1', "type = modern_tank_chassis_1`n`tmodel = `"doc91_m1a1_entity`"")
    }
    $s += "`t`tmain_armament_slot = $gun`n`t`tturret_type_slot = tank_modern_tank_turret`n`t`tsuspension_type_slot = tank_torsion_bar_suspension`n"
    $s += "`t`tarmor_type_slot = $armor`n`t`tengine_type_slot = $engine`n"
    for ($k = 0; $k -lt $spec.Count; $k++) { $s += "`t`tspecial_type_slot_$($k + 1) = $($spec[$k])`n" }
    return $s + "`t}`n`tupgrades = { tank_nsb_engine_upgrade = $eng tank_nsb_armor_upgrade = $arm }`n}`n"
}
$T55 = Variant 'Т-55' tank_medium_cannon_2 tank_cast_armor tank_diesel_engine @('smoke_launchers', 'tank_radio_2') 1 1
$T62 = Variant 'Т-62' tank_high_velocity_cannon_2 tank_cast_armor tank_diesel_engine @('stabilizer', 'smoke_launchers', 'tank_radio_2') 1 2
$T72M = Variant 'Т-72М' tank_heavy_cannon_3 tank_cast_armor tank_diesel_engine @('auto_loader', 'stabilizer', 'smoke_launchers', 'tank_radio_3') 3 4
$BABIL = Variant 'Т-72М «Асад Бабиль»' tank_heavy_cannon_3 tank_cast_armor tank_diesel_engine @('auto_loader', 'stabilizer', 'smoke_launchers', 'tank_radio_3') 3 4
$M60A3 = Variant 'M60A3 Patton' tank_heavy_cannon_2 tank_cast_armor tank_diesel_engine @('stabilizer', 'smoke_launchers', 'extra_ammo_storage', 'tank_radio_3') 3 4
$M1 = Variant 'M1 Abrams' tank_heavy_cannon_2 tank_welded_armor tank_gas_turbine_engine @('stabilizer', 'smoke_launchers', 'wet_ammo_storage', 'tank_radio_3') 6 7
$M1A1 = Variant 'M1A1 Abrams' tank_heavy_cannon_3 tank_welded_armor tank_gas_turbine_engine @('stabilizer', 'smoke_launchers', 'wet_ammo_storage', 'tank_radio_3') 6 9
$M1A1HA = Variant 'M1A1HA Abrams' tank_heavy_cannon_3 tank_welded_armor tank_gas_turbine_engine @('stabilizer', 'smoke_launchers', 'wet_ammo_storage', 'tank_radio_3') 6 12

function Techs([string[]]$ids) { "set_technology = {`n" + (($ids | ForEach-Object { "`t$_ = 1" }) -join "`n") + "`n}`n" }
$US = 'm14 m16 m16a2 airborne air_assault rangers marines light_div m113 bradley bradley_a2 m35 hmmwv m60 m60a3 m1 m1a1 m1a1ha m109 m198 mlrs vulcan stinger avenger tow tow2 logistics volunteer airland sincgars gps' -split ' ' | ForEach-Object { "doc_usa_$_" }
function Exp([string]$list) { $list -split ' ' | ForEach-Object { "doc_exp_$_" } }
$EXP_ALL = Exp 'ak tabuk ak74 commandos guard mountain advisers conscription trench btr60 bmp1 bmp2 t55 t62 t72m upgrades d30 gc45 grad astros scud zu23 shilka strela malyutka konkurs'
$EXP_HEAVY = Exp 'ak tabuk ak74 commandos guard advisers conscription trench btr60 bmp1 bmp2 t55 t62 t72m d30 grad zu23 shilka strela malyutka konkurs'
$EXP_MID = Exp 'ak commandos advisers conscription btr60 bmp1 t55 t62 d30 grad zu23 shilka strela malyutka'
$EXP_BASIC = Exp 'ak advisers btr60 d30 zu23 malyutka'

$Blocks = [ordered]@{}
$Blocks['USA - DOC1991.txt'] = @('The US arsenal (common/technologies/doc_usa.txt) and the army of January 1991. The divisions in the Gulf are with the UN mandate force (history/units/DOC_UNM_1991.txt), the troops in Germany, Korea and Japan come with events/docarmy_union.txt.',
    ((Techs $US) + $M60A3 + $M1 + $M1A1 + $M1A1HA + "oob = `"DOC_USA_1991`"`n"))
$Blocks['IRQ - DOC1991.txt'] = @('Export arms (common/technologies/doc_exp.txt), the Iraqi army in occupied Kuwait and the embargo of the Security Council (Resolution 661). The Gulf War: common/scripted_effects/docgulf_war.txt.',
    ((Techs $EXP_ALL) + $T55 + $T62 + $BABIL + "oob = `"DOC_IRQ_1991`"`nadd_ideas = DOCG_embargo`nset_war_support = 0.5`n"))
$Blocks['SYR - DOC1991.txt'] = @('Export arms: the Soviet-equipped army of Hafez al-Assad.', ((Techs $EXP_HEAVY) + $T55 + $T62 + $T72M))
$Blocks['LBA - DOC1991.txt'] = @('Export arms: the Soviet tanks of Gaddafi.', ((Techs $EXP_HEAVY) + $T55 + $T62 + $T72M))
$Blocks['ALG - DOC1991.txt'] = @('Export arms: the Soviet-equipped army of Algeria.', ((Techs $EXP_HEAVY) + $T55 + $T62 + $T72M))
$Blocks['EGY - DOC1991.txt'] = @('Export arms: the Soviet tanks of the October War, now joined by American ones.', ((Techs $EXP_MID) + $T55 + $T62))
$Blocks['YEM - DOC1991.txt'] = @('Export arms: the armies of the two Yemens, united in 1990.', ((Techs (Exp 'ak advisers conscription btr60 t55 d30 grad zu23 malyutka')) + $T55))
$Blocks['JOR - DOC1991.txt'] = @('Export arms.', (Techs (Exp 'ak commandos advisers btr60 d30 zu23 malyutka')))
$Blocks['SAU - DOC1991.txt'] = @('Export arms.', (Techs (Exp 'ak commandos advisers btr60 d30 grad astros zu23 malyutka')))
$Blocks['KUW - DOC1991.txt'] = @('Export arms: the army of Kuwait that is rebuilt after the occupation.', (Techs (Exp 'ak commandos advisers btr60 d30 zu23 malyutka')))
foreach ($t in 'MOR', 'TUN', 'SUD', 'OMA', 'UAE', 'QAT', 'BHR', 'LEB', 'AFG', 'ETH', 'SOM', 'ANG', 'MZB', 'CUB', 'PRK', 'VIN', 'LAO', 'PER') {
    $f = Get-ChildItem (Join-Path $Mod 'history\countries') -Filter "$t - *.txt" | Select-Object -First 1
    if (-not $f) { Write-Warning "No history file for $t"; continue }
    $set = if ($t -in 'PER', 'ETH', 'ANG', 'CUB', 'PRK', 'VIN') { (Techs $EXP_MID) + $T55 + $T62 } else { Techs $EXP_BASIC }
    $Blocks[$f.Name] = @('Export arms.', $set)
}

foreach ($name in $Blocks.Keys) {
    $path = Join-Path $Mod "history\countries\$name"
    if (-not (Test-Path $path)) { throw "No $name" }
    $text = [IO.File]::ReadAllText($path)
    if ($text.Length -and $text[0] -eq [char]0xfeff) { $text = $text.Substring(1) }
    $text = [regex]::Replace($text, '(?s)\r?\n?# DOC_ARSENAL BEGIN.*?# DOC_ARSENAL END[^\n]*\n?', "`n")
    $text = $text.TrimEnd() + "`n"
    $block = "`n# DOC_ARSENAL BEGIN - tools/arsenal/apply_history.ps1`n# $($Blocks[$name][0])`n" + $Blocks[$name][1] + "# DOC_ARSENAL END`n"
    if ($name -eq 'IRQ - DOC1991.txt') { $text = $text.Replace('add_ideas = { civilian_economy volunteer_only free_trade DOC_NO_CONTENT }', 'add_ideas = { civilian_economy volunteer_only free_trade }') }
    [IO.File]::WriteAllText($path, $text + $block, $bom)
    "$name"
}
