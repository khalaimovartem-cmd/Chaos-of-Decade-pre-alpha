# Event pictures of 1993: documents (204x165), the ballots, a banknote, the White House on 4 October,
# and news cards of the republics (528x255).
param([string]$Mod = (Join-Path $PSScriptRoot '..\..\chaos_of_decade'), [string]$Preview)
$out = Join-Path $Mod 'gfx\event_pictures\doc193'
if (-not (Test-Path $out)) { New-Item -ItemType Directory -Force $out | Out-Null }
. (Join-Path $PSScriptRoot '..\hist92\picture_lib.ps1')
function PT([double]$x, [double]$y) { New-Object Drawing.PointF ([float]$x), ([float]$y) }

$made = [ordered]@{}
$made['pic_address'] = Document 'pic_address' 'Обращение Президента к гражданам России' 'Об особом порядке управления' 'До преодоления кризиса власти решения, противоречащие указам Президента, не подлежат исполнению.' 'Москва, 20 марта 1993 года'
$made['pic_conference'] = Document 'pic_conference' 'Конституционное совещание' 'Проект Конституции Российской Федерации' 'Одобрен представителями органов власти, регионов, партий и общественных объединений.' 'Москва, Кремль, 12 июля 1993 года'
$made['pic_urals'] = Document 'pic_urals' 'Свердловский областной Совет народных депутатов' 'О статусе Уральской Республики' 'Свердловская область провозглашается Уральской Республикой в составе Российской Федерации.' 'Екатеринбург, 1 июля 1993 года'
$made['pic_banknotes'] = Document 'pic_banknotes' 'Центральный банк Российской Федерации' 'О замене денежных знаков' 'Банкноты Госбанка СССР образца 1961–1992 годов прекращают хождение с 26 июля.' 'Москва, 24 июля 1993 года'
$made['pic_outpost'] = Document 'pic_outpost' 'Пограничные войска России · срочное донесение' '12-я застава Московского погранотряда' 'Застава атакована с сопредельной территории. Ведёт бой. Есть погибшие.' 'Таджикистан, 13 июля 1993 года'
$made['pic_decree'] = Document 'pic_decree' 'Указ Президента Российской Федерации № 1400' 'О поэтапной конституционной реформе' 'Прервать осуществление законодательной, распорядительной и контрольной функций Съездом и Верховным Советом.' 'Москва, Кремль, 21 сентября 1993 года'
$made['pic_zero'] = Document 'pic_zero' 'Совместное заявление' 'Об одновременных досрочных выборах' 'Выборы народных депутатов — 12 декабря 1993 года, Президента — 12 июня 1994 года.' 'Москва, сентябрь 1993 года'
$made['pic_constitution'] = Document 'pic_constitution' 'Принята всенародным голосованием' 'Конституция Российской Федерации' 'Мы, многонациональный народ Российской Федерации, соединённые общей судьбой на своей земле...' 'Москва, 12 декабря 1993 года'
$made['pic_may'] = Document 'pic_may' 'ГУВД Москвы · оперативная сводка' 'Первое мая' 'У Калужской площади прорвано оцепление, на Ленинском проспекте столкновения. Пострадали сотрудники милиции и участники шествия.' 'Москва, 1 мая 1993 года'
$made['pic_miners'] = Document 'pic_miners' 'Стачечный комитет Донбасса' 'Требования горняков' 'Выплатить задолженность по зарплате, дать региону экономическую самостоятельность, провести референдум о доверии.' 'Донецк, 7 июня 1993 года'
$made['pic_massandra'] = Document 'pic_massandra' 'Протокол' 'О Черноморском флоте и ядерном оружии' 'Стороны рассмотрят передачу доли флота в счёт задолженности за энергоносители.' 'Массандра, 3 сентября 1993 года'
$made['pic_dark_years'] = Document 'pic_dark_years' 'Армэнерго · график подачи электроэнергии' 'Ереван, январь 1993 года' 'Жилой сектор: 1 час утром, 1 час вечером. Отопление не предусмотрено.' 'Ереван, 1993 год'
$made['pic_ganja'] = Document 'pic_ganja' 'Обращение' 'К народу Азербайджана' 'Требую отставки руководства республики, виновного в поражениях на фронте.' 'Гянджа, июнь 1993 года'
$made['pic_sukhumi'] = Document 'pic_sukhumi' 'Соглашение' 'О прекращении огня в Абхазии' 'Стороны прекращают огонь с 28 июля и выводят тяжёлую технику из зоны конфликта.' 'Сочи, 27 июля 1993 года'
$made['pic_kaz_constitution'] = Document 'pic_kaz_constitution' 'Верховный Совет Республики Казахстан' 'Конституция Республики Казахстан' 'Республика Казахстан — демократическое, светское и унитарное государство.' 'Алма-Ата, 28 января 1993 года'
$made['pic_tengiz'] = Document 'pic_tengiz' 'Соглашение' 'О создании «Тенгизшевройл»' 'Республика Казахстан и Chevron создают совместное предприятие для освоения Тенгизского месторождения.' 'Алма-Ата, 6 апреля 1993 года'
$made['pic_saeima'] = Document 'pic_saeima' 'Центральная избирательная комиссия Латвии' 'Выборы в Пятый Сейм' 'Восстанавливается действие Сатверсме — Конституции 1922 года.' 'Рига, 6 июня 1993 года'
$made['pic_narva'] = Document 'pic_narva' 'Бюллетень' 'Референдум о национально-территориальной автономии' 'Согласны ли Вы, чтобы город Нарва имел статус национально-территориальной автономии в составе Эстонии?' 'Нарва, 16–17 июля 1993 года'

# The impeachment vote: the tally board of the Ninth Congress.
$pg = New-Paper 204 165; $b = $pg[0]; $g = $pg[1]
$g.DrawString('IX СЪЕЗД НАРОДНЫХ ДЕПУТАТОВ', (F 'Courier New' 7.5), (B $inkL), 12, 10)
$g.DrawLine((New-Object Drawing.Pen $rule, 1), 12, 22, 192, 22)
[void](Wrap $g 'Об отрешении Президента от должности' (F 'Georgia' 12 'Bold') (B $ink) 12 27 180)
$rows = @(@('Избрано депутатов', '1033'), @('Необходимо для решения', '689'), @('Голосовали «за»', '. . .'), @('Голосовали «против»', '. . .'))
for ($k = 0; $k -lt $rows.Count; $k++) {
    $yy = 66 + $k * 16
    $g.DrawString($rows[$k][0], (F 'Georgia' 9.5), (B $ink), 14, $yy)
    $g.DrawString($rows[$k][1], (F 'Courier New' 9.5 'Bold'), (B $ink), 150, $yy)
    $g.DrawLine((New-Object Drawing.Pen (C '#c2b897'), 1), 12, $yy + 14, 192, $yy + 14)
}
$g.DrawString('Москва, 28 марта 1993 года', (F 'Courier New' 8), (B $inkL), 12, 140)
$g.Dispose(); Save-Dds $b (Join-Path $out 'pic_impeachment.dds'); $made['pic_impeachment'] = $b

# The referendum ballot: four questions with YES and NO.
$pg = New-Paper 204 165; $b = $pg[0]; $g = $pg[1]
$sf = New-Object Drawing.StringFormat; $sf.Alignment = 'Center'
$g.DrawString('БЮЛЛЕТЕНЬ ДЛЯ ГОЛОСОВАНИЯ', (F 'Courier New' 8 'Bold'), (B $ink), (New-Object Drawing.RectangleF 0, 8, 204, 12), $sf)
$g.DrawString('Всероссийский референдум 25 апреля 1993 года', (F 'Georgia' 8), (B $inkL), (New-Object Drawing.RectangleF 0, 20, 204, 12), $sf)
$q = @('Доверяете ли Вы Президенту?', 'Одобряете ли Вы его политику?', 'Досрочные выборы Президента?', 'Досрочные выборы депутатов?')
$marks = @(0, 0, 1, 0)
for ($k = 0; $k -lt 4; $k++) {
    $yy = 38 + $k * 27
    $g.DrawString($q[$k], (F 'Georgia' 8.5), (B $ink), 10, $yy)
    foreach ($j in 0, 1) {
        $bx = 118 + $j * 42
        $g.DrawString(@('ДА', 'НЕТ')[$j], (F 'Courier New' 8 'Bold'), (B $ink), $bx, $yy + 11)
        $g.DrawRectangle((New-Object Drawing.Pen $ink, 1), $bx + 24, $yy + 11, 10, 10)
        if ($marks[$k] -eq $j) { $p = New-Object Drawing.Pen (C '#2d4fa0'), 2; $g.DrawLine($p, $bx + 25, $yy + 12, $bx + 33, $yy + 20); $g.DrawLine($p, $bx + 33, $yy + 12, $bx + 25, $yy + 20) }
    }
    $g.DrawLine((New-Object Drawing.Pen (C '#c2b897'), 1), 8, $yy + 25, 196, $yy + 25)
}
$g.Dispose(); Save-Dds $b (Join-Path $out 'pic_ballot.dds'); $made['pic_ballot'] = $b

# The ballot of 12 December: the federal party lists.
$pg = New-Paper 204 165; $b = $pg[0]; $g = $pg[1]
$g.DrawString('ГОСУДАРСТВЕННАЯ ДУМА · ОБЩЕФЕДЕРАЛЬНЫЙ ОКРУГ', (F 'Courier New' 6.5 'Bold'), (B $ink), 8, 8)
$g.DrawLine((New-Object Drawing.Pen $rule, 1), 8, 19, 196, 19)
$parties = @('Аграрная партия России', '«Будущее России — Новые имена»', '«Выбор России»', '«Гражданский союз»', 'Демократическая партия России', '«Достоинство и милосердие»', 'КЕДР', 'КПРФ', 'ЛДПР', 'ПРЕС', 'РДДР', '«Женщины России»', '«Яблоко»')
for ($k = 0; $k -lt $parties.Count; $k++) {
    $yy = 22 + $k * 10.4
    $g.DrawString($parties[$k], (F 'Georgia' 7.2), (B $ink), 10, $yy)
    $g.DrawRectangle((New-Object Drawing.Pen $ink, 1), 182, $yy + 2, 7, 7)
}
$g.Dispose(); Save-Dds $b (Join-Path $out 'pic_duma_ballot.dds'); $made['pic_duma_ballot'] = $b

# A banknote: the new national money.
$pg = New-Paper 204 165; $b = $pg[0]; $g = $pg[1]
$g.FillRectangle((B (C '#d8cfe6')), 14, 34, 176, 96); $g.DrawRectangle((New-Object Drawing.Pen (C '#5d4f7d'), 2), 14, 34, 176, 96)
$g.DrawRectangle((New-Object Drawing.Pen (C '#8a7fa6'), 1), 20, 40, 164, 84)
for ($k = 0; $k -lt 12; $k++) { $g.DrawEllipse((New-Object Drawing.Pen ([Drawing.Color]::FromArgb(70, 93, 79, 125)), 1), 112 + $k * 2, 52 + $k, 60 - $k * 4, 60 - $k * 2) }
$g.FillEllipse((B (C '#bdb1d2')), 30, 54, 50, 50); $g.DrawEllipse((New-Object Drawing.Pen (C '#5d4f7d'), 1.5), 30, 54, 50, 50)
$g.DrawString('100', (F 'Georgia' 20 'Bold'), (B (C '#3f335e')), 118, 92)
$g.DrawString('НАЦИОНАЛЬНЫЙ БАНК', (F 'Courier New' 7 'Bold'), (B (C '#3f335e')), 28, 42)
$g.DrawString('1993', (F 'Courier New' 8), (B $inkL), 14, 140)
$g.Dispose(); Save-Dds $b (Join-Path $out 'pic_currency.dds'); $made['pic_currency'] = $b

# 4 October: the White House with blackened upper floors, tanks on the bridge.
$S = 3; $Wd = 204 * $S; $Ht = 165 * $S
$big = New-Object Drawing.Bitmap $Wd, $Ht, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [Drawing.Graphics]::FromImage($big); $g.SmoothingMode = 'AntiAlias'
$sky = New-Object Drawing.Drawing2D.LinearGradientBrush (New-Object Drawing.Rectangle 0, 0, $Wd, 330), (C '#8d9298'), (C '#c9c6bc'), 90
$g.FillRectangle($sky, 0, 0, $Wd, 332)
$rnd = New-Object Random 1004
for ($k = 0; $k -lt 220; $k++) {
    $t = $k / 220.0
    $cx = 300 + 40 * [Math]::Sin($t * 7) + $t * 220 + $rnd.Next(-20, 20); $cy = 150 - $t * 170 + $rnd.Next(-10, 10)
    $r = 14 + $t * 60 + $rnd.Next(0, 14); $a = [int](60 - $t * 40); $sh = 25 + $rnd.Next(0, 30)
    $g.FillEllipse((B ([Drawing.Color]::FromArgb($a, $sh, $sh, $sh))), [float]($cx - $r), [float]($cy - $r * 0.7), [float](2 * $r), [float](1.4 * $r))
}
$white = C '#e7e5de'; $shade = C '#c9c7bf'
# The lower wings and the tower.
$g.FillRectangle((B $white), 40, 230, 532, 110)
$g.FillRectangle((B $shade), 40, 230, 532, 8)
$g.FillRectangle((B $white), 210, 70, 192, 170)
$g.FillRectangle((B $shade), 396, 70, 6, 170)
$g.FillRectangle((B (C '#d8d6cf')), 250, 40, 112, 32)
$g.FillRectangle((B (C '#b9b7ae')), 296, 14, 4, 28)
for ($r = 0; $r -lt 11; $r++) { $g.FillRectangle((B (C '#9aa4ad')), 216, 80 + $r * 14, 180, 5) }
for ($r = 0; $r -lt 6; $r++) { $g.FillRectangle((B (C '#9aa4ad')), 46, 246 + $r * 14, 520, 5) }
# Soot over the upper floors.
for ($k = 0; $k -lt 160; $k++) {
    $cx = 220 + $rnd.Next(0, 170); $cy = 80 + [Math]::Pow($rnd.NextDouble(), 1.8) * 90; $r = 6 + $rnd.Next(0, 18)
    $g.FillEllipse((B ([Drawing.Color]::FromArgb(110, 24, 22, 20))), [float]($cx - $r), [float]($cy - $r * 0.6), [float](2 * $r), [float](1.2 * $r))
}
# The river embankment and the bridge with tanks.
$g.FillRectangle((B (C '#6f7a80')), 0, 340, $Wd, 40)
$g.FillRectangle((B (C '#5b5f60')), 0, 380, $Wd, 115)
$g.FillRectangle((B (C '#3e4244')), 0, 380, $Wd, 10)
foreach ($tx in 60, 250, 430) {
    $tk = B (C '#2f3331')
    $g.FillPolygon($tk, [Drawing.PointF[]]@((PT $tx 452), (PT ($tx + 12) 432), (PT ($tx + 118) 432), (PT ($tx + 130) 452), (PT ($tx + 120) 468), (PT ($tx + 10) 468)))
    $g.FillEllipse($tk, $tx + 40, 412, 52, 28)
    $g.FillRectangle($tk, $tx + 88, 421, 70, 6)
    for ($w = 0; $w -lt 6; $w++) { $g.FillEllipse((B (C '#1d201f')), $tx + 12 + $w * 18, 456, 14, 14) }
}
$g.Dispose()
$b = New-Object Drawing.Bitmap 204, 165, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [Drawing.Graphics]::FromImage($b); $g.InterpolationMode = 'HighQualityBicubic'; $g.PixelOffsetMode = 'HighQuality'
$g.DrawImage($big, (New-Object Drawing.Rectangle 0, 0, 204, 165))
$g.FillRectangle((B ([Drawing.Color]::FromArgb(170, 20, 22, 24))), 0, 147, 204, 18)
$g.DrawString('МОСКВА  /  4 ОКТЯБРЯ 1993', (F 'Arial' 8 'Bold'), (B (C '#e6e2d6')), 6, 150)
$g.Dispose(); Save-Dds $b (Join-Path $out 'pic_october.dds'); $made['pic_october'] = $b

# News cards of 1993.
$made['news_1'] = Card 1 'LIT' 'Вильнюс' '14 февраля' '1993' 'Первые президентские выборы'
$made['news_2'] = Card 2 'AZR_DOC112_FREE' 'Кельбаджар' '2 апреля' '1993' 'Война выходит за пределы Карабаха'
$made['news_3'] = Card 3 'AZR_DOC112_FREE' 'Баку' '24 июня' '1993' 'Полномочия переданы Гейдару Алиеву'
$made['news_4'] = Card 4 'LAT' 'Рига' '7 июля' '1993' 'Президент Гунтис Улманис'
$made['news_5'] = Card 5 'LIT' 'Вильнюс' '31 августа' '1993' 'Российские войска покинули Литву'
$made['news_6'] = Card 6 'GEO_DOC110_FREE' 'Сухуми' '27 сентября' '1993' 'Город оставлен'
$made['news_7'] = Card 7 'KAZ_DOC192' 'Алма-Ата' '15 ноября' '1993' 'Тенге вместо рубля'
$made['news_10'] = Card 10 'RSR_DOC112_FREE' 'Москва' '28 марта' '1993' 'Съезд отрешил президента'
$made['news_11'] = Card 11 'RSR_DOC112_FREE' 'Москва' '21 сентября' '1993' 'Указ № 1400'
$made['news_12'] = Card 12 'RSR_DOC112_FREE' 'Москва' '4 октября' '1993' 'Штурм Белого дома'
$made['news_13'] = Card 13 'RSR_DOC112_FREE' 'Москва' '4 октября' '1993' 'Власть у Верховного Совета'
$made['news_14'] = Card 14 'RSR_DOC112_FREE' 'Москва' 'сентябрь' '1993' 'Одновременные выборы'
$made['news_15'] = Card 15 'RSR_DOC112_FREE' 'Москва' '12 декабря' '1993' 'Выборы в Государственную думу'
$made['news_16'] = Card 16 'RSR_DOC112_FREE' 'Москва' '25 апреля' '1993' 'Всероссийский референдум'

if ($Preview) {
    $sheet = New-Object Drawing.Bitmap 1600, 1400
    $g = [Drawing.Graphics]::FromImage($sheet); $g.Clear((C '#555555'))
    $x = 4; $y = 4; $rowH = 0
    foreach ($k in $made.Keys) {
        $img = $made[$k]
        if ($x + $img.Width -gt 1600) { $x = 4; $y += $rowH + 4; $rowH = 0 }
        $g.DrawImage($img, $x, $y, $img.Width, $img.Height); $x += $img.Width + 4; if ($img.Height -gt $rowH) { $rowH = $img.Height }
    }
    $sheet.Save($Preview)
}
