# Static check for the VPK tab and its data. Run from any directory.
param([string]$Mod = (Join-Path $PSScriptRoot '..\..\chaos_of_decade'))
$ErrorActionPreference = 'Stop'

function Read-ModText([string]$path) {
    $bytes = [IO.File]::ReadAllBytes((Join-Path $Mod $path))
    $s = [Text.Encoding]::UTF8.GetString($bytes)
    if ($path.EndsWith('.yml')) {
        if ($s[0] -ne [char]0xfeff) { throw "Missing UTF-8 BOM: $path" }
        $s = $s.Substring(1)
    }
    if ($s.Contains([char]0xfeff)) { throw "Unexpected BOM: $path" }
    return ($s -replace '(?m)#.*$', '')
}

$gui = Read-ModText 'interface/countrytechtreeview.gui'
$folders = Read-ModText 'common/technology_tags/00_technology.txt'
$tech = Read-ModText 'common/technologies/doc_vpk.txt'
$equipment = Read-ModText 'common/units/equipment/doc_vpk_equipment.txt'
$gfx = Read-ModText 'interface/doc_vpk.gfx'
$loc = Read-ModText 'localisation/russian/doc_vpk_l_russian.yml'
$null = Read-ModText 'common/scripted_effects/doc_vpk_army.txt'

# Check the actual parent of each control; a tab outside folder_tabs is ignored.
$stack = [Collections.Generic.Stack[string]]::new()
$paths = @()
foreach ($token in [regex]::Matches($gui, '(\w+)\s*=\s*\{|\{|\}|name\s*=\s*"([^"]+)"|"[^"]*"')) {
    if ($token.Value -eq '}') { $null = $stack.Pop() }
    elseif ($token.Value.EndsWith('{')) { $stack.Push($token.Groups[1].Value) }
    elseif ($token.Groups[2].Success) {
        $stack.Push($stack.Pop() + ':' + $token.Groups[2].Value)
        $paths += $stack.ToArray() -join '/'
    }
}
if ($stack.Count) { throw 'Unclosed GUI block' }
$window = 'containerWindowType:countrytechtreeview/guiTypes'
$tab = "buttonType:doc_vpk_folder_tab/containerWindowType:folder_tabs/$window"
$folder = "containerWindowType:doc_vpk_folder/$window"
if (@($paths -eq $tab).Count -ne 1 -or @($paths -eq $folder).Count -ne 1) { throw 'Missing, duplicated or misplaced VPK control' }
if ($folders -notmatch '(?s)industry_folder\s*=\s*\{[^}]*\}\s*doc_vpk_folder\s*=\s*\{' -or
    $gui -notmatch 'name\s*=\s*"doc_vpk_folder_tab"\s*quadTextureSprite\s*=\s*"GFX_doc_vpk_folder_tab"' -or
    $gfx -notmatch 'name\s*=\s*"GFX_doc_vpk_folder_tab"[^}]*noOfFrames\s*=\s*2' -or
    $loc -notmatch '(?m)^\s*doc_vpk_folder:') { throw 'Broken VPK registration' }

foreach ($file in [regex]::Matches($gfx, 'textureFile\s*=\s*"([^"]+)"','IgnoreCase')) {
    if (!(Test-Path -LiteralPath (Join-Path $Mod $file.Groups[1].Value))) { throw $file.Value }
}
$ids = @([regex]::Matches($tech, '(?m)^\s*(doc_vpk_\w+)\s*=\s*\{') | ForEach-Object { $_.Groups[1].Value })
$links = @([regex]::Matches($tech, 'leads_to_tech\s*=\s*(\w+)') | ForEach-Object { $_.Groups[1].Value })
$roots = @($ids | Where-Object { $_ -notin $links })
foreach ($id in $roots) {
    if ("gridboxtype:$($id)_tree/$folder" -notin $paths) { throw "Missing grid: $id" }
}
foreach ($id in $links) { if ($id -notin $ids) { throw "Unknown target: $id" } }
foreach ($id in $ids) {
    if ($gfx -notmatch "GFX_$($id)_medium\b" -or $loc -notmatch "(?m)^\s*$($id):") { throw "Missing icon or label: $id" }
}
foreach ($entry in [regex]::Matches($tech, 'enable_equipments\s*=\s*\{\s*(doc_\w+)')) {
    if ($equipment -notmatch ("\b" + $entry.Groups[1].Value + "\s*=\s*\{")) { throw $entry.Value }
}
if ($ids.Count -ne 48 -or $roots.Count -ne 4 -or $links.Count -ne 44) { throw 'Unexpected VPK tree size' }
$allowed = [regex]::Match($folders, '(?s)doc_vpk_folder\s*=\s*\{(.+?)land_doctrine_folder').Groups[1].Value
$tags = @([regex]::Matches($allowed, 'original_tag\s*=\s*(\w+)') | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique)
if ($tags.Count -ne 16) { throw 'Expected the USSR and 15 republics' }
foreach ($tag in $tags) {
    $country = @(Get-ChildItem (Join-Path $Mod 'history/countries') -Filter "$tag*.txt")
    if ($country.Count -ne 1) { throw "Missing or ambiguous country: $tag" }
    $history = [IO.File]::ReadAllText($country[0].FullName)
    $start = @([regex]::Matches($history, '\b(doc_vpk_\w+)\s*=\s*1\b') | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique)
    if ($start.Count -ne 22) { throw "Unexpected number of starting technologies: $tag" }
    foreach ($id in $start) { if ($id -notin $ids) { throw "Unknown starting tech: $tag $id" } }
}
"VPK OK: $($ids.Count) technologies, $($links.Count) links, $($roots.Count) grids, $($tags.Count) countries"
