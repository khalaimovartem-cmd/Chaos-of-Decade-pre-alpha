# Pictures of the world events of 1991-1993: the photograph of Desert Storm and news cards (528x255).
param([string]$Mod = (Join-Path $PSScriptRoot '..\..\chaos_of_decade'), [string]$Preview)
$out = Join-Path $Mod 'gfx\event_pictures\docw'
if (-not (Test-Path $out)) { New-Item -ItemType Directory -Force $out | Out-Null }
. (Join-Path $PSScriptRoot '..\hist92\picture_lib.ps1')

# A photograph with a caption bar, like the other photographs of the mod.
function Photo-Card([string]$name, [string]$file, [int]$w, [int]$h, [int]$sx, [int]$sy, [int]$sw, [int]$sh, [string]$caption) {
    $img = [Drawing.Image]::FromFile((Join-Path $PSScriptRoot "photos\$file"))
    $b = New-Object Drawing.Bitmap $w, $h, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($b); $g.InterpolationMode = 'HighQualityBicubic'; $g.PixelOffsetMode = 'HighQuality'; $g.TextRenderingHint = 'AntiAliasGridFit'
    $g.DrawImage($img, (New-Object Drawing.Rectangle 0, 0, $w, $h), $sx, $sy, $sw, $sh, 'Pixel')
    $bar = [int]($h * 0.11)
    $g.FillRectangle((B ([Drawing.Color]::FromArgb(175, 20, 22, 24))), 0, $h - $bar, $w, $bar)
    $g.DrawString($caption, (F 'Arial' ([Math]::Max(8, $bar * 0.48)) 'Bold'), (B (C '#e6e2d6')), 6, $h - $bar + $bar * 0.2)
    $img.Dispose(); $g.Dispose()
    Save-Dds $b (Join-Path $out "$name.dds"); return $b
}

# A flag of the European Communities for the cards of Maastricht and the Union.
function EU-Flag {
    $b = New-Object Drawing.Bitmap 82, 52; $g = [Drawing.Graphics]::FromImage($b); $g.SmoothingMode = 'AntiAlias'
    $g.Clear((C '#003399'))
    for ($k = 0; $k -lt 12; $k++) {
        $a = 2 * [Math]::PI * $k / 12; $cx = 41 + 16 * [Math]::Sin($a); $cy = 26 - 16 * [Math]::Cos($a)
        $pts = New-Object 'Collections.Generic.List[Drawing.PointF]'
        for ($j = 0; $j -lt 10; $j++) { $aa = [Math]::PI / 2 + $j * [Math]::PI / 5; $rr = if ($j % 2) { 1.3 } else { 3.2 }; $pts.Add((New-Object Drawing.PointF ([float]($cx + $rr * [Math]::Cos($aa))), ([float]($cy - $rr * [Math]::Sin($aa))))) }
        $g.FillPolygon((B (C '#ffcc00')), $pts.ToArray())
    }
    $g.Dispose(); return $b
}
$eu = Join-Path $Mod 'gfx\flags\DOCW_EU.tga'
Save-Tga (EU-Flag) $eu

$made = [ordered]@{}
$made['storm'] = Photo-Card 'storm' 'desert_storm_1991.jpg' 528 255 0 110 960 464 'ОПЕРАЦИЯ «БУРЯ В ПУСТЫНЕ»  /  1991'
$made['storm_doc'] = Photo-Card 'storm_doc' 'desert_storm_1991.jpg' 204 165 140 40 760 615 'БУРЯ В ПУСТЫНЕ  /  1991'
$made['news_2'] = Card 2 'KUW' 'Эль-Кувейт' '28 февраля' '1991' 'Наземная война закончена за сто часов'
$made['news_3'] = Card 3 'IRQ' 'Северный Ирак' 'апрель' '1991' 'Зона безопасности для курдов'
$made['news_4'] = Card 4 'SLV' 'Любляна' '25 июня' '1991' 'Словения и Хорватия объявляют независимость'
$made['news_5'] = Card 5 'SLV' 'Бриони' '7 июля' '1991' 'Армия уходит из Словении'
$made['news_6'] = Card 6 'SOV' 'Москва' '31 июля' '1991' 'Договор СНВ-1'
$made['news_7'] = Card 7 'MAC' 'Скопье' '8 сентября' '1991' 'Референдум о независимости'
$made['news_8'] = Card 8 'CRO' 'Загреб' '8 октября' '1991' 'Хорватия порывает с Югославией'
$made['news_9'] = Card 9 'SPR' 'Мадрид' '30 октября' '1991' 'Мирная конференция по Ближнему Востоку'
$made['news_10'] = Card 10 'CRO' 'Вуковар' '18 ноября' '1991' 'Город пал после осады'
$made['news_11'] = Card 11 'DOCW_EU' 'Маастрихт' '7 февраля' '1992' 'Договор о Европейском союзе'
$made['news_12'] = Card 12 'BOS' 'Сараево' '6 апреля' '1992' 'Начало осады'
$made['news_13'] = Card 13 'USA' 'Лос-Анджелес' '29 апреля' '1992' 'Беспорядки после приговора'
$made['news_14'] = Card 14 'BRA' 'Рио-де-Жанейро' '3 июня' '1992' 'Саммит Земли'
$made['news_15'] = Card 15 'ENG' 'Лондон' '16 сентября' '1992' 'Фунт покидает механизм курсов'
$made['news_16'] = Card 16 'USA' 'Литл-Рок' '3 ноября' '1992' 'Победа Билла Клинтона'
$made['news_17'] = Card 17 'SOM' 'Могадишо' '9 декабря' '1992' 'Высадка морской пехоты'
$made['news_18'] = Card 18 'SLO' 'Братислава' '1 января' '1993' 'Две республики вместо одной'
$made['news_19'] = Card 19 'RSR_DOC112_FREE' 'Москва' '3 января' '1993' 'Договор СНВ-2'
$made['news_20'] = Card 20 'USA' 'Нью-Йорк' '26 февраля' '1993' 'Взрыв во Всемирном торговом центре'
$made['news_21'] = Card 21 'ERI' 'Асмэра' '24 мая' '1993' 'Независимость Эритреи'
$made['news_22'] = Card 22 'ISR' 'Вашингтон' '13 сентября' '1993' 'Рукопожатие Рабина и Арафата'
$made['news_23'] = Card 23 'SOM' 'Могадишо' '3 октября' '1993' 'Бой в городе'
$made['news_24'] = Card 24 'DOCW_EU' 'Брюссель' '1 ноября' '1993' 'Европейский союз'
$made['news_25'] = Card 25 'MEX' 'Вашингтон' '8 декабря' '1993' 'Североамериканская зона свободной торговли'
Remove-Item $eu

if ($Preview) {
    $sheet = New-Object Drawing.Bitmap 1600, 2400
    $g = [Drawing.Graphics]::FromImage($sheet); $g.Clear((C '#555555'))
    $x = 4; $y = 4; $rowH = 0
    foreach ($k in $made.Keys) {
        $img = $made[$k]
        if ($x + $img.Width -gt 1600) { $x = 4; $y += $rowH + 4; $rowH = 0 }
        $g.DrawImage($img, $x, $y, $img.Width, $img.Height); $x += $img.Width + 4; if ($img.Height -gt $rowH) { $rowH = $img.Height }
    }
    $sheet.Save($Preview)
}
