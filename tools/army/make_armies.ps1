# Orders of battle of 1991 (replaces tools/vpk/make_oob.ps1):
#  - the Soviet Army on 1 January 1991, about 1.3 million men in the field. The divisions of the centre
#    (Moscow, the garrisons that stay Russian) are in history/units/DOC_SOV_1991.txt, the groups of forces in
#    Germany and Poland in DOC_SOV_1991_groups.txt (loaded at the start, after the access is given), and the
#    divisions stationed in each republic are created at the start by events/docarmy_union.txt with one id per
#    republic. When a republic leaves the Union, doc_army_split (common/scripted_effects/doc_vpk_army.txt)
#    deletes these divisions and the republic loads the same divisions from DOC_<TAG>_1991.txt.
#  - the US Army and Marine Corps (DOC_USA_1991 at home, DOC_USA_1991_abroad in Germany, Korea and Japan,
#    DOC_USA_1991_return and _remnants for the troops coming back from the Gulf);
#  - the UN mandate force of the Gulf War (DOC_UNM_1991) and the Iraqi army (DOC_IRQ_1991, and the troops in
#    Kuwait created at the start of the war by events/docgulf_units.txt).
# A location is a state id (its largest victory point, else its first province) or 'p<province>'. Every location
# is checked against the owners of history/states: a division in another country's province stops the script.
param([string]$Mod = (Join-Path $PSScriptRoot '..\..\chaos_of_decade'))
$ErrorActionPreference = 'Stop'
$Mod = (Resolve-Path $Mod).Path
$bom = New-Object Text.UTF8Encoding $true
$noBom = New-Object Text.UTF8Encoding $false

# ---------- Map: owners of provinces, the main province of each state ----------
$owner = @{}; $main = @{}; $stateOwner = @{}; $stateOf = @{}
foreach ($f in Get-ChildItem (Join-Path $Mod 'history\states') -Filter *.txt) {
    $t = [IO.File]::ReadAllText($f.FullName)
    $id = [int][regex]::Match($t, '\bid\s*=\s*(\d+)').Groups[1].Value
    $o = [regex]::Match($t, 'owner\s*=\s*([A-Z0-9]{3})').Groups[1].Value
    $provs = @([regex]::Match($t, 'provinces\s*=\s*\{([^}]*)\}').Groups[1].Value -split '\s+' | Where-Object { $_ -match '^\d+$' } | ForEach-Object { [int]$_ })
    foreach ($p in $provs) { $owner[$p] = $o; $stateOf[$p] = $id }
    $best = $null; $bv = -1
    foreach ($m in [regex]::Matches($t, 'victory_points\s*=\s*\{\s*(\d+)\s+([\d.]+)')) { if ([double]$m.Groups[2].Value -gt $bv) { $bv = [double]$m.Groups[2].Value; $best = [int]$m.Groups[1].Value } }
    if (-not $best -or -not ($provs -contains $best)) { $best = $provs[0] }
    $main[$id] = $best; $stateOwner[$id] = $o
}
function Loc($l) { if ("$l" -match '^p(\d+)$') { return [int]$Matches[1] }; if (-not $main.ContainsKey([int]$l)) { throw "No state $l" }; return $main[[int]$l] }

# ---------- Manpower of the battalions and companies (vanilla common/units) ----------
$MP = @{ infantry = 1000; motorized = 1200; mechanized = 1200; modern_armor = 500; paratrooper = 1000; marine = 1000; mountaineers = 1000
    artillery_brigade = 500; rocket_artillery_brigade = 500; anti_air_brigade = 500; anti_tank_brigade = 500; recon = 500; engineer = 300
    signal_company = 500; logistics_company = 500; maintenance_company = 500; field_hospital = 500; anti_air = 300; artillery = 300; military_police = 500; anti_tank = 300 }

# ---------- Templates: name, icon (template_counter), priority, regiments by column, support ----------
$Tpl = @{}
function T([string]$key, [string]$name, [int]$counter, [int]$prio, [object[]]$cols, [string[]]$sup) { $Tpl[$key] = @{ name = $name; counter = $counter; prio = $prio; cols = $cols; sup = $sup } }
# The Soviet Army and its successors (icons 122-135, tools/vpk/make_division_icons.ps1).
T msd 'Мотострелковая дивизия' 122 1 @(@('mechanized', 3), @('mechanized', 3), @('modern_armor', 2), @('artillery_brigade', 2)) @('recon', 'engineer', 'signal_company', 'logistics_company', 'anti_air')
T gmsd 'Гвардейская мотострелковая дивизия' 134 2 @(@('mechanized', 3), @('mechanized', 3), @('modern_armor', 2), @('artillery_brigade', 2, 'rocket_artillery_brigade', 1)) @('recon', 'engineer', 'signal_company', 'logistics_company', 'anti_air')
T td 'Танковая дивизия' 123 1 @(@('modern_armor', 3), @('modern_armor', 3), @('mechanized', 3), @('artillery_brigade', 1)) @('recon', 'engineer', 'signal_company', 'maintenance_company', 'logistics_company')
T vdd 'Воздушно-десантная дивизия' 124 2 @(@('paratrooper', 3), @('paratrooper', 3), @('artillery_brigade', 1)) @('recon', 'engineer', 'anti_air')
T pulad 'Пулемётно-артиллерийская дивизия' 126 0 @(@('infantry', 3), @('infantry', 3), @('artillery_brigade', 2)) @('engineer', 'artillery')
T odon 'Дивизия оперативного назначения' 130 1 @(@('motorized', 3), @('motorized', 3)) @('recon', 'engineer')
T cadre 'Кадрированная мотострелковая дивизия' 133 0 @(@('motorized', 3), @('artillery_brigade', 1)) @('engineer')
T art 'Артиллерийская дивизия' 127 0 @(@('motorized', 2), @('artillery_brigade', 3), @('artillery_brigade', 1, 'rocket_artillery_brigade', 2)) @('recon', 'engineer', 'signal_company')
T vol 'Добровольческая дивизия' 135 0 @(@('infantry', 3), @('infantry', 3)) @('engineer')
T mtn 'Горнострелковая дивизия' 132 1 @(@('mountaineers', 3), @('mountaineers', 3), @('artillery_brigade', 1)) @('engineer', 'recon')
# The United States (icons 136-142, tools/army/make_division_icons.ps1).
T us_ad 'Бронетанковая дивизия' 136 2 @(@('modern_armor', 3), @('modern_armor', 3), @('mechanized', 4), @('artillery_brigade', 2, 'rocket_artillery_brigade', 1)) @('recon', 'engineer', 'maintenance_company', 'logistics_company', 'anti_air')
T us_mech 'Механизированная пехотная дивизия' 137 2 @(@('mechanized', 3), @('mechanized', 3), @('modern_armor', 4), @('artillery_brigade', 2, 'rocket_artillery_brigade', 1)) @('recon', 'engineer', 'maintenance_company', 'logistics_company', 'anti_air')
T us_cav 'Кавалерийская дивизия' 142 2 @(@('modern_armor', 3), @('modern_armor', 2), @('mechanized', 4), @('artillery_brigade', 2, 'rocket_artillery_brigade', 1)) @('recon', 'engineer', 'maintenance_company', 'logistics_company', 'anti_air')
T us_acr 'Бронекавалерийский полк' 142 1 @(@('modern_armor', 3), @('mechanized', 3), @('artillery_brigade', 1)) @('recon', 'engineer', 'anti_air')
T us_abn 'Воздушно-десантная дивизия' 138 2 @(@('paratrooper', 3), @('paratrooper', 3), @('paratrooper', 3), @('artillery_brigade', 1)) @('recon', 'engineer', 'signal_company', 'logistics_company', 'anti_air')
T us_aaslt 'Воздушно-штурмовая дивизия' 139 2 @(@('paratrooper', 3), @('paratrooper', 3), @('paratrooper', 3), @('artillery_brigade', 1, 'anti_tank_brigade', 1)) @('recon', 'engineer', 'signal_company', 'logistics_company', 'anti_air')
T us_light 'Лёгкая пехотная дивизия' 140 1 @(@('infantry', 3), @('infantry', 3), @('infantry', 3), @('artillery_brigade', 1)) @('recon', 'engineer', 'signal_company', 'logistics_company')
T us_mtn 'Горная дивизия' 132 1 @(@('mountaineers', 3), @('mountaineers', 3), @('mountaineers', 3), @('artillery_brigade', 1)) @('recon', 'engineer', 'signal_company', 'logistics_company')
T us_mot 'Моторизованная пехотная дивизия' 137 1 @(@('motorized', 3), @('motorized', 3), @('artillery_brigade', 2, 'anti_tank_brigade', 1)) @('recon', 'engineer', 'signal_company', 'logistics_company', 'anti_air')
T us_mar 'Дивизия морской пехоты' 141 2 @(@('marine', 3), @('marine', 3), @('marine', 3), @('modern_armor', 2, 'artillery_brigade', 2)) @('recon', 'engineer', 'signal_company', 'logistics_company', 'anti_air')
T us_ng 'Пехотная дивизия Национальной гвардии' 140 0 @(@('mechanized', 3), @('mechanized', 3), @('modern_armor', 2), @('artillery_brigade', 2)) @('recon', 'engineer', 'logistics_company')
T us_ngad 'Бронетанковая дивизия Национальной гвардии' 136 0 @(@('modern_armor', 3), @('modern_armor', 3), @('mechanized', 3), @('artillery_brigade', 2)) @('recon', 'engineer', 'logistics_company')
T us_bde 'Отдельная пехотная бригада' 140 0 @(@('infantry', 3), @('artillery_brigade', 1)) @('recon', 'engineer')
# The UN mandate force (icons 136-143).
T un_ad 'Бронетанковая дивизия США' 136 2 $Tpl.us_ad.cols $Tpl.us_ad.sup
T un_mech 'Механизированная дивизия США' 137 2 $Tpl.us_mech.cols $Tpl.us_mech.sup
T un_cav 'Кавалерийская дивизия США' 142 2 $Tpl.us_cav.cols $Tpl.us_cav.sup
T un_acr 'Бронекавалерийский полк США' 142 1 $Tpl.us_acr.cols $Tpl.us_acr.sup
T un_abn 'Воздушно-десантная дивизия США' 138 2 $Tpl.us_abn.cols $Tpl.us_abn.sup
T un_aaslt 'Воздушно-штурмовая дивизия США' 139 2 $Tpl.us_aaslt.cols $Tpl.us_aaslt.sup
T un_mar 'Дивизия морской пехоты США' 141 2 $Tpl.us_mar.cols $Tpl.us_mar.sup
T un_uk 'Британская бронетанковая дивизия' 136 2 @(@('modern_armor', 3), @('modern_armor', 1), @('mechanized', 3), @('artillery_brigade', 2, 'rocket_artillery_brigade', 1)) @('recon', 'engineer', 'maintenance_company', 'logistics_company', 'anti_air')
T un_fr 'Французская лёгкая бронетанковая дивизия' 143 1 @(@('motorized', 3), @('modern_armor', 2), @('paratrooper', 2), @('artillery_brigade', 1, 'anti_tank_brigade', 1)) @('recon', 'engineer', 'signal_company', 'logistics_company', 'anti_air')
T un_arab_ad 'Арабская бронетанковая дивизия' 143 1 @(@('modern_armor', 3), @('modern_armor', 2), @('mechanized', 3), @('artillery_brigade', 2)) @('recon', 'engineer', 'logistics_company', 'anti_air')
T un_arab_mech 'Арабская механизированная дивизия' 143 1 @(@('mechanized', 3), @('mechanized', 3), @('modern_armor', 2), @('artillery_brigade', 2)) @('recon', 'engineer', 'logistics_company', 'anti_air')
T un_kuw 'Бригады Кувейта' 143 0 @(@('motorized', 3), @('modern_armor', 1), @('artillery_brigade', 1)) @('recon', 'engineer')
# Iraq (icons 144-146).
T rg_ad 'Бронетанковая дивизия Республиканской гвардии' 145 2 @(@('modern_armor', 3), @('modern_armor', 3), @('mechanized', 4), @('artillery_brigade', 2, 'rocket_artillery_brigade', 1)) @('recon', 'engineer', 'signal_company', 'logistics_company', 'anti_air')
T rg_mech 'Механизированная дивизия Республиканской гвардии' 145 2 @(@('mechanized', 3), @('mechanized', 3), @('modern_armor', 3), @('artillery_brigade', 2)) @('recon', 'engineer', 'signal_company', 'logistics_company', 'anti_air')
T rg_inf 'Пехотная дивизия Республиканской гвардии' 145 1 @(@('motorized', 3), @('motorized', 3), @('artillery_brigade', 2)) @('recon', 'engineer', 'anti_air')
T rg_sf 'Дивизия спецназа Республиканской гвардии' 145 1 @(@('paratrooper', 3), @('paratrooper', 3)) @('recon', 'engineer')
T iq_ad 'Бронетанковая дивизия' 144 1 @(@('modern_armor', 3), @('modern_armor', 2), @('mechanized', 3), @('artillery_brigade', 2)) @('recon', 'engineer', 'logistics_company', 'anti_air')
T iq_mech 'Механизированная дивизия' 144 1 @(@('mechanized', 3), @('mechanized', 3), @('modern_armor', 2), @('artillery_brigade', 2)) @('recon', 'engineer', 'logistics_company', 'anti_air')
T iq_inf 'Пехотная дивизия' 146 0 @(@('infantry', 3), @('infantry', 3), @('artillery_brigade', 1)) @('engineer')

function Men([string]$k) { $n = 0; foreach ($c in $Tpl[$k].cols) { for ($i = 0; $i -lt $c.Count; $i += 2) { $n += $MP[$c[$i]] * $c[$i + 1] } }; foreach ($s in $Tpl[$k].sup) { $n += $MP[$s] }; $n }

# ---------- Divisions: template, name, location, experience, equipment, optional tank variant ----------
function D([string]$tpl, [string]$name, $loc, [double]$xp, [double]$eq, [string]$variant = '') { , @($tpl, $name, $loc, $xp, 1.0, $variant) }

# ===== The Soviet Army =====
# The centre: Moscow and the garrisons that stay Russian after the division (the Baltic states, the 14th Army
# in Transnistria, the 201st in Tajikistan, Gyumri, Ganja and the 31st Corps in Georgia).
$SOV_CENTRE = @(
    (D gmsd '2-я гвардейская Таманская мотострелковая дивизия' 219 0.5 1.0), (D td '4-я гвардейская Кантемировская танковая дивизия' 219 0.5 1.0)
    (D odon 'Отдельная дивизия оперативного назначения им. Дзержинского' 219 0.4 0.9), (D art '34-я артиллерийская дивизия' 219 0.3 0.8)
    (D gmsd '3-я гвардейская мотострелковая дивизия' 188 0.2 0.7), (D msd '107-я мотострелковая дивизия' 784 0.3 0.7)
    (D vdd '7-я гвардейская воздушно-десантная дивизия' 11 0.5 0.9), (D gmsd '144-я гвардейская мотострелковая дивизия' 812 0.2 0.7)
    (D gmsd '59-я гвардейская мотострелковая дивизия' 78 0.3 0.7), (D msd '201-я мотострелковая дивизия' 742 0.4 0.8)
    (D msd '127-я мотострелковая дивизия' 230 0.2 0.6), (D vdd '104-я гвардейская воздушно-десантная дивизия' 229 0.5 0.9)
    (D gmsd '10-я гвардейская мотострелковая дивизия' 231 0.2 0.6), (D msd '145-я мотострелковая дивизия' 826 0.2 0.6), (D msd '147-я мотострелковая дивизия' 231 0.2 0.6)
)
# The Western Group of Forces in Germany and the Northern Group in Poland.
$SOV_GROUPS = @(
    (D td '9-я танковая дивизия' 65 0.4 0.9), (D td '11-я гвардейская танковая дивизия' 65 0.4 0.9), (D gmsd '20-я гвардейская мотострелковая дивизия' 65 0.4 0.9)
    (D td '16-я гвардейская танковая дивизия' 61 0.4 0.9), (D msd '21-я мотострелковая дивизия' 64 0.4 0.9), (D gmsd '94-я гвардейская мотострелковая дивизия' 61 0.4 0.9), (D msd '207-я мотострелковая дивизия' 64 0.4 0.9)
    (D td '7-я гвардейская танковая дивизия' 64 0.4 0.9), (D td '10-я гвардейская Уральско-Львовская танковая дивизия' 64 0.4 0.9), (D td '12-я гвардейская танковая дивизия' 62 0.4 0.9), (D td '47-я гвардейская танковая дивизия' 64 0.4 0.9)
    (D gmsd '27-я гвардейская мотострелковая дивизия' 65 0.4 0.9), (D gmsd '39-я гвардейская мотострелковая дивизия' 65 0.4 0.9), (D gmsd '57-я гвардейская мотострелковая дивизия' 65 0.4 0.9), (D td '79-я гвардейская танковая дивизия' 65 0.4 0.9)
    (D td '25-я танковая дивизия' 64 0.4 0.9), (D msd '35-я мотострелковая дивизия' 64 0.4 0.9), (D td '90-я гвардейская танковая дивизия' 64 0.4 0.9)
    , (D td '20-я гвардейская танковая дивизия' 66 0.3 0.8)
)
# The republics: the divisions stationed on their territory, which they take when they leave the Union.
$C = [ordered]@{}
$C['RSR'] = @(
    (D gmsd '45-я гвардейская мотострелковая дивизия' 195 0.3 0.7), (D gmsd '64-я гвардейская мотострелковая дивизия' 244 0.3 0.7), (D msd '131-я мотострелковая дивизия' 213 0.2 0.6)
    (D cadre '54-я мотострелковая дивизия' 147 0.2 0.5), (D cadre '111-я мотострелковая дивизия' 215 0.2 0.5), (D cadre '77-я гвардейская мотострелковая дивизия' 214 0.2 0.5)
    (D vdd '76-я гвардейская воздушно-десантная дивизия' 208 0.5 0.9), (D art '2-я гвардейская артиллерийская дивизия' 244 0.3 0.7)
    (D vdd '106-я гвардейская воздушно-десантная дивизия' 223 0.5 0.9), (D td '31-я танковая дивизия' 252 0.3 0.7)
    (D cadre 'Кадрированная мотострелковая дивизия (Воронеж)' 240 0.1 0.5), (D cadre 'Кадрированная мотострелковая дивизия (Тверь)' 247 0.1 0.5), (D cadre 'Кадрированная мотострелковая дивизия (Ярославль)' 248 0.1 0.5)
    (D msd '19-я мотострелковая дивизия' 828 0.3 0.7), (D msd '9-я мотострелковая дивизия' 234 0.2 0.6), (D gmsd '14-я гвардейская мотострелковая дивизия' 218 0.2 0.6)
    (D cadre '42-я гвардейская учебная мотострелковая дивизия' 821 0.2 0.5), (D cadre 'Кадрированная мотострелковая дивизия (Астрахань)' 236 0.1 0.5), (D cadre 'Кадрированная мотострелковая дивизия (Ставрополь)' 235 0.1 0.5)
    , (D art 'Артиллерийская дивизия (Ростов-на-Дону)' 218 0.2 0.6)
    (D msd '34-я мотострелковая дивизия' 653 0.2 0.6), (D cadre 'Кадрированная мотострелковая дивизия (Казань)' 249 0.1 0.5), (D cadre 'Кадрированная мотострелковая дивизия (Самара)' 251 0.1 0.5)
    (D cadre 'Кадрированная мотострелковая дивизия (Пермь)' 398 0.1 0.5), (D cadre 'Кадрированная мотострелковая дивизия (Оренбург)' 582 0.1 0.5)
    (D msd '85-я мотострелковая дивизия' 570 0.2 0.6), (D cadre 'Кадрированная мотострелковая дивизия (Омск)' 569 0.1 0.5), (D cadre 'Кадрированная мотострелковая дивизия (Барнаул)' 568 0.1 0.5)
    (D cadre 'Кадрированная мотострелковая дивизия (Красноярск)' 566 0.1 0.5), (D cadre 'Кадрированная мотострелковая дивизия (Томск)' 578 0.1 0.5)
    (D td '5-я гвардейская Донская танковая дивизия' 564 0.3 0.7), (D msd '29-я мотострелковая дивизия' 563 0.2 0.6), (D msd '91-я мотострелковая дивизия' 565 0.2 0.6)
    (D msd '52-я мотострелковая дивизия' 561 0.2 0.6), (D td '2-я гвардейская танковая дивизия' 561 0.3 0.7), (D gmsd '122-я гвардейская мотострелковая дивизия' 575 0.2 0.6)
    (D gmsd '245-я гвардейская мотострелковая дивизия' 567 0.2 0.6), (D cadre 'Кадрированная мотострелковая дивизия (Улан-Удэ)' 567 0.1 0.5), (D cadre 'Кадрированная мотострелковая дивизия (Борзя)' 565 0.1 0.5)
    (D gmsd '81-я гвардейская мотострелковая дивизия' 409 0.3 0.7), (D msd '40-я мотострелковая дивизия' 408 0.3 0.7), (D msd '270-я мотострелковая дивизия' 409 0.2 0.6)
    (D td '21-я танковая дивизия' 657 0.2 0.6), (D msd '73-я мотострелковая дивизия' 560 0.2 0.6), (D cadre 'Кадрированная мотострелковая дивизия (Уссурийск)' 408 0.1 0.5)
    (D msd '33-я мотострелковая дивизия' 537 0.2 0.6), (D msd '79-я мотострелковая дивизия' 655 0.2 0.6), (D pulad '18-я пулемётно-артиллерийская дивизия' 537 0.2 0.6)
    , (D cadre 'Кадрированная мотострелковая дивизия (Магадан)' 874 0.1 0.5)
    (D gmsd '1-я гвардейская мотострелковая дивизия' 763 0.3 0.8), (D gmsd '18-я гвардейская мотострелковая дивизия' 763 0.3 0.8), (D td '40-я гвардейская танковая дивизия' 763 0.3 0.8)
    , (D cadre 'Кадрированная мотострелковая дивизия (Гусев)' 763 0.1 0.5)
)
$C['UKR'] = @(
    (D msd '25-я мотострелковая дивизия' 225 0.2 0.6), (D td '41-я гвардейская танковая дивизия' 203 0.2 0.6), (D msd '72-я мотострелковая дивизия' 202 0.3 0.7)
    (D td '17-я гвардейская танковая дивизия' 226 0.3 0.7), (D td '75-я гвардейская танковая дивизия' 221 0.3 0.7), (D gmsd '93-я гвардейская мотострелковая дивизия' 227 0.2 0.6)
    (D td '23-я танковая дивизия' 201 0.2 0.6), (D td '30-я гвардейская танковая дивизия' 200 0.3 0.8), (D td '117-я гвардейская танковая дивизия' 198 0.2 0.6)
    (D td '51-я гвардейская танковая дивизия' 93 0.2 0.6), (D gmsd '97-я гвардейская мотострелковая дивизия' 199 0.2 0.6), (D msd '161-я мотострелковая дивизия' 199 0.2 0.6)
    (D gmsd '70-я гвардейская мотострелковая дивизия' 80 0.2 0.6), (D gmsd '128-я гвардейская мотострелковая дивизия' 73 0.3 0.8), (D gmsd '24-я гвардейская Железная мотострелковая дивизия' 91 0.3 0.8)
    (D cadre '287-я мотострелковая дивизия' 89 0.2 0.5), (D gmsd '28-я гвардейская мотострелковая дивизия' 192 0.3 0.7), (D gmsd '92-я гвардейская мотострелковая дивизия' 197 0.2 0.6)
    (D msd '180-я мотострелковая дивизия' 766 0.2 0.6), (D msd '126-я мотострелковая дивизия' 137 0.2 0.6), (D vdd '98-я гвардейская воздушно-десантная дивизия' 766 0.5 0.9)
    , (D art '26-я артиллерийская дивизия' 91 0.2 0.6)
)
$C['BLR'] = @(
    (D gmsd '120-я гвардейская мотострелковая дивизия' 206 0.3 0.8), (D td '8-я гвардейская танковая дивизия' 206 0.3 0.8), (D td '29-я танковая дивизия' 194 0.2 0.7)
    (D td '37-я гвардейская танковая дивизия' 207 0.2 0.7), (D vdd '103-я гвардейская воздушно-десантная дивизия' 207 0.5 0.9), (D td '193-я танковая дивизия' 241 0.2 0.7)
    (D gmsd '50-я гвардейская мотострелковая дивизия' 204 0.2 0.7), (D td '6-я гвардейская танковая дивизия' 95 0.2 0.7), (D td '34-я гвардейская танковая дивизия' 96 0.2 0.6)
    (D td '3-я гвардейская танковая дивизия' 96 0.2 0.6), (D art '51-я гвардейская артиллерийская дивизия' 94 0.2 0.6)
)
$C['KAZ'] = @((D msd '68-я мотострелковая дивизия' 586 0.2 0.6), (D td '78-я танковая дивизия' 588 0.2 0.6), (D cadre '203-я мотострелковая дивизия' 590 0.2 0.5), (D msd '71-я мотострелковая дивизия' 589 0.2 0.6), (D cadre 'Кадрированная мотострелковая дивизия (Алма-Ата)' 583 0.1 0.5))
$C['UZB'] = @((D msd '108-я мотострелковая дивизия' 585 0.4 0.7), (D cadre '360-я мотострелковая дивизия' 585 0.2 0.5), (D cadre 'Кадрированная мотострелковая дивизия (Самарканд)' 830 0.1 0.5))
$C['TMS'] = @((D msd '84-я мотострелковая дивизия' 584 0.2 0.6), (D cadre '88-я мотострелковая дивизия' 584 0.2 0.5), (D cadre '58-я мотострелковая дивизия' 832 0.2 0.5))
$C['KYR'] = @(, (D mtn '8-я гвардейская мотострелковая дивизия им. Панфилова' 732 0.2 0.6))
$C['AZR'] = @((D gmsd '23-я гвардейская мотострелковая дивизия' 229 0.2 0.7), (D msd '295-я мотострелковая дивизия' 229 0.2 0.6), (D msd '60-я мотострелковая дивизия' 229 0.2 0.6), (D msd '75-я мотострелковая дивизия' 229 0.2 0.6))
$C['ARM'] = @((D msd '164-я мотострелковая дивизия' 230 0.2 0.6), (D msd '15-я мотострелковая дивизия' 230 0.2 0.6))
$C['MOL'] = @(, (D gmsd '86-я гвардейская мотострелковая дивизия' 78 0.2 0.6))
$Ids = @{ RSR = 9101; UKR = 9102; BLR = 9103; KAZ = 9104; UZB = 9105; TMS = 9106; KYR = 9107; AZR = 9108; ARM = 9109; MOL = 9110 }
# Republics without Soviet divisions of their own: national guards and volunteers.
$VOL = [ordered]@{
    GEO = @((D vol 'Национальная гвардия Грузии' 231 0.3 0.5), (D vol 'Мхедриони' 231 0.2 0.4))
    TAJ = @(, (D vol 'Народный фронт Таджикистана' 742 0.2 0.4))
    LIT = @(, (D vol 'Добровольческие силы охраны края' 784 0.2 0.5))
    LAT = @(, (D vol 'Земессардзе' 808 0.2 0.5))
    EST = @(, (D vol 'Кайтселийт' 812 0.2 0.5))
}

# ===== The United States =====
$USA_HOME = @(
    (D us_ad '2-я бронетанковая дивизия «Ад на колёсах»' 375 0.3 0.9), (D us_mech '4-я пехотная дивизия' 382 0.3 0.9), (D us_mech '5-я пехотная дивизия' 371 0.3 0.9)
    (D us_light '7-я пехотная дивизия' 378 0.3 0.9), (D us_mot '9-я пехотная дивизия' 386 0.3 0.9), (D us_mtn '10-я горная дивизия' 358 0.3 0.9)
    (D us_light '6-я пехотная дивизия' 463 0.3 0.9), (D us_light '25-я пехотная дивизия «Тропическая молния»' 629 0.3 0.9), (D us_mar '4-я дивизия морской пехоты' 371 0.2 0.8)
    (D us_ng '26-я пехотная дивизия «Янки»' 357 0.1 0.7), (D us_ng '28-я пехотная дивизия' 360 0.1 0.7), (D us_light '29-я пехотная дивизия' 362 0.1 0.7)
    (D us_ng '34-я пехотная дивизия «Красный бык»' 391 0.1 0.7), (D us_ng '35-я пехотная дивизия' 383 0.1 0.7), (D us_ng '38-я пехотная дивизия' 396 0.1 0.7)
    (D us_ng '40-я пехотная дивизия' 378 0.1 0.7), (D us_ng '42-я пехотная дивизия «Радуга»' 358 0.1 0.7), (D us_ng '47-я пехотная дивизия' 395 0.1 0.7)
    (D us_ngad '49-я бронетанковая дивизия' 375 0.1 0.7), (D us_ngad '50-я бронетанковая дивизия' 359 0.1 0.7)
)
$USA_ABROAD = @(
    (D us_mech '3-я пехотная дивизия' 54 0.3 0.9), (D us_mech '8-я пехотная дивизия' 51 0.3 0.9), (D us_acr '11-й бронекавалерийский полк' 55 0.4 0.9), (D us_bde 'Берлинская бригада' 64 0.3 0.9)
    (D us_mech '2-я пехотная дивизия' 525 0.3 0.9), (D us_mar '3-я дивизия морской пехоты' 526 0.3 0.9)
)
$USA_RETURN = @(
    (D us_ad '1-я бронетанковая дивизия «Старое железо»' 54 0.5 0.9), (D us_ad '3-я бронетанковая дивизия «Наконечник копья»' 55 0.5 0.9), (D us_mech '1-я пехотная дивизия «Большая красная единица»' 383 0.5 0.9)
    (D us_cav '1-я кавалерийская дивизия' 375 0.5 0.9), (D us_mech '24-я пехотная дивизия' 365 0.5 0.9), (D us_abn '82-я воздушно-десантная дивизия' 363 0.5 0.9)
    (D us_aaslt '101-я воздушно-штурмовая дивизия' 369 0.5 0.9), (D us_acr '2-й бронекавалерийский полк' 54 0.5 0.9), (D us_acr '3-й бронекавалерийский полк' 375 0.5 0.9)
    (D us_mar '1-я дивизия морской пехоты' 378 0.5 0.9), (D us_mar '2-я дивизия морской пехоты' 363 0.5 0.9), (D us_acr 'Тигровая бригада' 375 0.5 0.9)
)
$USA_REMNANTS = @($USA_RETURN | Select-Object -First 7 | ForEach-Object { , @($_[0], $_[1], $_[2], 0.4, 0.4, '') })

# ===== The UN mandate force: VII and XVIII Corps, the Marines, the British, the French and the Arab commands =====
$UNM = @(
    (D un_ad '1-я бронетанковая дивизия США' p13367 0.5 1.0 'M1A1HA Abrams'), (D un_ad '3-я бронетанковая дивизия США' p13367 0.5 1.0 'M1A1HA Abrams')
    (D un_mech '1-я пехотная дивизия США' p13367 0.5 1.0 'M1A1 Abrams'), (D un_cav '1-я кавалерийская дивизия США' p13367 0.5 1.0 'M1A1 Abrams')
    (D un_acr '2-й бронекавалерийский полк США' p13367 0.6 1.0 'M1A1 Abrams'), (D un_mech '24-я пехотная дивизия США' p13367 0.5 1.0 'M1A1 Abrams')
    (D un_abn '82-я воздушно-десантная дивизия США' p13367 0.6 1.0), (D un_aaslt '101-я воздушно-штурмовая дивизия США' p13367 0.6 1.0)
    (D un_acr '3-й бронекавалерийский полк США' p13367 0.5 1.0 'M1A1 Abrams'), (D un_mar '1-я дивизия морской пехоты США' p13367 0.5 1.0 'M60A1')
    (D un_mar '2-я дивизия морской пехоты США' p13367 0.5 1.0 'M60A1'), (D un_acr 'Тигровая бригада 2-й бронетанковой дивизии' p13367 0.5 1.0 'M1A1 Abrams')
    (D un_uk '1-я британская бронетанковая дивизия' p13367 0.5 1.0 'Challenger 1'), (D un_fr '6-я французская лёгкая бронетанковая дивизия «Даге»' p13367 0.5 1.0 'AMX-30B2')
    (D un_arab_mech '3-я египетская механизированная дивизия' p13367 0.3 0.9 'M60A1'), (D un_arab_ad '4-я египетская бронетанковая дивизия' p13367 0.3 0.9 'M60A1')
    (D un_arab_ad '9-я сирийская бронетанковая дивизия' p13367 0.3 0.9 'T-62'), (D un_arab_mech 'Группа «Север» Объединённого командования' p13367 0.3 0.9 'M60A1')
    (D un_arab_mech 'Группа «Восток» Объединённого командования' p13367 0.3 0.9 'M60A1'), (D un_kuw 'Бригады «Шахид» и «Тахрир»' p13367 0.3 0.8 'M-84')
)

# ===== Iraq =====
$IRQ_ARMY = @(
    # Republican Guard, between Basra and the border of Kuwait.
    (D rg_ad 'Бронетанковая дивизия «Хаммурапи»' 1011 0.5 0.9 'Т-72М «Асад Бабиль»'), (D rg_ad 'Бронетанковая дивизия «Медина»' 1011 0.5 0.9 'Т-72М «Асад Бабиль»')
    (D rg_mech 'Механизированная дивизия «Таваккальна»' p2089 0.5 0.9 'Т-72М «Асад Бабиль»'), (D rg_inf 'Пехотная дивизия «Аль-Фао»' p12726 0.4 0.8)
    (D rg_inf 'Пехотная дивизия «Аднан»' p8001 0.4 0.8), (D rg_inf 'Пехотная дивизия «Навуходоносор»' p2089 0.4 0.8), (D rg_inf 'Пехотная дивизия «Багдад»' 291 0.4 0.8)
    , (D rg_sf 'Дивизия спецназа Республиканской гвардии' 291 0.5 0.8)
    # VII Corps and the Jihad Corps west of Kuwait.
    (D iq_inf '25-я пехотная дивизия' p13368 0.2 0.6), (D iq_inf '26-я пехотная дивизия' p13368 0.2 0.6), (D iq_inf '27-я пехотная дивизия' p13368 0.2 0.6)
    (D iq_inf '31-я пехотная дивизия' p13368 0.2 0.6), (D iq_inf '45-я пехотная дивизия' p13368 0.2 0.6), (D iq_inf '48-я пехотная дивизия' p13368 0.2 0.6)
    (D iq_ad '52-я бронетанковая дивизия' p13368 0.3 0.7 'Т-55'), (D iq_ad '10-я бронетанковая дивизия' p13368 0.3 0.7 'Т-62'), (D iq_ad '12-я бронетанковая дивизия' p13368 0.3 0.7 'Т-55')
    # The east (II and III Corps behind the Iranian border) and the capital.
    (D iq_inf '2-я пехотная дивизия' p78 0.2 0.6), (D iq_inf '15-я пехотная дивизия' p7977 0.2 0.6), (D iq_mech '51-я механизированная дивизия' p2004 0.3 0.7 'Т-55')
    (D iq_inf '19-я пехотная дивизия' 291 0.2 0.6), (D iq_inf '32-я пехотная дивизия' 291 0.2 0.6)
    # The north (I and V Corps against the Kurds).
    (D iq_inf '4-я пехотная дивизия' 676 0.2 0.6), (D iq_inf '24-я пехотная дивизия' 676 0.2 0.6), (D iq_inf '33-я пехотная дивизия' 676 0.2 0.6)
    (D iq_inf '34-я пехотная дивизия' 676 0.2 0.6), (D iq_inf '38-я пехотная дивизия' 676 0.2 0.6), (D iq_ad '17-я бронетанковая дивизия' 676 0.3 0.7 'Т-55')
    # The west: the Scud launchers against Israel.
    (D iq_inf '35-я пехотная дивизия' 1010 0.2 0.6), (D iq_inf '37-я пехотная дивизия' 1010 0.2 0.6)
)
# The army in Kuwait: III Corps on the coast, IV Corps in the west. At the start it holds the three provinces of
# Kuwait; when the war begins it is recreated in the two provinces Iraq keeps and next to the border.
$IRQ_KTO = @(
    (D iq_ad '3-я бронетанковая дивизия «Саладин»' p8085 0.3 0.8 'Т-72М «Асад Бабиль»'), (D iq_mech '5-я механизированная дивизия' p8085 0.3 0.7 'Т-62')
    (D iq_inf '7-я пехотная дивизия' p8085 0.2 0.6), (D iq_inf '8-я пехотная дивизия' p8085 0.2 0.6), (D iq_inf '11-я пехотная дивизия' p8085 0.2 0.6)
    (D iq_inf '14-я пехотная дивизия' p8085 0.2 0.6), (D iq_inf '18-я пехотная дивизия' p8085 0.2 0.6), (D iq_inf '29-я пехотная дивизия' p8085 0.2 0.6)
    (D iq_ad '6-я бронетанковая дивизия' p13366 0.3 0.7 'Т-55'), (D iq_mech '1-я механизированная дивизия' p13366 0.3 0.7 'Т-55')
    (D iq_inf '16-я пехотная дивизия' p13366 0.2 0.6), (D iq_inf '20-я пехотная дивизия' p13366 0.2 0.6), (D iq_inf '36-я пехотная дивизия' p13366 0.2 0.6)
    (D iq_inf '21-я пехотная дивизия' p13367 0.2 0.6), (D iq_inf '30-я пехотная дивизия' p13367 0.2 0.6), (D iq_ad '17-я бронетанковая дивизия «Хиттин»' p13367 0.3 0.7 'Т-55')
)
# Where the western group of IV Corps goes when the coalition takes 13367: the Iraqi side of the border.
$KTO_WAR = @{ 'p13367' = 'p13368' }

# Explicit template models follow transferred Soviet formations and the US contingents.
# Other UNM members, volunteers, artillery and Iraqi formations retain their own defaults.
$MapModels = @{}
foreach ($k in 'msd','gmsd','vdd','pulad','odon','cadre','mtn') { $MapModels[$k] = 'sov' }
$MapModels['td'] = 't80u'
foreach ($k in 'us_mech','us_abn','us_aaslt','us_light','us_mtn','us_mot','us_mar','us_ng','us_bde') { $MapModels[$k] = 'woodland' }
foreach ($k in 'un_mech','un_abn','un_aaslt','un_mar') { $MapModels[$k] = 'gulf' }
foreach ($k in 'us_ad','us_cav','us_acr','us_ngad','un_ad','un_cav','un_acr') { $MapModels[$k] = 'm1a1' }

# ---------- Writers ----------
function Write-Templates([string[]]$keys) {
    $s = ''
    foreach ($k in $keys) {
        $t = $Tpl[$k]
        $s += "`tdivision_template = {`n`t`tname = `"$($t.name)`"`n`t`ttemplate_counter = $($t.counter)`n`t`tpriority = $($t.prio)`n"
        if ($MapModels.ContainsKey($k)) { $s += "`t`toverride_model = doc91_$($MapModels[$k])_entity`n" }
        $s += "`t`tregiments = {`n"
        $x = 0
        foreach ($c in $t.cols) { $y = 0; for ($i = 0; $i -lt $c.Count; $i += 2) { for ($n = 0; $n -lt $c[$i + 1]; $n++) { $s += "`t`t`t$($c[$i]) = { x = $x y = $y }`n"; $y++ } }; $x++ }
        $s += "`t`t}`n`t`tsupport = {`n"
        $y = 0; foreach ($r in $t.sup) { $s += "`t`t`t$r = { x = 0 y = $y }`n"; $y++ }
        $s += "`t`t}`n`t}`n"
    }
    return $s
}
function Check-Loc($d, [string[]]$allowed, [string]$what) {
    $prov = Loc $d[2]
    if (-not $owner.ContainsKey($prov)) { throw "${what}: province $prov ($($d[1])) is not in any state" }
    if (-not ($allowed -contains $owner[$prov])) { throw "${what}: province $prov ($($d[1])) belongs to $($owner[$prov]), not to $($allowed -join '/')" }
    return $prov
}
$Totals = [ordered]@{}
function Write-Oob([string]$file, [string]$tag, [string[]]$allowed, $divs, [string]$comment, [switch]$NoTemplates) {
    $keys = @($divs | ForEach-Object { $_[0] } | Select-Object -Unique)
    $body = "# $comment`n# Generated by tools/army/make_armies.ps1.`n`n"
    if (-not $NoTemplates) { $body += Write-Templates $keys }
    $body += "`nunits = {`n"
    foreach ($d in $divs) {
        $prov = Check-Loc $d $allowed $file
        $body += "`tdivision = {`n`t`tname = `"$($d[1])`"`n`t`tlocation = $prov`n`t`tdivision_template = `"$($Tpl[$d[0]].name)`"`n`t`tstart_experience_factor = $($d[3])`n`t`tstart_equipment_factor = $($d[4])`n"
        if ($d[5]) { $body += "`t`tforce_equipment_variants = { modern_tank_chassis_1 = { owner = `"$tag`" version_name = `"$($d[5])`" } }`n" }
        $body += "`t}`n"
    }
    $body += "}`n"
    [IO.File]::WriteAllText((Join-Path $Mod "history\units\$file.txt"), $body, $bom)
    $men = 0; foreach ($d in $divs) { $men += Men $d[0] }
    $Totals[$file] = @($divs.Count, $men)
}
# A create_unit block for an event: the division string is the same as in an OOB.
function Create-Unit($d, [string]$tag, [int]$id, [int]$prov, [switch]$Enemy) {
    $div = "name = \`"$($d[1])\`" division_template = \`"$($Tpl[$d[0]].name)\`" start_experience_factor = $($d[3]) start_equipment_factor = $($d[4])"
    if ($d[5]) { $div += " force_equipment_variants = { modern_tank_chassis_1 = { owner = \`"$tag\`" version_name = \`"$($d[5])\`" } }" }
    $s = "`t`t$($stateOf[$prov]) = { create_unit = {`n`t`t`tdivision = `"$div`"`n`t`t`towner = $tag`n`t`t`tprioritize_location = $prov`n"
    if ($Enemy) { $s += "`t`t`tallow_spawning_on_enemy_provs = yes`n" }
    if ($id) { $s += "`t`t`tid = $id`n" }
    return $s + "`t`t} }`n"
}

$units = Join-Path $Mod 'history\units'
$union = @('SOV', 'RSR', 'UKR', 'BLR', 'KAZ', 'UZB', 'TMS', 'KYR', 'TAJ', 'AZR', 'ARM', 'GEO', 'MOL', 'LIT', 'LAT', 'EST')

# --- The Soviet Army ---
$allSov = @($SOV_CENTRE + $SOV_GROUPS); foreach ($k in $C.Keys) { $allSov += $C[$k] }
$sovKeys = @($allSov | ForEach-Object { $_[0] } | Select-Object -Unique)
# DOC_SOV_1991: every template of the army and the divisions of the centre.
$body = "# The Soviet Army, 1 January 1991: the templates and the divisions of the centre. The groups of forces abroad are in`n"
$body += "# DOC_SOV_1991_groups.txt, the divisions in the republics are created by events/docarmy_union.txt.`n# Generated by tools/army/make_armies.ps1.`n`n" + (Write-Templates $sovKeys) + "`nunits = {`n"
foreach ($d in $SOV_CENTRE) { $prov = Check-Loc $d $union 'DOC_SOV_1991'; $body += "`tdivision = {`n`t`tname = `"$($d[1])`"`n`t`tlocation = $prov`n`t`tdivision_template = `"$($Tpl[$d[0]].name)`"`n`t`tstart_experience_factor = $($d[3])`n`t`tstart_equipment_factor = $($d[4])`n`t}`n" }
$body += "}`n"
[IO.File]::WriteAllText((Join-Path $units 'DOC_SOV_1991.txt'), $body, $bom)
$men = 0; foreach ($d in $SOV_CENTRE) { $men += Men $d[0] }; $Totals['DOC_SOV_1991'] = @($SOV_CENTRE.Count, $men)
Write-Oob 'DOC_SOV_1991_groups' 'SOV' @('GER', 'POL') $SOV_GROUPS 'The Western Group of Forces in Germany and the Northern Group in Poland, 1991.' -NoTemplates

# events/docarmy_union.txt: the divisions in the republics (SOV) and the US troops abroad (USA).
$ev = "add_namespace = docarmy`n`n# Generated by tools/army/make_armies.ps1. Fired once at the start by on_startup in common/on_actions/doc_vpk_army.txt.`n`n"
$ev += "# The Soviet Army in the republics: one id per republic, see doc_army_split in common/scripted_effects/doc_vpk_army.txt.`n"
$ev += "country_event = {`n`tid = docarmy.1`n`thidden = yes`n`tis_triggered_only = yes`n`timmediate = {`n"
$ev += "`t`tif = { limit = { country_exists = GER } GER = { give_military_access = SOV } }`n`t`tif = { limit = { country_exists = POL } POL = { give_military_access = SOV } }`n`t`tload_oob = `"DOC_SOV_1991_groups`"`n"
foreach ($k in $C.Keys) {
    $ev += "`t`t# $k`n"
    foreach ($d in $C[$k]) { $prov = Check-Loc $d @($k) "contingent $k"; $ev += Create-Unit $d 'SOV' $Ids[$k] $prov }
}
$ev += "`t}`n}`n`n# The US Army in Germany, Korea and Japan.`ncountry_event = {`n`tid = docarmy.2`n`thidden = yes`n`tis_triggered_only = yes`n`timmediate = {`n"
$ev += "`t`tif = { limit = { country_exists = GER } GER = { give_military_access = USA } }`n`t`tif = { limit = { country_exists = KOR } KOR = { give_military_access = USA } }`n`t`tif = { limit = { country_exists = JAP } JAP = { give_military_access = USA } }`n`t`tload_oob = `"DOC_USA_1991_abroad`"`n`t}`n}`n"
[IO.File]::WriteAllText((Join-Path $Mod 'events\docarmy_union.txt'), $ev, $bom)
foreach ($k in $C.Keys) { $m = 0; foreach ($d in $C[$k]) { $m += Men $d[0] }; $Totals["contingent $k (id $($Ids[$k]))"] = @($C[$k].Count, $m) }

# The successors: the same divisions, loaded when they leave the Union.
$what = @{ RSR = 'Russia: the divisions on the territory of the RSFSR outside Moscow.'; UKR = 'Ukraine: the divisions of the Kiev, Carpathian and Odessa districts.'; BLR = 'Belarus: the Belarusian Military District.'
    KAZ = 'Kazakhstan: the divisions of the 40th Army and the Central Asian District.'; UZB = 'Uzbekistan: the divisions of the Turkestan District on its territory.'; TMS = 'Turkmenistan: the 36th Army Corps.'
    KYR = 'Kyrgyzstan: the Panfilov division.'; AZR = 'Azerbaijan: the divisions of the 4th Army; the 104th Airborne stays Russian.'; ARM = 'Armenia: the 7th Army; the 127th at Gyumri stays Russian.'; MOL = 'Moldova: the division at Balti; the 14th Army stays Russian.' }
foreach ($k in $C.Keys) { Write-Oob "DOC_$($k)_1991" $k @($k) $C[$k] $what[$k] }
foreach ($k in $VOL.Keys) { Write-Oob "DOC_$($k)_1991" $k @($k) $VOL[$k] "$($k): national guards and volunteers; the Soviet divisions on its territory stay Russian." }

# --- The United States ---
$usKeys = @('us_ad', 'us_mech', 'us_cav', 'us_acr', 'us_abn', 'us_aaslt', 'us_light', 'us_mtn', 'us_mot', 'us_mar', 'us_ng', 'us_ngad', 'us_bde')
$body = "# The US Army and Marine Corps at home, January 1991: every template (also those of the troops in the Gulf, who come`n"
$body += "# back through DOC_USA_1991_return) and the divisions in the United States. Generated by tools/army/make_armies.ps1.`n`n" + (Write-Templates $usKeys) + "`nunits = {`n"
foreach ($d in $USA_HOME) { $prov = Check-Loc $d @('USA') 'DOC_USA_1991'; $body += "`tdivision = {`n`t`tname = `"$($d[1])`"`n`t`tlocation = $prov`n`t`tdivision_template = `"$($Tpl[$d[0]].name)`"`n`t`tstart_experience_factor = $($d[3])`n`t`tstart_equipment_factor = $($d[4])`n`t}`n" }
$body += "}`n"; [IO.File]::WriteAllText((Join-Path $units 'DOC_USA_1991.txt'), $body, $bom)
$men = 0; foreach ($d in $USA_HOME) { $men += Men $d[0] }; $Totals['DOC_USA_1991'] = @($USA_HOME.Count, $men)
Write-Oob 'DOC_USA_1991_abroad' 'USA' @('GER', 'KOR', 'JAP') $USA_ABROAD 'The US Army in Germany, Korea and Japan; loaded by docarmy.2 after the access is given.' -NoTemplates
Write-Oob 'DOC_USA_1991_return' 'USA' @('USA', 'GER') $USA_RETURN 'The troops of Desert Storm come home after the victory (docgulf_victory).' -NoTemplates
Write-Oob 'DOC_USA_1991_remnants' 'USA' @('USA', 'GER') $USA_REMNANTS 'What is left of the troops of Desert Storm after a defeat (docgulf_defeat).' -NoTemplates

# --- The UN mandate force and Iraq ---
Write-Oob 'DOC_UNM_1991' 'UNM' @('IRQ', 'KUW') $UNM 'The UN mandate force, 17 January 1991: it appears in western Kuwait (province 13367) and attacks Iraq.'
Write-Oob 'DOC_IRQ_1991' 'IRQ' @('IRQ') @($IRQ_ARMY + $IRQ_KTO) 'The Iraqi army, January 1991: the Republican Guard, the corps in occupied Kuwait and the rest of the country.'
# events/docgulf_units.txt: the army in Kuwait at the start of the war (Iraq scope, after the provinces are set).
$ev = "add_namespace = docgulf_units`n`n# Generated by tools/army/make_armies.ps1. Fired by docgulf.10 when the war begins: the Iraqi army in Kuwait`n"
$ev += "# is recreated in the provinces that Iraq keeps (8085, 13366) and next to the border (13368).`n"
$ev += "country_event = {`n`tid = docgulf_units.1`n`thidden = yes`n`tis_triggered_only = yes`n`timmediate = {`n"
foreach ($d in $IRQ_KTO) { $l = if ($KTO_WAR.ContainsKey("$($d[2])")) { $KTO_WAR["$($d[2])"] } else { $d[2] }; $ev += Create-Unit $d 'IRQ' 0 (Loc $l) -Enemy }
$ev += "`t}`n}`n"
[IO.File]::WriteAllText((Join-Path $Mod 'events\docgulf_units.txt'), $ev, $bom)

# --- Old files of tools/vpk/make_oob.ps1 ---
foreach ($f in Get-ChildItem $units -Filter 'DOC_*_1992.txt') { Remove-Item $f.FullName }

$sovMen = 0; $sovDiv = 0
foreach ($k in $Totals.Keys) { "{0,-34} {1,4} divisions {2,10:N0} men" -f $k, $Totals[$k][0], $Totals[$k][1]; if ($k -match '^DOC_SOV|^contingent') { $sovMen += $Totals[$k][1]; $sovDiv += $Totals[$k][0] } }
"The Soviet Army in total: $sovDiv divisions, {0:N0} men" -f $sovMen