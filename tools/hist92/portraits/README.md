# Фотографии лидеров для сценария 1992 года

Для игрового портрета начните с [отобранных крупных планов](selected/README.md).

Исходники для обработки в стиле Chaos of Decade. Имена персонажей сверены с `doc192_leaders.txt`. Снимки сохранены в том виде, в каком опубликованы по ссылкам. Поздние фотографии отмечены датами. Для Военного совета есть два отдельных исходника для коллективного портрета.

| Файл | Персонаж | Дата и подсказка для кадрирования | Автор / архив | Лицензия |
| --- | --- | --- | --- | --- |
| [`nabiyev.jpg`](nabiyev.jpg) | `DOC192_nabiyev` | 21.12.1991, Алма-Ата, готовый крупный план | Egemen Kazakhstan / EgemenMedia · [источник](https://commons.wikimedia.org/wiki/File:Rahmon_Nabiyev_1991-1992_%28cropped%29.jpg) | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) |
| [`shevardnadze.jpg`](shevardnadze.jpg) | `DOC192_shevardnadze` | 01.06.1990, Шеварднадзе в центре кадра | Susan Biddle / Национальный архив США · [источник](https://commons.wikimedia.org/wiki/File:Baker-Shevardnadze-Translator-White-House-Cabinet-Room-June-1990.jpg) | Public domain (США) |
| [`shevardnadze-1997.jpg`](shevardnadze-1997.jpg) | `DOC192_shevardnadze` | 17.07.1997, отдельный портрет, удобный для обработки | Robert D. Ward / Министерство обороны США · [источник](https://commons.wikimedia.org/wiki/File:Eduard_Shevardnadze_%28July_17%2C_1997%29.jpg) | Public domain (США) |
| [`elchibey.jpg`](elchibey.jpg) | `DOC192_elchibey` | Май 2000, Эльчибей в заднем ряду, в центре, в красном галстуке | Voice of America · [источник](https://commons.wikimedia.org/wiki/File:El%C3%A7ib%C9%99y_2000-ci_ild%C9%99_Amerikan%C4%B1n_S%C9%99sind%C9%99.jpg) | Public domain (США) |
| [`meri.jpg`](meri.jpg) | `DOC192_meri` | 1992, фото из предвыборного плаката, готовый крупный план | Фотограф неизвестен / Saaremaa Muuseum · [источник](https://commons.wikimedia.org/wiki/File:Lennart_Meri_for_president_1992_%28SM_10020_33Ard_pisipilt%29_%28cropped%29.jpg) | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) |
| [`rahmonov.jpg`](rahmonov.jpg) | `DOC192_rahmonov` | 1999, Рахмонов справа, в профиль | ArdaShambiev · [источник](https://commons.wikimedia.org/wiki/File:%D0%94%D0%BE%D0%B4%D1%85%D1%83%D0%B4%D0%BE%D0%B5%D0%B2%D0%B0_%D0%91.%D0%94_%D0%B8_%D0%AD%D0%BC%D0%BE%D0%BC%D0%B0%D0%BB%D0%B8_%D0%A0%D0%B0%D1%85%D0%BC%D0%BE%D0%BD.jpg) | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) |
| [`rahmonov-2000.jpg`](rahmonov-2000.jpg) | `DOC192_rahmonov` | 24.05.2000, отдельный кадрированный снимок | Пресс-служба президента Российской Федерации / Kremlin.ru · [источник](https://commons.wikimedia.org/wiki/File:Emomali_Rahmon_24_May_2000_%28cropped%29.jpg) | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| [`brazauskas.jpg`](brazauskas.jpg) | `DOC192_brazauskas` | 27.01.1994, Бразаускас справа, Жак Делор слева | Christian Lambiotte / European Commission · [источник](https://commons.wikimedia.org/wiki/File:Visit_of_Algirdas_Brazauskas%2C_President_of_Lithuania%2C_to_the_EC_%28P-000127_01-33A%29.jpg) | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| [`council-kitovani.jpg`](council-kitovani.jpg) | `DOC192_georgia_council` | Тенгиз Китовани в Ркони; в описании 1991, в ранней записи 1997 | AlexandreIV · [источник](https://commons.wikimedia.org/wiki/File:Tengiz_Kitovani_in_Rkoni.jpg) | [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/) |
| [`council-ioseliani.png`](council-ioseliani.png) | `DOC192_georgia_council` | Джаба Иоселиани, кадр из видео; дата съёмки не указана | alexsandre (кредит на странице файла) · [источник](https://commons.wikimedia.org/wiki/File:Jaba_Ioseliani.png) | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |

При добавлении готовых портретов в мод перенесите атрибуцию в титры. Для производных от CC BY-SA сохраните совместимую лицензию и укажите кадрирование или обработку.

## Обновление 1991–1993 годов

В [leaders/](leaders/) лежат 16 исходников, включая кадр выступления Паэниу в Европарламенте 17 октября 1995 года (04:05). [Список авторов и лицензий](../../../CREDITS.html#leaders91) и [обзор игровых портретов](../../../preview/leaders_1991_1993.png).

Из корневой папки выполните `./tools/hist92/make_portraits.ps1 -Preview "$PWD/preview/leaders_1991_1993.png"`. Кадрирование задано в `$Crops`. Последнее необязательное значение регулирует гамму.

Полноразмерные оригиналы трёх архивных фотографий в репозиторий не включены. Без них скрипт сохраняет уже готовые игровые DDS. Если есть права на исходники, их можно положить в `leaders/` под именами `mammadov.jpg` (150 × 180), `iskandarov.jpg` (1000 × 666) и `elchibey.jpg` (980 × 1319 — область кадрирования из 1008 × 1320). Для другого размера измените координаты.

## Архивные источники

У фотографий ниже условия повторной публикации не подтверждены.

- **Абульфаз Эльчибей** — [Democracy Web](https://www.democracyweb.org/study-guide/free-elections/azerbaijan), чёрно-белый портрет. Файл в верхней таблице относится к более позднему групповому снимку.

- **Ягуб Мамедов** (`DOC192_mammadov`), Ягуб Джавад оглы Мамедов, 1941 г. р. [Биография в Национальной академии наук Азербайджана](https://science.gov.az/az/forms/chlenyikorrespondentyi/130), [портрет на с. 113 календаря Национальной библиотеки Азербайджана](https://anl.az/down/teqvim2016.pdf#page=113).
- **Акбаршо Искандаров** (`DOC192_iskandarov`). [Фото в интервью Радио Озоди](https://www.ozodi.org/a/interview-with-akbarshoh-iskandarov/31387887.html), [публикация с фото](https://sputnik.tj/20150904/1016668784.html).
