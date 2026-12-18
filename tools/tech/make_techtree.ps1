# The modern technology tree of Chaos of Decade (TECH.md). Nine tabs take the place of the vanilla ones (the vanilla
# folders and the old VPK, US and export folders are switched off, their technologies stay in the game unseen).
# Data: tools/tech/tech_data.ps1. Writes:
#   common/technologies/doc_tech.txt            every technology (the old ones keep their ids and effects)
#   common/scripted_triggers/doc_blocs.txt       doc_bloc_soviet / doc_bloc_east / doc_bloc_west
#   common/units/equipment/zzzz_doc_modern_equipment.txt
#   common/technology_tags/00_technology.txt     folders (block "# DOC_TECH folders"), vanilla folders switched off
#   interface/countrytechtreeview.gui            tabs, sheets, items (blocks "# DOC_ARSENAL doc_tech_*")
#   interface/doc_tech.gfx, localisation/russian/doc_tech_l_russian.yml, icons in gfx/interface/technologies/doc_tech
#   history/countries/*.txt                      block "# DOC_TECH BEGIN/END": starting technologies by bloc and level
param([string]$Mod = (Join-Path $PSScriptRoot '..\..\chaos_of_decade'), [string]$Preview, [string[]]$Only, [switch]$NoIcons, [switch]$NoHistory)
$ErrorActionPreference = 'Stop'
if (-not $env:HOI4) { $env:HOI4 = 'A:\SteamLibrary\steamapps\common\Hearts of Iron IV' }
. (Join-Path $PSScriptRoot '..\vpk\blueprint_lib.ps1')
. (Join-Path $PSScriptRoot '..\arsenal\arsenal_draw.ps1')
. (Join-Path $PSScriptRoot 'tech_draw.ps1')
$Gnd = 192
. (Join-Path $PSScriptRoot 'tech_data.ps1')
. (Join-Path $PSScriptRoot 'designs_data.ps1')
$DlcName = @{ bba = 'By Blood Alone'; mtg = 'Man the Guns' }
function Design([string]$name, [string]$kind, [string]$tabs) {
    $k = $Kinds[$kind]; if (-not $k) { throw "No design kind $kind" }
    $s = "$($tabs)create_equipment_variant = {`n$($tabs)`tname = `"$name`"`n$($tabs)`ttype = $($k.type)`n"
    if ($k.dlc -eq 'mtg') { $s += "$($tabs)`tparent_version = 0`n" }
    $s += "$($tabs)`tmodules = {`n"
    foreach ($m in ($k.m -split '\|')) { $s += "$($tabs)`t`t$($m.Trim())`n" }
    return $s + "$($tabs)`t}`n$($tabs)}`n"
}
$Mod = (Resolve-Path $Mod).Path
$noBom = New-Object Text.UTF8Encoding $false
$withBom = New-Object Text.UTF8Encoding $true

# ---------- The old technologies: bodies without position, links and research data ----------
$Old = @{}
foreach ($f in 'doc_vpk.txt', 'doc_usa.txt', 'doc_exp.txt') {
    $path = Join-Path $Mod "common\technologies\$f"
    if (-not (Test-Path $path)) { $path = Join-Path $PSScriptRoot "legacy\$f" }
    $t = [IO.File]::ReadAllText($path) -replace "`r`n", "`n"
    foreach ($m in [regex]::Matches($t, '(?ms)^\t(doc_\w+) = \{\n(.*?)^\t\}')) {
        $b = $m.Groups[2].Value
        $rec = @{ id = $m.Groups[1].Value; cost = [double][regex]::Match($b, 'research_cost = ([\d.]+)').Groups[1].Value; year = [int][regex]::Match($b, 'start_year = (\d+)').Groups[1].Value
            cat = [regex]::Match($b, 'categories = \{ ([^}]*) \}').Groups[1].Value.Trim(); ai = [int][regex]::Match($b, 'ai_will_do = \{ factor = (\d+)').Groups[1].Value; old = $true }
        $lines = $b -split "`n" | Where-Object { $_ -notmatch '^\s*(path = |research_cost = |start_year = |folder = |categories = |ai_will_do = )' -and $_.Trim() -ne '' }
        $rec.body = (($lines | ForEach-Object { $_ -replace '^\t\t', '' }) -join "`n").TrimEnd()
        $Old[$rec.id] = $rec
    }
}
if ($Old.Count -lt 113) { throw "Only $($Old.Count) old technologies found" }
# Keep a copy of the old files: they are deleted from the mod below.
$legacy = Join-Path $PSScriptRoot 'legacy'
if (-not (Test-Path $legacy)) { New-Item -ItemType Directory -Force $legacy | Out-Null }
foreach ($f in 'doc_vpk.txt', 'doc_usa.txt', 'doc_exp.txt') { $p = Join-Path $Mod "common\technologies\$f"; if (Test-Path $p) { Copy-Item $p (Join-Path $legacy $f) -Force } }

function Get-Tech([string]$id) { if ($NewTech.Contains($id)) { return $NewTech[$id] } elseif ($Old.ContainsKey($id)) { return $Old[$id] } else { throw "Unknown technology $id" } }
function RowOf([int]$year) { [Math]::Max(0, [int][Math]::Floor(($year - 1960) * 0.4)) }
$BlocTrig = @{ soviet = 'doc_bloc_soviet = yes'; west = 'doc_bloc_west = yes'; east = 'doc_bloc_east = yes' }
$PalOf = @{ soviet = 'green'; west = 'blue'; east = 'sand'; shared = 'steel' }

# ---------- Layout ----------
$Placed = [ordered]@{}   # id -> @{ tab; x; y; paths; allow; bloc; pal }
foreach ($tk in $Tabs.Keys) {
    $tab = $Tabs[$tk]
    foreach ($col in $tab.cols) {
        $taken = @{}
        foreach ($line in $col.lines) {
            $prev = $null; $row = -1
            $place = {
                param($id, $after, [string]$allow, [string]$bloc, [bool]$branch = $false)
                if ($Placed.Contains($id)) { throw "$id is placed twice" }
                $t = Get-Tech $id
                $r = [Math]::Max((RowOf $t.year), $after + 1)
                $Placed[$id] = @{ tab = $tk; x = $col.c; y = $r; paths = New-Object Collections.Generic.List[string]; allow = $allow; bloc = $bloc; pal = $PalOf[$bloc]; branch = $branch }
                return $r
            }
            for ($i = 0; $i -lt $line.chain.Count; $i++) {
                $id = $line.chain[$i]
                $allow = if ($i -eq 0 -and $line.bloc -ne 'shared') { $BlocTrig[$line.bloc] } else { '' }
                $row = & $place $id $row $allow $line.bloc
                if ($prev) { $Placed[$prev].paths.Add($id) }
                $prev = $id
            }
            foreach ($br in $line.branches) {
                $bprev = $prev; $brow = $row
                for ($i = 0; $i -lt $br.chain.Count; $i++) {
                    $id = $br.chain[$i]
                    $allow = if ($i -eq 0) { $br.allow } else { '' }
                    $brow = & $place $id $brow $allow 'soviet' $true
                    if ($bprev) { $Placed[$bprev].paths.Add($id) }
                    $bprev = $id
                }
            }
        }
    }
}
# Overlaps: a shared technology shares its slot with nobody; two technologies of one bloc outside the branches never share one.
$slots = @{}
foreach ($id in $Placed.Keys) { $q = $Placed[$id]; $slotKey = "$($q.tab):$($q.x):$($q.y)"; if (-not $slots.ContainsKey($slotKey)) { $slots[$slotKey] = @() }; $slots[$slotKey] += $id }
foreach ($slotKey in $slots.Keys) {
    $ids = $slots[$slotKey]; if ($ids.Count -lt 2) { continue }
    $sh = @($ids | Where-Object { $Placed[$_].bloc -eq 'shared' }); if ($sh.Count) { throw "Overlap at $($slotKey): $($ids -join ' ')" }
    $main = @($ids | Where-Object { -not $Placed[$_].branch }); if (@($main | ForEach-Object { $Placed[$_].bloc } | Select-Object -Unique).Count -ne $main.Count) { throw "Overlap at $($slotKey): $($ids -join ' ')" }
}
$missing = @($NewTech.Keys | Where-Object { -not $Placed.Contains($_) }) + @($Old.Keys | Where-Object { -not $Placed.Contains($_) })
if ($missing.Count) { throw "Not placed: $($missing -join ' ')" }

# ---------- common/technologies/doc_tech.txt ----------
function Indent([string]$text, [string]$tabs) { ($text -split "`n" | ForEach-Object { "$tabs$_" }) -join "`n" }
$s = "# The modern technology tree: generated by tools/tech/make_techtree.ps1 from tools/tech/tech_data.ps1 - edit there.`n"
$s += "# Rows: two per five years from 1960. Columns: three slots apart. Lines of the three blocs share their columns and are`n# hidden for the other blocs with allow_branch (common/scripted_triggers/doc_blocs.txt).`n`ntechnologies = {`n"
foreach ($id in $Placed.Keys) {
    $p = $Placed[$id]; $t = Get-Tech $id
    $body = $t.body
    if ($TankModels.ContainsKey($id)) {
        $type = 'type = modern_tank_chassis_1'
        if (-not $body.Contains($type)) { throw "Missing tank design for $id" }
        $body = $body.Replace($type, "$type`n`t`tmodel = `"$($TankModels[$id])`"")
    }
    if ($p.allow) {
        $pre = ''
        if ($body -notmatch '(?m)^allow_branch = ') { $pre += "allow_branch = { $($p.allow) }`n" }
        if ($body -notmatch '(?m)^allow = ') { $pre += "allow = { $($p.allow) }`n" }
        $body = $pre + $body
    }
    if ($ResearchDesigns.Contains($id) -and $body -notmatch 'on_research_complete') {
        $rd = $ResearchDesigns[$id]; $dlc = $Kinds[$rd[0]].dlc
        $RUc = 'OR = { original_tag = RSR original_tag = SOV }'
        $alts = @()
        if ($rd[1]) { $alts += , @($RUc, $rd[1]) }
        if ($rd[2]) { $alts += , @('doc_bloc_west = yes', $rd[2]) }
        if ($rd[3]) { $alts += , @("NOT = { doc_bloc_west = yes } NOT = { $RUc }", $rd[3]) }
        $o = "on_research_complete = {`n`tif = {`n`t`tlimit = { has_dlc = `"$($DlcName[$dlc])`" }`n"
        foreach ($al in $alts) { $o += "`t`tif = {`n`t`t`tlimit = { $($al[0]) }`n" + (Design $al[1] $rd[0] "`t`t`t") + "`t`t}`n" }
        $body += "`n" + $o + "`t}`n}"
    }
    if ($body -match '[^\x09\x0a\x0d\x20-\x7e]') { throw "$($id): non-ASCII body" }
    $s += "`n`t$id = {`n" + (Indent $body "`t`t") + "`n"
    foreach ($q in $p.paths) { $s += "`t`tpath = { leads_to_tech = $q research_cost_coeff = 1 }`n" }
    $ai = if ($t.ai) { $t.ai } else { 1 }
    $s += "`t`tresearch_cost = $($t.cost)`n`t`tstart_year = $($t.year)`n`t`tfolder = { name = $($Tabs[$p.tab].folder) position = { x = $($p.x) y = $($p.y) } }`n"
    $s += "`t`tcategories = { $($t.cat) }`n`t`tai_will_do = { factor = $ai }`n`t}`n"
}
$s += "}`n"
[IO.File]::WriteAllText((Join-Path $Mod 'common\technologies\doc_tech.txt'), $s, $noBom)
foreach ($f in 'doc_vpk.txt', 'doc_usa.txt', 'doc_exp.txt') { $p = Join-Path $Mod "common\technologies\$f"; if (Test-Path $p) { Remove-Item $p } }

# ---------- Blocs ----------
$Soviet = 'SOV RSR UKR BLR KAZ UZB TMS KYR TAJ AZR ARM GEO MOL LIT LAT EST' -split ' '
$East = 'IRQ PER SYR EGY JOR LBA SAU KUW YEM LEB ALG MOR TUN SUD OMA UAE QAT BHR AFG ETH SOM ANG MZB CUB PRK VIN LAO CAM MON PRC POL CZE HUN BUL ROM YUG ALB IND NIC' -split ' '
$tr = "# Equipment blocs of the technology tree (tools/tech/make_techtree.ps1). Each country sees the land lines of its bloc.`n"
$tr += "doc_bloc_soviet = { OR = { " + (($Soviet | ForEach-Object { "original_tag = $_" }) -join ' ') + " } }`n"
$tr += "doc_bloc_east = { NOT = { doc_bloc_soviet = yes } OR = { " + (($East | ForEach-Object { "original_tag = $_" }) -join ' ') + " } }`n"
$tr += "doc_bloc_west = { NOT = { doc_bloc_soviet = yes } NOT = { doc_bloc_east = yes } }`n"
[IO.File]::WriteAllText((Join-Path $Mod 'common\scripted_triggers\doc_blocs.txt'), $tr, $noBom)

# ---------- Equipment ----------
$e = "# Land equipment of 1971-2022 for the modern technology tree (tools/tech/tech_data.ps1). The name starts with zzzz_ so that`n# it loads after the vanilla archetypes and zz_doc_vpk, zz_doc_usa, zzz_doc_exp (a parent not loaded yet crashes the game).`n`nequipments = {`n"
foreach ($q in $NewEquip) {
    $e += "`t$($q.id) = {`n`t`tyear = $($q.year)`n`t`tarchetype = $($q.arch)`n`t`tparent = $($q.parent)`n`t`tpriority = 30`n"
    if ($q.vis) { $e += "`t`tvisual_level = $($q.vis)`n" }
    foreach ($kv in [regex]::Matches($q.stats, '(\w+) = ([\d.]+)')) { $e += "`t`t$($kv.Groups[1].Value) = $($kv.Groups[2].Value)`n" }
    if ($q.res) { $e += "`t`tresources = { $($q.res) }`n" }
    $e += "`t}`n"
}
$e += "}`n"
[IO.File]::WriteAllText((Join-Path $Mod 'common\units\equipment\zzzz_doc_modern_equipment.txt'), $e, $noBom)

# ---------- Localisation ----------
$l = "l_russian:`n # Generated by tools/tech/make_techtree.ps1.`n"
foreach ($tk in $Tabs.Keys) {
    $tab = $Tabs[$tk]; $up = $tk.ToUpper()
    $l += " $($tab.folder):0 `"$($tab.name)`"`n $($tab.folder)_desc:0 `"$($tab.name): технологии 1960–2025 годов.`"`n DOC_T_$($up)_TITLE:0 `"$($tab.title)`"`n"
    foreach ($col in $tab.cols) { $l += " DOC_T_$($up)_HEAD_$($col.c):0 `"$($col.head)`"`n" }
}
foreach ($id in $NewTech.Keys) { $t = $NewTech[$id]; $l += " $($id):0 `"$($t.name)`"`n $($id)_desc:0 `"$($t.desc)`"`n" }
foreach ($q in $NewEquip) { $l += " $($q.id):0 `"$($q.name)`"`n $($q.id)_short:0 `"$($q.short)`"`n $($q.id)_desc:0 `"$($q.desc)`"`n" }
[IO.File]::WriteAllText((Join-Path $Mod 'localisation\russian\doc_tech_l_russian.yml'), $l, $withBom)

# ---------- Sprites ----------
$g2 = "spriteTypes = {`n    # The modern technology tree (tools/tech/make_techtree.ps1).`n"
$g2 += "    corneredTileSpriteType = { name = `"GFX_doc_tech_blueprint_bg`" textureFile = `"gfx/interface/techtree/doc_tech_grid.dds`" size = { x = 140 y = 140 } borderSize = { x = 0 y = 0 } tilingCenter = yes alwaystransparent = yes }`n"
foreach ($id in $NewTech.Keys) { $g2 += "    spriteType = { name = `"GFX_$($id)_medium`" textureFile = `"gfx/interface/technologies/doc_tech/$id.dds`" }`n" }
$g2 += "}`n"
[IO.File]::WriteAllText((Join-Path $Mod 'interface\doc_tech.gfx'), $g2, $noBom)

# ---------- Folders ----------
$tagsPath = Join-Path $Mod 'common\technology_tags\00_technology.txt'
$tags = [IO.File]::ReadAllText($tagsPath); $nl = if ($tags.Contains("`r`n")) { "`r`n" } else { "`n" }; $tags = $tags -replace "`r`n", "`n"
$off = @('infantry_folder', 'support_folder', 'armour_folder', 'nsb_armour_folder', 'artillery_folder', 'naval_folder', 'mtgnavalfolder', 'mtgnavalsupportfolder', 'air_techs_folder', 'bba_air_techs_folder', 'electronics_folder', 'industry_folder', 'doc_vpk_folder', 'doc_usa_folder', 'doc_exp_folder')
foreach ($f in $off) {
    $m = [regex]::Match($tags, "(?ms)^\t$f = \{\n(.*?)^\t\}\n")
    if (-not $m.Success) { throw "Folder $f not found" }
    $ledger = [regex]::Match($m.Groups[1].Value, 'ledger = (\w+)').Groups[1].Value
    $tags = $tags.Remove($m.Index, $m.Length).Insert($m.Index, "`t$f = {`n`t`tledger = $ledger`n`t`t# Chaos of Decade: replaced by the modern tree (tools/tech/make_techtree.ps1).`n`t`tavailable = { always = no }`n`t}`n")
}
$tags = [regex]::Replace($tags, "(?s)# DOC_TECH folders BEGIN.*?# DOC_TECH folders END\n", '')
$blk = "# DOC_TECH folders BEGIN`n"
foreach ($tk in $Tabs.Keys) { $blk += "`t$($Tabs[$tk].folder) = {`n`t`tledger = $($Tabs[$tk].ledger)`n`t}`n" }
$blk += "# DOC_TECH folders END`n"
$i = $tags.IndexOf("`tland_doctrine_folder = {"); if ($i -lt 0) { throw 'land_doctrine_folder not found' }
$tags = $tags.Insert($i, $blk)
[IO.File]::WriteAllText($tagsPath, ($tags -replace "`n", $nl), $noBom)

# ---------- GUI ----------
function Set-Block([string]$text, [string]$name, [string]$block, [string]$anchor) {
    $begin = "# DOC_ARSENAL $name BEGIN"; $end = "# DOC_ARSENAL $name END"
    $text = [regex]::Replace($text, "[ \t]*" + [regex]::Escape($begin) + "[\s\S]*?" + [regex]::Escape($end) + "[^\n]*\n", '')
    $i = $text.IndexOf($anchor); if ($i -lt 0) { throw "Anchor not found for $name" }
    $ls = $text.LastIndexOf("`n", $i) + 1
    return $text.Substring(0, $ls) + $begin + "`n" + $block.TrimEnd() + "`n" + $end + "`n" + $text.Substring($ls)
}
function TextBox([string]$name, [int]$x, [int]$y, [string]$font, [string]$text, [int]$w, [string]$format) {
    "`t`t`t`tinstantTextBoxType = {`n`t`t`t`t`tname = `"$name`"`n`t`t`t`t`tposition = { x = $x y = $y }`n`t`t`t`t`ttextureFile = `"`"`n`t`t`t`t`tfont = `"$font`"`n`t`t`t`t`tborderSize = { x = 0 y = 0 }`n`t`t`t`t`ttext = `"$text`"`n`t`t`t`t`tmaxWidth = $w`n`t`t`t`t`tmaxHeight = 40`n`t`t`t`t`tformat = $format`n`t`t`t`t`tOrientation = `"UPPER_LEFT`"`n`t`t`t`t}`n"
}
$guiPath = Join-Path $Mod 'interface\countrytechtreeview.gui'
$gt = [IO.File]::ReadAllText($guiPath); $gnl = if ($gt.Contains("`r`n")) { "`r`n" } else { "`n" }; $gui = $gt -replace "`r`n", "`n"
$vpkItems = [regex]::Match($gui, '(?s)\tcontainerWindowType = \{\n\t\tname = "techtree_doc_vpk_folder_item".*?\n\tcontainerWindowType = \{\n\t\tname = "techtree_doc_vpk_folder_small_item".*?\n\t\}\n')
if (-not $vpkItems.Success) { throw 'VPK item templates not found' }
foreach ($tk in $Tabs.Keys) {
    $tab = $Tabs[$tk]; $up = $tk.ToUpper()
    $ids = @($Placed.Keys | Where-Object { $Placed[$_].tab -eq $tk })
    $maxX = ($ids | ForEach-Object { $Placed[$_].x } | Measure-Object -Maximum).Maximum
    $maxY = ($ids | ForEach-Object { $Placed[$_].y } | Measure-Object -Maximum).Maximum
    # One slot of the grid: the items are 72x72, so 84 leaves a gap of 12 px between neighbours.
    $Slot = 84
    $W = 200 + $maxX * $Slot + 260; $H = 120 + $maxY * $Slot + 160
    $targets = @{}; foreach ($id in $ids) { foreach ($q in $Placed[$id].paths) { $targets[$q] = 1 } }
    $roots = @($ids | Where-Object { -not $targets.ContainsKey($_) })
    $c = "`t`tcontainerWindowType = {`n`t`t`tname = `"$($tab.folder)`"`n`t`t`tposition = { x=0 y=47 }`n`t`t`tsize = { width = 100%% height = 100%% }`n"
    $c += "`t`t`tmargin = { top = 13 left = 13 bottom = 24 right = 25}`n`t`t`tdrag_scroll = { left middle }`n`t`t`tverticalScrollbar = `"right_vertical_slider`"`n`t`t`thorizontalScrollbar = `"bottom_horizontal_slider`"`n`t`t`tscroll_wheel_factor = 40`n`n"
    $c += "`t`t`tbackground = {`n`t`t`t`tname = `"Background`"`n`t`t`t`tquadTextureSprite =`"GFX_tiled_window_2b_border`"`n`t`t`t}`n`n"
    $c += "`t`t`tcontainerWindowType = {`n`t`t`t`tname = `"size_filler`"`n`t`t`t`tposition = { x=0 y=0 }`n`t`t`t`tsize = {`n`t`t`t`t`twidth = $W height = $H`n`t`t`t`t`tmin = { width = 100%% height = 100%% }`n`t`t`t`t}`n"
    $c += "`t`t`t`tbackground = {`n`t`t`t`t`tname = `"Background`"`n`t`t`t`t`tquadTextureSprite = `"GFX_doc_tech_blueprint_bg`"`n`t`t`t`t}`n"
    $c += TextBox "doc_t_$($tk)_title" 24 14 'hoi_22tech' "DOC_T_$($up)_TITLE" 900 'left'
    for ($y = 0; $y -le $maxY; $y += 2) { $c += TextBox "doc_t_$($tk)_year_$y" 24 (138 + $y * $Slot) 'hoi_36header' ([string](1960 + $y * 2.5)) 110 'left' }
    foreach ($col in $tab.cols) { $c += TextBox "doc_t_$($tk)_head_$($col.c)" (200 + $col.c * $Slot - 56) 62 'hoi_22tech' "DOC_T_$($up)_HEAD_$($col.c)" 183 'centre' }
    $c += "`t`t`t}`n`n"
    foreach ($root in $roots) { $c += "`t`t`tgridboxtype = {`n`t`t`t`tname = `"$($root)_tree`"`n`t`t`t`tposition = { x = 200 y = 120 }`n`t`t`t`tsize = { width = $($W - 200) height = $($H - 120) }`n`t`t`t`tslotsize = { width = $Slot height = $Slot }`n`t`t`t`tformat = `"UP`"`n`t`t`t}`n" }
    $c += "`t`t}`n"
    $gui = Set-Block $gui "doc_tech_$tk" $c "`t`tcontainerWindowType = {`n`t`t`tname = `"folder_tabs`""
    $b = "`t`t`tbuttonType = {`n`t`t`t`tposition = { x = $($tab.x) y = 0 }`n`t`t`t`tname = `"$($tab.folder)_tab`"`n`t`t`t`tquadTextureSprite = `"$($tab.tab)`"`n`t`t`t`tframe = 1`n`t`t`t`tclicksound = $($tab.click)`n`t`t`t}"
    $gui = Set-Block $gui "doc_tech_$($tk)_tab" $b "`t`t`ticonType = {`n`t`t`t`tname = `"highlight_industry_folder`""
    $items = "`t# Chaos of Decade: tech items of the $($tab.folder).`n" + $vpkItems.Value.Replace('techtree_doc_vpk_folder_', "techtree_$($tab.folder)_")
    $gui = Set-Block $gui "doc_tech_$($tk)_items" $items "`t# Chaos of Decade: tech items of the VPK folder."
    "{0,-16} {1,3} technologies, {2,2} roots, sheet {3}x{4}" -f $tab.folder, $ids.Count, $roots.Count, $W, $H
}
[IO.File]::WriteAllText($guiPath, ($gui -replace "`n", $gnl), $noBom)

# ---------- Starting technologies ----------
if (-not $NoHistory) {
    $tierOf = @{}; foreach ($kv in $Tier.GetEnumerator()) { foreach ($tg in ($kv.Value -split ' ')) { $tierOf[$tg] = [int]$kv.Key } }
    $n = 0; $nDes = 0
    foreach ($f in Get-ChildItem (Join-Path $Mod 'history\countries') -Filter '*.txt') {
        $tag = $f.Name.Substring(0, 3)
        $bloc = if ($Soviet -contains $tag) { 'soviet' } elseif ($East -contains $tag) { 'east' } else { 'west' }
        $limit = if ($tierOf.ContainsKey($tag)) { $tierOf[$tag] } else { 1975 }
        # The lines of its bloc and the shared ones; national branches start after 1991 and are researched in the game.
        $set = @($Placed.Keys | Where-Object { $q = $Placed[$_]; ($q.bloc -eq 'shared' -or $q.bloc -eq $bloc) -and -not $q.branch -and (Get-Tech $_).year -le $limit })
        $raw = [IO.File]::ReadAllBytes($f.FullName); $hasBom = $raw.Length -ge 3 -and $raw[0] -eq 0xEF
        $text = [IO.File]::ReadAllText($f.FullName); if ($text.Length -and $text[0] -eq [char]0xfeff) { $text = $text.Substring(1) }
        $text = [regex]::Replace($text, '(?s)\r?\n?# DOC_TECH BEGIN.*?# DOC_TECH END[^\n]*\n?', "`n").TrimEnd() + "`n"
        $block = "`n# DOC_TECH BEGIN - tools/tech/make_techtree.ps1: the $bloc bloc and the shared lines up to $limit.`nset_technology = {`n" + (($set | ForEach-Object { "`t$_ = 1" }) -join "`n") + "`n}`n"
        # Aircraft and ship designs of the technologies the country has (tools/tech/designs_data.ps1).
        $grp = if ($tag -eq 'USA' -or $tag -eq 'UNM') { 'usa' } else { $bloc }
        foreach ($dlc in 'bba', 'mtg') {
            $ds = @($StartDesigns | Where-Object { $_[0] -eq $grp -and $Kinds[$_[2]].dlc -eq $dlc -and $set -contains $_[3] })
            if ($ds.Count) { $block += "if = {`n`tlimit = { has_dlc = `"$($DlcName[$dlc])`" }`n" + (($ds | ForEach-Object { Design $_[1] $_[2] "`t" }) -join '') + "}`n"; $nDes += $ds.Count }
        }
        $block += "# DOC_TECH END`n"
        if ($block -match '[^\x00-\x7f]') { $hasBom = $true }
        [IO.File]::WriteAllText($f.FullName, $text + $block, (New-Object Text.UTF8Encoding $hasBom))
        $n++
    }
    "History: $n countries, $nDes designs"
}

# ---------- Icons ----------
if (-not $NoIcons) {
    $out = Join-Path $Mod 'gfx\interface\technologies\doc_tech'
    if (-not (Test-Path $out)) { New-Item -ItemType Directory -Force $out | Out-Null }
    foreach ($id in $NewTech.Keys) {
        if ($Only -and -not ($Only -contains $id)) { continue }
        Set-Palette $Placed[$id].pal
        Save-Dds (New-Blueprint $NewTech[$id].title $NewTech[$id].draw) (Join-Path $out "$id.dds")
    }
    Set-Palette steel
    $tile = New-Object Drawing.Bitmap 140, 140, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($tile); $g.Clear((PC tile))
    for ($i = 0; $i -lt 140; $i += 14) { $pen = New-Object Drawing.Pen (PC grid $(if ($i % 70 -eq 0) { 90 } else { 34 })), 1; $g.DrawLine($pen, $i, 0, $i, 139); $g.DrawLine($pen, 0, $i, 139, $i) }
    $g.Dispose(); Save-Dds $tile (Join-Path $Mod 'gfx\interface\techtree\doc_tech_grid.dds')
    Set-Palette green
    if ($Preview) {
        $list = @($NewTech.Keys | Where-Object { -not $Only -or $Only -contains $_ })
        $cols = 8; $rows = [int][Math]::Ceiling($list.Count / $cols)
        $sheet = New-Object Drawing.Bitmap (160 * $cols), (66 * $rows)
        $g = [Drawing.Graphics]::FromImage($sheet); $g.Clear([Drawing.Color]::FromArgb(255, 40, 40, 40)); $i = 0
        foreach ($id in $list) { $g.DrawImage((Read-Dds (Join-Path $out "$id.dds")), ($i % $cols) * 160 + 5, [Math]::Floor($i / $cols) * 66 + 4); $i++ }
        $sheet.Save($Preview)
    }
}
"Technologies: $($Placed.Count) ($($NewTech.Count) new), equipment: $($NewEquip.Count) new"
