# Generates the region-indexed part of the "Russian opposition" mechanic:
# scripted effects, triggers and localisation, sprite definitions, and the GUI
# elements and scripted GUI rules that are spliced into the GKChP window.
# Re-run after changing the data tables below:
#   powershell -ExecutionPolicy Bypass -File tools\gkchp\gen_opposition.ps1
param([string]$Mod = (Join-Path $PSScriptRoot '..\..\chaos_of_decade'))
$ErrorActionPreference = 'Stop'
$Mod = (Resolve-Path $Mod).Path
$utf8 = New-Object Text.UTF8Encoding $false
$utf8bom = New-Object Text.UTF8Encoding $true
function Save-Text([string]$rel, [string]$text, [bool]$bom = $false) {
    $enc = if ($bom) { $utf8bom } else { $utf8 }
    [IO.File]::WriteAllText((Join-Path $Mod $rel), ($text -replace "`r?`n", "`r`n"), $enc)
}

# ------------------------------------------------------------------ data ----
# Macroregions. c/o: starting control and opposition from the spec; dc/do: own weekly drift.
$Regions = @(
    @{ i = 1; key = 'nw';       name = 'Северо-Запад';     nb = 2, 3, 6;    c = 45; o = 65; w = 1.5; dc = 0;   do = 0.3; lx = -45; ly = -16 },
    @{ i = 2; key = 'center';   name = 'Центр';            nb = 1, 3, 4;    c = 80; o = 30; w = 2;   dc = 0.3; do = 0;   lx = -22; ly = -14 },
    @{ i = 3; key = 'volga';    name = 'Поволжье';         nb = 1, 2, 4, 6; c = 65; o = 35; w = 1;   dc = 0;   do = 0;   lx = -26; ly = -24 },
    @{ i = 4; key = 'south';    name = 'Юг';               nb = 2, 3, 5;    c = 65; o = 30; w = 1;   dc = 0;   do = 0;   lx = -10; ly = -12 },
    @{ i = 5; key = 'caucasus'; name = 'Северный Кавказ';  nb = 4;          c = 50; o = 40; w = 1;   dc = 0;   do = 0;   lx = 18;  ly = -10 },
    @{ i = 6; key = 'ural';     name = 'Урал';             nb = 1, 3, 7;    c = 70; o = 35; w = 1;   dc = 0;   do = 0;   lx = -16; ly = -10 },
    @{ i = 7; key = 'siberia';  name = 'Сибирь';           nb = 6, 8;       c = 60; o = 30; w = 1;   dc = 0;   do = 0;   lx = -22; ly = -10 },
    @{ i = 8; key = 'fareast';  name = 'Дальний Восток';   nb = 7;          c = 55; o = 25; w = 1;   dc = 0;   do = 0;   lx = -50; ly = -10 }
)
$wsum = ($Regions | ForEach-Object { $_.w } | Measure-Object -Sum).Sum

# Measures. cat: 1 administrative, 2 political, 3 force. *now: applied at start; *end: at completion.
$Measures = @(
    @{ i = 1;  key = 'commission'; cost = 20; dur = 7;  cd = 21; cat = 1; cnow = 0;  onow = 0; cend = 5;  oend = 0;   name = 'Направить союзную комиссию';            desc = 'Комиссия союзных ведомств разбирает конфликты на месте.\nКонтроль §G+5§! по завершении.' },
    @{ i = 2;  key = 'councils';   cost = 30; dur = 10; cd = 30; cat = 2; cnow = 0;  onow = 0; cend = 6;  oend = -5;  name = 'Переговоры с местными советами';        desc = 'Москва договаривается с советами о порядке работы.\nКонтроль §G+6§!, оппозиция §G-5§! по завершении.' },
    @{ i = 3;  key = 'finance';    cost = 40; dur = 14; cd = 45; cat = 1; cnow = 0;  onow = 0; cend = 10; oend = 0;   name = 'Чрезвычайное финансирование';           desc = 'Деньги на зарплаты, снабжение и коммунальное хозяйство.\nКонтроль §G+10§! по завершении. Растёт государственный долг.' },
    @{ i = 4;  key = 'links';      cost = 25; dur = 14; cd = 30; cat = 1; cnow = 0;  onow = 0; cend = 8;  oend = 0;   name = 'Восстановление административных связей'; desc = 'Восстанавливаются каналы между министерствами и областями.\nКонтроль §G+8§! по завершении, распад управления немного замедляется.' },
    @{ i = 5;  key = 'compromise'; cost = 35; dur = 14; cd = 45; cat = 2; cnow = -2; onow = 0; cend = 0;  oend = -12; name = 'Политический компромисс';               desc = 'Уступки местным политикам ради прекращения противостояния.\nКонтроль §R-2§! сразу, оппозиция §G-12§! по завершении.' },
    @{ i = 6;  key = 'powers';     cost = 40; dur = 14; cd = 60; cat = 3; cnow = 12; onow = 0; cend = -6; oend = 3;   name = 'Чрезвычайные полномочия';               desc = 'Особый режим управления на время кризиса.\nКонтроль §G+12§! сразу, но по окончании режима §R-6§!, оппозиция §R+3§!. Стабильность §R-1%§!.' },
    @{ i = 7;  key = 'support';    cost = 25; dur = 10; cd = 21; cat = 1; cnow = 0;  onow = 0; cend = 5;  oend = -3;  name = 'Поддержка местной администрации';       desc = 'Помощь лояльным областным руководителям.\nКонтроль §G+5§!, оппозиция §G-3§! по завершении.' },
    @{ i = 8;  key = 'program';    cost = 50; dur = 21; cd = 60; cat = 1; cnow = 0;  onow = 0; cend = 12; oend = -8;  name = 'Программа стабилизации региона';        desc = 'Комплекс мер по снабжению, занятости и работе органов власти.\nКонтроль §G+12§!, оппозиция §G-8§! по завершении.' },
    @{ i = 9;  key = 'commandant'; cost = 35; dur = 14; cd = 45; cat = 3; cnow = 8;  onow = 0; cend = 0;  oend = 3;   name = 'Военная комендатура';                   desc = 'Гарнизон берёт на себя охрану учреждений и связи.\nКонтроль §G+8§! сразу, оппозиция §R+3§! по завершении. Стабильность §R-1%§!.' },
    @{ i = 10; key = 'districts';  cost = 30; dur = 10; cd = 30; cat = 2; cnow = 0;  onow = 0; cend = 6;  oend = -4;  name = 'Округа и гражданские власти';           desc = 'Командование округа передаёт дела гражданской администрации.\nКонтроль §G+6§!, оппозиция §G-4§! по завершении.' },
    @{ i = 11; key = 'operative';  cost = 30; dur = 14; cd = 45; cat = 3; cnow = 0;  onow = 0; cend = 0;  oend = -10; name = 'Оперативная разработка';                desc = 'Органы госбезопасности работают с лидерами оппозиции.\nОппозиция §G-10§! по завершении. Частое применение вызывает недовольство.' },
    @{ i = 12; key = 'audit';      cost = 25; dur = 10; cd = 30; cat = 1; cnow = 0;  onow = 0; cend = 7;  oend = 0;   name = 'Проверка аппарата';                     desc = 'Проверка исполнения распоряжений в областных учреждениях.\nКонтроль §G+7§! по завершении, распад управления немного замедляется.' },
    @{ i = 13; key = 'militia';    cost = 25; dur = 10; cd = 30; cat = 3; cnow = 0;  onow = 0; cend = 5;  oend = -4;  name = 'Усиление милиции';                      desc = 'Дополнительные наряды и проверки.\nКонтроль §G+5§!, оппозиция §G-4§! по завершении.' },
    @{ i = 14; key = 'laworder';   cost = 35; dur = 14; cd = 45; cat = 3; cnow = 0;  onow = 0; cend = 8;  oend = -6;  name = 'Восстановить правопорядок';             desc = 'Массовые проверки и задержания нарушителей порядка.\nКонтроль §G+8§!, оппозиция §G-6§! по завершении. Стабильность §R-1%§!, пока не пресечён произвол.' }
)
# Leaders: 1 Yanaev, 2 Yazov, 3 Kryuchkov, 4 Pugo. Slots list the measures in button order.
$Leaders = @(
    @{ i = 1; flag = 'doc132_ruler_yanaev';    slots = 7, 1, 4, 2, 5, 3, 8;    eff = 100, 120, 70 },
    @{ i = 2; flag = 'doc132_ruler_yazov';     slots = 1, 7, 4, 9, 6, 10, 2, 8; eff = 90, 70, 130 },
    @{ i = 3; flag = 'doc132_ruler_kryuchkov'; slots = 1, 7, 11, 4, 12, 5, 3, 8; eff = 120, 80, 110 },
    @{ i = 4; flag = 'doc132_ruler_pugo';      slots = 1, 7, 13, 14, 2, 5, 4, 8; eff = 100, 100, 115 }
)
$tiers = 0.8, 1.0, 1.25, 1.5
function Cost($m, $t) { [int][Math]::Round($m.cost * $tiers[$t]) }

# Map layout inside the GKChP window.
$MapX = 18; $MapY = 162
$boxes = @{}
foreach ($l in Get-Content (Join-Path $PSScriptRoot 'region_boxes.tsv')) {
    $p = $l.Split("`t"); $boxes[[int]$p[0]] = @{ x = [int]$p[1]; y = [int]$p[2]; w = [int]$p[3]; h = [int]$p[4]; cx = [int]$p[5]; cy = [int]$p[6] }
}

$sb = New-Object Text.StringBuilder
function W([string]$s) { [void]$sb.AppendLine($s) }
function Reset { [void]$sb.Clear() }

# ------------------------------------------------------- scripted effects ----
Reset
W '# GENERATED by tools/gkchp/gen_opposition.ps1. Do not edit by hand.'
W '# Region index: 1 North-West, 2 Centre, 3 Volga, 4 South, 5 North Caucasus, 6 Urals, 7 Siberia, 8 Far East.'
W ''
W '# Starting values; doc133_opp_activate then adjusts them for the earlier stages.'
W 'docopp_init_regions = {'
foreach ($r in $Regions) { W "    set_variable = { docopp_c_$($r.i) = $($r.c) }"; W "    set_variable = { docopp_o_$($r.i) = $($r.o) }"; W "    set_variable = { docopp_m_$($r.i) = 0 }"; W "    set_variable = { docopp_st_$($r.i) = 0 }"; W "    set_variable = { docopp_wdc_$($r.i) = 0 }"; W "    set_variable = { docopp_wdo_$($r.i) = 0 }" }
W '}'
W ''
W '# Adds temp docopp_add_c / docopp_add_o to every region.'
W 'docopp_add_all = {'
foreach ($r in $Regions) { W "    add_to_variable = { docopp_c_$($r.i) = docopp_add_c }"; W "    add_to_variable = { docopp_o_$($r.i) = docopp_add_o }" }
W '    docopp_clamp = yes'
W '}'
W ''
W '# Adds temp docopp_add_c / docopp_add_o to the region in temp docopp_target.'
W 'docopp_add_target = {'
foreach ($r in $Regions) { W "    if = { limit = { check_variable = { docopp_target = $($r.i) } } add_to_variable = { docopp_c_$($r.i) = docopp_add_c } add_to_variable = { docopp_o_$($r.i) = docopp_add_o } }" }
W '    docopp_clamp = yes'
W '}'
W ''
W 'docopp_clamp = {'
foreach ($r in $Regions) { W "    clamp_variable = { var = docopp_c_$($r.i) min = 0 max = 100 }"; W "    clamp_variable = { var = docopp_o_$($r.i) min = 0 max = 100 }" }
W '}'
W ''
W '# Picks into docopp_target the region with the lowest control (0 if none qualifies).'
W '# With docopp_need_free = 1 only regions without an active measure are considered.'
W 'docopp_pick_lowest = {'
W '    set_temp_variable = { docopp_target = 0 }'
W '    set_temp_variable = { docopp_best = 101 }'
foreach ($r in $Regions) {
    W "    if = {"
    W "        limit = { check_variable = { docopp_c_$($r.i) < docopp_best } OR = { NOT = { check_variable = { docopp_need_free = 1 } } check_variable = { docopp_m_$($r.i) = 0 } } }"
    W "        set_temp_variable = { docopp_best = docopp_c_$($r.i) }"
    W "        set_temp_variable = { docopp_target = $($r.i) }"
    W "    }"
}
W '}'
W ''
W '# First region in administrative paralysis (low control, low opposition), else 0.'
W 'docopp_pick_paralysed = {'
W '    set_temp_variable = { docopp_target = 0 }'
foreach ($r in ($Regions | Sort-Object { -$_.i })) { W "    if = { limit = { check_variable = { docopp_c_$($r.i) < 40 } check_variable = { docopp_o_$($r.i) < 40 } } set_temp_variable = { docopp_target = $($r.i) } }" }
W '}'
W ''
W '# Region-wide factors shared by every region this week.'
W 'docopp_week_global = {'
W '    set_temp_variable = { docopp_g_dc = docopp_bonus_dc }'
W '    set_temp_variable = { docopp_g_do = docopp_bonus_do }'
W '    if = { limit = { has_stability < 0.35 } add_to_temp_variable = { docopp_g_dc = -0.75 } }'
W '    else_if = { limit = { has_stability > 0.6 } add_to_temp_variable = { docopp_g_dc = 0.5 } }'
W '    set_temp_variable = { docopp_t = doc132_paralysis }'
W '    multiply_temp_variable = { docopp_t = 0.02 }'
W '    subtract_from_temp_variable = { docopp_g_dc = docopp_t }'
W '    if = {'
W '        limit = { check_variable = { docopp_leader = 1 } }'
W '        set_temp_variable = { docopp_t = doc132_paralysis }'
W '        multiply_temp_variable = { docopp_t = 0.015 }'
W '        subtract_from_temp_variable = { docopp_g_dc = docopp_t }'
W '        add_to_temp_variable = { docopp_g_do = 0.2 }'
W '    }'
W '    if = { limit = { check_variable = { doc132_paralysis > 74 } } add_to_temp_variable = { docopp_g_dc = -1 } }'
W '    if = { limit = { check_variable = { docopp_leader = 2 } } add_to_temp_variable = { docopp_g_dc = 0.6 } }'
W '    if = { limit = { check_variable = { docopp_leader = 3 } } add_to_temp_variable = { docopp_g_do = -0.6 } }'
W '    if = { limit = { check_variable = { docopp_leader = 4 } } add_to_temp_variable = { docopp_g_dc = 0.3 } add_to_temp_variable = { docopp_g_do = -0.3 } }'
W '    set_variable = { docopp_gf_eco = 0 }'
W '    if = {'
W '        limit = { has_country_flag = docecon_initialized OR = { check_variable = { docecon_inflation > 25 } check_variable = { docecon_arrears > 0 } } }'
W '        add_to_temp_variable = { docopp_g_dc = -0.4 }'
W '        add_to_temp_variable = { docopp_g_do = 0.3 }'
W '        set_variable = { docopp_gf_eco = 1 }'
W '    }'
W '    if = { limit = { doc132_any_exit = yes } add_to_temp_variable = { docopp_g_do = 0.3 } }'
W '    if = { limit = { check_variable = { SOV_union_viability < 25 } } add_to_temp_variable = { docopp_g_do = 0.2 } }'
W '}'
W ''
foreach ($r in $Regions) {
    $i = $r.i
    W "docopp_week_r$i = {"
    W "    set_temp_variable = { docopp_dc = $($r.dc) }"
    W "    set_temp_variable = { docopp_do = $($r.do) }"
    foreach ($f in 'a', 'b', 'c', 'd', 'e') { W "    set_variable = { docopp_f$($f)_$i = 0 }" }
    W "    # Organised opposition erodes the administration."
    W "    if = {"
    W "        limit = { check_variable = { docopp_o_$i > 50 } }"
    W "        set_temp_variable = { docopp_t = docopp_o_$i }"
    W "        subtract_from_temp_variable = { docopp_t = 50 }"
    W "        multiply_temp_variable = { docopp_t = 0.06 }"
    W "        subtract_from_temp_variable = { docopp_dc = docopp_t }"
    W "        set_variable = { docopp_fa_$i = 1 }"
    W "    }"
    W "    # A weak administration gives the opposition room to grow."
    W "    if = {"
    W "        limit = { check_variable = { docopp_c_$i < 40 } }"
    W "        set_temp_variable = { docopp_t = 40 }"
    W "        subtract_from_temp_variable = { docopp_t = docopp_c_$i }"
    W "        multiply_temp_variable = { docopp_t = 0.05 }"
    W "        add_to_temp_variable = { docopp_do = docopp_t }"
    W "        set_variable = { docopp_fb_$i = 1 }"
    W "    }"
    W "    # Long-held control with little opposition settles the region."
    W "    if = {"
    W "        limit = { check_variable = { docopp_c_$i > 69 } check_variable = { docopp_o_$i < 36 } }"
    W "        add_to_temp_variable = { docopp_do = -1 }"
    W "        add_to_temp_variable = { docopp_dc = 0.5 }"
    W "        add_to_variable = { docopp_st_$i = 1 }"
    W "        set_variable = { docopp_fc_$i = 1 }"
    W "        if = { limit = { check_variable = { doc132_paralysis > 49 } check_variable = { docopp_leader = 1 } } add_to_temp_variable = { docopp_dc = -0.5 } }"
    W "    }"
    W "    else = { set_variable = { docopp_st_$i = 0 } }"
    W "    # Low control and low opposition: local authorities simply act on their own."
    W "    if = {"
    W "        limit = { check_variable = { docopp_c_$i < 40 } check_variable = { docopp_o_$i < 40 } }"
    W "        add_to_temp_variable = { docopp_dc = -0.75 }"
    W "        add_to_variable = { docopp_drift_n = 1 }"
    W "        set_variable = { docopp_fd_$i = 1 }"
    W "    }"
    $nbC = ($r.nb | ForEach-Object { "check_variable = { docopp_c_$_ < 30 }" }) -join ' '
    $nbO = ($r.nb | ForEach-Object { "check_variable = { docopp_o_$_ > 70 }" }) -join ' '
    W "    # A crisis next door spreads, slowly."
    W "    if = { limit = { OR = { $nbC } } add_to_temp_variable = { docopp_dc = docopp_spread } set_variable = { docopp_fe_$i = 1 } }"
    W "    if = { limit = { OR = { $nbO } } add_to_temp_variable = { docopp_do = 0.5 } set_variable = { docopp_fe_$i = 1 } }"
    W "    if = { limit = { NOT = { check_variable = { docopp_st_$i > 0 } } } add_to_temp_variable = { docopp_do = 0.3 } }"
    W "    add_to_temp_variable = { docopp_dc = docopp_g_dc }"
    W "    add_to_temp_variable = { docopp_do = docopp_g_do }"
    W "    clamp_temp_variable = { var = docopp_dc min = -4 max = 4 }"
    W "    clamp_temp_variable = { var = docopp_do min = -4 max = 4 }"
    W "    set_variable = { docopp_wdc_$i = docopp_dc }"
    W "    set_variable = { docopp_wdo_$i = docopp_do }"
    W "}"
    W ''
}
W '# One weekly step for all regions: compute every change first, then apply.'
W 'docopp_week_regions = {'
W '    set_variable = { docopp_drift_n = 0 }'
W '    docopp_week_global = yes'
foreach ($r in $Regions) { W "    docopp_week_r$($r.i) = yes" }
foreach ($r in $Regions) { W "    add_to_variable = { docopp_c_$($r.i) = docopp_wdc_$($r.i) }"; W "    add_to_variable = { docopp_o_$($r.i) = docopp_wdo_$($r.i) }" }
W '    docopp_clamp = yes'
W '    docopp_aggregate = yes'
W '}'
W ''
W '# Overall figures. Centre and North-West weigh more; collapsed regions are not hidden by averages.'
W 'docopp_aggregate = {'
W '    set_variable = { docopp_ctrl = 0 }'
W '    set_variable = { docopp_opp = 0 }'
W '    set_variable = { docopp_crisis_n = 0 }'
W '    set_variable = { docopp_high_n = 0 }'
W '    set_variable = { docopp_min_c = 100 }'
foreach ($r in $Regions) {
    $i = $r.i
    W "    set_temp_variable = { docopp_t = docopp_c_$i }"
    W "    multiply_temp_variable = { docopp_t = $($r.w) }"
    W "    add_to_variable = { docopp_ctrl = docopp_t }"
    W "    set_temp_variable = { docopp_t = docopp_o_$i }"
    W "    multiply_temp_variable = { docopp_t = $($r.w) }"
    W "    add_to_variable = { docopp_opp = docopp_t }"
    W "    if = { limit = { check_variable = { docopp_c_$i < 35 } } add_to_variable = { docopp_crisis_n = 1 } }"
    W "    if = { limit = { check_variable = { docopp_c_$i > 69 } } add_to_variable = { docopp_high_n = 1 } }"
    W "    if = { limit = { check_variable = { docopp_c_$i < docopp_min_c } } set_variable = { docopp_min_c = docopp_c_$i } }"
}
W "    divide_variable = { docopp_ctrl = $wsum }"
W "    divide_variable = { docopp_opp = $wsum }"
foreach ($r in $Regions) { W "    if = { limit = { check_variable = { docopp_c_$($r.i) < 25 } } add_to_variable = { docopp_ctrl = -4 } }"; W "    if = { limit = { check_variable = { docopp_o_$($r.i) > 70 } } add_to_variable = { docopp_opp = 3 } }" }
W '    clamp_variable = { var = docopp_ctrl min = 0 max = 100 }'
W '    clamp_variable = { var = docopp_opp min = 0 max = 100 }'
W '    set_variable = { docopp_stage = 1 }'
W '    if = { limit = { check_variable = { docopp_crisis_n > 1 } } set_variable = { docopp_stage = 2 } }'
W '    if = { limit = { OR = { check_variable = { docopp_ctrl < 40 } check_variable = { docopp_crisis_n > 3 } } } set_variable = { docopp_stage = 3 } }'
W '    if = { limit = { check_variable = { docopp_ctrl < 25 } } set_variable = { docopp_stage = 4 } }'
W '    if = { limit = { has_country_flag = doc133_opp_active } set_variable = { doc132_control = docopp_ctrl } }'
W '}'
W ''

# Efficiency of a measure category for the current leader (temp docopp_cat -> temp docopp_k, percent).
W '# Effectiveness in percent for category temp docopp_cat (1 administrative, 2 political, 3 force).'
W 'docopp_calc_k = {'
W '    set_temp_variable = { docopp_k = 100 }'
W '    if = { limit = { check_variable = { docopp_cat = 1 } } set_temp_variable = { docopp_k = docopp_eff_1 } }'
W '    if = { limit = { check_variable = { docopp_cat = 2 } } set_temp_variable = { docopp_k = docopp_eff_2 } }'
W '    if = { limit = { check_variable = { docopp_cat = 3 } } set_temp_variable = { docopp_k = docopp_eff_3 } }'
W '    if = { limit = { check_variable = { docopp_cat = 1 } has_country_flag = docopp_envoys } multiply_temp_variable = { docopp_k = 1.25 } }'
W '    if = {'
W '        limit = { check_variable = { docopp_leader = 1 } }'
W '        # Under Yanaev every measure loses force as the apparatus decays.'
W '        set_temp_variable = { docopp_decay = doc132_paralysis }'
W '        divide_temp_variable = { docopp_decay = -150 }'
W '        add_to_temp_variable = { docopp_decay = 1 }'
W '        clamp_temp_variable = { var = docopp_decay min = 0.3 max = 1 }'
W '        multiply_temp_variable = { docopp_k = docopp_decay }'
W '    }'
W '    clamp_temp_variable = { var = docopp_k min = 20 max = 200 }'
W '}'
W ''

# Start effects.
foreach ($m in $Measures) {
    $i = $m.i
    W "docopp_start_$i = {"
    W "    if = { limit = { check_variable = { docopp_tier = 0 } } add_political_power = -$(Cost $m 0) }"
    W "    else_if = { limit = { check_variable = { docopp_tier = 1 } } add_political_power = -$(Cost $m 1) }"
    W "    else_if = { limit = { check_variable = { docopp_tier = 2 } } add_political_power = -$(Cost $m 2) }"
    W "    else = { add_political_power = -$(Cost $m 3) }"
    W "    set_temp_variable = { docopp_cat = $($m.cat) }"
    W "    docopp_calc_k = yes"
    W "    set_temp_variable = { docopp_add_c = $($m.cnow) }"
    W "    set_temp_variable = { docopp_add_o = $($m.onow) }"
    W "    multiply_temp_variable = { docopp_add_c = docopp_k }"
    W "    divide_temp_variable = { docopp_add_c = 100 }"
    W "    multiply_temp_variable = { docopp_add_o = docopp_k }"
    W "    divide_temp_variable = { docopp_add_o = 100 }"
    foreach ($r in $Regions) {
        $j = $r.i
        W "    if = {"
        W "        limit = { check_variable = { docopp_sel = $j } }"
        W "        set_variable = { docopp_m_$j = $i }"
        W "        set_variable = { docopp_e_$j = global.num_days }"
        W "        add_to_variable = { docopp_e_$j = $($m.dur) }"
        W "        set_variable = { docopp_cd_$($i)_$j = global.num_days }"
        W "        add_to_variable = { docopp_cd_$($i)_$j = $($m.cd) }"
        W "        add_to_variable = { docopp_c_$j = docopp_add_c }"
        W "        add_to_variable = { docopp_o_$j = docopp_add_o }"
        W "    }"
    }
    if ($m.key -in 'powers', 'commandant') { W "    add_stability = -0.01"; W "    add_to_variable = { doc133_militarisation = 1 }" }
    if ($m.key -eq 'laworder') { W "    if = { limit = { NOT = { has_country_flag = doc133_arbitrariness_curbed } } add_stability = -0.01 }"; W "    add_to_variable = { doc133_laworder_uses = 1 }" }
    if ($m.key -eq 'operative') { W "    add_to_variable = { doc133_kgb_overreach = 1 }" }
    W "    add_to_variable = { docopp_active_n = 1 }"
    W "    docopp_clamp = yes"
    W "    docopp_aggregate = yes"
    W "    docopp_ui_update = yes"
    W "}"
    W ''
}

# Completion per region.
foreach ($r in $Regions) {
    $j = $r.i
    W "docopp_finish_r$j = {"
    W "    set_temp_variable = { docopp_done = docopp_m_$j }"
    foreach ($m in $Measures) {
        W "    if = {"
        W "        limit = { check_variable = { docopp_m_$j = $($m.i) } }"
        W "        set_temp_variable = { docopp_cat = $($m.cat) }"
        W "        docopp_calc_k = yes"
        W "        set_temp_variable = { docopp_add_c = $($m.cend) }"
        W "        set_temp_variable = { docopp_add_o = $($m.oend) }"
        if ($m.key -eq 'finance') { W "        if = { limit = { has_country_flag = docopp_reserves } multiply_temp_variable = { docopp_k = 1.25 } }" }
        W "    }"
    }
    W "    multiply_temp_variable = { docopp_add_c = docopp_k }"
    W "    divide_temp_variable = { docopp_add_c = 100 }"
    W "    multiply_temp_variable = { docopp_add_o = docopp_k }"
    W "    divide_temp_variable = { docopp_add_o = 100 }"
    W "    # Temporary measures are not scaled down when they end."
    W "    if = { limit = { check_variable = { docopp_m_$j = 6 } } set_temp_variable = { docopp_add_c = -6 } set_temp_variable = { docopp_add_o = 3 } }"
    W "    if = { limit = { check_variable = { docopp_m_$j = 9 } } set_temp_variable = { docopp_add_c = 0 } set_temp_variable = { docopp_add_o = 3 } }"
    W "    add_to_variable = { docopp_c_$j = docopp_add_c }"
    W "    add_to_variable = { docopp_o_$j = docopp_add_o }"
    W "    if = { limit = { check_variable = { docopp_m_$j = 3 } has_country_flag = docecon_initialized } add_to_variable = { docecon_debt = 4 } }"
    W "    if = { limit = { check_variable = { docopp_m_$j = 4 } } add_to_variable = { doc132_paralysis = -0.5 } }"
    W "    if = { limit = { check_variable = { docopp_m_$j = 12 } } add_to_variable = { doc132_paralysis = -1 } }"
    W "    # A Yanaev measure that barely works still costs the apparatus."
    W "    if = { limit = { check_variable = { docopp_leader = 1 } check_variable = { docopp_k < 60 } } add_to_variable = { doc133_failed_measures = 1 } }"
    W "    set_variable = { docopp_last_m = docopp_done }"
    W "    set_variable = { docopp_last_r = $j }"
    W "    set_variable = { docopp_last_dc = docopp_add_c }"
    W "    set_variable = { docopp_last_do = docopp_add_o }"
    W "    set_variable = { docopp_m_$j = 0 }"
    W "    add_to_variable = { docopp_active_n = -1 }"
    W "    clamp_variable = { var = docopp_active_n min = 0 max = 10 }"
    W "    docopp_clamp = yes"
    W "    # First visible success of the administrative measures."
    W "    if = {"
    W "        limit = { NOT = { has_country_flag = doc133_ev_envoy } check_variable = { docopp_add_c > 2 } OR = { check_variable = { docopp_done = 1 } check_variable = { docopp_done = 4 } check_variable = { docopp_done = 7 } check_variable = { docopp_done = 10 } check_variable = { docopp_done = 12 } } }"
    W "        set_country_flag = doc133_ev_envoy"
    W "        set_variable = { doc133_ev_region = $j }"
    W "        country_event = { id = doc133.22 days = 1 }"
    W "    }"
    W "}"
    W ''
}
W '# Daily: end the measures whose time is up.'
W 'docopp_daily = {'
W '    if = {'
W '        limit = { check_variable = { docopp_active_n > 0 } }'
foreach ($r in $Regions) { W "        if = { limit = { check_variable = { docopp_m_$($r.i) > 0 } NOT = { check_variable = { global.num_days < docopp_e_$($r.i) } } } docopp_finish_r$($r.i) = yes }" }
W '        docopp_aggregate = yes'
W '    }'
W '    if = { limit = { has_country_flag = doc132_ui_open check_variable = { doc132_tab = 4 } } docopp_ui_update = yes }'
W '}'
W ''

# UI values.
W '# Values shown in the window; run after every change and daily while the tab is open.'
W 'docopp_ui_update = {'
W '    set_variable = { docopp_tier = 1 }'
W '    if = { limit = { check_variable = { docopp_leader = 1 } check_variable = { doc132_paralysis > 74 } } set_variable = { docopp_tier = 3 } }'
W '    else_if = { limit = { check_variable = { docopp_leader = 1 } check_variable = { doc132_paralysis > 49 } } set_variable = { docopp_tier = 2 } }'
W '    if = { limit = { has_country_flag = docopp_discount } add_to_variable = { docopp_tier = -1 } }'
W '    clamp_variable = { var = docopp_tier min = 0 max = 3 }'
foreach ($m in $Measures) {
    W "    if = { limit = { check_variable = { docopp_tier = 0 } } set_variable = { docopp_cost_$($m.i) = $(Cost $m 0) } }"
    W "    else_if = { limit = { check_variable = { docopp_tier = 1 } } set_variable = { docopp_cost_$($m.i) = $(Cost $m 1) } }"
    W "    else_if = { limit = { check_variable = { docopp_tier = 2 } } set_variable = { docopp_cost_$($m.i) = $(Cost $m 2) } }"
    W "    else = { set_variable = { docopp_cost_$($m.i) = $(Cost $m 3) } }"
}
foreach ($c in 1, 2, 3) { W "    set_temp_variable = { docopp_cat = $c }"; W "    docopp_calc_k = yes"; W "    set_variable = { docopp_effp_$c = docopp_k }" }
W '    set_variable = { docopp_ctrl_frame = docopp_ctrl }'
W '    divide_variable = { docopp_ctrl_frame = 2 }'
W '    add_to_variable = { docopp_ctrl_frame = 1 }'
W '    set_variable = { docopp_opp_frame = docopp_opp }'
W '    divide_variable = { docopp_opp_frame = 2 }'
W '    add_to_variable = { docopp_opp_frame = 1 }'
W '    set_variable = { docopp_hold_days = docopp_hold_weeks }'
W '    multiply_variable = { docopp_hold_days = 7 }'
foreach ($r in $Regions) {
    $j = $r.i
    W "    set_variable = { docopp_left_$j = 0 }"
    W "    if = { limit = { check_variable = { docopp_m_$j > 0 } } set_variable = { docopp_left_$j = docopp_e_$j } subtract_from_variable = { docopp_left_$j = global.num_days } }"
}
W '    set_variable = { docopp_sel_busy = 0 }'
foreach ($r in $Regions) {
    $j = $r.i
    W "    if = {"
    W "        limit = { check_variable = { docopp_sel = $j } }"
    W "        set_variable = { docopp_sel_c = docopp_c_$j }"
    W "        set_variable = { docopp_sel_o = docopp_o_$j }"
    W "        set_variable = { docopp_sel_m = docopp_m_$j }"
    W "        set_variable = { docopp_sel_left = docopp_left_$j }"
    W "        set_variable = { docopp_sel_dc = docopp_wdc_$j }"
    W "        set_variable = { docopp_sel_do = docopp_wdo_$j }"
    W "        set_variable = { docopp_sel_st = docopp_st_$j }"
    foreach ($f in 'a', 'b', 'c', 'd', 'e') { W "        set_variable = { docopp_sel_f$f = docopp_f$($f)_$j }" }
    W "        if = { limit = { check_variable = { docopp_m_$j > 0 } } set_variable = { docopp_sel_busy = 1 } }"
    foreach ($m in $Measures) { W "        set_variable = { docopp_sel_cd_$($m.i) = docopp_cd_$($m.i)_$j }" }
    W "    }"
}
foreach ($m in $Measures) { W "    subtract_from_variable = { docopp_sel_cd_$($m.i) = global.num_days }"; W "    clamp_variable = { var = docopp_sel_cd_$($m.i) min = 0 max = 999 }" }
W '    set_variable = { docopp_sel_cframe = docopp_sel_c }'
W '    divide_variable = { docopp_sel_cframe = 2 }'
W '    add_to_variable = { docopp_sel_cframe = 1 }'
W '    set_variable = { docopp_sel_oframe = docopp_sel_o }'
W '    divide_variable = { docopp_sel_oframe = 2 }'
W '    add_to_variable = { docopp_sel_oframe = 1 }'
W '    # Status: 1 settled, 2 stable, 3 tense, 4 administrative paralysis, 5 acute crisis.'
W '    set_variable = { docopp_sel_status = 2 }'
W '    if = { limit = { check_variable = { docopp_sel_c > 49 } check_variable = { docopp_sel_o > 49 } } set_variable = { docopp_sel_status = 3 } }'
W '    if = { limit = { check_variable = { docopp_sel_c < 50 } check_variable = { docopp_sel_o < 50 } } set_variable = { docopp_sel_status = 4 } }'
W '    if = { limit = { check_variable = { docopp_sel_c < 50 } check_variable = { docopp_sel_o > 49 } } set_variable = { docopp_sel_status = 5 } }'
W '    if = { limit = { check_variable = { docopp_sel_c > 79 } check_variable = { docopp_sel_o < 21 } check_variable = { docopp_sel_st > 3 } } set_variable = { docopp_sel_status = 1 } }'
W '    set_variable = { docopp_sel_crisis = 0 }'
W '    if = { limit = { check_variable = { docopp_sel_c < 35 } } set_variable = { docopp_sel_crisis = 1 } }'
W '    if = { limit = { check_variable = { docopp_sel_c < 35 } check_variable = { docopp_sel_o > 49 } } set_variable = { docopp_sel_crisis = 2 } }'
W '    # Up to three reasons behind the weekly change, most important first.'
W '    set_variable = { docopp_cause_1 = 0 }'
W '    set_variable = { docopp_cause_2 = 0 }'
W '    set_variable = { docopp_cause_3 = 0 }'
$causes = @(@{ k = 1; t = 'check_variable = { docopp_sel_fa = 1 }' }, @{ k = 2; t = 'check_variable = { docopp_sel_fd = 1 }' }, @{ k = 3; t = 'check_variable = { docopp_sel_fb = 1 }' }, @{ k = 4; t = 'check_variable = { docopp_sel_fe = 1 }' }, @{ k = 5; t = 'check_variable = { doc132_paralysis > 49 }' }, @{ k = 6; t = 'check_variable = { docopp_gf_eco = 1 }' }, @{ k = 7; t = 'check_variable = { docopp_sel_fc = 1 }' }, @{ k = 8; t = 'check_variable = { docopp_sel_m > 0 }' })
foreach ($c in $causes) {
    W "    if = {"
    W "        limit = { $($c.t) }"
    W "        if = { limit = { check_variable = { docopp_cause_1 = 0 } } set_variable = { docopp_cause_1 = $($c.k) } }"
    W "        else_if = { limit = { check_variable = { docopp_cause_2 = 0 } } set_variable = { docopp_cause_2 = $($c.k) } }"
    W "        else_if = { limit = { check_variable = { docopp_cause_3 = 0 } } set_variable = { docopp_cause_3 = $($c.k) } }"
    W "    }"
}
W '}'
W ''

# AI.
W '# AI: start one measure a week in the weakest free region, keeping some political power in reserve.'
W 'docopp_ai_week = {'
W '    if = {'
W '        limit = { is_ai = yes check_variable = { docopp_active_n < docopp_max } }'
W '        docopp_ui_update = yes'
W '        set_temp_variable = { docopp_need_free = 1 }'
W '        docopp_pick_lowest = yes'
W '        if = {'
W '            limit = { check_variable = { docopp_target > 0 } }'
W '            set_variable = { docopp_sel = docopp_target }'
W '            docopp_ui_update = yes'
foreach ($l in $Leaders) {
    $first = $true
    W "            if = {"
    W "                limit = { check_variable = { docopp_leader = $($l.i) } }"
    foreach ($mi in $l.slots) {
        $kw = if ($first) { 'if' } else { 'else_if' }; $first = $false
        W "                $kw = { limit = { has_country_flag = docopp_u_$mi check_variable = { docopp_sel_cd_$mi < 1 } check_variable = { political_power > docopp_cost_$mi } check_variable = { political_power > 60 } } docopp_start_$mi = yes }"
    }
    W "            }"
}
W '        }'
W '    }'
W '}'
W ''
# Debug helpers on the selected region.
W 'docopp_debug_sel = {'
foreach ($r in $Regions) { W "    if = { limit = { check_variable = { docopp_sel = $($r.i) } } add_to_variable = { docopp_c_$($r.i) = docopp_add_c } add_to_variable = { docopp_o_$($r.i) = docopp_add_o } }" }
W '    docopp_clamp = yes'
W '    docopp_aggregate = yes'
W '    docopp_ui_update = yes'
W '}'
W 'docopp_debug_set_all = {'
foreach ($r in $Regions) { W "    set_variable = { docopp_c_$($r.i) = docopp_add_c }"; W "    set_variable = { docopp_o_$($r.i) = docopp_add_o }" }
W '    docopp_aggregate = yes'
W '    docopp_ui_update = yes'
W '}'
Save-Text 'common\scripted_effects\docopp_generated.txt' $sb.ToString()

# ------------------------------------------------------- scripted triggers ----
Reset
W '# GENERATED by tools/gkchp/gen_opposition.ps1. Do not edit by hand.'
W '# Macroregions of the RSFSR for the Russian opposition mechanic, by state.'
foreach ($l in Get-Content (Join-Path $PSScriptRoot 'regions.tsv')) {
    $p = $l.Split("`t"); $ids = $p[1].Split(' ') | ForEach-Object { "state = $_" }
    W "docopp_state_in_region_$($p[0]) = { OR = { $($ids -join ' ') } }"
}
W ''
W '# A measure can be started in the selected region.'
W 'docopp_can_start = {'
W '    has_country_flag = doc133_opp_active'
W '    NOT = { has_country_flag = doc133_opp_finished }'
W '    check_variable = { docopp_sel > 0 }'
W '    check_variable = { docopp_sel_busy = 0 }'
W '    check_variable = { docopp_active_n < docopp_max }'
W '}'
Save-Text 'common\scripted_triggers\docopp_generated.txt' $sb.ToString()

# --------------------------------------------------- scripted localisation ----
Reset
W '# GENERATED by tools/gkchp/gen_opposition.ps1. Do not edit by hand.'
foreach ($r in $Regions) {
    $j = $r.i
    W "defined_text = {"
    W "    name = GetDocoppImageR$j"
    W "    text = { trigger = { check_variable = { docopp_c_$j > 79 } } localization_key = `"GFX_docopp_r$($j)_c1`" }"
    W "    text = { trigger = { check_variable = { docopp_c_$j > 59 } } localization_key = `"GFX_docopp_r$($j)_c2`" }"
    W "    text = { trigger = { check_variable = { docopp_c_$j > 39 } } localization_key = `"GFX_docopp_r$($j)_c3`" }"
    W "    text = { trigger = { check_variable = { docopp_c_$j > 19 } } localization_key = `"GFX_docopp_r$($j)_c4`" }"
    W "    text = { localization_key = `"GFX_docopp_r$($j)_c5`" }"
    W "}"
    W "defined_text = {"
    W "    name = GetDocoppStatusR$j"
    W "    text = { trigger = { check_variable = { docopp_c_$j > 79 } check_variable = { docopp_o_$j < 21 } check_variable = { docopp_st_$j > 3 } } localization_key = docopp_status_1 }"
    W "    text = { trigger = { check_variable = { docopp_c_$j > 49 } check_variable = { docopp_o_$j < 50 } } localization_key = docopp_status_2 }"
    W "    text = { trigger = { check_variable = { docopp_c_$j > 49 } } localization_key = docopp_status_3 }"
    W "    text = { trigger = { check_variable = { docopp_o_$j < 50 } } localization_key = docopp_status_4 }"
    W "    text = { localization_key = docopp_status_5 }"
    W "}"
    W "defined_text = {"
    W "    name = GetDocoppMeasureR$j"
    foreach ($m in $Measures) { W "    text = { trigger = { check_variable = { docopp_m_$j = $($m.i) } } localization_key = docopp_mrow_$($m.i)_r$j }" }
    W "    text = { localization_key = docopp_mrow_none }"
    W "}"
}
W 'defined_text = {'
W '    name = GetDocoppSelName'
foreach ($r in $Regions) { W "    text = { trigger = { check_variable = { docopp_sel = $($r.i) } } localization_key = docopp_rname_$($r.i) }" }
W '    text = { localization_key = docopp_rname_0 }'
W '}'
W 'defined_text = {'
W '    name = GetDocoppSelMeasure'
foreach ($m in $Measures) { W "    text = { trigger = { check_variable = { docopp_sel_m = $($m.i) } } localization_key = docopp_selm_$($m.i) }" }
W '    text = { localization_key = docopp_selm_0 }'
W '}'
W 'defined_text = {'
W '    name = GetDocoppLastMeasure'
foreach ($m in $Measures) { W "    text = { trigger = { check_variable = { docopp_last_m = $($m.i) } } localization_key = docopp_mname_$($m.i) }" }
W '    text = { localization_key = docopp_mname_0 }'
W '}'
W 'defined_text = {'
W '    name = GetDocoppLastRegion'
foreach ($r in $Regions) { W "    text = { trigger = { check_variable = { docopp_last_r = $($r.i) } } localization_key = docopp_rname_$($r.i) }" }
W '    text = { localization_key = docopp_rname_0 }'
W '}'
W 'defined_text = {'
W '    name = GetDoc133EventRegion'
foreach ($r in $Regions) { W "    text = { trigger = { check_variable = { doc133_ev_region = $($r.i) } } localization_key = docopp_rname_gen_$($r.i) }" }
W '    text = { localization_key = docopp_rname_gen_0 }'
W '}'
foreach ($k in 1, 2, 3) {
    W 'defined_text = {'
    W "    name = GetDocoppCause$k"
    foreach ($c in 1..8) { W "    text = { trigger = { check_variable = { docopp_cause_$k = $c } } localization_key = docopp_cause_$c }" }
    W '    text = { localization_key = docopp_cause_0 }'
    W '}'
}
Save-Text 'common\scripted_localisation\docopp_generated.txt' $sb.ToString()

# --------------------------------------------------------------- sprites ----
Reset
W '# GENERATED by tools/gkchp/gen_opposition.ps1. Do not edit by hand.'
W 'spriteTypes = {'
W '    spriteType = { name = "GFX_docopp_panel" texturefile = "gfx/interface/docopp/panel.dds" }'
W '    spriteType = { name = "GFX_docopp_map_bg" texturefile = "gfx/interface/docopp/map_bg.dds" }'
W '    spriteType = { name = "GFX_docopp_warning" texturefile = "gfx/interface/docopp/warning.dds" }'
W '    spriteType = { name = "GFX_docopp_marker" texturefile = "gfx/interface/docopp/marker.dds" }'
W '    spriteType = { name = "GFX_docopp_swatch" texturefile = "gfx/interface/docopp/swatch.dds" noOfFrames = 5 }'
foreach ($r in $Regions) {
    foreach ($k in 1..5) { W "    spriteType = { name = `"GFX_docopp_r$($r.i)_c$k`" texturefile = `"gfx/interface/docopp/r$($r.i)_c$k.dds`" effectFile = `"gfx/FX/buttonstate.lua`" transparencecheck = yes }" }
    W "    spriteType = { name = `"GFX_docopp_r$($r.i)_sel`" texturefile = `"gfx/interface/docopp/r$($r.i)_sel.dds`" }"
}
W '}'
Save-Text 'interface\docopp.gfx' $sb.ToString()

# ------------------------------------------------------------ GUI elements ----
function Txt($name, $x, $y, $font, $key, $w, $h, $fmt = 'left') {
    W "        instantTextBoxType = { name = `"$name`" position = { x = $x y = $y } font = `"$font`" text = `"$key`" format = $fmt maxWidth = $w maxHeight = $h alwaystransparent = yes }"
}
function Icon($name, $x, $y, $sprite) { W "        iconType = { name = `"$name`" position = { x = $x y = $y } spriteType = `"$sprite`" alwaystransparent = yes }" }
function Btn($name, $x, $y, $sprite, $text, $tt, $font = 'hoi_16mbs') {
    $t = if ($text) { " buttonText = `"$text`" buttonFont = `"$font`"" } else { '' }
    W "        buttonType = { name = `"$name`" position = { x = $x y = $y } spriteType = `"$sprite`"$t clicksound = click_default pdx_tooltip = `"$tt`" }"
}
$vis = New-Object Collections.Generic.List[string]   # element -> extra trigger (beyond tab = 4)
$guiTop = New-Object Text.StringBuilder
[void]$guiTop.AppendLine('        # >>> docopp plate (generated)')
[void]$guiTop.AppendLine('        iconType = { name = "docopp_plate" position = { x = 0 y = 0 } spriteType = "GFX_docopp_panel" alwaystransparent = yes }')
[void]$guiTop.AppendLine('        # <<< docopp plate')
$vis.Add('docopp_plate|')

Reset
W '        # >>> docopp view (generated)'
# Fourth tab in the normal layout.
Btn 'tab_opp' 650 320 'GFX_DOC132_tab' 'DOC133_tab_opp' 'DOC133_tab_opp_tt' 'hoi_18mbs'
# Tab row in the opposition layout.
Btn 'otab_rsr' 20 66 'GFX_DOC132_tab' 'DOC132_tab_rsr' 'DOC133_tab_back_tt' 'hoi_18mbs'; $vis.Add('otab_rsr|')
Btn 'otab_rep' 230 66 'GFX_DOC132_tab' 'DOC132_tab_rep' 'DOC133_tab_back_tt' 'hoi_18mbs'; $vis.Add('otab_rep|')
Btn 'otab_com' 440 66 'GFX_DOC132_tab' 'DOC132_tab_com' 'DOC133_tab_back_tt' 'hoi_18mbs'; $vis.Add('otab_com|')
Btn 'otab_opp' 650 66 'GFX_DOC132_tab' 'DOC133_tab_opp' 'DOC133_tab_opp_tt' 'hoi_18mbs'; $vis.Add('otab_opp|')
Icon 'otab_opp_on' 650 66 'GFX_DOC132_tab_on'; $vis.Add('otab_opp_on|')
# Summary strip.
Txt 'docopp_sum_ctrl' 28 108 'hoi_16mbs' 'DOC133_sum_ctrl' 210 20; $vis.Add('docopp_sum_ctrl|')
Icon 'docopp_sum_ctrl_bar' 28 134 'GFX_DOC132_bar'; $vis.Add('docopp_sum_ctrl_bar|')
Txt 'docopp_sum_opp' 258 108 'hoi_16mbs' 'DOC133_sum_opp' 210 20; $vis.Add('docopp_sum_opp|')
Icon 'docopp_sum_opp_bar' 258 134 'GFX_DOC132_bar'; $vis.Add('docopp_sum_opp_bar|')
Txt 'docopp_sum_pp' 488 108 'hoi_16mbs' 'DOC133_sum_pp' 200 20; $vis.Add('docopp_sum_pp|')
Txt 'docopp_sum_active' 488 130 'hoi_16mbs' 'DOC133_sum_active' 200 20; $vis.Add('docopp_sum_active|')
Txt 'docopp_sum_stage' 708 108 'hoi_16mbs' 'DOC133_sum_stage' 230 20; $vis.Add('docopp_sum_stage|')
Txt 'docopp_sum_progress' 708 130 'hoi_16mbs' 'DOC133_sum_progress' 230 20; $vis.Add('docopp_sum_progress|NOT = { check_variable = { docopp_leader = 1 } }')
Txt 'docopp_sum_wait' 28 116 'hoi_16mbs' 'DOC133_sum_wait' 900 20; $vis.Add('docopp_sum_wait|NOT = { has_country_flag = doc133_opp_active }')
# Map.
Icon 'docopp_map_bg' $MapX $MapY 'GFX_docopp_map_bg'; $vis.Add('docopp_map_bg|')
foreach ($r in $Regions) { $b = $boxes[$r.i]; Btn "docopp_reg_$($r.i)" ($MapX + $b.x) ($MapY + $b.y) "GFX_docopp_r$($r.i)_c3" $null "docopp_tt_r$($r.i)"; $vis.Add("docopp_reg_$($r.i)|") }
foreach ($r in $Regions) { $b = $boxes[$r.i]; Icon "docopp_selmark_$($r.i)" ($MapX + $b.x) ($MapY + $b.y) "GFX_docopp_r$($r.i)_sel"; $vis.Add("docopp_selmark_$($r.i)|check_variable = { docopp_sel = $($r.i) }") }
foreach ($r in $Regions) { $b = $boxes[$r.i]; Icon "docopp_mark_$($r.i)" ($MapX + $b.cx - 20) ($MapY + $b.cy + 4) 'GFX_docopp_marker'; $vis.Add("docopp_mark_$($r.i)|check_variable = { docopp_m_$($r.i) > 0 }") }
foreach ($r in $Regions) { $b = $boxes[$r.i]; Icon "docopp_warn_$($r.i)" ($MapX + $b.cx + 4) ($MapY + $b.cy + 3) 'GFX_docopp_warning'; $vis.Add("docopp_warn_$($r.i)|check_variable = { docopp_c_$($r.i) < 35 }") }
foreach ($r in $Regions) { $b = $boxes[$r.i]; Txt "docopp_lbl_$($r.i)" ($MapX + $b.cx + $r.lx) ($MapY + $b.cy + $r.ly) 'hoi_16mbs' "docopp_lbl_$($r.i)" 130 18; $vis.Add("docopp_lbl_$($r.i)|") }
# Legend and table.
foreach ($k in 1..5) { Icon "docopp_legend_$k" (24 + 124 * ($k - 1)) 406 'GFX_docopp_swatch'; $vis.Add("docopp_legend_$k|"); Txt "docopp_legend_t$k" (42 + 124 * ($k - 1)) 405 'hoi_16mbs' "DOC133_legend_$k" 100 18; $vis.Add("docopp_legend_t$k|") }
Txt 'docopp_th_name' 28 432 'hoi_16mbs' 'DOC133_th_name' 200 18; $vis.Add('docopp_th_name|')
Txt 'docopp_th_c' 220 432 'hoi_16mbs' 'DOC133_th_c' 80 18; $vis.Add('docopp_th_c|')
Txt 'docopp_th_o' 300 432 'hoi_16mbs' 'DOC133_th_o' 90 18; $vis.Add('docopp_th_o|')
Txt 'docopp_th_m' 396 432 'hoi_16mbs' 'DOC133_th_m' 236 18; $vis.Add('docopp_th_m|')
foreach ($r in $Regions) {
    $y = 453 + 21 * ($r.i - 1)
    Txt "docopp_row_n_$($r.i)" 28 $y 'hoi_16mbs' "docopp_rname_$($r.i)" 190 18; $vis.Add("docopp_row_n_$($r.i)|")
    Txt "docopp_row_c_$($r.i)" 220 $y 'hoi_16mbs' "docopp_rowc_$($r.i)" 70 18; $vis.Add("docopp_row_c_$($r.i)|")
    Txt "docopp_row_o_$($r.i)" 300 $y 'hoi_16mbs' "docopp_rowo_$($r.i)" 80 18; $vis.Add("docopp_row_o_$($r.i)|")
    Txt "docopp_row_m_$($r.i)" 396 $y 'hoi_16mbs' "docopp_rowm_$($r.i)" 236 18; $vis.Add("docopp_row_m_$($r.i)|")
}
Txt 'docopp_last' 28 632 'hoi_16mbs' 'DOC133_last' 604 20; $vis.Add('docopp_last|check_variable = { docopp_last_m > 0 }')
Txt 'docopp_stage_desc' 28 654 'hoi_16mbs' 'DOC133_stage_desc' 604 34; $vis.Add('docopp_stage_desc|')
# Region panel.
Txt 'docopp_sel_name' 662 166 'hoi_24header' 'DOC133_sel_name' 276 28; $vis.Add('docopp_sel_name|')
Txt 'docopp_sel_hint' 662 200 'hoi_16mbs' 'DOC133_sel_hint' 276 60; $vis.Add('docopp_sel_hint|check_variable = { docopp_sel = 0 }')
Txt 'docopp_sel_status' 662 196 'hoi_16mbs' 'DOC133_sel_status' 276 20; $vis.Add('docopp_sel_status|check_variable = { docopp_sel > 0 }')
Txt 'docopp_sel_c' 662 216 'hoi_16mbs' 'DOC133_sel_c' 276 20; $vis.Add('docopp_sel_c|check_variable = { docopp_sel > 0 }')
Icon 'docopp_sel_cbar' 654 236 'GFX_DOC132_bar_wide'; $vis.Add('docopp_sel_cbar|check_variable = { docopp_sel > 0 }')
Txt 'docopp_sel_o' 662 248 'hoi_16mbs' 'DOC133_sel_o' 276 20; $vis.Add('docopp_sel_o|check_variable = { docopp_sel > 0 }')
Icon 'docopp_sel_obar' 654 268 'GFX_DOC132_bar_wide'; $vis.Add('docopp_sel_obar|check_variable = { docopp_sel > 0 }')
Txt 'docopp_sel_crisis' 662 280 'hoi_16mbs' 'DOC133_sel_crisis' 276 20; $vis.Add('docopp_sel_crisis|check_variable = { docopp_sel > 0 } check_variable = { docopp_sel_crisis > 0 }')
Txt 'docopp_sel_measure' 662 300 'hoi_16mbs' 'DOC133_sel_measure' 276 20; $vis.Add('docopp_sel_measure|check_variable = { docopp_sel > 0 }')
Txt 'docopp_sel_week' 662 328 'hoi_16mbs' 'DOC133_sel_week' 276 20; $vis.Add('docopp_sel_week|check_variable = { docopp_sel > 0 } has_country_flag = doc133_opp_active')
foreach ($k in 1, 2, 3) { Txt "docopp_sel_cause_$k" 662 (330 + 18 * $k) 'hoi_16mbs' "DOC133_sel_cause_$k" 276 18; $vis.Add("docopp_sel_cause_$k|check_variable = { docopp_sel > 0 } has_country_flag = doc133_opp_active NOT = { check_variable = { docopp_cause_$k = 0 } }") }
Txt 'docopp_meas_head' 662 408 'hoi_18mbs' 'DOC133_meas_head' 276 22; $vis.Add('docopp_meas_head|')
foreach ($l in $Leaders) {
    $s = 0
    foreach ($mi in $l.slots) {
        $s++
        Btn "docopp_b$($l.i)_$s" 648 (430 + 32 * ($s - 1)) 'GFX_DOC132_btn' "docopp_btn_$mi" "docopp_btt_$mi"
        $vis.Add("docopp_b$($l.i)_$s|check_variable = { docopp_leader = $($l.i) } has_country_flag = docopp_u_$mi")
    }
}
W '        # <<< docopp view'
$guiBody = $sb.ToString()

# Splice into doc132.gui: plate right after the window background, the view before the window closes.
$guiPath = Join-Path $Mod 'interface\doc132.gui'
$gui = [IO.File]::ReadAllText($guiPath, $utf8)
$gui = [regex]::Replace($gui, '(?s)\r?\n        # >>> docopp plate \(generated\).*?# <<< docopp plate\r?\n', "`r`n")
$gui = [regex]::Replace($gui, '(?s)\r?\n        # >>> docopp view \(generated\).*?# <<< docopp view\r?\n', "`r`n")
$anchor = 'background = { name = "plate" spriteType = "GFX_DOC132_panel" }'
$ix = $gui.IndexOf($anchor); if ($ix -lt 0) { throw 'doc132.gui anchor not found' }
$ix += $anchor.Length
$gui = $gui.Insert($ix, "`r`n" + $guiTop.ToString().TrimEnd())
# The GKChP window is the last container of the file: insert before its closing brace.
$close = $gui.LastIndexOf('}'); $close = $gui.LastIndexOf('}', $close - 1)
$lineStart = $gui.LastIndexOf("`n", $close) + 1
$gui = $gui.Insert($lineStart, $guiBody.Replace("`n", "`r`n").Replace("`r`r`n", "`r`n"))
[IO.File]::WriteAllText($guiPath, $gui, $utf8)

# ------------------------------------------------------ scripted GUI rules ----
$topElems = 'portrait_yanaev leadmark_yanaev name_yanaev post_yanaev inf_yanaev bar_yanaev s_yanaev portrait_yazov leadmark_yazov name_yazov post_yazov inf_yazov bar_yazov s_yazov portrait_kryuchkov leadmark_kryuchkov name_kryuchkov post_kryuchkov inf_kryuchkov bar_kryuchkov s_kryuchkov portrait_pugo leadmark_pugo name_pugo post_pugo inf_pugo bar_pugo s_pugo state_head ind_unity ind_unity_v ind_unity_bar ind_stab ind_stab_v ind_stab_bar ind_control ind_control_v ind_control_bar ind_viab ind_viab_v ind_viab_bar top_line tab_rsr tab_rsr_on tab_rep tab_rep_on tab_com tab_com_on'.Split(' ')
$sgPath = Join-Path $Mod 'common\scripted_guis\doc132.txt'
$sg = [IO.File]::ReadAllText($sgPath, $utf8)
$sg = [regex]::Replace($sg, '(?s)\r?\n            # >>> docopp (properties|triggers|effects) \(generated\).*?# <<< docopp \1\r?\n', "`r`n")
# Existing triggers of the top elements gain "not in the opposition tab".
$notOpp = 'NOT = { check_variable = { doc132_tab = 4 } }'
$existing = @{}
foreach ($m in [regex]::Matches($sg, '(?m)^            ([a-zA-Z0-9_]+)_visible = \{')) { $existing[$m.Groups[1].Value] = $true }
$evaluator = [Text.RegularExpressions.MatchEvaluator] {
    param($mm)
    $n = $mm.Groups[2].Value
    if ($topElems -contains $n -and -not $mm.Groups[1].Value.Contains($notOpp)) { $mm.Groups[1].Value + " $notOpp" + $mm.Groups[3].Value } else { $mm.Value }
}
$sg = [regex]::Replace($sg, "(?m)^(            ([a-zA-Z0-9_]+)_visible = \{.*?)( \}\r?)$", $evaluator)
Reset
W '            # >>> docopp triggers (generated)'
foreach ($e in $topElems) { if (-not $existing[$e]) { W "            $($e)_visible = { $notOpp }" } }
W '            tab_hint_visible = { NOT = { has_country_flag = doc133_consolidated } }'
W '            tab_opp_visible = { has_country_flag = doc133_consolidated NOT = { check_variable = { doc132_tab = 4 } } }'
foreach ($v in $vis) {
    $n, $extra = $v.Split('|', 2)
    W "            $($n)_visible = { check_variable = { doc132_tab = 4 } $extra }".Replace('  }', ' }')
}
foreach ($l in $Leaders) {
    $s = 0
    foreach ($mi in $l.slots) { $s++; W "            docopp_b$($l.i)_$($s)_click_enabled = { docopp_can_start = yes check_variable = { docopp_sel_cd_$mi < 1 } NOT = { check_variable = { political_power < docopp_cost_$mi } } }" }
}
W '            # <<< docopp triggers'
$trig = $sb.ToString()
Reset
W '            # >>> docopp effects (generated)'
W '            tab_opp_click = { set_variable = { doc132_tab = 4 } docopp_ui_update = yes }'
W '            otab_opp_click = { docopp_ui_update = yes }'
W '            otab_rsr_click = { set_variable = { doc132_tab = 1 } }'
W '            otab_rep_click = { set_variable = { doc132_tab = 2 } }'
W '            otab_com_click = { set_variable = { doc132_tab = 3 } }'
foreach ($r in $Regions) { W "            docopp_reg_$($r.i)_click = { set_variable = { docopp_sel = $($r.i) } docopp_ui_update = yes }" }
foreach ($l in $Leaders) { $s = 0; foreach ($mi in $l.slots) { $s++; W "            docopp_b$($l.i)_$($s)_click = { docopp_start_$mi = yes }" } }
W '            # <<< docopp effects'
$eff = $sb.ToString()
Reset
W '            # >>> docopp properties (generated)'
foreach ($r in $Regions) { W "            docopp_reg_$($r.i) = { image = `"[GetDocoppImageR$($r.i)]`" }" }
W '            docopp_sum_ctrl_bar = { frame = docopp_ctrl_frame }'
W '            docopp_sum_opp_bar = { frame = docopp_opp_frame }'
W '            docopp_sel_cbar = { frame = docopp_sel_cframe }'
W '            docopp_sel_obar = { frame = docopp_sel_oframe }'
foreach ($k in 1..5) { W "            docopp_legend_$k = { frame = $k }" }
W '            # <<< docopp properties'
$props = $sb.ToString()
function Insert-Block([string]$text, [string]$blockName, [string]$payload) {
    # Insert before the closing brace of the first "        <blockName> = {" inside doc132_panel.
    $panel = $text.IndexOf('    doc132_panel = {')
    $start = $text.IndexOf("        $blockName = {", $panel)
    if ($start -lt 0) { throw "block $blockName not found" }
    $endTok = "`n        }"
    $end = $text.IndexOf($endTok, $start)
    return $text.Insert($end + 1, $payload.Replace("`n", "`r`n").Replace("`r`r`n", "`r`n"))
}
$sg = Insert-Block $sg 'properties' $props
$sg = Insert-Block $sg 'triggers' $trig
$sg = Insert-Block $sg 'effects' $eff
[IO.File]::WriteAllText($sgPath, $sg, $utf8)

# ----------------------------------------------------- generated localisation ----
Reset
W 'l_russian:'
W ' docopp_rname_0:0 "Регион не выбран"'
W ' docopp_rname_gen_0:0 "одного из регионов"'
$gen = @{ 1 = 'Северо-Запада'; 2 = 'Центра'; 3 = 'Поволжья'; 4 = 'Юга'; 5 = 'Северного Кавказа'; 6 = 'Урала'; 7 = 'Сибири'; 8 = 'Дальнего Востока' }
foreach ($r in $Regions) {
    $j = $r.i
    W " docopp_rname_$($j):0 `"$($r.name)`""
    W " docopp_rname_gen_$($j):0 `"$($gen[$j])`""
    W " docopp_lbl_$($j):0 `"§W$($r.name)§!`""
    W " docopp_rowc_$($j):0 `"§Y[?docopp_c_$j|0]§!`""
    W " docopp_rowo_$($j):0 `"§Y[?docopp_o_$j|0]§!`""
    W " docopp_rowm_$($j):0 `"[GetDocoppMeasureR$j]`""
    W " docopp_tt_r$($j):0 `"§Y$($r.name)§!\nКонтроль правительства: §Y[?docopp_c_$j|0]§!\nРоссийская оппозиция: §Y[?docopp_o_$j|0]§!\n[GetDocoppStatusR$j]\nМероприятие: [GetDocoppMeasureR$j]\n\n§gНажмите, чтобы выбрать регион.§!`""
    foreach ($m in $Measures) { W " docopp_mrow_$($m.i)_r$($j):0 `"$($m.name) · [?docopp_left_$j|0] дн.`"" }
}
W ' docopp_mrow_none:0 "§g—§!"'
W ' docopp_mname_0:0 "—"'
W ' docopp_selm_0:0 "Мероприятий в регионе нет"'
$catName = @{ 1 = 'административное'; 2 = 'политическое'; 3 = 'силовое' }
foreach ($m in $Measures) {
    $i = $m.i
    W " docopp_mname_$($i):0 `"$($m.name)`""
    W " docopp_selm_$($i):0 `"§Y$($m.name)§!: осталось [?docopp_sel_left|0] дн.`""
    W " docopp_btn_$($i):0 `"$($m.name) · [?docopp_cost_$i|0]`""
    W " docopp_btt_$($i):0 `"§Y$($m.name)§!\n$($m.desc)\n\nСтоимость: §Y[?docopp_cost_$i|0]§! политической власти\nДлительность: §Y$($m.dur)§! дн.\nПовтор в том же регионе: через §Y$($m.cd)§! дн.\nТип: $($catName[$m.cat]), эффективность §Y[?docopp_effp_$($m.cat)|0]%§!\n\nСейчас в выбранном регионе: повтор через [?docopp_sel_cd_$i|0] дн.\n§gОдновременно идёт не больше [?docopp_max|0] мероприятий, в одном регионе — одно.§!`""
}
Save-Text 'localisation\russian\docopp_generated_l_russian.yml' $sb.ToString() $true
'generated'
