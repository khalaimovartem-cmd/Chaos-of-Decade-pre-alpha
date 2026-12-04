# Event pictures of Russia 1991-1992 (documents, 204x165) and news cards of the republics (528x255).
param([string]$Mod = (Join-Path $PSScriptRoot '..\..\chaos_of_decade'), [string]$Preview)
. (Join-Path $PSScriptRoot '..\gkchp\ddsutil.ps1')
. (Join-Path $PSScriptRoot 'tga.ps1')
$out = Join-Path $Mod 'gfx\event_pictures\doc192'
if (-not (Test-Path $out)) { New-Item -ItemType Directory -Force $out | Out-Null }
function C([string]$h) { [Drawing.ColorTranslator]::FromHtml($h) }
function B($c) { New-Object Drawing.SolidBrush $c }
function F([string]$name, [float]$size, [string]$style = 'Regular') { New-Object Drawing.Font $name, $size, ([Drawing.FontStyle]::$style), ([Drawing.GraphicsUnit]::Pixel) }
$ink = C '#2e2a22'; $inkL = C '#6b6250'; $rule = C '#8f856c'

function New-Paper([int]$w, [int]$h) {
    $b = New-Object Drawing.Bitmap $w, $h, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($b); $g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAliasGridFit'
    $lg = New-Object Drawing.Drawing2D.LinearGradientBrush (New-Object Drawing.Rectangle 0, 0, $w, $h), (C '#ece5cf'), (C '#d9cfb2'), 60
    $g.FillRectangle($lg, 0, 0, $w, $h)
    $rnd = New-Object Random 7
    for ($k = 0; $k -lt 900; $k++) { $g.FillRectangle((B ([Drawing.Color]::FromArgb(18, 90, 70, 40))), $rnd.Next($w), $rnd.Next($h), 1, 1) }
    $g.DrawRectangle((New-Object Drawing.Pen (C '#a89c7c'), 2), 1, 1, $w - 3, $h - 3)
    return @($b, $g)
}
function Wrap($g, [string]$text, $font, $brush, [float]$x, [float]$y, [float]$w) {
    $sf = New-Object Drawing.StringFormat
    $size = $g.MeasureString($text, $font, [int]$w, $sf)
    $g.DrawString($text, $font, $brush, (New-Object Drawing.RectangleF $x, $y, $w, $size.Height), $sf)
    return $y + $size.Height
}

# A document: header in small capitals, title, subject and place with date.
function Document([string]$name, [string]$header, [string]$title, [string]$subject, [string]$place) {
    $pg = New-Paper 204 165; $b = $pg[0]; $g = $pg[1]
    $y = Wrap $g $header.ToUpper() (F 'Courier New' 7.5) (B $inkL) 12 10 180
    $g.DrawLine((New-Object Drawing.Pen $rule, 1), 12, $y + 2, 192, $y + 2)
    $y = Wrap $g $title (F 'Georgia' 13 'Bold') (B $ink) 12 ($y + 7) 180
    $y = Wrap $g $subject (F 'Georgia' 9.5) (B $ink) 12 ($y + 4) 180
    $g.DrawLine((New-Object Drawing.Pen $rule, 1), 12, $y + 5, 192, $y + 5)
    [void](Wrap $g $place (F 'Courier New' 8) (B $inkL) 12 ($y + 10) 180)
    $g.Dispose(); Save-Dds $b (Join-Path $out "$name.dds"); return $b
}

$made = [ordered]@{}
$made['pic_cpsu'] = Document 'pic_cpsu' 'Указ Президента РСФСР' '№ 169' 'О деятельности КПСС и КП РСФСР' 'Москва, 6 ноября 1991 года'
$made['pic_decree'] = Document 'pic_decree' 'Президент России' 'Указ' 'Вступает в силу с момента подписания и подлежит немедленному исполнению.' 'Москва, Кремль'
$made['pic_powers'] = Document 'pic_powers' 'Постановление V Съезда народных депутатов РСФСР' 'О правовом обеспечении экономической реформы' 'Президенту предоставляются дополнительные полномочия до 1 декабря 1992 года.' 'Москва, 1 ноября 1991 года'
$made['pic_un'] = Document 'pic_un' 'Генеральному секретарю ООН' 'Послание Президента России' 'Членство Союза ССР в Организации Объединённых Наций продолжается Российской Федерацией.' 'Москва, 24 декабря 1991 года'
$made['pic_federation'] = Document 'pic_federation' 'Федеративный договор' 'О разграничении предметов ведения и полномочий' 'Между федеральными органами власти и органами власти республик, краёв и областей.' 'Москва, 31 марта 1992 года'
$made['pic_trade'] = Document 'pic_trade' 'Указ Президента РФ № 65' 'О свободе торговли' 'Предприятиям и гражданам разрешается торговля без специальных разрешений.' 'Москва, 29 января 1992 года'
$made['pic_imf'] = Document 'pic_imf' 'Международный валютный фонд' 'Россия принята в члены Фонда' 'Квота Российской Федерации утверждена Советом управляющих.' 'Вашингтон, 1 июня 1992 года'
$made['pic_bank'] = Document 'pic_bank' 'Центральный банк Российской Федерации' 'Телеграмма' 'Коммерческим банкам и учреждениям ЦБ РФ в республиках, краях и областях.' 'Москва, 1992 год'
$made['pic_fleet'] = Document 'pic_fleet' 'Соглашение' 'О Черноморском флоте' 'Флот выводится из состава ОВС СНГ и подчиняется президентам России и Украины.' 'Ялта, 3 августа 1992 года'
$made['pic_army'] = Document 'pic_army' 'Указ Президента РФ № 466' 'О создании Вооружённых Сил Российской Федерации' 'Войска на территории России и под её юрисдикцией переходят в ведение Президента.' 'Москва, 7 мая 1992 года'
$made['pic_dniester'] = Document 'pic_dniester' 'Соглашение' 'О принципах мирного урегулирования в Приднестровском регионе' 'Стороны прекращают огонь и создают совместную контрольную комиссию.' 'Москва, 21 июля 1992 года'
$made['pic_dagomys'] = Document 'pic_dagomys' 'Соглашение' 'О принципах урегулирования грузино-осетинского конфликта' 'Вводятся смешанные силы по поддержанию мира.' 'Сочи, 24 июня 1992 года'
$made['pic_cst'] = Document 'pic_cst' 'Армения · Казахстан · Киргизия · Россия · Таджикистан · Узбекистан' 'Договор о коллективной безопасности' 'Агрессия против одного участника рассматривается как агрессия против всех.' 'Ташкент, 15 мая 1992 года'

# The rating vote of the Seventh Congress.
$pg = New-Paper 204 165; $b = $pg[0]; $g = $pg[1]
$g.DrawString('VII СЪЕЗД НАРОДНЫХ ДЕПУТАТОВ', (F 'Courier New' 7.5), (B $inkL), 12, 10)
$g.DrawLine((New-Object Drawing.Pen $rule, 1), 12, 22, 192, 22)
$g.DrawString('Рейтинговое голосование', (F 'Georgia' 12 'Bold'), (B $ink), 12, 27)
$rows = @(@('Ю. В. Скоков', '637'), @('В. С. Черномырдин', '621'), @('Е. Т. Гайдар', '400'), @('В. Ф. Шумейко', '283'), @('В. В. Каданников', '253'))
for ($k = 0; $k -lt $rows.Count; $k++) {
    $yy = 50 + $k * 16
    $g.DrawString($rows[$k][0], (F 'Georgia' 9.5), (B $ink), 14, $yy)
    $g.DrawString($rows[$k][1], (F 'Courier New' 9.5 'Bold'), (B $ink), 160, $yy)
    $g.DrawLine((New-Object Drawing.Pen (C '#c2b897'), 1), 12, $yy + 14, 192, $yy + 14)
}
$g.DrawString('Москва, 14 декабря 1992 года', (F 'Courier New' 8), (B $inkL), 12, 140)
$g.Dispose(); Save-Dds $b (Join-Path $out 'pic_rating.dds'); $made['pic_rating'] = $b

# The privatisation cheque.
$pg = New-Paper 204 165; $b = $pg[0]; $g = $pg[1]
$g.FillRectangle((B (C '#cfe0c6')), 16, 22, 172, 112); $g.DrawRectangle((New-Object Drawing.Pen (C '#5f7d55'), 2), 16, 22, 172, 112)
$g.DrawRectangle((New-Object Drawing.Pen (C '#7f9b74'), 1), 22, 28, 160, 100)
for ($k = 0; $k -lt 14; $k++) { $g.DrawEllipse((New-Object Drawing.Pen ([Drawing.Color]::FromArgb(60, 95, 125, 85)), 1), 60 + $k * 3, 48 + $k, 84 - $k * 6, 50 - $k * 2) }
$sf = New-Object Drawing.StringFormat; $sf.Alignment = 'Center'
$g.DrawString('ПРИВАТИЗАЦИОННЫЙ ЧЕК', (F 'Georgia' 10 'Bold'), (B (C '#3f5a38')), (New-Object Drawing.RectangleF 16, 36, 172, 16), $sf)
$g.DrawString('10 000', (F 'Georgia' 24 'Bold'), (B (C '#3f5a38')), (New-Object Drawing.RectangleF 16, 58, 172, 30), $sf)
$g.DrawString('десять тысяч рублей', (F 'Georgia' 9), (B (C '#3f5a38')), (New-Object Drawing.RectangleF 16, 90, 172, 14), $sf)
$g.DrawString('Россия · 1992', (F 'Courier New' 8), (B (C '#3f5a38')), (New-Object Drawing.RectangleF 16, 112, 172, 14), $sf)
$g.Dispose(); Save-Dds $b (Join-Path $out 'pic_voucher.dds'); $made['pic_voucher'] = $b

# News cards: the flag of the republic, the city, the date and a line of the headline.
function Card([int]$id, [string]$flag, [string]$city, [string]$day, [string]$year, [string]$line) {
    $b = New-Object Drawing.Bitmap 528, 255, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($b); $g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAliasGridFit'
    $g.Clear((C '#1e2f33'))
    $g.DrawRectangle((New-Object Drawing.Pen (C '#3d5a5f'), 2), 8, 8, 511, 238)
    $f = Read-Tga (Join-Path $Mod "gfx\flags\$flag.tga")
    $g.InterpolationMode = 'HighQualityBicubic'; $g.PixelOffsetMode = 'HighQuality'
    $g.FillRectangle((B (C '#0f1a1d')), 26, 44, 244, 158)
    $g.DrawImage($f, (New-Object Drawing.Rectangle 28, 46, 240, 154))
    $g.DrawLine((New-Object Drawing.Pen (C '#3d5a5f'), 2), 296, 40, 296, 214)
    $g.DrawString($city.ToUpper(), (F 'Arial' 15 'Bold'), (B (C '#9fb6b8')), 316, 52)
    $g.DrawString($day.ToUpper(), (F 'Arial' 30 'Bold'), (B (C '#eef2f2')), 312, 80)
    $g.DrawString($year, (F 'Arial' 20), (B (C '#c9d5d6')), 316, 124)
    $y = Wrap $g $line (F 'Georgia' 15) (B (C '#e0c98a')) 316 160 196
    $g.Dispose(); Save-Dds $b (Join-Path $out "news_$id.dds"); return $b
}
$made['news_1'] = Card 1 'UZB_DOC112_FREE' 'Ташкент' '29 декабря' '1991' 'Первые президентские выборы'
$made['news_2'] = Card 2 'GEO_DOC110_FREE' 'Тбилиси' '6 января' '1992' 'Власть переходит к Военному совету'
$made['news_3'] = Card 3 'AZR_DOC112_FREE' 'Баку' '6 марта' '1992' 'Отставка Аяза Муталибова'
$made['news_4'] = Card 4 'GEO_DOC110_FREE' 'Тбилиси' '10 марта' '1992' 'Государственный совет Грузии'
$made['news_5'] = Card 5 'TAJ_DOC112_FREE' 'Душанбе' '5 мая' '1992' 'Столкновения на площадях столицы'
$made['news_6'] = Card 6 'AZR_DOC112_FREE' 'Баку' '16 июня' '1992' 'Президент Абульфаз Эльчибей'
$made['news_7'] = Card 7 'TMS_DOC192' 'Ашхабад' '21 июня' '1992' 'Президентские выборы'
$made['news_8'] = Card 8 'TAJ_DOC112_FREE' 'Душанбе' '7 сентября' '1992' 'Отставка Рахмона Набиева'
$made['news_9'] = Card 9 'EST' 'Таллин' '6 октября' '1992' 'Президент Леннарт Мери'
$made['news_10'] = Card 10 'GEO_DOC110_FREE' 'Тбилиси' '11 октября' '1992' 'Выборы в парламент'
$made['news_11'] = Card 11 'TAJ_DOC112_FREE' 'Худжанд' '19 ноября' '1992' 'XVI сессия Верховного Совета'
$made['news_12'] = Card 12 'LIT' 'Вильнюс' '25 ноября' '1992' 'Председатель Сейма Бразаускас'
$made['news_14'] = Card 14 'GEO_DOC110_FREE' 'Сухуми' '14 августа' '1992' 'Война в Абхазии'

if ($Preview) {
    $sheet = New-Object Drawing.Bitmap 1600, 1200
    $g = [Drawing.Graphics]::FromImage($sheet); $g.Clear((C '#555555'))
    $x = 4; $y = 4; $rowH = 0
    foreach ($k in $made.Keys) {
        $img = $made[$k]
        if ($x + $img.Width -gt 1600) { $x = 4; $y += $rowH + 4; $rowH = 0 }
        $g.DrawImage($img, $x, $y, $img.Width, $img.Height); $x += $img.Width + 4; if ($img.Height -gt $rowH) { $rowH = $img.Height }
    }
    $sheet.Save($Preview)
}
