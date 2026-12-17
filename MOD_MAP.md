# Карта мода Chaos of Decade

Где что лежит. Репозиторий: `https://github.com/khalaimovartem-cmd/Chaos-of-Decade-pre-alpha`. Сам мод — папка `chaos_of_decade/` (Hearts of Iron IV 1.19.5, старт 1 января 1991 года, только русская локализация). Игра загружает копию мода из `Документы/Paradox Interactive/Hearts of Iron IV/mod/chaos_of_decade`, поэтому после правок в репозитории папку нужно скопировать туда.

## Документы в корне

| Файл | О чём |
|---|---|
| `README_RU.txt` | история версий для игроков, установка |
| `ECONOMY.md` | модуль экономики (ВВП, инфляция, бюджет, окно «Экономика») |
| `GKCHP_STAGES.md` | альтернативный путь победы ГКЧП |
| `HISTORY_1992.md` | Россия и республики август 1991 — декабрь 1992 |
| `HISTORY_1993.md` | Россия и республики в 1993 году |
| `WORLD_EVENTS.md` | мировые события 1991–1993 |
| `VPK.md` | вкладка технологий «ВПК», снаряжение, дивизии, иконки дивизий |
| `CREDITS.html` | источники и лицензии фотографий и флагов |
| `MOD_MAP.md` | этот файл |

## Префиксы

Почти всё своё в моде начинается с `DOC`/`doc` и номера этапа:

| Префикс | Что это |
|---|---|
| `DOC91_`, `cod_` | СССР в 1991 году, союзный договор (`common/national_focus/cod_union.txt`) |
| `DOC17_`, `DOC18_`, `doc18_` | баланс Кремль — Белый дом, календарь 1991 года, мировые события старта |
| `DOC19_`, `doc19_` | РСФСР до августа 1991 |
| `DOC110_`, `doc110_` | Грузия, Руцкой |
| `DOC112_`, `doc112_` | республики 1991 года, распад Союза (`common/scripted_effects/doc112_union.txt`, финал — `doc112_final_transfer`) |
| `doc121_` | жизнеспособность Союза |
| `DOC130_`, `doc130_` | август 1991, путч |
| `DOC132_`–`DOC134_`, `doc132_`–`doc134_` | победивший ГКЧП (окно комитета, лидеры, стадии) |
| `DOC192_`, `doc192_` | историческая ветка 1991–1992 |
| `DOC193_`, `doc193_`, `doc193r`, `doc193_news` | 1993 год |
| `DOCW_`, `docw` | мировые события 1991–1993 |
| `docecon_` | экономика |
| `docopp_` | российская оппозиция при ГКЧП |
| `doc_vpk_`, `DOC_VPK_` | вкладка «ВПК», снаряжение, дивизии |
| `docdebug_` | раздел решений «Отладка сценария» (виден с `debug`) |

## Папки мода

| Что | Где |
|---|---|
| Деревья фокусов | `common/national_focus/`: СССР — `cod_union.txt`; РСФСР и Россия 1991–1993 — `doc19_rsr.txt` (до августа `DOC19_`, после `DOC192_`, 1993 — `DOC193_` в конце файла); Украина, Беларусь, Казахстан — `doc112_ukr/blr/kaz.txt`; остальные — общее дерево `doc_prototype.txt` |
| События | `events/`: файл = пространство имён (`doc192_russia.txt` → `doc192`, `doc193_russia.txt` → `doc193` и `doc193_news`, `doc193_republics.txt` → `doc193r`, `docw_world.txt` → `docw` и т. д.) |
| Календари по датам | `common/scripted_effects/` (`doc192_history.txt`, `doc193_history.txt`, `docw_world.txt`, `doc112_union.txt`), запускаются из `common/on_actions/` (`on_daily_SOV`, `on_daily_RSR`, `on_daily_USA`) |
| Национальные духи | `common/ideas/` (`doc192_history.txt`, `doc193_history.txt`, …) |
| Решения | `common/decisions/` и категории в `common/decisions/categories/` |
| Балансы сил | `common/bop/` (`DOC192_power` — «Президент и Съезд») |
| Триггеры | `common/scripted_triggers/` (например, `doc192_free_republic`, `doc192_ruble_republic`, `doc193_russia_line`) |
| Персонажи | `common/characters/` (`doc192_leaders.txt`, `doc193_leaders.txt`, `zz_doc_<TAG>.txt` — стартовые лидеры) |
| Окна и интерфейс | `interface/*.gui`, `common/scripted_guis/`; спрайты — `interface/*.gfx` |
| Технологии | `common/technologies/doc_vpk.txt`; папки — `common/technology_tags/00_technology.txt` (копия ванильного + «ВПК»); окно — `interface/countrytechtreeview.gui` (копия ванильного + «ВПК») |
| Снаряжение | `common/units/equipment/doc_vpk_equipment.txt` |
| Стартовая история стран | `history/countries/` (`replace_path`), технологии и танки республик — в конце файлов шестнадцати советских стран |
| Составы дивизий | `history/units/DOC_SOV_1991.txt`, `DOC_<TAG>_1992.txt` |
| Области | `history/states/` (`replace_path`) |
| Тексты | `localisation/russian/*_l_russian.yml` (UTF-8 **с** BOM); английский — только отладка |
| Картинки | портреты `gfx/leaders/DOC/`, иконки фокусов `gfx/interface/goals/`, события `gfx/event_pictures/`, флаги `gfx/flags/`, чертежи технологий `gfx/interface/technologies/doc_vpk/`, иконки дивизий `gfx/interface/counters/division_templates_*` |

## Скрипты графики (`tools/`)

Вся графика 1992–1993 годов, мировых событий и ВПК рисуется скриптами PowerShell (System.Drawing), исходники фотографий лежат рядом:

- `tools/hist92/` — флаги, портреты (`make_portraits.ps1`), иконки фокусов, документы и новостные карточки 1992 года; общие функции — `icon_lib.ps1`, `picture_lib.ps1`, `tga.ps1`;
- `tools/hist93/` — иконки и картинки 1993 года;
- `tools/world/` — флаги новых государств, картинки мировых событий, фото «Бури в пустыне»;
- `tools/vpk/` — чертежи технологий и вкладка (`make_icons.ps1`), иконки дивизий (`make_division_icons.ps1`), составы дивизий (`make_oob.ps1`);
- `tools/gkchp/` — окно ГКЧП, карта, `ddsutil.ps1` (чтение и запись DDS).

Каждый скрипт запускается без параметров и пишет прямо в `chaos_of_decade/`. Ключ `-Preview путь.png` сохраняет лист для просмотра.

## Правила, о которые легко споткнуться

- Файлы `common/` и `interface/` — **без** BOM (с ним игра не разбирает файл: «unexpected token»). Локализация — **с** BOM. `history/` и `events/` — можно с BOM; кириллицу в строках скриптов (названия дивизий, проектов танков) держать только там.
- `history/countries`, `history/states`, `events`, `common/national_focus`, `common/decisions`, `common/on_actions` подменяют ванильные целиком (`replace_path` в `descriptor.mod`).
- Скрипт-эффекты в HOI4 не принимают параметры `$name$`.
- Шаблоны дивизий получают иконку через `template_counter = N` (наши 122–135).
- Ошибки загрузки — `Документы/Paradox Interactive/Hearts of Iron IV/logs/error.log`.
