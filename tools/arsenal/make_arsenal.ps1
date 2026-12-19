# Two more technology folders made like the VPK one (tools/vpk): the US arsenal (doc_usa_folder, blue
# cyanotype blueprints) and the export arms of the third world (doc_exp_folder, sand blueprints).
# Writes: common/technologies/doc_usa.txt and doc_exp.txt, the folders in common/technology_tags/00_technology.txt,
# their tabs, sheets and items in interface/countrytechtreeview.gui, interface/doc_usa.gfx and doc_exp.gfx,
# localisation/russian/doc_usa_l_russian.yml and doc_exp_l_russian.yml and the icons.
# The equipment is in common/units/equipment/zz_doc_usa_equipment.txt and zzz_doc_exp_equipment.txt.
# Every block it puts into a vanilla copy is between "# DOC_ARSENAL <name> BEGIN/END" lines and is replaced on a rerun.
param([string]$Mod = (Join-Path $PSScriptRoot '..\..\chaos_of_decade'), [string]$Preview, [string[]]$Only, [switch]$NoIcons, [switch]$IconsOnly)
# Since 0.1.17 the technologies, folders, tabs and texts come from tools/tech/make_techtree.ps1. This script only redraws
# the icons of the old US and export technologies: run it with -IconsOnly.
if (-not $IconsOnly) { throw 'Superseded by tools/tech/make_techtree.ps1: run with -IconsOnly to redraw the icons' }
$ErrorActionPreference = 'Stop'
if (-not $env:HOI4) { $env:HOI4 = 'A:\SteamLibrary\steamapps\common\Hearts of Iron IV' }
. (Join-Path $PSScriptRoot '..\vpk\blueprint_lib.ps1')
. (Join-Path $PSScriptRoot 'arsenal_draw.ps1')
$Mod = (Resolve-Path $Mod).Path
$Gnd = 192
$noBom = New-Object Text.UTF8Encoding $false
$withBom = New-Object Text.UTF8Encoding $true

function Variant([string]$name, [string]$gun, [string]$armor, [string]$engine, [string[]]$spec, [int]$eng, [int]$arm) {
    $s = "create_equipment_variant = {`n`tname = `"$name`"`n`ttype = modern_tank_chassis_1`n`tparent_version = 0`n`tmodules = {`n"
    $s += "`t`tmain_armament_slot = $gun`n`t`tturret_type_slot = tank_modern_tank_turret`n`t`tsuspension_type_slot = tank_torsion_bar_suspension`n"
    $s += "`t`tarmor_type_slot = $armor`n`t`tengine_type_slot = $engine`n"
    for ($key = 0; $key -lt $spec.Count; $key++) { $s += "`t`tspecial_type_slot_$($key + 1) = $($spec[$key])`n" }
    $s += "`t}`n`tupgrades = { tank_nsb_engine_upgrade = $eng tank_nsb_armor_upgrade = $arm }`n}"
    return $s
}
function OnDone([string]$variant) { "on_research_complete = {`n" + (($variant -split "`n" | ForEach-Object { "`t$_" }) -join "`n") + "`n}" }

$US_M60A3 = Variant 'M60A3 Patton' tank_heavy_cannon_2 tank_cast_armor tank_diesel_engine @('stabilizer', 'smoke_launchers', 'extra_ammo_storage', 'tank_radio_3') 3 4
$US_M1 = Variant 'M1 Abrams' tank_heavy_cannon_2 tank_welded_armor tank_gas_turbine_engine @('stabilizer', 'smoke_launchers', 'wet_ammo_storage', 'tank_radio_3') 6 7
$US_M1A1 = Variant 'M1A1 Abrams' tank_heavy_cannon_3 tank_welded_armor tank_gas_turbine_engine @('stabilizer', 'smoke_launchers', 'wet_ammo_storage', 'tank_radio_3') 6 9
$US_M1A1HA = Variant 'M1A1HA Abrams' tank_heavy_cannon_3 tank_welded_armor tank_gas_turbine_engine @('stabilizer', 'smoke_launchers', 'wet_ammo_storage', 'tank_radio_3') 6 12
$US_M1A2 = Variant 'M1A2 Abrams' tank_heavy_cannon_3 tank_welded_armor tank_gas_turbine_engine @('stabilizer', 'smoke_launchers', 'armor_skirts', 'tank_radio_3') 7 13
$EX_T55 = Variant 'T-55' tank_medium_cannon_2 tank_cast_armor tank_diesel_engine @('smoke_launchers', 'tank_radio_2') 1 1
$EX_T62 = Variant 'T-62' tank_high_velocity_cannon_2 tank_cast_armor tank_diesel_engine @('stabilizer', 'smoke_launchers', 'tank_radio_2') 1 2
$EX_T72M = Variant 'T-72M' tank_heavy_cannon_3 tank_cast_armor tank_diesel_engine @('auto_loader', 'stabilizer', 'smoke_launchers', 'tank_radio_3') 3 4

# Rows: two per period. Columns: three slots apart (an icon is 150 px, a slot 70 px).
$Years = @(@(0, '1960'), @(2, '1964'), @(4, '1968'), @(6, '1972'), @(8, '1976'), @(10, '1980'), @(12, '1983'), @(14, '1986'), @(16, '1989'), @(18, '1991'), @(20, '1993'), @(22, '1995'))

$Folders = [ordered]@{}

# =====================================================================================================
$Folders['usa'] = @{
    folder = 'doc_usa_folder'; palette = 'blue'; emblem = 'star'
    available = 'original_tag = USA original_tag = UNM'
    name = 'Арсенал США'
    desc = 'Сухопутная техника и доктрины армии и морской пехоты Соединённых Штатов от «Паттона» до «Абрамса».'
    title = 'АРСЕНАЛ США · 1959–1996'
    heads = @(@(0, 'Стрелковое оружие'), @(3, 'Десант'), @(6, 'Морская пехота'), @(9, 'БТР и БМП'), @(12, 'Автомобили'), @(15, 'Танки'), @(18, 'Артиллерия'), @(21, 'ПВО'), @(24, 'ПТО'), @(27, 'Управление'))
    techs = @(
        @{ id = 'doc_usa_m14'; x = 0; y = 0; year = 1959; cat = 'infantry_weapons'; cost = 1.5; ai = 2; paths = @('doc_usa_m16', 'doc_usa_airborne', 'doc_usa_marines', 'doc_usa_m113')
           body = "enable_equipments = { doc_m14_equipment }`nenable_subunits = { recon engineer }"
           name = 'Винтовка M14'; desc = 'Автоматическая винтовка калибра 7,62 мм, принятая в 1959 году. С ней американская пехота встречает шестидесятые.'
           title = 'M14'; draw = { param($g) RifleW $g 60 100 440 'm14'; DimH $g 60 500 185 '1118' } }
        @{ id = 'doc_usa_m16'; x = 0; y = 2; year = 1964; cat = 'infantry_weapons'; cost = 1.5; ai = 2; paths = @('doc_usa_m16a2')
           body = "enable_equipments = { doc_m16_equipment }`ncategory_light_infantry = { soft_attack = 0.05 }"
           name = 'M16A1'; desc = 'Лёгкая 5,56-мм винтовка Юджина Стоунера. После трудного начала во Вьетнаме она становится оружием каждого американского солдата.'
           title = 'M16A1'; draw = { param($g) RifleW $g 60 100 430 'm16'; DimH $g 60 490 185 '986'; Label $g '5,56×45' 70 30 18 } }
        @{ id = 'doc_usa_m16a2'; x = 0; y = 12; year = 1983; cat = 'infantry_weapons'; cost = 1.5; ai = 2; paths = @('doc_usa_m4')
           body = "enable_equipments = { doc_m16a2_equipment }`ncategory_light_infantry = { soft_attack = 0.05 defense = 0.05 }"
           name = 'M16A2'; desc = 'Модернизация 1983 года: утяжелённый ствол, очередь по три патрона и новый прицел для стрельбы на дальние дистанции.'
           title = 'M16A2'; draw = { param($g) RifleW $g 60 100 430 'm16a2'; DimH $g 60 490 185 '1006' } }
        @{ id = 'doc_usa_m4'; x = 0; y = 22; year = 1994; cat = 'infantry_weapons'; cost = 1.75; ai = 1; paths = @()
           body = "enable_equipments = { doc_m4_equipment }`ncategory_light_infantry = { soft_attack = 0.05 }"
           name = 'Карабин M4'; desc = 'Укороченный карабин с выдвижным прикладом — сначала для десантников и сил специальных операций, потом для всей армии.'
           title = 'M4'; draw = { param($g) RifleW $g 40 100 430 'm4'; DimH $g 100 446 185 '838' } }

        @{ id = 'doc_usa_airborne'; x = 3; y = 2; year = 1962; cat = 'para_tech'; cost = 1.5; ai = 1; paths = @('doc_usa_air_assault')
           body = "enable_subunits = { paratrooper }`nparatrooper = { defense = 0.05 }"
           name = '82-я воздушно-десантная'; desc = 'Дивизия «Все американцы» из Форт-Брэгга готова начать переброску в любую точку мира через восемнадцать часов после приказа.'
           title = 'T-10'; draw = { param($g) Parachute $g 300 14 190; Soldier $g 300 200 80 'plain' } }
        @{ id = 'doc_usa_air_assault'; x = 3; y = 8; year = 1974; cat = 'para_tech'; cost = 1.75; ai = 1; paths = @('doc_usa_rangers')
           body = "paratrooper = { soft_attack = 0.1 breakthrough = 0.05 }"
           name = 'Аэромобильные войска'; desc = 'Опыт Вьетнама: 101-я дивизия становится воздушно-штурмовой и уходит в бой на вертолётах «Ирокез», а потом «Блэк Хок».'
           title = 'UH-60'; draw = { param($g) Helicopter $g 70 112 440; Ground $g 40 560 $Gnd } }
        @{ id = 'doc_usa_rangers'; x = 3; y = 14; year = 1984; cat = 'para_tech'; cost = 1.75; ai = 1; paths = @()
           body = "paratrooper = { soft_attack = 0.05 defense = 0.05 }`nmarine = { soft_attack = 0.05 }`nmountaineers = { soft_attack = 0.05 }"
           name = 'Рейнджеры и спецназ'; desc = '75-й полк рейнджеров, «зелёные береты» и «Дельта»: захват аэродромов, рейды и действия в тылу противника.'
           title = '75TH'; draw = { param($g) Soldier $g 200 196 130 'beret'; Soldier $g 300 196 130 'plain'; Shape $g @(380, 50, 560, 50, 560, 84, 380, 84) 3.5 30; Label $g 'RANGER' 470 56 20 'Center' } }

        @{ id = 'doc_usa_marines'; x = 6; y = 2; year = 1962; cat = 'marine_tech'; cost = 1.5; ai = 1; paths = @('doc_usa_light_div')
           body = "enable_subunits = { marine }`nmarine = { defense = 0.05 }"
           name = 'Корпус морской пехоты'; desc = 'Три дивизии морской пехоты с собственной авиацией и десантными кораблями первыми высаживаются на чужой берег.'
           title = 'AAV-7'; draw = { param($g) BoxTracked $g 90 ($Gnd - 10) 380 6 'aav' } }
        @{ id = 'doc_usa_light_div'; x = 6; y = 14; year = 1984; cat = 'mountaineers_tech'; cost = 1.75; ai = 1; paths = @()
           body = "enable_subunits = { mountaineers }`nmountaineers = { soft_attack = 0.1 defense = 0.05 }"
           name = 'Лёгкие дивизии'; desc = 'Реформа 1984 года: лёгкие пехотные дивизии и 10-я горная, которые перебрасываются по воздуху за считанные дни.'
           title = '10TH MTN'; draw = { param($g)
               foreach ($key in 0..5) { $g.DrawEllipse((Thin (210 - $key * 22)), [float](160 - $key * 22), [float](70 - $key * 10), [float](190 + $key * 44), [float](70 + $key * 22)) }
               Soldier $g 470 200 90 'plain' } }

        @{ id = 'doc_usa_m113'; x = 9; y = 2; year = 1960; cat = 'cat_mechanized_equipment'; cost = 1.5; ai = 2; paths = @('doc_usa_bradley')
           body = "enable_subunits = { mechanized motorized }`nenable_equipments = { doc_m113_equipment }"
           name = 'M113'; desc = 'Алюминиевый бронетранспортёр, самая массовая бронемашина Запада. На его шасси строят зенитки, миномёты и командные машины.'
           title = 'M113'; draw = { param($g) BoxTracked $g 70 $Gnd 400 5 'm113'; DimH $g 70 470 214 '4863' } }
        @{ id = 'doc_usa_bradley'; x = 9; y = 12; year = 1981; cat = 'cat_mechanized_equipment'; cost = 2; ai = 2; paths = @('doc_usa_bradley_a2')
           body = "enable_equipments = { doc_bradley_equipment }`nmechanized = { soft_attack = 0.05 }"
           name = 'M2 «Брэдли»'; desc = 'Боевая машина пехоты с 25-мм пушкой «Бушмастер» и пусковой установкой противотанковых ракет TOW.'
           title = 'M2'; draw = { param($g) BoxTracked $g 60 $Gnd 400 6 'bradley'; DimH $g 60 460 214 '6553' } }
        @{ id = 'doc_usa_bradley_a2'; x = 9; y = 16; year = 1988; cat = 'cat_mechanized_equipment'; cost = 2; ai = 2; paths = @()
           body = "enable_equipments = { doc_bradley_a2_equipment }`nmechanized = { defense = 0.05 }"
           name = 'M2A2 «Брэдли»'; desc = 'Усиленная броня и навесные экраны. В «Буре в пустыне» «Брэдли» уничтожат больше иракской техники, чем «Абрамсы».'
           title = 'M2A2'; draw = { param($g) BoxTracked $g 60 $Gnd 400 6 'bradley'; foreach ($key in 0..3) { Rect $g (80 + $key * 86) ($Gnd - 84) 76 24 2.4 50 }; DimH $g 60 460 214 '6553' } }

        @{ id = 'doc_usa_m35'; x = 12; y = 0; year = 1960; cat = 'motorized_equipment'; cost = 1.5; ai = 2; paths = @('doc_usa_hmmwv')
           body = "enable_subunits = { motorized }`nenable_equipments = { doc_m35_equipment }"
           name = 'Грузовики M35'; desc = 'Двух с половиной тонный «Дьюс-энд-э-хаф» возит пехоту, снаряды и топливо со времён Корейской войны.'
           title = 'M35'; draw = { param($g) Truck $g 40 $Gnd 420 'bed'; DimH $g 40 460 214 '6710' } }
        @{ id = 'doc_usa_hmmwv'; x = 12; y = 14; year = 1985; cat = 'motorized_equipment'; cost = 1.75; ai = 2; paths = @('doc_usa_fmtv')
           body = "enable_equipments = { doc_hmmwv_equipment }`nmotorized = { maximum_speed = 0.05 }"
           name = 'HMMWV'; desc = 'Многоцелевой «Хамви» заменяет джипы и лёгкие грузовики и служит шасси для пулемёта, ракет и санитарного кузова.'
           title = 'M998'; draw = { param($g) Hmmwv $g 90 $Gnd 380 'plain'; DimH $g 90 470 214 '4570' } }
        @{ id = 'doc_usa_fmtv'; x = 12; y = 22; year = 1995; cat = 'motorized_equipment'; cost = 1.75; ai = 1; paths = @()
           body = "enable_equipments = { doc_fmtv_equipment }`nmotorized = { defense = 0.05 }"
           name = 'FMTV'; desc = 'Новое семейство средних грузовиков с общей кабиной и двигателем облегчает работу тыла.'
           title = 'M1078'; draw = { param($g) Truck $g 40 $Gnd 420 'bed'; DimH $g 40 460 214 '6960'; Label $g '2,5 T' 70 24 18 } }

        @{ id = 'doc_usa_m60'; x = 15; y = 0; year = 1960; cat = 'armor cat_heavy_armor'; cost = 2; ai = 2; paths = @('doc_usa_m60a3')
           body = "enable_subunits = { modern_armor }`nenable_equipments = { modern_tank_chassis_1 }`nenable_equipment_modules = {`n`ttank_modern_tank_turret`n`ttank_heavy_cannon_2`n`ttank_torsion_bar_suspension`n`ttank_cast_armor`n`ttank_diesel_engine`n`tstabilizer`n`tsmoke_launchers`n`textra_ammo_storage`n`ttank_radio_3`n}"
           name = 'M60 «Паттон»'; desc = 'Основной танк США шестидесятых: 105-мм пушка M68 и литая башня. С него начинается американский основной боевой танк.'
           title = 'M60'; draw = { param($g) TankW $g 40 $Gnd 340 6 170 'm60'; DimH $g 40 380 214 '6946' } }
        @{ id = 'doc_usa_m60a3'; x = 15; y = 10; year = 1978; cat = 'armor cat_heavy_armor'; cost = 2; ai = 2; paths = @('doc_usa_m1')
           body = "modern_armor = { hard_attack = 0.05 }`n" + (OnDone $US_M60A3)
           name = 'M60A3'; desc = 'Лазерный дальномер, баллистический вычислитель и тепловизор делают старый «Паттон» танком восьмидесятых.'
           title = 'M60A3'; draw = { param($g) TankW $g 40 $Gnd 340 6 170 'm60'; Rect $g 186 64 30 14 2.6 60; DimH $g 40 380 214 '6946'; Label $g 'LRF' 46 24 16 } }
        @{ id = 'doc_usa_m1'; x = 15; y = 12; year = 1980; cat = 'armor cat_heavy_armor'; cost = 2.25; ai = 2; paths = @('doc_usa_m1a1')
           body = "enable_equipment_modules = { tank_welded_armor tank_gas_turbine_engine wet_ammo_storage armor_skirts }`nmodern_armor = { defense = 0.05 maximum_speed = 0.05 }`n" + (OnDone $US_M1)
           name = 'M1 «Абрамс»'; desc = 'Газотурбинный танк с многослойной бронёй «Чобхэм», рассчитанный на встречу с советскими танковыми армиями в Германии.'
           title = 'M1'; draw = { param($g) TankW $g 40 $Gnd 340 7 150 'm1'; DimH $g 40 380 214 '7920'; Label $g 'AGT-1500' 46 24 16 } }
        @{ id = 'doc_usa_m1a1'; x = 15; y = 14; year = 1985; cat = 'armor cat_heavy_armor'; cost = 2.25; ai = 2; paths = @('doc_usa_m1a1ha')
           body = "enable_equipment_modules = { tank_heavy_cannon_3 }`nmodern_armor = { hard_attack = 0.10 }`n" + (OnDone $US_M1A1)
           name = 'M1A1'; desc = '120-мм гладкоствольная пушка «Рейнметалл», защита от оружия массового поражения и новые подкалиберные снаряды.'
           title = 'M1A1'; draw = { param($g) TankW $g 40 $Gnd 340 7 178 'm1'; DimH $g 40 380 214 '9830'; Label $g '120 MM' 46 24 16 } }
        @{ id = 'doc_usa_m1a1ha'; x = 15; y = 16; year = 1988; cat = 'armor cat_heavy_armor'; cost = 2.25; ai = 2; paths = @('doc_usa_m1a2')
           body = "modern_armor = { defense = 0.10 breakthrough = 0.05 }`n" + (OnDone $US_M1A1HA)
           name = 'M1A1HA'; desc = 'Тяжёлая броня со вставками из обеднённого урана: снаряды иракских танков не пробивают лоб башни.'
           title = 'M1A1HA'; draw = { param($g) TankW $g 40 $Gnd 340 7 178 'm1'; foreach ($key in 0..2) { Rect $g (100 + $key * 30) 82 26 24 2.4 60 }; DimH $g 40 380 214 '9830'; Label $g 'DU' 46 24 18 } }
        @{ id = 'doc_usa_m1a2'; x = 15; y = 20; year = 1992; cat = 'armor cat_heavy_armor'; cost = 2.5; ai = 2; paths = @()
           body = "modern_armor = { hard_attack = 0.05 defense = 0.05 breakthrough = 0.05 }`n" + (OnDone $US_M1A2)
           name = 'M1A2'; desc = 'Командирский тепловизор и цифровая система управления боем: танк становится узлом информационной сети.'
           title = 'M1A2'; draw = { param($g) TankW $g 40 $Gnd 340 7 178 'm1'; Rect $g 110 58 30 26 3 60; DimH $g 40 380 214 '9830'; Label $g 'CITV' 46 24 16 } }

        @{ id = 'doc_usa_m109'; x = 18; y = 2; year = 1963; cat = 'artillery'; cost = 1.5; ai = 2; paths = @('doc_usa_m198')
           body = "enable_subunits = { artillery_brigade artillery }`nenable_equipments = { doc_m109_equipment }"
           name = 'Гаубица M109'; desc = '155-мм самоходная гаубица — основа дивизионной артиллерии США и союзников по НАТО.'
           title = 'M109'; draw = { param($g) SPHowitzer $g 50 $Gnd 300 200; DimH $g 50 350 214 '6190' } }
        @{ id = 'doc_usa_m198'; x = 18; y = 10; year = 1979; cat = 'artillery'; cost = 1.5; ai = 2; paths = @('doc_usa_mlrs')
           body = "enable_equipments = { doc_m198_equipment }`nartillery_brigade = { soft_attack = 0.05 }"
           name = 'Гаубица M198'; desc = 'Буксируемая 155-мм гаубица для лёгких дивизий и морской пехоты. Её переносит вертолёт CH-47.'
           title = 'M198'; draw = { param($g) TowedGun $g 70 $Gnd 380 'long' } }
        @{ id = 'doc_usa_mlrs'; x = 18; y = 12; year = 1983; cat = 'artillery rocketry'; cost = 2; ai = 2; paths = @('doc_usa_atacms')
           body = "enable_subunits = { rocket_artillery_brigade }`nenable_equipments = { doc_mlrs_equipment }"
           name = 'РСЗО MLRS'; desc = 'Двенадцать 227-мм ракет с кассетными частями накрывают квадрат километр на километр. Иракцы назовут их «стальным дождём».'
           title = 'M270'; draw = { param($g) BoxTracked $g 60 $Gnd 400 6 'mlrs'; DimH $g 60 460 214 '6850' } }
        @{ id = 'doc_usa_atacms'; x = 18; y = 18; year = 1991; cat = 'artillery rocketry'; cost = 2; ai = 1; paths = @('doc_usa_paladin')
           body = "rocket_artillery_brigade = { soft_attack = 0.10 }"
           name = 'ATACMS'; desc = 'Оперативно-тактическая ракета, которую запускают из MLRS. Впервые применена в 1991 году по иракским зенитным позициям.'
           title = 'MGM-140'; draw = { param($g)
               Shape $g @(60, 150, 90, 138, 300, 138, 320, 150, 300, 162, 90, 162) 4.5 40; Shape $g @(60, 150, 44, 132, 74, 142) 2.6 40; Shape $g @(60, 150, 44, 168, 74, 158) 2.6 40
               $a = Thin 180; $a.DashPattern = [single[]]@(8, 6); $a.CustomEndCap = New-Object Drawing.Drawing2D.AdjustableArrowCap 5, 6; $g.DrawBezier($a, 330, 140, 400, 20, 500, 20, 560, 180)
               DimH $g 60 320 206 '3960' } }
        @{ id = 'doc_usa_paladin'; x = 18; y = 22; year = 1994; cat = 'artillery'; cost = 2; ai = 1; paths = @()
           body = "enable_equipments = { doc_paladin_equipment }`nartillery_brigade = { soft_attack = 0.05 maximum_speed = 0.10 }"
           name = 'M109A6 «Паладин»'; desc = 'Самоходная гаубица с автоматизированным управлением огнём открывает огонь через минуту после остановки.'
           title = 'M109A6'; draw = { param($g) SPHowitzer $g 50 $Gnd 300 220; Rect $g 150 54 24 16 2.6 60; DimH $g 50 350 214 '9120' } }

        @{ id = 'doc_usa_vulcan'; x = 21; y = 4; year = 1968; cat = 'cat_anti_air'; cost = 1.5; ai = 1; paths = @('doc_usa_stinger')
           body = "enable_subunits = { anti_air_brigade anti_air }`nenable_equipments = { doc_vulcan_equipment }"
           name = 'M163 «Вулкан»'; desc = 'Шестиствольная 20-мм зенитная установка на шасси M113.'
           title = 'M163'; draw = { param($g) BoxTracked $g 70 $Gnd 360 5 'vulcan'; DimH $g 70 430 214 '4860' } }
        @{ id = 'doc_usa_stinger'; x = 21; y = 12; year = 1981; cat = 'cat_anti_air'; cost = 1.5; ai = 1; paths = @('doc_usa_avenger')
           body = "anti_air_brigade = { air_attack = 0.10 }`nanti_air = { air_attack = 0.10 }"
           name = 'ПЗРК «Стингер»'; desc = 'Переносной зенитный комплекс с инфракрасной головкой самонаведения, прославившийся в Афганистане.'
           title = 'FIM-92'; draw = { param($g) Soldier $g 300 200 150 'tube'; Ground $g 160 440 202 } }
        @{ id = 'doc_usa_avenger'; x = 21; y = 16; year = 1989; cat = 'cat_anti_air'; cost = 1.75; ai = 1; paths = @()
           body = "enable_equipments = { doc_avenger_equipment }"
           name = '«Эвенджер»'; desc = 'Восемь ракет «Стингер» на шасси «Хамви» прикрывают войска на марше.'
           title = 'AN/TWQ-1'; draw = { param($g) Hmmwv $g 90 $Gnd 380 'avenger'; DimH $g 90 470 214 '4950' } }

        @{ id = 'doc_usa_tow'; x = 24; y = 6; year = 1970; cat = 'cat_anti_tank'; cost = 1.5; ai = 1; paths = @('doc_usa_tow2')
           body = "enable_subunits = { anti_tank_brigade anti_tank }`nenable_equipments = { doc_tow_equipment }"
           name = 'ПТУР TOW'; desc = 'Противотанковая ракета, управляемая по проводам, на треноге, «Хамви» и «Брэдли».'
           title = 'BGM-71'; draw = { param($g) Tripod $g 260 $Gnd 'tow' } }
        @{ id = 'doc_usa_tow2'; x = 24; y = 12; year = 1983; cat = 'cat_anti_tank'; cost = 1.5; ai = 1; paths = @('doc_usa_javelin')
           body = "anti_tank_brigade = { hard_attack = 0.10 }`nmechanized = { hard_attack = 0.05 }"
           name = 'TOW-2'; desc = 'Увеличенная боевая часть и тепловизионный прицел против танков с динамической защитой.'
           title = 'TOW-2'; draw = { param($g) Hmmwv $g 90 $Gnd 380 'tow'; DimH $g 90 470 214 '4570' } }
        @{ id = 'doc_usa_javelin'; x = 24; y = 22; year = 1996; cat = 'cat_anti_tank'; cost = 2; ai = 1; paths = @()
           body = "enable_equipments = { doc_javelin_equipment }`ncategory_light_infantry = { hard_attack = 0.05 }"
           name = '«Джавелин»'; desc = 'Переносной комплекс «выстрелил и забыл»: ракета поражает танк сверху. Принят на вооружение в 1996 году.'
           title = 'FGM-148'; draw = { param($g)
               Soldier $g 150 200 140 'tube'
               $a = Thin 180; $a.DashPattern = [single[]]@(8, 6); $a.CustomEndCap = New-Object Drawing.Drawing2D.AdjustableArrowCap 5, 6; $g.DrawBezier($a, 220, 50, 330, -20, 440, 0, 470, 130)
               Shape $g @(400, 192, 404, 160, 540, 160, 550, 192) 3.5 30; Shape $g @(440, 160, 450, 140, 500, 140, 510, 160) 3 30 } }

        @{ id = 'doc_usa_logistics'; x = 27; y = 0; year = 1960; cat = 'support_tech'; cost = 1.5; ai = 2; paths = @('doc_usa_volunteer')
           body = "enable_subunits = { signal_company logistics_company maintenance_company field_hospital military_police }"
           name = 'Тыл и связь'; desc = 'Связь, снабжение, ремонт, медицина и военная полиция — без них армия не уйдёт дальше своих складов.'
           title = '1960'; draw = { param($g) Crates $g 150 $Gnd } }
        @{ id = 'doc_usa_volunteer'; x = 27; y = 8; year = 1973; cat = 'infantry_tech'; cost = 1.5; ai = 1; paths = @('doc_usa_airland')
           body = "training_time_army_factor = -0.10`narmy_org_factor = 0.05"
           name = 'Добровольческая армия'; desc = 'В 1973 году призыв отменён. Армия становится меньше, но в ней служат профессионалы.'
           title = '1973'; draw = { param($g) foreach ($cx in 180, 300, 420) { Soldier $g $cx 200 140 'plain' }; Ground $g 100 500 202 } }
        @{ id = 'doc_usa_airland'; x = 27; y = 12; year = 1982; cat = 'infantry_tech'; cost = 2; ai = 2; paths = @('doc_usa_sincgars')
           body = "planning_speed = 0.10`nmax_planning = 0.10`nbreakthrough_factor = 0.05"
           name = 'Воздушно-наземная операция'; desc = 'Доктрина «Эйрлэнд бэттл» 1982 года: авиация и артиллерия бьют по вторым эшелонам противника, пока танки обходят его первый эшелон.'
           title = 'FM 100-5'; draw = { param($g)
               foreach ($key in 0..2) { $y = 50 + $key * 60; Shape $g @(60, ($y - 10), 380, ($y - 10), 380, ($y - 24), 440, $y, 380, ($y + 24), 380, ($y + 10), 60, ($y + 10)) 4 30 }
               $a = Thin 180; $a.DashPattern = [single[]]@(8, 6); $a.CustomEndCap = New-Object Drawing.Drawing2D.AdjustableArrowCap 5, 6; $g.DrawBezier($a, 120, 20, 300, -10, 480, 10, 560, 110) } }
        @{ id = 'doc_usa_sincgars'; x = 27; y = 16; year = 1988; cat = 'electronics support_tech'; cost = 1.5; ai = 1; paths = @('doc_usa_gps')
           body = "land_reinforce_rate = 0.02`narmy_org_factor = 0.05"
           name = 'SINCGARS'; desc = 'Защищённые от помех радиостанции со скачущей частотой во всех звеньях — от взвода до корпуса.'
           title = 'AN/PRC-119'; draw = { param($g)
               Rect $g 180 90 160 100 4.5 34; Rect $g 196 104 60 30 2.6 0; foreach ($key in 0..3) { Circle $g (280 + $key * 14) 116 5 2.2 0 }
               Line $g 320 90 380 20 3.5; foreach ($key in 0..3) { $g.DrawArc((Thin (200 - $key * 40)), [float](360 - $key * 16), [float](0 - $key * 16), [float](40 + $key * 32), [float](40 + $key * 32), 270, 90) }
               DimV $g 140 90 190 '210' } }
        @{ id = 'doc_usa_gps'; x = 27; y = 18; year = 1990; cat = 'electronics'; cost = 2; ai = 1; paths = @('doc_usa_jstars')
           body = "max_planning = 0.05`nattrition = -0.05`nsupply_consumption_factor = -0.05"
           name = 'GPS'; desc = 'Спутниковая навигация NAVSTAR. В 1991 году «левый хук» VII корпуса идёт по пустыне, где нет ни дорог, ни ориентиров.'
           title = 'NAVSTAR'; draw = { param($g) Satellite $g 300 100 } }
        @{ id = 'doc_usa_jstars'; x = 27; y = 20; year = 1991; cat = 'electronics'; cost = 2; ai = 1; paths = @('doc_usa_force_xxi')
           body = "initiative_factor = 0.05`nplanning_speed = 0.05"
           name = 'E-8 JSTARS'; desc = 'Самолёт с радаром бокового обзора видит колонны противника за сотни километров. Первое применение — Залив, 1991 год.'
           title = 'E-8'; draw = { param($g) Aircraft $g 60 100 470 'jstars'; foreach ($key in 0..3) { $g.DrawLine((Dash), 200, 145, [float](120 + $key * 120), 200) }; Ground $g 40 560 202 } }
        @{ id = 'doc_usa_force_xxi'; x = 27; y = 22; year = 1994; cat = 'electronics'; cost = 2.25; ai = 1; paths = @()
           body = "army_attack_factor = 0.03`narmy_defence_factor = 0.03"
           name = 'Сила XXI'; desc = 'Эксперименты с «цифровой дивизией»: каждая машина видит на экране себя, соседей и противника.'
           title = 'XXI'; draw = { param($g)
               Rect $g 120 30 360 150 4.5 20; Rect $g 140 46 320 118 2.6 0
               $nodes = @(@(200, 80), @(300, 70), @(400, 90), @(250, 140), @(360, 140))
               foreach ($e in @(@(0, 1), @(1, 2), @(0, 3), @(3, 4), @(4, 2), @(1, 4))) { Line $g $nodes[$e[0]][0] $nodes[$e[0]][1] $nodes[$e[1]][0] $nodes[$e[1]][1] 2.2 }
               foreach ($n in $nodes) { Circle $g $n[0] $n[1] 10 3 60 }
               Rect $g 270 180 60 14 3 30 } }
    )
    equipment = [ordered]@{
        doc_m14_equipment = @('M14', 'M14', '7,62-мм автоматическая винтовка M14.')
        doc_m16_equipment = @('M16A1', 'M16A1', '5,56-мм винтовка M16A1.')
        doc_m16a2_equipment = @('M16A2', 'M16A2', '5,56-мм винтовка M16A2 с очередью по три патрона.')
        doc_m4_equipment = @('M4', 'M4', '5,56-мм карабин M4.')
        doc_m35_equipment = @('M35', 'M35', 'Грузовик M35 грузоподъёмностью 2,5 тонны.')
        doc_hmmwv_equipment = @('HMMWV', 'HMMWV', 'Многоцелевой автомобиль повышенной проходимости M998.')
        doc_fmtv_equipment = @('FMTV', 'FMTV', 'Семейство средних тактических грузовиков.')
        doc_m113_equipment = @('M113', 'M113', 'Гусеничный бронетранспортёр M113.')
        doc_bradley_equipment = @('M2 «Брэдли»', 'M2', 'Боевая машина пехоты M2 «Брэдли».')
        doc_bradley_a2_equipment = @('M2A2 «Брэдли»', 'M2A2', 'Боевая машина пехоты M2A2 с усиленной бронёй.')
        doc_m109_equipment = @('M109', 'M109', '155-мм самоходная гаубица M109.')
        doc_m198_equipment = @('M198', 'M198', '155-мм буксируемая гаубица M198.')
        doc_paladin_equipment = @('M109A6 «Паладин»', 'M109A6', '155-мм самоходная гаубица M109A6 «Паладин».')
        doc_mlrs_equipment = @('M270 MLRS', 'MLRS', '227-мм реактивная система залпового огня M270.')
        doc_vulcan_equipment = @('M163 «Вулкан»', 'M163', '20-мм самоходная зенитная установка M163.')
        doc_avenger_equipment = @('«Эвенджер»', 'Avenger', 'Зенитный ракетный комплекс AN/TWQ-1 «Эвенджер».')
        doc_tow_equipment = @('TOW', 'TOW', 'Противотанковый ракетный комплекс BGM-71 TOW.')
        doc_javelin_equipment = @('«Джавелин»', 'Javelin', 'Переносной противотанковый комплекс FGM-148 «Джавелин».')
    }
}

# =====================================================================================================
$Folders['exp'] = @{
    folder = 'doc_exp_folder'; palette = 'sand'; emblem = 'globe'
    available = 'original_tag = IRQ original_tag = PER original_tag = SYR original_tag = EGY original_tag = JOR original_tag = LBA original_tag = SAU original_tag = KUW original_tag = YEM original_tag = LEB original_tag = ALG original_tag = MOR original_tag = TUN original_tag = SUD original_tag = OMA original_tag = UAE original_tag = QAT original_tag = BHR original_tag = AFG original_tag = ETH original_tag = SOM original_tag = ANG original_tag = MZB original_tag = CUB original_tag = PRK original_tag = VIN original_tag = LAO'
    name = 'Экспортное вооружение'
    desc = 'Оружие, которое армии Ближнего Востока, Африки и Азии покупают у Москвы, Пекина и Запада, и то, что они научились делать сами.'
    title = 'ЭКСПОРТНОЕ ВООРУЖЕНИЕ · 1960–1990'
    heads = @(@(0, 'Стрелковое оружие'), @(3, 'Особые части'), @(6, 'Армия'), @(9, 'БТР и БМП'), @(12, 'Танки'), @(15, 'Ствольная артиллерия'), @(18, 'Ракеты'), @(21, 'ПВО'), @(24, 'ПТО'))
    techs = @(
        @{ id = 'doc_exp_ak'; x = 0; y = 0; year = 1960; cat = 'infantry_weapons'; cost = 1.5; ai = 2; paths = @('doc_exp_tabuk', 'doc_exp_commandos')
           body = "enable_equipments = { doc_akm_equipment }`nenable_subunits = { recon engineer }"
           name = 'Автомат Калашникова'; desc = 'АКМ и его копии из Китая, Румынии и ГДР — самое распространённое оружие третьего мира.'
           title = 'АКМ'; draw = { param($g) Rifle $g 60 100 430 'akm'; DimH $g 60 490 185 '880' } }
        @{ id = 'doc_exp_tabuk'; x = 0; y = 10; year = 1978; cat = 'infantry_weapons'; cost = 1.5; ai = 2; paths = @('doc_exp_ak74')
           body = "category_light_infantry = { soft_attack = 0.05 }`nproduction_factory_start_efficiency_factor = 0.05"
           name = 'Лицензионное производство'; desc = 'Свои заводы выпускают автоматы, патроны и мины по советским и югославским лицензиям. В Ираке так появляется автомат «Табук».'
           title = 'ТАБУК'; draw = { param($g) Rifle $g 60 100 430 'akm'; DimH $g 60 490 185 '880'; Label $g '7,62×39' 70 30 18 } }
        @{ id = 'doc_exp_ak74'; x = 0; y = 14; year = 1985; cat = 'infantry_weapons'; cost = 1.5; ai = 1; paths = @()
           body = "enable_equipments = { doc_ak74_equipment }`ncategory_light_infantry = { soft_attack = 0.05 }"
           name = 'АК-74 на экспорт'; desc = 'Малокалиберные автоматы советского образца для армий-союзников.'
           title = 'АК-74'; draw = { param($g) Rifle $g 60 100 430 'ak74'; DimH $g 60 490 185 '943'; Label $g '5,45×39' 70 30 18 } }

        @{ id = 'doc_exp_commandos'; x = 3; y = 4; year = 1965; cat = 'para_tech'; cost = 1.5; ai = 1; paths = @('doc_exp_guard')
           body = "enable_subunits = { paratrooper }`nparatrooper = { soft_attack = 0.05 }"
           name = 'Коммандос'; desc = 'Парашютные и десантно-штурмовые бригады — для рейдов, захвата аэродромов и защиты режима.'
           title = 'Д-6'; draw = { param($g) Parachute $g 300 14 190; Soldier $g 300 200 80 'beret' } }
        @{ id = 'doc_exp_guard'; x = 3; y = 12; year = 1982; cat = 'infantry_tech'; cost = 1.75; ai = 2; paths = @('doc_exp_mountain')
           body = "modern_armor = { defense = 0.05 }`nmechanized = { defense = 0.05 }`narmy_morale_factor = 0.05"
           name = 'Гвардия режима'; desc = 'Лучшие танки, лучшее довольствие и личная преданность вождю: республиканская или президентская гвардия.'
           title = 'ГВАРДИЯ'; draw = { param($g) Soldier $g 120 200 140 'beret'; Tank $g 220 $Gnd 300 5 120 36 140 @() } }
        @{ id = 'doc_exp_mountain'; x = 3; y = 16; year = 1987; cat = 'mountaineers_tech'; cost = 1.5; ai = 1; paths = @()
           body = "enable_subunits = { mountaineers }`nmountaineers = { soft_attack = 0.1 }"
           name = 'Горная пехота'; desc = 'Бригады для войны в горах — против партизан, курдских пешмерга или соседних армий.'
           title = '1987'; draw = { param($g)
               foreach ($key in 0..5) { $g.DrawEllipse((Thin (210 - $key * 22)), [float](160 - $key * 22), [float](70 - $key * 10), [float](190 + $key * 44), [float](70 + $key * 22)) }
               Soldier $g 470 200 90 'plain' } }

        @{ id = 'doc_exp_advisers'; x = 6; y = 0; year = 1960; cat = 'support_tech'; cost = 1.5; ai = 2; paths = @('doc_exp_conscription')
           body = "enable_subunits = { signal_company logistics_company maintenance_company field_hospital military_police }"
           name = 'Иностранные советники'; desc = 'Советские, восточногерманские или американские советники учат штабы, связистов и тыловиков.'
           title = '1960'; draw = { param($g)
               Rect $g 320 30 230 140 4 20; foreach ($x in 370, 430, 490) { $g.DrawLine((Dash), [float]$x, 34, [float]$x, 166) }; foreach ($y in 80, 120) { $g.DrawLine((Dash), 324, [float]$y, 546, [float]$y) }
               $a = Pn 4 230; $a.CustomEndCap = New-Object Drawing.Drawing2D.AdjustableArrowCap 5, 6; $g.DrawLine($a, 350, 150, 470, 60)
               Soldier $g 160 200 140 'plain'; Soldier $g 250 200 140 'beret' } }
        @{ id = 'doc_exp_conscription'; x = 6; y = 8; year = 1975; cat = 'infantry_tech'; cost = 1.5; ai = 2; paths = @('doc_exp_trench')
           body = "conscription = 0.01`ntraining_time_army_factor = -0.10"
           name = 'Массовый призыв'; desc = 'Всеобщая воинская обязанность и народное ополчение дают армию в сотни тысяч человек.'
           title = '1975'; draw = { param($g) foreach ($key in 0..5) { Soldier $g (70 + $key * 92) 200 110 'plain' }; Ground $g 30 570 202 } }
        @{ id = 'doc_exp_trench'; x = 6; y = 14; year = 1984; cat = 'infantry_tech'; cost = 1.75; ai = 2; paths = @()
           body = "dig_in_speed_factor = 0.25`narmy_core_defence_factor = 0.05"
           name = 'Позиционная оборона'; desc = 'Уроки ирано-иракской войны: валы, противотанковые рвы и окопы для закопанных по башню танков.'
           title = '1984'; draw = { param($g)
               Tank $g 250 ($Gnd + 30) 300 5 120 36 140 @()
               Shape $g @(40, 200, 130, 120, 240, 116, 300, 200) 4.5 60
               Shape $g @(320, 200, 330, 150, 560, 150, 560, 200) 3 26
               Ground $g 20 580 200 } }

        @{ id = 'doc_exp_btr60'; x = 9; y = 2; year = 1961; cat = 'cat_mechanized_equipment'; cost = 1.5; ai = 2; paths = @('doc_exp_bmp1')
           body = "enable_subunits = { motorized mechanized }`nenable_equipments = { doc_btr60_equipment doc_ural_equipment }"
           name = 'БТР-60 и грузовики'; desc = 'Колёсные бронетранспортёры и армейские грузовики советского образца.'
           title = 'БТР-60'; draw = { param($g) APC $g 50 $Gnd 400 'btr80'; DimH $g 50 450 214 '7560' } }
        @{ id = 'doc_exp_bmp1'; x = 9; y = 8; year = 1975; cat = 'cat_mechanized_equipment'; cost = 1.5; ai = 2; paths = @('doc_exp_bmp2')
           body = "enable_equipments = { doc_bmp1_equipment }"
           name = 'БМП-1'; desc = 'Первая в мире боевая машина пехоты, проданная в три десятка стран.'
           title = 'БМП-1'; draw = { param($g) IFV $g 50 $Gnd 400 6 90 'bmp1'; DimH $g 50 450 214 '6735' } }
        @{ id = 'doc_exp_bmp2'; x = 9; y = 16; year = 1987; cat = 'cat_mechanized_equipment'; cost = 1.75; ai = 1; paths = @()
           body = "enable_equipments = { doc_bmp2_equipment }`nmechanized = { soft_attack = 0.05 }"
           name = 'БМП-2'; desc = '30-мм автоматическая пушка и ракеты «Конкурс» — для армий, которые могут за неё заплатить.'
           title = 'БМП-2'; draw = { param($g) IFV $g 50 $Gnd 400 6 120 'bmp2'; DimH $g 50 450 214 '6735' } }

        @{ id = 'doc_exp_t55'; x = 12; y = 0; year = 1960; cat = 'armor cat_heavy_armor'; cost = 2; ai = 2; paths = @('doc_exp_t62')
           body = "enable_subunits = { modern_armor }`nenable_equipments = { modern_tank_chassis_1 }`nenable_equipment_modules = {`n`ttank_modern_tank_turret`n`ttank_medium_cannon_2`n`ttank_torsion_bar_suspension`n`ttank_cast_armor`n`ttank_diesel_engine`n`tsmoke_launchers`n`ttank_radio_2`n}`n" + (OnDone $EX_T55)
           name = 'Т-55'; desc = 'Самый массовый танк второй половины века и его китайская копия «Тип 69». Им вооружены армии от Каира до Ханоя.'
           title = 'Т-55'; draw = { param($g) Tank $g 40 $Gnd 330 5 128 40 160 @(); DimH $g 40 370 214 '6450' } }
        @{ id = 'doc_exp_t62'; x = 12; y = 6; year = 1970; cat = 'armor cat_heavy_armor'; cost = 2; ai = 2; paths = @('doc_exp_t72m')
           body = "enable_equipment_modules = { tank_high_velocity_cannon_2 stabilizer }`nmodern_armor = { hard_attack = 0.05 }`n" + (OnDone $EX_T62)
           name = 'Т-62'; desc = 'Первый в мире танк с гладкоствольной пушкой: 115 мм и стабилизатор в двух плоскостях.'
           title = 'Т-62'; draw = { param($g) Tank $g 40 $Gnd 330 5 132 40 186 @(); DimH $g 40 370 214 '6630' } }
        @{ id = 'doc_exp_t72m'; x = 12; y = 10; year = 1980; cat = 'armor cat_heavy_armor'; cost = 2.25; ai = 2; paths = @('doc_exp_upgrades')
           body = "enable_equipment_modules = { tank_heavy_cannon_3 auto_loader tank_radio_3 }`nmodern_armor = { defense = 0.05 }`n" + (OnDone $EX_T72M)
           name = 'Т-72М'; desc = 'Экспортный Т-72 с упрощённой бронёй. В Ираке его собирают под названием «Асад Бабиль» — «Лев Вавилона».'
           title = 'Т-72М'; draw = { param($g) Tank $g 40 $Gnd 330 6 140 38 170 @(); DimH $g 40 370 214 '6950' } }
        @{ id = 'doc_exp_upgrades'; x = 12; y = 16; year = 1989; cat = 'armor'; cost = 1.75; ai = 1; paths = @()
           body = "enable_equipment_modules = { armor_skirts }`nmodern_armor = { defense = 0.10 }"
           name = 'Местная модернизация'; desc = 'Дополнительная броня, новые прицелы и двигатели, которые собственные заводы ставят на старые танки.'
           title = '1989'; draw = { param($g) Tank $g 40 $Gnd 330 5 128 40 160 @('era'); DimH $g 40 370 214 '6450' } }

        @{ id = 'doc_exp_d30'; x = 15; y = 4; year = 1965; cat = 'artillery'; cost = 1.5; ai = 2; paths = @('doc_exp_gc45')
           body = "enable_subunits = { artillery_brigade artillery }`nenable_equipments = { doc_d30_equipment }"
           name = 'Гаубица Д-30'; desc = '122-мм буксируемая гаубица с круговым обстрелом — основа дивизионной артиллерии.'
           title = 'Д-30'; draw = { param($g) TowedGun $g 0 $Gnd 0 'd30' } }
        @{ id = 'doc_exp_gc45'; x = 15; y = 12; year = 1983; cat = 'artillery'; cost = 1.75; ai = 1; paths = @()
           body = "enable_equipments = { doc_gc45_equipment }`nartillery_brigade = { soft_attack = 0.05 }"
           name = 'Гаубица GHN-45'; desc = '155-мм пушка-гаубица Джеральда Булла, купленная в Австрии и ЮАР. Бьёт дальше советских орудий.'
           title = 'GHN-45'; draw = { param($g) TowedGun $g 60 $Gnd 400 'long' } }

        @{ id = 'doc_exp_grad'; x = 18; y = 4; year = 1965; cat = 'artillery rocketry'; cost = 1.5; ai = 2; paths = @('doc_exp_astros')
           body = "enable_subunits = { rocket_artillery_brigade }`nenable_equipments = { doc_grad_equipment }"
           name = 'РСЗО «Град»'; desc = 'Сорок 122-мм ракет на грузовике «Урал».'
           title = 'БМ-21'; draw = { param($g) Truck $g 40 $Gnd 420 'grad'; DimH $g 40 460 214 '7350' } }
        @{ id = 'doc_exp_astros'; x = 18; y = 14; year = 1984; cat = 'artillery rocketry'; cost = 1.75; ai = 1; paths = @('doc_exp_scud')
           body = "rocket_artillery_brigade = { soft_attack = 0.10 }"
           name = 'РСЗО «Астрос II»'; desc = 'Бразильская реактивная система, купленная Ираком и Саудовской Аравией. В Ираке её выпускают под названием «Саджиль».'
           title = 'ASTROS II'; draw = { param($g) MissileTruck $g 40 $Gnd 440 'astros' } }
        @{ id = 'doc_exp_scud'; x = 18; y = 16; year = 1987; cat = 'artillery rocketry'; cost = 2; ai = 1; paths = @()
           body = "rocket_artillery_brigade = { soft_attack = 0.05 breakthrough = 0.05 }"
           name = '«Скад» и «Аль-Хусейн»'; desc = 'Советская оперативно-тактическая ракета Р-17 и её иракская версия с удвоенной дальностью — до Эр-Рияда и Тель-Авива.'
           title = 'Р-17'; draw = { param($g) MissileTruck $g 80 $Gnd 420 'scud' } }

        @{ id = 'doc_exp_zu23'; x = 21; y = 0; year = 1960; cat = 'cat_anti_air'; cost = 1.5; ai = 1; paths = @('doc_exp_shilka')
           body = "enable_subunits = { anti_air_brigade anti_air }`nenable_equipments = { doc_zu23_equipment }"
           name = 'Зенитки ЗУ-23-2'; desc = 'Спаренные 23-мм автоматы ставят на что угодно — от грузовика до крыши дома.'
           title = 'ЗУ-23-2'; draw = { param($g)
               Shape $g @(160, 170, 380, 170, 360, 150, 180, 150) 4 30; Wheel $g 200 176 18; Wheel $g 340 176 18
               Shape $g @(240, 150, 250, 110, 300, 110, 310, 150) 4 40
               Line $g 270 118 470 40 4.5; Line $g 270 132 470 54 4.5; Rect $g 466 34 14 26 3 40
               Shape $g @(250, 110, 255, 92, 300, 92, 300, 110) 3 20
               Ground $g 120 520 $Gnd } }
        @{ id = 'doc_exp_shilka'; x = 21; y = 4; year = 1966; cat = 'cat_anti_air'; cost = 1.5; ai = 1; paths = @('doc_exp_strela')
           body = "enable_equipments = { doc_shilka_equipment }"
           name = 'ЗСУ-23-4 «Шилка»'; desc = 'Самоходная зенитная установка с радаром — гроза низколетящих самолётов и вертолётов.'
           title = 'ЗСУ-23-4'; draw = { param($g) Shilka $g 60 $Gnd 340 } }
        @{ id = 'doc_exp_strela'; x = 21; y = 8; year = 1975; cat = 'cat_anti_air'; cost = 1.5; ai = 1; paths = @()
           body = "anti_air_brigade = { air_attack = 0.10 }`nanti_air = { air_attack = 0.10 }"
           name = 'ПЗРК «Стрела»'; desc = 'Переносные зенитные ракеты «Стрела-2» и «Стрела-3» в каждом батальоне.'
           title = '9К32'; draw = { param($g) Soldier $g 300 200 150 'tube'; Ground $g 160 440 202 } }

        @{ id = 'doc_exp_malyutka'; x = 24; y = 2; year = 1963; cat = 'cat_anti_tank'; cost = 1.5; ai = 1; paths = @('doc_exp_konkurs')
           body = "enable_subunits = { anti_tank_brigade anti_tank }`nenable_equipments = { doc_malyutka_equipment }`ncategory_light_infantry = { hard_attack = 0.05 }"
           name = '«Малютка» и РПГ-7'; desc = 'Противотанковая ракета, управляемая по проводам, и гранатомёт РПГ-7 — оружие египетской пехоты на Суэцком канале в 1973 году.'
           title = '9К11'; draw = { param($g)
               Soldier $g 130 200 130 'plain'
               Rect $g 330 160 80 34 3.5 30; Shape $g @(340, 150, 410, 120, 420, 132, 350, 160) 3.5 40; Shape $g @(410, 120, 430, 110, 424, 132) 2.6 40
               $a = Thin 170; $a.DashPattern = [single[]]@(6, 6); $g.DrawBezier($a, 160, 150, 240, 190, 300, 190, 330, 178); Ground $g 60 560 $Gnd } }
        @{ id = 'doc_exp_konkurs'; x = 24; y = 12; year = 1981; cat = 'cat_anti_tank'; cost = 1.5; ai = 1; paths = @()
           body = "enable_equipments = { doc_konkurs_equipment }`nanti_tank_brigade = { hard_attack = 0.10 }"
           name = 'ПТУР «Конкурс»'; desc = 'Полуавтоматическая противотанковая ракета для пусковых установок и БМП-2.'
           title = '9К113'; draw = { param($g) Tripod $g 260 $Gnd 'konkurs' } }
    )
    equipment = [ordered]@{
        doc_btr60_equipment = @('БТР-60', 'БТР-60', 'Колёсный бронетранспортёр БТР-60ПБ.')
        doc_gc45_equipment = @('GHN-45', 'GHN-45', '155-мм буксируемая пушка-гаубица GHN-45.')
        doc_shilka_equipment = @('ЗСУ-23-4 «Шилка»', 'Шилка', 'Самоходная зенитная установка ЗСУ-23-4.')
        doc_malyutka_equipment = @('9К11 «Малютка»', 'Малютка', 'Противотанковый ракетный комплекс 9К11 «Малютка».')
    }
}

# =====================================================================================================
# Checks: unique ids, paths to existing techs, one place per slot, ASCII in every line that goes to common/.
$all = @{}
foreach ($key in $Folders.Keys) { foreach ($t in $Folders[$key].techs) { if ($all.ContainsKey($t.id)) { throw "Duplicate $($t.id)" }; $all[$t.id] = $t } }
foreach ($key in $Folders.Keys) {
    $slots = @{}
    foreach ($t in $Folders[$key].techs) {
        foreach ($p in $t.paths) { if (-not $all.ContainsKey($p)) { throw "$($t.id): no tech $p" } }
        $s = "$($t.x),$($t.y)"; if ($slots.ContainsKey($s)) { throw "$($t.id) and $($slots[$s]) share $s" }; $slots[$s] = $t.id
        if ($t.body -match '[^\x09\x0a\x0d\x20-\x7e]') { throw "$($t.id): non-ASCII in the body" }
    }
}

function Indent([string]$text, [string]$tabs) { ($text -split "`n" | ForEach-Object { "$tabs$_" }) -join "`n" }

if (-not $IconsOnly) {
# ---------- Technologies ----------
foreach ($key in $Folders.Keys) {
    $fd = $Folders[$key]
    $s = "# The $($fd.folder): generated by tools/arsenal/make_arsenal.ps1 - edit the data there and rerun.`n"
    $s += "# Rows are periods (two rows apart), columns are three slots apart. Every tree has a gridbox <root>_tree`n"
    $s += "# at the same place in interface/countrytechtreeview.gui, so the positions are those of the whole sheet.`n`ntechnologies = {`n"
    foreach ($t in $fd.techs) {
        $s += "`n`t$($t.id) = {`n" + (Indent $t.body "`t`t") + "`n"
        foreach ($p in $t.paths) { $s += "`t`tpath = { leads_to_tech = $p research_cost_coeff = 1 }`n" }
        $s += "`t`tresearch_cost = $($t.cost)`n`t`tstart_year = $($t.year)`n"
        $s += "`t`tfolder = { name = $($fd.folder) position = { x = $($t.x) y = $($t.y) } }`n"
        $s += "`t`tcategories = { $($t.cat) }`n`t`tai_will_do = { factor = $($t.ai) }`n`t}`n"
    }
    $s += "}`n"
    [IO.File]::WriteAllText((Join-Path $Mod "common\technologies\doc_$key.txt"), $s, $noBom)
}

# ---------- Localisation ----------
foreach ($key in $Folders.Keys) {
    $fd = $Folders[$key]; $up = $key.ToUpper()
    $s = "l_russian:`n # Generated by tools/arsenal/make_arsenal.ps1.`n"
    $s += " $($fd.folder):0 `"$($fd.name)`"`n $($fd.folder)_desc:0 `"$($fd.desc)`"`n"
    $s += " DOC_$($up)_TITLE:0 `"$($fd.title)`"`n"
    foreach ($hd in $fd.heads) { $s += " DOC_$($up)_HEAD_$($hd[0]):0 `"$($hd[1])`"`n" }
    foreach ($t in $fd.techs) { $s += " $($t.id):0 `"$($t.name)`"`n $($t.id)_desc:0 `"$($t.desc)`"`n" }
    foreach ($e in $fd.equipment.Keys) { $v = $fd.equipment[$e]; $s += " $($e):0 `"$($v[0])`"`n $($e)_short:0 `"$($v[1])`"`n $($e)_desc:0 `"$($v[2])`"`n" }
    if ($s.Contains('""')) { throw "Empty string in $key" }
    [IO.File]::WriteAllText((Join-Path $Mod "localisation\russian\doc_$($key)_l_russian.yml"), $s, $withBom)
}

# ---------- Sprites ----------
foreach ($key in $Folders.Keys) {
    $fd = $Folders[$key]
    $s = "spriteTypes = {`n    # The $($fd.folder) (tools/arsenal/make_arsenal.ps1).`n"
    $s += "    spriteType = { name = `"GFX_doc_$($key)_folder_tab`" textureFile = `"gfx/interface/techtree/doc_$($key)_tab.dds`" noOfFrames = 2 }`n"
    $s += "    corneredTileSpriteType = { name = `"GFX_doc_$($key)_blueprint_bg`" textureFile = `"gfx/interface/techtree/doc_$($key)_grid.dds`" size = { x = 140 y = 140 } borderSize = { x = 0 y = 0 } tilingCenter = yes alwaystransparent = yes }`n"
    foreach ($t in $fd.techs) { $s += "    spriteType = { name = `"GFX_$($t.id)_medium`" textureFile = `"gfx/interface/technologies/doc_$key/$($t.id).dds`" }`n" }
    $s += "}`n"
    [IO.File]::WriteAllText((Join-Path $Mod "interface\doc_$key.gfx"), $s, $noBom)
}

# ---------- Folders in common/technology_tags ----------
function Set-Block([string]$text, [string]$name, [string]$block, [string]$anchor, [string]$nl) {
    $begin = "# DOC_ARSENAL $name BEGIN"; $end = "# DOC_ARSENAL $name END"
    $text = [regex]::Replace($text, "[ \t]*" + [regex]::Escape($begin) + "[\s\S]*?" + [regex]::Escape($end) + "[^\n]*\n", '')
    $i = $text.IndexOf($anchor); if ($i -lt 0) { throw "Anchor not found for $name" }
    $ls = $text.LastIndexOf("`n", $i) + 1
    $ins = ("`t" * 0) + $begin + "`n" + $block.TrimEnd() + "`n" + $end + "`n"
    $ins = $ins -replace "`r?`n", $nl
    return $text.Substring(0, $ls) + $ins + $text.Substring($ls)
}
function Read-Text([string]$p) { $t = [IO.File]::ReadAllText($p); $nl = if ($t.Contains("`r`n")) { "`r`n" } else { "`n" }; return @($t, $nl) }

$tagsPath = Join-Path $Mod 'common\technology_tags\00_technology.txt'
$r = Read-Text $tagsPath; $tags = $r[0]; $nl = $r[1]
foreach ($key in $Folders.Keys) {
    $fd = $Folders[$key]
    $block = "`t# Chaos of Decade: the $($fd.folder) - common/technologies/doc_$key.txt, tools/arsenal/make_arsenal.ps1.`n`t$($fd.folder) = {`n`t`tledger = army`n`t`tavailable = {`n`t`t`tOR = { $($fd.available) }`n`t`t}`n`t}"
    $tags = Set-Block $tags $fd.folder $block "`tland_doctrine_folder = {" $nl
}
[IO.File]::WriteAllText($tagsPath, $tags, $noBom)

# ---------- GUI ----------
$guiPath = Join-Path $Mod 'interface\countrytechtreeview.gui'
$r = Read-Text $guiPath; $gui = $r[0] -replace "`r`n", "`n"; $nl = $r[1]
$vpkItems = [regex]::Match($gui, '(?s)\tcontainerWindowType = \{\n\t\tname = "techtree_doc_vpk_folder_item".*?\n\tcontainerWindowType = \{\n\t\tname = "techtree_doc_vpk_folder_small_item".*?\n\t\}\n')
if (-not $vpkItems.Success) { throw 'VPK item templates not found' }
function TextBox([string]$name, [int]$x, [int]$y, [string]$font, [string]$text, [int]$w, [string]$format) {
    "`t`t`t`tinstantTextBoxType = {`n`t`t`t`t`tname = `"$name`"`n`t`t`t`t`tposition = { x = $x y = $y }`n`t`t`t`t`ttextureFile = `"`"`n`t`t`t`t`tfont = `"$font`"`n`t`t`t`t`tborderSize = { x = 0 y = 0 }`n`t`t`t`t`ttext = `"$text`"`n`t`t`t`t`tmaxWidth = $w`n`t`t`t`t`tmaxHeight = 40`n`t`t`t`t`tformat = $format`n`t`t`t`t`tOrientation = `"UPPER_LEFT`"`n`t`t`t`t}`n"
}
foreach ($key in $Folders.Keys) {
    $fd = $Folders[$key]; $up = $key.ToUpper()
    $maxX = ($fd.techs | ForEach-Object { $_.x } | Measure-Object -Maximum).Maximum
    $maxY = ($fd.techs | ForEach-Object { $_.y } | Measure-Object -Maximum).Maximum
    $W = 200 + $maxX * 70 + 260; $H = 120 + $maxY * 70 + 160
    $targets = @{}; foreach ($t in $fd.techs) { foreach ($p in $t.paths) { $targets[$p] = 1 } }
    $roots = @($fd.techs | Where-Object { -not $targets.ContainsKey($_.id) } | ForEach-Object { $_.id })
    $c = "`t`tcontainerWindowType = {`n`t`t`tname = `"$($fd.folder)`"`n`t`t`tposition = { x=0 y=47 }`n`t`t`tsize = { width = 100%% height = 100%% }`n"
    $c += "`t`t`tmargin = { top = 13 left = 13 bottom = 24 right = 25}`n`t`t`tdrag_scroll = { left middle }`n`t`t`tverticalScrollbar = `"right_vertical_slider`"`n`t`t`thorizontalScrollbar = `"bottom_horizontal_slider`"`n`t`t`tscroll_wheel_factor = 40`n`n"
    $c += "`t`t`tbackground = {`n`t`t`t`tname = `"Background`"`n`t`t`t`tquadTextureSprite =`"GFX_tiled_window_2b_border`"`n`t`t`t}`n`n"
    $c += "`t`t`tcontainerWindowType = {`n`t`t`t`tname = `"size_filler`"`n`t`t`t`tposition = { x=0 y=0 }`n`t`t`t`tsize = {`n`t`t`t`t`twidth = $W height = $H`n`t`t`t`t`tmin = { width = 100%% height = 100%% }`n`t`t`t`t}`n"
    $c += "`t`t`t`tbackground = {`n`t`t`t`t`tname = `"Background`"`n`t`t`t`t`tquadTextureSprite = `"GFX_doc_$($key)_blueprint_bg`"`n`t`t`t`t}`n"
    $c += TextBox "doc_$($key)_title" 24 14 'hoi_22tech' "DOC_$($up)_TITLE" 900 'left'
    foreach ($yr in $Years) { if ($yr[0] -le $maxY) { $c += TextBox "doc_$($key)_year_$($yr[0])" 24 (138 + $yr[0] * 70) 'hoi_36header' $yr[1] 110 'left' } }
    foreach ($hd in $fd.heads) { $c += TextBox "doc_$($key)_head_$($hd[0])" (200 + $hd[0] * 70 - 56) 62 'hoi_22tech' "DOC_$($up)_HEAD_$($hd[0])" 183 'centre' }
    $c += "`t`t`t}`n`n"
    foreach ($root in $roots) { $c += "`t`t`tgridboxtype = {`n`t`t`t`tname = `"$($root)_tree`"`n`t`t`t`tposition = { x = 200 y = 120 }`n`t`t`t`tsize = { width = $($W - 200) height = $($H - 120) }`n`t`t`t`tslotsize = { width = 70 height = 70 }`n`t`t`t`tformat = `"UP`"`n`t`t`t}`n" }
    $c += "`t`t}`n"
    $gui = Set-Block $gui "$($fd.folder)" $c "`t`tcontainerWindowType = {`n`t`t`tname = `"folder_tabs`"" "`n"
    $tab = "`t`t`tbuttonType = {`n`t`t`t`tposition = { x = 823 y = 0 }`n`t`t`t`tname = `"$($fd.folder)_tab`"`n`t`t`t`tquadTextureSprite = `"GFX_doc_$($key)_folder_tab`"`n`t`t`t`tframe = 1`n`t`t`t`tclicksound = ui_research_tab_infantry`n`t`t`t}"
    $gui = Set-Block $gui "$($fd.folder)_tab" $tab "`t`t`ticonType = {`n`t`t`t`tname = `"highlight_industry_folder`"" "`n"
    $items = "`t# Chaos of Decade: tech items of the $($fd.folder).`n" + $vpkItems.Value.Replace('techtree_doc_vpk_folder_', "techtree_$($fd.folder)_")
    $gui = Set-Block $gui "$($fd.folder)_items" $items "`t# Chaos of Decade: tech items of the VPK folder." "`n"
    "{0}: {1} technologies, roots {2}, sheet {3}x{4}" -f $fd.folder, $fd.techs.Count, ($roots -join ' '), $W, $H
}
[IO.File]::WriteAllText($guiPath, ($gui -replace "`n", $nl), $noBom)

}
# ---------- Icons and folder graphics ----------
if (-not $NoIcons) {
    $tt = Join-Path $Mod 'gfx\interface\techtree'
    foreach ($key in $Folders.Keys) {
        $fd = $Folders[$key]; Set-Palette $fd.palette
        $out = Join-Path $Mod "gfx\interface\technologies\doc_$key"
        if (-not (Test-Path $out)) { New-Item -ItemType Directory -Force $out | Out-Null }
        foreach ($t in $fd.techs) {
            if ($Only -and -not ($Only -contains $t.id)) { continue }
            Save-Dds (New-Blueprint $t.title $t.draw) (Join-Path $out "$($t.id).dds")
        }
        # The tab: the vanilla industry tab with the factory painted out and a gold emblem.
        $tab = Read-Dds (Join-Path $env:HOI4 'gfx\interface\techtree\techtree_industry_tab.dds')
        $g = [Drawing.Graphics]::FromImage($tab); $g.SmoothingMode = 'AntiAlias'
        foreach ($fr in 0, 1) {
            $ox = $fr * 91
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
            $cx = $ox + 45; $cy = 30
            if ($fd.emblem -eq 'star') {
                $pts = for ($i = 0; $i -lt 10; $i++) { $a = -[Math]::PI / 2 + $i * [Math]::PI / 5; $rr = if ($i % 2) { 5.5 } else { 13 }; PF ($cx + $rr * [Math]::Cos($a)) ($cy + $rr * [Math]::Sin($a)) }
                $g.FillPolygon($gold, [Drawing.PointF[]]$pts)
            } else {
                $pen = New-Object Drawing.Pen ([Drawing.Color]::FromArgb(255, 214, 160, 58)), 2.4
                $g.DrawEllipse($pen, $cx - 12, $cy - 12, 24, 24); $g.DrawEllipse($pen, $cx - 5, $cy - 12, 10, 24)
                $g.DrawLine($pen, $cx - 12, $cy, $cx + 12, $cy); $g.DrawLine($pen, $cx - 10, $cy - 6, $cx + 10, $cy - 6); $g.DrawLine($pen, $cx - 10, $cy + 6, $cx + 10, $cy + 6)
            }
        }
        $g.Dispose(); Save-Dds $tab (Join-Path $tt "doc_$($key)_tab.dds")
        # The grid of the drawing sheet: minor lines every 14 px, major every 70 px, the size of a tech slot.
        $tile = New-Object Drawing.Bitmap 140, 140, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
        $g = [Drawing.Graphics]::FromImage($tile); $g.Clear((PC tile))
        for ($i = 0; $i -lt 140; $i += 14) {
            $pen = New-Object Drawing.Pen (PC grid $(if ($i % 70 -eq 0) { 90 } else { 34 })), 1
            $g.DrawLine($pen, $i, 0, $i, 139); $g.DrawLine($pen, 0, $i, 139, $i)
        }
        $g.Dispose(); Save-Dds $tile (Join-Path $tt "doc_$($key)_grid.dds")
    }
    if ($Preview) {
        $list = @(); foreach ($key in $Folders.Keys) { foreach ($t in $Folders[$key].techs) { if (-not $Only -or $Only -contains $t.id) { $list += , @($key, $t.id) } } }
        $cols = 7; $rows = [int][Math]::Ceiling($list.Count / $cols)
        $sheet = New-Object Drawing.Bitmap (160 * $cols), (66 * $rows)
        $g = [Drawing.Graphics]::FromImage($sheet); $g.Clear([Drawing.Color]::FromArgb(255, 40, 40, 40))
        $i = 0
        foreach ($e in $list) { $g.DrawImage((Read-Dds (Join-Path $Mod "gfx\interface\technologies\doc_$($e[0])\$($e[1]).dds")), ($i % $cols) * 160 + 5, [Math]::Floor($i / $cols) * 66 + 4); $i++ }
        $sheet.Save($Preview)
    }
}
Set-Palette green
