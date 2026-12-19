# Карта мода Chaos of Decade

Где что лежит. Репозиторий: `https://github.com/khalaimovartem-cmd/Chaos-of-Decade-pre-alpha`. Сам мод — папка `chaos_of_decade/` (Hearts of Iron IV 1.19.5, старт 1 января 1991 года, только русская локализация). Игра загружает копию мода из `Документы/Paradox Interactive/Hearts of Iron IV/mod/chaos_of_decade`, поэтому после правок в репозитории папку нужно скопировать туда.

## Документы в корне

| Файл | О чём |
|---|---|
| `README_RU.txt` | история версий для игроков, установка |
| `GKCHP_STAGES.md` | альтернативный путь победы ГКЧП |
| `HISTORY_1992.md` | Россия и республики август 1991 — декабрь 1992 |
| `HISTORY_1993.md` | Россия и республики в 1993 году |
| `WORLD_EVENTS.md` | мировые события 1991–1993 |
| `VPK.md` | вкладка технологий «ВПК», советское снаряжение, иконки дивизий |
| `TECH.md` | дерево технологий 1960–2025: девять вкладок, три блока, флот, авиация, стартовые технологии |
| `ARSENAL.md` | вкладки «Арсенал США» и «Экспортное вооружение», американское и экспортное снаряжение |
| `ARMIES_1991.md` | составы армий СССР, республик, США, сил ООН и Ирака, раздел Советской армии |
| [USA_1992.md](USA_1992.md) | США, выборы 1992 года, пять президентских программ и последствия решений до января 1997 года |
| [REPUBLICS_1992.md](REPUBLICS_1992.md) | Украина, Беларусь и Казахстан после Союза: ветки 1992–1993 годов, развилки и файлы |
| `GULF_WAR.md` | война в Персидском заливе 1991 года |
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
| `docecon_` | сюжетные переменные инфляции и цен 1992–1993 (`docecon_inflation`, `docecon_price_anchor`): модуль и окно экономики удалены в 0.1.17, экономика — только нацдухи и события |
| `docopp_` | российская оппозиция при ГКЧП |
| `doc_vpk_`, `DOC_VPK_` | вкладка «ВПК», снаряжение |
| `doc_tech`, `doc_inf_`…`doc_ind_folder`, `doc_ru_`, `doc_ua_`, `doc_w_`, `doc_e_`, `doc_s_`, `doc_g_`, `doc_x_`, `doc_a_`, `doc_n_`, `doc_el_`, `doc_in_` | дерево технологий 1960–2025 (TECH.md) |
| `DOCE_`, `doce_`, флаги `doc_infl_*` | инфляция 1990-х: нацдухи и флаги |
| `DOCUS_`, `docus_`, `DOCUT_`, `docut_` | США, кампания 1992 года и срок 1993–1997 |
| `DOCREP_`, `docrep` | Украина, Беларусь и Казахстан в 1992–1993 годах (REPUBLICS_1992.md) |
| `doc_usa_`, `doc_exp_`, `DOC_USA_`, `DOC_EXP_` | вкладки «Арсенал США» и «Экспортное вооружение» |
| `docarmy`, `doc_army_` | армии 1991 года, раздел Советской армии |
| `docgulf`, `DOCG_`, тег `UNM` | война в Заливе, силы мандата ООН |
| `docdebug_` | раздел решений «Отладка сценария» (виден с `debug`) |

## Папки мода

| Что | Где |
|---|---|
| Деревья фокусов | `common/national_focus/`: СССР — `cod_union.txt`; РСФСР и Россия 1991–1993 — `doc19_rsr.txt` (до августа `DOC19_`, после `DOC192_`, 1993 — `DOC193_` в конце файла); Украина, Беларусь, Казахстан — `doc112_ukr/blr/kaz.txt`; США — `docus_1992.txt`; остальные — общее дерево `doc_prototype.txt` |
| События | `events/`: файл = пространство имён (`doc192_russia.txt` → `doc192`, `doc193_russia.txt` → `doc193` и `doc193_news`, `doc193_republics.txt` → `doc193r`, `docw_world.txt` → `docw` и т. д.) |
| Календари по датам | `common/scripted_effects/` (`doc192_history.txt`, `doc193_history.txt`, `docw_world.txt`, `docus_1992.txt`, `docut_term.txt`, `doc112_union.txt`), запускаются из `common/on_actions/` (`on_daily_SOV`, `on_daily_RSR`, `on_daily_USA`) |
| Национальные духи | `common/ideas/` (`doc192_history.txt`, `doc193_history.txt`, …) |
| Решения | `common/decisions/` и категории в `common/decisions/categories/` |
| Балансы сил | `common/bop/` (`DOC192_power` — «Президент и Съезд») |
| Триггеры | `common/scripted_triggers/` (например, `doc192_free_republic`, `doc192_ruble_republic`, `doc193_russia_line`) |
| Персонажи | `common/characters/` (`doc192_leaders.txt`, `doc193_leaders.txt`, `zz_doc_<TAG>.txt` — стартовые лидеры) |
| Окна и интерфейс | `interface/*.gui`, `common/scripted_guis/`; спрайты — `interface/*.gfx` |
| Технологии | `common/technologies/doc_vpk.txt`, `doc_usa.txt`, `doc_exp.txt`; папки — `common/technology_tags/00_technology.txt` (копия ванильного + «ВПК», «Арсенал США», «Экспортное вооружение»); окно — `interface/countrytechtreeview.gui` (копия ванильного + три папки; вставки двух новых помечены `# DOC_ARSENAL`) |
| Снаряжение | `common/units/equipment/zz_doc_vpk_equipment.txt`, `zz_doc_usa_equipment.txt`, `zzz_doc_exp_equipment.txt` (префиксы `zz_`/`zzz_` нужны для порядка загрузки) |
| Стартовая история стран | `history/countries/` (`replace_path`), технологии и танки республик — в конце файлов шестнадцати советских стран; США, Ирака и стран с экспортным вооружением — блок `# DOC_ARSENAL` в конце файла |
| Составы дивизий | `history/units/DOC_SOV_1991*.txt`, `DOC_<TAG>_1991.txt` (республики), `DOC_USA_1991*.txt`, `DOC_UNM_1991.txt`, `DOC_IRQ_1991.txt`; дивизии в республиках и иракские войска в Кувейте — `create_unit` в `events/docarmy_union.txt` и `events/docgulf_units.txt` |
| Области | `history/states/` (`replace_path`) |
| Тексты | `localisation/russian/*_l_russian.yml` (UTF-8 **с** BOM); английский — только отладка |
| Картинки | портреты `gfx/leaders/DOC/`, иконки фокусов `gfx/interface/goals/`, события `gfx/event_pictures/`, флаги `gfx/flags/`, чертежи технологий `gfx/interface/technologies/doc_vpk|doc_usa|doc_exp/`, иконки дивизий `gfx/interface/counters/division_templates_*` |

## Скрипты графики (`tools/`)

Вся графика 1992–1993 годов, мировых событий и ВПК рисуется скриптами PowerShell (System.Drawing), исходники фотографий лежат рядом:

- `tools/hist92/` — флаги, портреты (`make_portraits.ps1`), иконки фокусов, документы и новостные карточки 1992 года; общие функции — `icon_lib.ps1`, `picture_lib.ps1`, `tga.ps1`;
- `tools/hist93/` — иконки и картинки 1993 года;
- `tools/world/` — флаги новых государств и сил ООН (`make_flags.ps1`, флаг из `photos/un_flag.png`), картинки мировых событий, фото «Бури в пустыне», картинки и портрет Шварцкопфа для войны в Заливе (`make_gulf_art.ps1`);
- `tools/vpk/` — чертежи технологий и вкладка ВПК (`make_icons.ps1`), иконки дивизий 122–146 (`make_division_icons.ps1`), библиотека чертежа с палитрами (`blueprint_lib.ps1`);
- `tools/tech/` — дерево технологий 1960–2025 (`make_techtree.ps1`, данные `tech_data.ps1`, рисунки `tech_draw.ps1`, старые файлы технологий `legacy/`);
- `tools/arsenal/` — папки «Арсенал США» и «Экспортное вооружение» целиком (`make_arsenal.ps1`), рисунки техники (`arsenal_draw.ps1`), стартовые технологии и танки в истории стран (`apply_history.ps1`);
- `tools/army/` — составы всех армий 1991 года (`make_armies.ps1`) и проверка (`check_armies.ps1`);
- `tools/gkchp/` — окно ГКЧП, карта, `ddsutil.ps1` (чтение и запись DDS).

Каждый скрипт запускается без параметров и пишет прямо в `chaos_of_decade/`. Ключ `-Preview путь.png` сохраняет лист для просмотра.

## Правила, о которые легко споткнуться

- Файлы `common/` и `interface/` — **без** BOM (с ним игра не разбирает файл: «unexpected token»). Локализация — **с** BOM. `history/` и `events/` — можно с BOM; кириллицу в строках скриптов (названия дивизий, проектов танков) держать только там.
- `history/countries`, `history/states`, `events`, `common/national_focus`, `common/decisions`, `common/on_actions` подменяют ванильные целиком (`replace_path` в `descriptor.mod`).
- Скрипт-эффекты в HOI4 не принимают параметры `$name$`.
- Шаблоны дивизий получают иконку через `template_counter = N` (наши 122–146). В шаблоне не больше пяти рот поддержки.
- Файлы снаряжения читаются по алфавиту: архетип или родитель должен быть загружен раньше (поэтому `zz_`/`zzz_`). Иначе в `error.log` «Malformed token», а кампания вылетает при старте.
- В PowerShell имена переменных не различают регистр (`$F` и `$f`, `$K` и `$k` — одно и то же; библиотека чертежа хранит масштаб в `$script:K`), а запятая связывает сильнее `+`: `@('a', (X) + $b)` — это массив, а не строка.
- Ошибки загрузки — `Документы/Paradox Interactive/Hearts of Iron IV/logs/error.log`.

## Инструкция для ChatGPT (и любого следующего помощника)

1. Начинай с этой карты, затем открой документ нужной темы: 1992 — HISTORY_1992.md, 1993 — HISTORY_1993.md, мир — WORLD_EVENTS.md, Залив — GULF_WAR.md, армии — ARMIES_1991.md, технологии — VPK.md и ARSENAL.md, ГКЧП — GKCHP_STAGES.md.
2. Генерируемые файлы не правь руками — правь данные в скрипте и запускай его: технологии США и экспорта — `tools/arsenal/make_arsenal.ps1` (затем `apply_history.ps1`), составы армий — `tools/army/make_armies.ps1`, иконки дивизий — `tools/vpk/make_division_icons.ps1`, чертежи ВПК — `tools/vpk/make_icons.ps1`, флаги — `tools/world/make_flags.ps1`, картинки Залива — `tools/world/make_gulf_art.ps1`. Скрипты с кириллицей сохраняй в UTF-8 **с** BOM (Windows PowerShell 5.1 иначе читает их как ANSI).
3. После любых правок запусти `tools/army/check_armies.ps1`: проверка должна закончиться строкой «OK». Технологии меняются только через `tools/tech/make_techtree.ps1` (данные — `tools/tech/tech_data.ps1`); `tools/arsenal/make_arsenal.ps1` теперь только перерисовывает старые иконки (`-IconsOnly`).
4. Скопируй мод в игру: `robocopy chaos_of_decade "%USERPROFILE%\Documents\Paradox Interactive\Hearts of Iron IV\mod\chaos_of_decade" /MIR` (коды 0–3 — успех). Игру запускает пользователь сам; после запуска смотри `Документы/Paradox Interactive/Hearts of Iron IV/logs/error.log` и папку `crashes`.
5. Что ещё не проверено в игре и требует внимания: появление дивизий через `create_unit` (контингенты республик, иракские войска в Кувейте), выпуск тега `UNM` и ход войны в Заливе, перенос игрока между США и силами ООН (`change_tag_from`), три кнопки вкладок на одном месте. Портрет Шварцкопфа — нарисованная заглушка: заменить фотографией с источником в CREDITS.html (как с портретами 1991–1993).

## 3D-модели на карте

[Пехота СССР и США](models/infantry/README.md) и [Т-80У, M1A1 HA и M1A2](models/armor/README.md) хранятся в models/ в двух уровнях детализации. Автономные просмотрщики находятся в preview/infantry/index.html и preview/armor/index.html.

[Игровые файлы и проверка](tools/map_models/README.md) — сборка через `tools/map_models/make_map_models.ps1 -RebuildSources`. Имена начинаются с `doc91_`. Модели, DDS и анимации лежат в `chaos_of_decade/gfx/models/units/doc91/`, связи с игровыми состояниями — в `gfx/entities/doc91_units.gfx` и `doc91_units.asset`. Привязки шаблонов дивизий задаёт `tools/army/make_armies.ps1`, моделей исследуемых «Абрамсов» — `tools/tech/tech_data.ps1`. После сборки проверьте в новой партии масштаб и анимации на карте.
