# Static checks of the armies, technology folders and the Gulf War (0.1.17). Run from any directory; it stops at
# the first problem it finds. Checks encodings, braces, localisation keys, sprites and textures, event ids,
# templates and tank designs named in the orders of battle and in create_unit, technologies and equipment.
param([string]$Mod = (Join-Path $PSScriptRoot '..\..\chaos_of_decade'))
$ErrorActionPreference = 'Stop'
$Mod = (Resolve-Path $Mod).Path
function Raw([string]$rel) { [IO.File]::ReadAllBytes((Join-Path $Mod $rel)) }
function Text([string]$rel) { $s = [Text.Encoding]::UTF8.GetString((Raw $rel)); if ($s.Length -and $s[0] -eq [char]0xfeff) { $s = $s.Substring(1) }; return $s }
function NoComments([string]$s) { ($s -split "`n" | ForEach-Object { $q = $false; $o = ''; foreach ($ch in $_.ToCharArray()) { if ($ch -eq '"') { $q = -not $q }; if ($ch -eq '#' -and -not $q) { break }; $o += $ch }; $o }) -join "`n" }
$problems = New-Object Collections.Generic.List[string]
function Fail([string]$m) { $problems.Add($m) }

$common = @('common/technologies/doc_tech.txt', 'common/scripted_triggers/doc_blocs.txt', 'common/units/equipment/zzzz_doc_modern_equipment.txt', 'interface/doc_tech.gfx', 'common/scripted_effects/doce_inflation.txt', 'common/ideas/doce_inflation.txt', 'common/units/equipment/zz_doc_usa_equipment.txt', 'common/units/equipment/zzz_doc_exp_equipment.txt',
    'common/units/equipment/zz_doc_vpk_equipment.txt', 'common/technology_tags/00_technology.txt', 'common/scripted_effects/docgulf_war.txt', 'common/scripted_effects/doc_vpk_army.txt',
    'common/scripted_effects/docw_world.txt', 'common/scripted_effects/doc112_union.txt', 'common/on_actions/doc_vpk_army.txt', 'common/ideas/docgulf.txt', 'common/characters/docgulf_characters.txt',
    'common/countries/UNM - DOC.txt', 'common/country_tags/zz_doc_world.txt', 'interface/doc_usa.gfx', 'interface/doc_exp.gfx', 'interface/doc_army.gfx', 'interface/docgulf.gfx', 'interface/countrytechtreeview.gui')
foreach ($f in $common) {
    $b = Raw $f
    if ($b.Length -ge 3 -and $b[0] -eq 0xEF -and $b[1] -eq 0xBB) { Fail "BOM in $f (common and interface files must not have one)" }
    if ([Text.Encoding]::UTF8.GetString($b) -match '[^\x00-\x7f]') { Fail "Non-ASCII text in $f" }
}
foreach ($f in Get-ChildItem (Join-Path $Mod 'localisation\russian') -Filter 'doc*_l_russian.yml') { $b = [IO.File]::ReadAllBytes($f.FullName); if (-not ($b[0] -eq 0xEF -and $b[1] -eq 0xBB)) { Fail "No BOM in $($f.Name)" } }

# Braces.
$scripts = $common + @('events/docgulf_war.txt', 'events/docgulf_units.txt', 'events/docarmy_union.txt', 'events/docw_world.txt', 'history/countries/UNM - UN Mandate.txt', 'history/states/656-Kuwait.txt', 'common/bookmarks/doc_1991.txt')
$scripts += @(Get-ChildItem (Join-Path $Mod 'history\units') -Filter 'DOC_*.txt' | ForEach-Object { "history/units/$($_.Name)" })
$scripts += @(Get-ChildItem (Join-Path $Mod 'history\countries') -Filter '* - DOC1991.txt' | ForEach-Object { "history/countries/$($_.Name)" })
foreach ($f in $scripts) {
    $s = NoComments (Text $f); $d = 0
    foreach ($ch in $s.ToCharArray()) { if ($ch -eq '{') { $d++ } elseif ($ch -eq '}') { $d--; if ($d -lt 0) { break } } }
    if ($d -ne 0) { Fail "Unbalanced braces in $f ($d)" }
}

# Localisation keys.
$loc = @{}
foreach ($f in Get-ChildItem (Join-Path $Mod 'localisation') -Recurse -Filter '*.yml') { foreach ($m in [regex]::Matches([IO.File]::ReadAllText($f.FullName), '(?m)^\s*([\w.\-]+):\d*\s*"')) { $loc[$m.Groups[1].Value] = 1 } }
function Need([string]$k, [string]$where) { if (-not $loc.ContainsKey($k)) { Fail "Missing localisation $k ($where)" } }
$techIds = @{}
foreach ($f in @('common/technologies/doc_tech.txt')) {
    foreach ($m in [regex]::Matches((NoComments (Text $f)), '(?m)^\t(doc_\w+) = \{')) { $id = $m.Groups[1].Value; $techIds[$id] = $f; Need $id $f; Need "$($id)_desc" $f }
}
$equip = @{}
foreach ($f in 'common/units/equipment/zz_doc_vpk_equipment.txt', 'common/units/equipment/zz_doc_usa_equipment.txt', 'common/units/equipment/zzz_doc_exp_equipment.txt', 'common/units/equipment/zzzz_doc_modern_equipment.txt') {
    foreach ($m in [regex]::Matches((NoComments (Text $f)), '(?m)^\t(doc_\w+_equipment) = \{')) { $equip[$m.Groups[1].Value] = 1; Need $m.Groups[1].Value $f; Need "$($m.Groups[1].Value)_short" $f }
}
foreach ($f in @('common/technologies/doc_tech.txt')) {
    $s = NoComments (Text $f)
    foreach ($m in [regex]::Matches($s, 'enable_equipments = \{([^}]*)\}')) { foreach ($e in ($m.Groups[1].Value -split '\s+' | Where-Object { $_ })) { if ($e -match '^doc_' -and -not $equip.ContainsKey($e)) { Fail "$f enables unknown equipment $e" } } }
    foreach ($m in [regex]::Matches($s, 'leads_to_tech = (\w+)')) { if (-not $techIds.ContainsKey($m.Groups[1].Value)) { Fail "$f leads to unknown $($m.Groups[1].Value)" } }
}
foreach ($k in 'UNM', 'UNM_DEF', 'UNM_ADJ', 'DOCG_schwarzkopf', 'doc_usa_folder', 'doc_exp_folder', 'DOC_USA_TITLE', 'DOC_EXP_TITLE') { Need $k 'gulf/folders' }
foreach ($m in [regex]::Matches((NoComments (Text 'common/ideas/docgulf.txt')), '(?m)^\s{8}(DOCG_\w+) = \{')) { Need $m.Groups[1].Value 'ideas'; Need "$($m.Groups[1].Value)_desc" 'ideas' }

# Events: ids, localisation, pictures.
$events = @{}
foreach ($f in Get-ChildItem (Join-Path $Mod 'events') -Filter '*.txt') { foreach ($m in [regex]::Matches((NoComments ([IO.File]::ReadAllText($f.FullName))), '(?m)^(?:country_event|news_event|state_event|unit_leader_event)\s*=\s*\{\s*id\s*=\s*([\w.]+)')) { $events[$m.Groups[1].Value] = $f.Name } }
$used = @()
foreach ($f in $scripts) { foreach ($m in [regex]::Matches((NoComments (Text $f)), '(?:country_event|news_event)\s*=\s*\{\s*id\s*=\s*([\w.]+)')) { $used += $m.Groups[1].Value } }
foreach ($e in ($used | Select-Object -Unique)) { if (-not $events.ContainsKey($e)) { Fail "Event $e is fired but not defined" } }
$gw = NoComments (Text 'events/docgulf_war.txt')
foreach ($m in [regex]::Matches($gw, '(?:title|desc|name)\s*=\s*(docgulf[\w.]+)')) { Need $m.Groups[1].Value 'events/docgulf_war.txt' }
foreach ($m in [regex]::Matches($gw, 'custom_effect_tooltip\s*=\s*([\w.]+)')) { Need $m.Groups[1].Value 'events/docgulf_war.txt' }
$sprites = @{}
foreach ($f in Get-ChildItem (Join-Path $Mod 'interface') -Filter '*.gfx') {
    $s = [IO.File]::ReadAllText($f.FullName)
    foreach ($m in [regex]::Matches($s, '(?i)name\s*=\s*"(GFX_\w+)"[^}]*?texturefile\s*=\s*"([^"]+)"')) { $sprites[$m.Groups[1].Value] = $m.Groups[2].Value }
}
foreach ($m in [regex]::Matches($gw, 'picture\s*=\s*(GFX_\w+)')) { if (-not $sprites.ContainsKey($m.Groups[1].Value)) { Fail "No sprite $($m.Groups[1].Value)" } }
foreach ($id in $techIds.Keys) { if (-not $sprites.ContainsKey("GFX_$($id)_medium")) { Fail "No icon sprite for $id" } }
if (-not (Text 'interface/doc_tech.gfx').Contains('GFX_doc_tech_blueprint_bg')) { Fail 'No sheet background' }
foreach ($n in 136..146) { if (-not $sprites.ContainsKey("GFX_div_templ_$($n)_large")) { Fail "No division icon $n" } }
foreach ($k in $sprites.Keys) { if ($k -match '^GFX_(doc_|DOCG|div_templ_1[34])' -and -not (Test-Path (Join-Path $Mod $sprites[$k]))) { Fail "Missing texture $($sprites[$k]) for $k" } }
foreach ($t in 'gfx/leaders/DOC/DOCG_schwarzkopf.dds', 'gfx/flags/UNM.tga', 'gfx/flags/medium/UNM.tga', 'gfx/flags/small/UNM.tga', 'gfx/interface/techtree/doc_tech_grid.dds') { if (-not (Test-Path (Join-Path $Mod $t))) { Fail "Missing $t" } }

# Templates and tank designs in the orders of battle.
function Templates([string]$s) { @([regex]::Matches($s, 'division_template = \{\s*name = "([^"]+)"') | ForEach-Object { $_.Groups[1].Value }) }
function Variants([string]$s) { @([regex]::Matches($s, 'create_equipment_variant = \{\s*name = "([^"]+)"') | ForEach-Object { $_.Groups[1].Value }) }
$tplOf = @{ SOV = Templates (Text 'history/units/DOC_SOV_1991.txt'); USA = Templates (Text 'history/units/DOC_USA_1991.txt'); IRQ = Templates (Text 'history/units/DOC_IRQ_1991.txt'); UNM = Templates (Text 'history/units/DOC_UNM_1991.txt') }
$varOf = @{ IRQ = Variants (Text 'history/countries/IRQ - DOC1991.txt'); UNM = Variants $gw; USA = Variants (Text 'history/countries/USA - DOC1991.txt') }
foreach ($f in Get-ChildItem (Join-Path $Mod 'history\units') -Filter 'DOC_*.txt') {
    $s = Text "history/units/$($f.Name)"
    $own = Templates $s
    $tag = $f.Name.Substring(4, 3)
    foreach ($m in [regex]::Matches($s, 'division_template = "([^"]+)"')) {
        $t = $m.Groups[1].Value
        if (-not ($own -contains $t) -and -not ($tplOf.ContainsKey($tag) -and $tplOf[$tag] -contains $t)) { Fail "$($f.Name): template $t is not defined" }
    }
    foreach ($m in [regex]::Matches($s, 'version_name = "([^"]+)"')) { if (-not ($varOf.ContainsKey($tag) -and $varOf[$tag] -contains $m.Groups[1].Value)) { Fail "$($f.Name): no design $($m.Groups[1].Value) for $tag" } }
}
foreach ($pair in @(@('events/docarmy_union.txt', 'SOV'), @('events/docgulf_units.txt', 'IRQ'))) {
    $s = Text $pair[0]
    foreach ($m in [regex]::Matches($s, 'division_template = \\"([^\\]+)\\"')) { if (-not ($tplOf[$pair[1]] -contains $m.Groups[1].Value)) { Fail "$($pair[0]): template $($m.Groups[1].Value) is not a $($pair[1]) template" } }
    foreach ($m in [regex]::Matches($s, 'version_name = \\"([^\\]+)\\"')) { if (-not ($varOf[$pair[1]] -contains $m.Groups[1].Value)) { Fail "$($pair[0]): no design $($m.Groups[1].Value)" } }
}
# Every technology set in a history file or an event exists.
foreach ($f in $scripts) {
    $s = NoComments (Text $f)
    foreach ($m in [regex]::Matches($s, '(?s)set_technology = \{(.*?)\}')) { foreach ($t in [regex]::Matches($m.Groups[1].Value, '(doc_\w+)\s*=')) { if (-not $techIds.ContainsKey($t.Groups[1].Value)) { Fail "$f sets unknown technology $($t.Groups[1].Value)" } } }
}
$s = NoComments (Text 'events/docgulf_war.txt')
foreach ($m in [regex]::Matches($s, '(?s)set_technology = \{(.*?)\}')) { foreach ($t in [regex]::Matches($m.Groups[1].Value, '(doc_\w+)\s*=')) { if (-not $techIds.ContainsKey($t.Groups[1].Value)) { Fail "docgulf_war sets unknown technology $($t.Groups[1].Value)" } } }

# The tree: every root has a gridbox in its folder container, every folder a tab, equipment parents load earlier.
$gui = Text 'interface/countrytechtreeview.gui'
$tech = NoComments (Text 'common/technologies/doc_tech.txt')
$links = @{}; foreach ($m in [regex]::Matches($tech, 'leads_to_tech = (\w+)')) { $links[$m.Groups[1].Value] = 1 }
foreach ($id in $techIds.Keys) { if (-not $links.ContainsKey($id) -and -not $gui.Contains("name = `"$($id)_tree`"")) { Fail "No gridbox for the root $id" } }
foreach ($m in [regex]::Matches($tech, 'folder = \{ name = (\w+)')) { $f = $m.Groups[1].Value; if (-not $gui.Contains("name = `"$($f)_tab`"") -or -not $gui.Contains("name = `"techtree_$($f)_item`"")) { Fail "No tab or items for $f" } }
$loaded = @{}
foreach ($f in 'zz_doc_usa_equipment.txt', 'zz_doc_vpk_equipment.txt', 'zzz_doc_exp_equipment.txt', 'zzzz_doc_modern_equipment.txt') {
    $s = NoComments (Text "common/units/equipment/$f")
    foreach ($m in [regex]::Matches($s, '(?ms)^\t(doc_\w+) = \{.*?parent = (\w+)')) { if ($m.Groups[2].Value -match '^doc_' -and -not $loaded.ContainsKey($m.Groups[2].Value)) { Fail "$f : parent $($m.Groups[2].Value) of $($m.Groups[1].Value) is not loaded yet" }; $loaded[$m.Groups[1].Value] = 1 }
}
if ($problems.Count) { $problems | ForEach-Object { "PROBLEM: $_" }; exit 1 }
"Armies OK: {0} technologies, {1} equipment, {2} sprites, {3} events checked" -f $techIds.Count, $equip.Count, $sprites.Count, $events.Count
