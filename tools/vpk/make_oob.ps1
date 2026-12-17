# Orders of battle: the Soviet Army on 1 January 1991 (DOC_SOV_1991) and the armies of the successor states
# after the division of December 1991 (DOC_<TAG>_1992). Every location is checked against the owners of the
# states in history/states; a division that would stand in another country's province stops the script.
param([string]$Mod = (Join-Path $PSScriptRoot '..\..\chaos_of_decade'))
$ErrorActionPreference = 'Stop'
$enc = New-Object Text.UTF8Encoding $true

# ---------- Province owners from the state files ----------
$owner = @{}
foreach ($f in Get-ChildItem (Join-Path $Mod 'history\states') -Filter *.txt) {
    $t = [IO.File]::ReadAllText($f.FullName)
    $o = [regex]::Match($t, 'owner\s*=\s*([A-Z0-9]{3})').Groups[1].Value
    $m = [regex]::Match($t, 'provinces\s*=\s*\{([^}]*)\}')
    foreach ($p in ($m.Groups[1].Value -split '\s+' | Where-Object { $_ -match '^\d+$' })) { $owner[[int]$p] = $o }
}

# ---------- Templates ----------
$Tpl = [ordered]@{}
$Tpl['msd'] = @{ name = 'Мотострелковая дивизия'; counter = 122; prio = 1
    reg = @('mechanized 0 0', 'mechanized 0 1', 'mechanized 0 2', 'mechanized 1 0', 'mechanized 1 1', 'mechanized 1 2', 'modern_armor 2 0', 'modern_armor 2 1', 'artillery_brigade 3 0', 'artillery_brigade 3 1')
    sup = @('recon 0 0', 'engineer 0 1', 'signal_company 0 2', 'logistics_company 0 3', 'anti_air 0 4') }
$Tpl['gmsd'] = @{ name = 'Гвардейская мотострелковая дивизия'; counter = 134; prio = 2
    reg = $Tpl['msd'].reg + @('rocket_artillery_brigade 3 2'); sup = $Tpl['msd'].sup }
$Tpl['td'] = @{ name = 'Танковая дивизия'; counter = 123; prio = 1
    reg = @('modern_armor 0 0', 'modern_armor 0 1', 'modern_armor 0 2', 'modern_armor 1 0', 'modern_armor 1 1', 'modern_armor 1 2', 'mechanized 2 0', 'mechanized 2 1', 'mechanized 2 2', 'artillery_brigade 3 0')
    sup = @('recon 0 0', 'engineer 0 1', 'signal_company 0 2', 'maintenance_company 0 3', 'logistics_company 0 4') }
$Tpl['vdd'] = @{ name = 'Воздушно-десантная дивизия'; counter = 124; prio = 2
    reg = @('paratrooper 0 0', 'paratrooper 0 1', 'paratrooper 0 2', 'paratrooper 1 0', 'paratrooper 1 1', 'paratrooper 1 2', 'artillery_brigade 2 0')
    sup = @('recon 0 0', 'engineer 0 1', 'anti_air 0 2') }
$Tpl['pulad'] = @{ name = 'Пулемётно-артиллерийская дивизия'; counter = 126; prio = 0
    reg = @('infantry 0 0', 'infantry 0 1', 'infantry 0 2', 'infantry 1 0', 'infantry 1 1', 'infantry 1 2', 'artillery_brigade 2 0', 'artillery_brigade 2 1')
    sup = @('engineer 0 0', 'artillery 0 1') }
$Tpl['odon'] = @{ name = 'Дивизия оперативного назначения'; counter = 130; prio = 1
    reg = @('motorized 0 0', 'motorized 0 1', 'motorized 0 2', 'motorized 1 0', 'motorized 1 1', 'motorized 1 2')
    sup = @('recon 0 0', 'engineer 0 1') }
$Tpl['cadre'] = @{ name = 'Кадрированная мотострелковая дивизия'; counter = 133; prio = 0
    reg = @('motorized 0 0', 'motorized 0 1', 'motorized 0 2', 'motorized 1 0', 'motorized 1 1', 'motorized 1 2', 'artillery_brigade 2 0')
    sup = @('engineer 0 0') }
$Tpl['mech'] = @{ name = 'Механизированная дивизия'; counter = 122; prio = 1; reg = $Tpl['msd'].reg; sup = $Tpl['msd'].sup }
$Tpl['vol'] = @{ name = 'Добровольческая дивизия'; counter = 135; prio = 0
    reg = @('infantry 0 0', 'infantry 0 1', 'infantry 0 2', 'infantry 1 0', 'infantry 1 1', 'infantry 1 2')
    sup = @('engineer 0 0') }
$Tpl['mtn'] = @{ name = 'Горнострелковая дивизия'; counter = 132; prio = 1
    reg = @('mountaineers 0 0', 'mountaineers 0 1', 'mountaineers 0 2', 'mountaineers 1 0', 'mountaineers 1 1', 'mountaineers 1 2', 'artillery_brigade 2 0')
    sup = @('engineer 0 0', 'recon 0 1') }

# ---------- Divisions: template, name, province, experience, equipment ----------
# Russia (RSFSR) - Moscow, Leningrad, North Caucasus, Volga-Ural, Siberian, Transbaikal and Far East districts, Kaliningrad.
$RU = @(
    @('gmsd', '2-я гвардейская Таманская мотострелковая дивизия', 6380, 0.5, 1.0),
    @('td', '4-я гвардейская Кантемировская танковая дивизия', 6380, 0.5, 1.0),
    @('odon', 'Отдельная дивизия оперативного назначения им. Дзержинского', 6380, 0.4, 0.9),
    @('vdd', '106-я гвардейская воздушно-десантная дивизия', 6262, 0.5, 0.9),
    @('td', '47-я гвардейская танковая дивизия', 11375, 0.3, 0.7),
    @('gmsd', '45-я гвардейская мотострелковая дивизия', 3151, 0.3, 0.7),
    @('vdd', '76-я гвардейская воздушно-десантная дивизия', 11202, 0.5, 0.9),
    @('cadre', '131-я мотострелковая дивизия', 3134, 0.2, 0.5),
    @('msd', '19-я мотострелковая дивизия', 9628, 0.3, 0.7),
    @('gmsd', '20-я гвардейская мотострелковая дивизия', 3529, 0.3, 0.7),
    @('gmsd', '27-я гвардейская мотострелковая дивизия', 11225, 0.3, 0.7),
    @('cadre', '34-я мотострелковая дивизия', 1821, 0.2, 0.5),
    @('cadre', '85-я мотострелковая дивизия', 7274, 0.2, 0.5),
    @('td', '5-я гвардейская танковая дивизия', 7835, 0.3, 0.7),
    @('msd', '29-я мотострелковая дивизия', 4705, 0.2, 0.6),
    @('gmsd', '81-я гвардейская мотострелковая дивизия', 12189, 0.3, 0.7),
    @('msd', '40-я мотострелковая дивизия', 957, 0.2, 0.6),
    @('pulad', '18-я пулемётно-артиллерийская дивизия', 957, 0.2, 0.6),
    @('gmsd', '1-я гвардейская мотострелковая дивизия', 6332, 0.3, 0.8),
    @('td', '40-я гвардейская танковая дивизия', 6332, 0.3, 0.8),
    @('gmsd', '18-я гвардейская мотострелковая дивизия', 6332, 0.3, 0.8)
)
$UA = @(
    @('gmsd', '24-я гвардейская Железная мотострелковая дивизия', 11479, 0.3, 0.8),
    @('gmsd', '128-я гвардейская мотострелковая дивизия', 3548, 0.3, 0.8),
    @('gmsd', '17-я гвардейская мотострелковая дивизия', 3457, 0.3, 0.7),
    @('td', '30-я гвардейская танковая дивизия', 6593, 0.3, 0.8),
    @('msd', '72-я мотострелковая дивизия', 525, 0.3, 0.7),
    @('msd', '25-я мотострелковая дивизия', 11504, 0.2, 0.6),
    @('td', '75-я гвардейская танковая дивизия', 418, 0.3, 0.7),
    @('td', '41-я гвардейская танковая дивизия', 488, 0.2, 0.6),
    @('gmsd', '28-я гвардейская мотострелковая дивизия', 11670, 0.3, 0.7),
    @('gmsd', '92-я гвардейская мотострелковая дивизия', 11683, 0.2, 0.6),
    @('msd', '126-я мотострелковая дивизия', 705, 0.2, 0.6)
)
$UA_VDV = @(,@('vdd', '98-я гвардейская воздушно-десантная дивизия', 11670, 0.5, 0.9))
$BY = @(
    @('gmsd', '120-я гвардейская мотострелковая дивизия', 11370, 0.3, 0.8),
    @('td', '8-я гвардейская танковая дивизия', 11370, 0.3, 0.8),
    @('td', '29-я танковая дивизия', 11370, 0.2, 0.7),
    @('td', '37-я гвардейская танковая дивизия', 11241, 0.2, 0.7),
    @('vdd', '103-я гвардейская воздушно-десантная дивизия', 11241, 0.5, 0.9),
    @('td', '193-я танковая дивизия', 9288, 0.2, 0.7),
    @('gmsd', '50-я гвардейская мотострелковая дивизия', 3350, 0.2, 0.7),
    @('td', '6-я гвардейская танковая дивизия', 3393, 0.2, 0.7)
)
$MO = @(,@('gmsd', '86-я гвардейская мотострелковая дивизия', 3707, 0.2, 0.6))
$MO_14 = @(,@('gmsd', '59-я гвардейская мотострелковая дивизия', 3707, 0.3, 0.7))
$BALT = @(
    @('msd', '107-я мотострелковая дивизия', 3320, 0.3, 0.7),
    @('gmsd', '3-я гвардейская мотострелковая дивизия', 3288, 0.2, 0.7),
    @('vdd', '7-я гвардейская воздушно-десантная дивизия', 6296, 0.5, 0.9),
    @('gmsd', '144-я гвардейская мотострелковая дивизия', 3152, 0.2, 0.7)
)
$GE = @(@('msd', '145-я мотострелковая дивизия', 3653, 0.2, 0.6), @('msd', '147-я мотострелковая дивизия', 1599, 0.2, 0.6))
$AM = @(@('msd', '164-я мотострелковая дивизия', 12320, 0.2, 0.6), @('msd', '127-я мотострелковая дивизия', 12441, 0.2, 0.6))
$AZ = @(@('gmsd', '23-я гвардейская мотострелковая дивизия', 11674, 0.2, 0.7), @('msd', '295-я мотострелковая дивизия', 12434, 0.2, 0.6), @('msd', '75-я мотострелковая дивизия', 7661, 0.2, 0.6))
$AZ_VDV = @(,@('vdd', '104-я гвардейская воздушно-десантная дивизия', 11674, 0.5, 0.9))
$UZ = @(@('msd', '108-я мотострелковая дивизия', 1459, 0.4, 0.7), @('cadre', '360-я мотострелковая дивизия', 10671, 0.2, 0.5))
$TJ = @(,@('msd', '201-я мотострелковая дивизия', 1384, 0.4, 0.8))
$KG = @(,@('mtn', '8-я гвардейская мотострелковая дивизия им. Панфилова', 12583, 0.2, 0.6))
$TM = @(@('msd', '84-я мотострелковая дивизия', 12333, 0.2, 0.6), @('cadre', '88-я мотострелковая дивизия', 12333, 0.2, 0.5), @('cadre', '58-я мотострелковая дивизия', 1493, 0.2, 0.5))
$KZ = @(@('msd', '68-я мотострелковая дивизия', 1591, 0.2, 0.6), @('td', '78-я танковая дивизия', 12594, 0.2, 0.6), @('cadre', '203-я мотострелковая дивизия', 4333, 0.2, 0.5))

# ---------- Writers ----------
function Write-Templates($keys) {
    $s = ''
    foreach ($k in $keys) {
        $t = $Tpl[$k]
        $s += "`tdivision_template = {`n`t`tname = `"$($t.name)`"`n`t`ttemplate_counter = $($t.counter)`n`t`tpriority = $($t.prio)`n`t`tregiments = {`n"
        foreach ($r in $t.reg) { $p = $r -split ' '; $s += "`t`t`t$($p[0]) = { x = $($p[1]) y = $($p[2]) }`n" }
        $s += "`t`t}`n`t`tsupport = {`n"
        foreach ($r in $t.sup) { $p = $r -split ' '; $s += "`t`t`t$($p[0]) = { x = $($p[1]) y = $($p[2]) }`n" }
        $s += "`t`t}`n`t}`n"
    }
    return $s
}
function Write-Oob([string]$file, [string]$tag, [string[]]$allowed, $divs, [string]$comment, [hashtable]$rename = @{}) {
    $keys = @($divs | ForEach-Object { $_[0] } | Select-Object -Unique)
    $body = "# $comment`n# Generated by tools/vpk/make_oob.ps1.`n`n" + (Write-Templates $keys) + "`nunits = {`n"
    foreach ($d in $divs) {
        $prov = [int]$d[2]
        if (-not $owner.ContainsKey($prov)) { throw "${file}: province $prov ($($d[1])) is not in any state" }
        if (-not ($allowed -contains $owner[$prov])) { throw "${file}: province $prov ($($d[1])) belongs to $($owner[$prov]), not to $($allowed -join '/')" }
        $tname = $Tpl[$d[0]].name
        $body += "`tdivision = {`n`t`tname = `"$($d[1])`"`n`t`tlocation = $prov`n`t`tdivision_template = `"$tname`"`n`t`tstart_experience_factor = $($d[3])`n`t`tstart_equipment_factor = $($d[4])`n`t}`n"
    }
    $body += "}`n"
    [IO.File]::WriteAllText((Join-Path $Mod "history\units\$file.txt"), $body, $enc)
    "{0}: {1} divisions" -f $file, $divs.Count
}
$units = Join-Path $Mod 'history\units'
if (-not (Test-Path $units)) { New-Item -ItemType Directory -Force $units | Out-Null }

$union = @('SOV', 'RSR', 'UKR', 'BLR', 'KAZ', 'UZB', 'TMS', 'KYR', 'TAJ', 'AZR', 'ARM', 'GEO', 'MOL', 'LIT', 'LAT', 'EST')
$all1991 = $RU + $UA + $UA_VDV + $BY + $MO + $MO_14 + $BALT + $GE + $AM + $AZ + $AZ_VDV + $UZ + $TJ + $KG + $TM + $KZ
Write-Oob 'DOC_SOV_1991' 'SOV' $union $all1991 'The Soviet Army, 1 January 1991: the main divisions of the military districts.'

# December 1991: each state takes the divisions on its territory. Russia keeps Kaliningrad and the Far East;
# the troops in the Baltic states, Moldova (14th Army), Tajikistan (201st) and the airborne divisions abroad
# stay Russian and are withdrawn, so they are not in any successor's list.
# The states of the Union centre (Moscow) pass to Russia when it annexes the Union.
Write-Oob 'DOC_RSR_1992' 'RSR' @('RSR', 'SOV') $RU 'Russia after the division of the Soviet Army.'
Write-Oob 'DOC_UKR_1992' 'UKR' @('UKR') $UA 'Ukraine: the divisions of the Kiev, Carpathian and Odessa districts that took the oath in January 1992.'
Write-Oob 'DOC_BLR_1992' 'BLR' @('BLR') $BY 'Belarus: the Belarusian Military District.'
Write-Oob 'DOC_KAZ_1992' 'KAZ' @('KAZ') $KZ 'Kazakhstan: the divisions of the 40th Army and the Central Asian District.'
Write-Oob 'DOC_UZB_1992' 'UZB' @('UZB') $UZ 'Uzbekistan: the units of the Turkestan District on its territory.'
Write-Oob 'DOC_TMS_1992' 'TMS' @('TMS') $TM 'Turkmenistan: the 36th Army Corps.'
Write-Oob 'DOC_KYR_1992' 'KYR' @('KYR') $KG 'Kyrgyzstan: the Panfilov division.'
Write-Oob 'DOC_MOL_1992' 'MOL' @('MOL') $MO 'Moldova: the division at Balti.'
Write-Oob 'DOC_AZR_1992' 'AZR' @('AZR') $AZ 'Azerbaijan: the divisions of the 4th Army.'
Write-Oob 'DOC_ARM_1992' 'ARM' @('ARM') @(,$AM[0]) 'Armenia: the 164th division; the 127th at Gyumri stays Russian.'
Write-Oob 'DOC_GEO_1992' 'GEO' @('GEO') @(@('vol', 'Национальная гвардия Грузии', 1599, 0.3, 0.5), @('vol', 'Мхедриони', 1599, 0.2, 0.4)) 'Georgia: the National Guard and Mkhedrioni; the Soviet divisions stay Russian.'
Write-Oob 'DOC_TAJ_1992' 'TAJ' @('TAJ') @(,@('vol', 'Народный фронт Таджикистана', 1384, 0.2, 0.4)) 'Tajikistan: the Popular Front; the 201st division stays Russian.'
Write-Oob 'DOC_LIT_1992' 'LIT' @('LIT') @(,@('vol', 'Добровольческие силы охраны края', 3320, 0.2, 0.5)) 'Lithuania: the volunteers of 1991.'
Write-Oob 'DOC_LAT_1992' 'LAT' @('LAT') @(,@('vol', 'Земессардзе', 9340, 0.2, 0.5)) 'Latvia: the Home Guard.'
Write-Oob 'DOC_EST_1992' 'EST' @('EST') @(,@('vol', 'Кайтселийт', 3152, 0.2, 0.5)) 'Estonia: the Defence League.'
