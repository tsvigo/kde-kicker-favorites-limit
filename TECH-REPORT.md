# Технический отчёт KDE-KICKER-01

**Дата:** 2026-12-12
**Стадия:** подготовка к исправлению ограничения избранных приложений KDE Plasma 6.6.6.
**Изменения в системе не применялись.** Сборка не запускалась. Коммиты не создавались.

Обозначения достоверности: 🟢 — подтверждено источником или проверяемой командой;
🟡 — правдоподобно, но не подтверждено; 🔴 — предположение; ⬛ — данных недостаточно.

---

## 1. Инструкции проекта и системные скилы

- 🟢 Загружены и применены скилы `projectdocs2` (комплект документации) и `ubuntu-desktop-admin`
  (классы операций: READ ONLY / LOCAL REVERSIBLE / SYSTEM CHANGE / FORBIDDEN).
- 🟢 Комплект документации проекта согласован владельцем 2026-12-11, явное решение о создании
  документации получено ранее. Повторно этот вопрос не задавался (по правилам скила).
- 🟢 Решение 11.12: проектный `AGENTS.md` не нужен — глобальных инструкций достаточно.
- 🟢 Выполнено только разрешённое текущим этапом: чтение, загрузка исходников и их распаковка
  внутри проекта, имитация APT (`apt-get -s`), локальные диагностические пробы в каталоге проекта.
- Не выполнялось: `sudo`, изменение репозиториев и настроек, установка/обновление пакетов,
  применение исправления, сборка, замена системных библиотек, правка базы избранного,
  перезапуск Plasma, запись в `/tmp`, коммиты.

## 2. Состояние Git

- 🟢 Git-корень: `~` (не каталог проекта). Проект: `~/projects/настройка Убунты`.
- 🟢 До работы: 13 изменённых файлов (`README.md`, `STATUS.md`, `docs/00,01,02,04,06`,
  `docs/diagrams/*`) — чужие изменения, **не тронуты и не смешаны** со своими.
- 🟢 Коммиты не создавались (`git log` не менялся; последний — `c95f639`).
- 🟢 Скачанные исходники в Git не попадают: корневой `.gitignore` начинается с `*`
  (белый список), `git status --short` не показывает ни одного `??`;
  `git check-ignore` подтверждает игнорирование `kde-kicker/downloads/*.tar.xz`.
- 🟢 Новые файлы работают только на диске: `kde-kicker/{downloads,src,evidence,keyring,qml-override}`.

## 3. Официальное исправление KDE (проверено по исходному коду)

- 🟢 Задача ошибки: `https://bugs.kde.org/show_bug.cgi?id=506578` — заголовок получен:
  *«Apps are not removed from Favorites database when uninstalled which lowers the amount of
  Favorites that can be saved»*.
- 🟢 Коммит `afc0dc7e2e2503895404b26bd33612d73581dcab` получен с invent.kde.org
  (HTTP 200, 1329 байт, сохранён: `kde-kicker/evidence/kde-commit-afc0dc7e.patch`).
- 🟢 Содержимое коммита (одна строка):

  ```diff
  -        , m_query(LinkedResources | ... | Activity::global() | Limit(100))
  +        , m_query(LinkedResources | ... | Activity::global() | Limit(1000))
  ```

  Файл `applets/kicker/kastatsfavoritesmodel.cpp`, `1 file changed, 1 insertion(+), 1 deletion(-)`.
  Заголовок: *«applets/kicker: raise the favorites query limit from 100 to 1000»*,
  автор Niccolò Venerandi, дата 21.11.2026, `BUG: 506578`, `FIXED-IN: 6.8.5`.

- 🟢 В описании коммита прямо указан механизм: закреплённые за удалёнными приложениями
  записи остаются в базе и занимают лимит 100, поэтому часть избранного пропадает после
  перезапуска.

## 4. Поиск и получение официальных исходников Ubuntu 4:6.6.6-0ubuntu0.1

- 🟢 Установлено: `plasma-workspace 4:6.6.6-0ubuntu0.1`, `plasma-desktop 4:6.6.6-0ubuntu0.1`;
  кандидат APT — `4:6.6.7-0ubuntu0.1` (`resolute-updates/universe`);
  архивы `resolute` (26.04), зеркало `ru.archive.ubuntu.com`.
- 🟢 В пуле архива файлов версии 6.6.6 **нет**: `pool/universe/p/plasma-workspace/`
  содержит 6.6.4 (релиз) и 6.6.7 (updates); 6.6.6 вытеснена и удалена из индексов.
  Сохранён листинг: `kde-kicker/evidence/pool-listing.html`.
- 🟢 Источники найдены в архиве Launchpad (официальное хранилище вытесненных публикаций):
  `https://launchpad.net/ubuntu/+source/plasma-workspace/4:6.6.6-0ubuntu0.1`.
- 🟢 Скачано в `kde-kicker/downloads/` (размеры фактические):

  | Файл | Байт |
  |---|---:|
  | `plasma-workspace_6.6.6-0ubuntu0.1.dsc` | 5 896 |
  | `plasma-workspace_6.6.6-0ubuntu0.1_source.changes` | 1 844 |
  | `plasma-workspace_6.6.6.orig.tar.xz` | 19 353 172 |
  | `plasma-workspace_6.6.6-0ubuntu0.1.debian.tar.xz` | 74 080 |

- 🟡 Ссылка на `source.buildinfo` (22 036 байт) указана в `.changes`, но файл не скачивался —
  для целей задачи не требуется.

## 5. Подлинность и целостность исходников

Цепочка проверки (все шаги выполнены):

1. 🟢 Ключ загрузчика получен у Launchpad API:
   `https://api.launchpad.net/1.0/~rikmills/gpg_keys` → отпечаток
   `0CCBCFACAEBDBB9C2C8F34B622A04BEF9168BAD5`.
2. 🟢 Тот же ключ получен с `keyserver.ubuntu.com` (сервис Ubuntu),
   сохранён: `kde-kicker/evidence/rikmills.asc`; идентичный отпечаток, UID включает
   `rikmills@ubuntu.com` и `rikmills@kde.org`.
3. 🟢 `gpgv` — подпись `.dsc` **действительна**: «Подпись сделана 13 июл 2026 … ключом RSA …
   Действительная подпись пользователя Rik Mills».
   Тот же ключ совпал с записью Launchpad для автора публикации (`Changed-By: Rik Mills`).
4. 🟢 Контрольные суммы скачанных файлов совпали с подписанным `.dsc`:

   | Файл | SHA-256 (факт = значение из `.dsc`) |
   |---|---|
   | `...6.6.6.orig.tar.xz` | `c9ffe4110b59e465ab2d5d431db2185fec6ea109fa39e4f3cac04c9553c28a7b` |
   | `...6.6.6-0ubuntu0.1.debian.tar.xz` | `9d75ea01d4b9bf5e9bb81b8002862e52e87029571880f720c1155153bac8001d` |
   | `...6.6.6-0ubuntu0.1.dsc` | `e4f67a33f3f34c7db92408a61d638c60660496717196d23bd87547f1b67edd06` |

   Протокол: `kde-kicker/evidence/checksums.txt`.

5. 🟢 Проверено идентичным способом и для 6.6.7 (см. раздел 16).
6. ⬛ Ограничение: `.source.changes` приходит с Launchpad **без** detached-подписи
   (`gpgv: не найдено данных формата OpenPGP`), поэтому автономно подпись `.changes`
   проверить нельзя; опорой служит подписанный `.dsc`.
7. ⬛ Ограничение: независимо сверить, что установленный бинарный пакет собран именно из этих
   исходников, не удалось (старые `.deb` 6.6.6 вытеснены из пула, `/var/lib/apt/lists`
   обновлён на 6.6.7). Косвенно: версия пакета, дата файла `libkickerplugin.so` (13 июл 2026
   12:54) и дата публикации `.changes` (13 Jul 2026 10:54 +0100) совпадают 🟡.

## 6. Распаковка исходников

- 🟢 Выполнено внутри проекта: `dpkg-source -x downloads/plasma-workspace_6.6.6-0ubuntu0.1.dsc
  src/plasma-workspace-6.6.6` → код 0.
- 🟢 Итог: `kde-kicker/src/plasma-workspace-6.6.6` — 98 МБ (+ сам `orig.tar.xz` рядом, 19 МБ);
  каталог `kde-kicker/src` всего 116 МБ.
- 🟢 Наложены патчи Ubuntu из `debian/patches/series`:
  `relax-plasma-internal-build-deps.patch`, `kubuntu_fix-kconf-update-crash.patch`.
  Ни один из них не относится к kicker/избранному.
- 🟢 Предупреждение `dpkg-source: skipping absent keyring … debian-keyring.pgp /
  cannot verify inline signature` — ожидаемо: открытый ключ Rik Mills не в системном
  keyring Debian. Подпись проверена отдельно шагом `gpgv` (раздел 5).

## 7. Фактическое ограничение количества избранных

- 🟢 `applets/kicker/kastatsfavoritesmodel.cpp:176` — **`Limit(100)`** в конструкторе
  `KAStatsFavoritesModel::Private`, из которого собирается запрос `m_query`
  (`LinkedResources | Agent{AGENT_APPLICATIONS, AGENT_DOCUMENTS} | Type::any() |
  Activity::current() | Activity::global() | Limit(100)`). Это ровно та строка, которую
  меняет официальный фикс.
- 🟢 Второй `Limit(100)` — строка **782**, функция
  `KAStatsFavoritesModel::linkedActivitiesFor()`: запрос к одному URL
  (`Activity::any() | Url(url)`). Апстрим-фикс её **не** меняет.
- 🟢 Больше `Limit(100)` в дереве исходников нет. Весь модуль kicker содержит ровно шесть
  вызовов `Limit(int)`: `100`, `100`, `30`, `15`, `15` (`recentusagemodel.cpp`) и `5`
  (`actionlist.cpp:244`).
- 🟡 Наблюдаемое «119 записей в базе, отображается 96» согласуется с лимитом 100
  (обрыв на сотом результате), но численно не проверялось: доступ к базе избранного на
  этом этапе запрещён.

## 8. CMakeLists.txt и зависимости компонента Kicker

- 🟢 `applets/CMakeLists.txt` содержит безусловное `add_subdirectory(kicker)`.
- 🟢 `applets/kicker/CMakeLists.txt`:
  - цель — **`kickerplugin`** (`ecm_add_qml_module`, URI `org.kde.plasma.private.kicker`,
    версия 0.1, `GENERATE_PLUGIN_SOURCE`);
  - в `kickerplugin_SRCS` 29 исходников, среди них `kastatsfavoritesmodel.cpp`;
  - линкуется: `Qt::Core`, `Qt::Qml`, `Qt::Quick`, `Plasma::Activities`,
    `Plasma::ActivitiesStats`, `KF6::ConfigCore`, `KF6::CoreAddons`, `KF6::I18n`,
    `KF6::IconThemes`, `KF6::ItemModels`, `KF6::KIOCore`, `KF6::KIOWidgets`,
    `KF6::KIOFileWidgets`, `KF6::Notifications`, `Plasma::PlasmaQuick`, `KF6::Runner`,
    `KF6::Service`, `KF6::WindowSystem`, `Wayland::Client`, `PW::KWorkspace`;
    условно `AppStreamQt`, `ICU::i18n/uc`;
  - дополнительная генерация: wayland-протокол `plasma-shell.xml`, два DBus-интерфейса
    (`krunner/dbus/org.kde.krunner.App.xml`, `ksmserver/org.kde.KSMServerInterface.xml`),
    лог-категория `ecm_qt_declare_logging_category` (файл `debug.h`).
- 🟢 Корневой `CMakeLists.txt`: 25 вызовов `find_package(… REQUIRED)` (ECM, Qt6, QCoro6, KF6,
  Plasma, PlasmaQuick, KWayland, PlasmaActivities, PlasmaActivitiesStats, KScreen,
  LayerShellQt, KWinDBusInterface, ScreenSaverDBusInterface, PlasmaWaylandProtocols,
  Wayland, UDev, KNightTime и др.) плюс `configure_file` для четырёх заголовков
  (`config-workspace.h`, `config-X11.h`, `config-appstream.h`, `config-KDECI_BUILD.h`).
- 🟢 `kastatsfavoritesmodel.cpp` включает сгенерированные `config-KDECI_BUILD.h` и `debug.h`,
  а также заголовки `PlasmaActivities/Stats/*` и `KConfig/KI18n/KIO` — то есть требует
  dev-пакетов KF6 и libplasmaactivitiesstats.

## 9. Возможность сборки только необходимого компонента

- 🟢 Собрать можно только цель: после настройки дерева — `ninja <builddir> kickerplugin`
  (цель одна, лишние подпроекты не компилируются).
- 🟢 Но **настроить (configure) придётся всё дерево**: 25 обязательных `find_package` и
  безусловный `add_subdirectory(kicker)` отключить нельзя. Значит, все недостающие
  Build-Depends нужны и для «точечной» сборки.
- 🟢 Полностью независимая сборка одного файла невозможна: нужны сгенерированные ECM-ом
  `debug.h` и `config-KDECI_BUILD.h`, генерация DBus/wayland, и линковка всех объектов
  модуля в один `.so`.
- 🟢 Патч Ubuntu `relax-plasma-internal-build-deps.patch` снижает `PROJECT_DEP_VERSION`
  с `6.6.6` до `6.6.4` — Ubuntu намеренно допускает сборку против уже установленных
  (в т.ч. 6.6.7) библиотек Plasma, что снимает часть ограничений версий.

## 10. В какой библиотеке фактически находится KAStatsFavoritesModel

Четыре независимых подтверждения:

1. 🟢 Исходник входит в `kickerplugin_SRCS`, а цель `kickerplugin` устанавливается как
   `…/qt6/qml/org/kde/plasma/private/kicker/libkickerplugin.so`.
2. 🟢 `dpkg -S` → `plasma-workspace: /usr/lib/x86_64-linux-gnu/qt6/qml/org/kde/plasma/private/kicker/libkickerplugin.so`.
3. 🟢 `strings` установленной библиотеки: 9 вхождений `kastatsfavoritesmodel`, включая
   манглинг `N11QQmlPrivate11QQmlElementI21KAStatsFavoritesModelEE`,
   `QQmlListProperty<KAStatsFavoritesModel>`, тексты
   `KAStatsFavoritesModel::favorites returns nothing …`.
4. 🟢 Рантайм: в `/proc/7216/maps` (plasmashell, PID 7216) загружено 5 сегментов
   `/usr/lib/…/kicker/libkickerplugin.so`.

- 🟢 `nm -D` не показывает символов класса: файл `stripped`, класс внутренний для плагина
  (`file`: `ELF 64-bit LSB shared object … stripped`, 711 080 байт,
  SHA-256 `552e4e0e88a7e18e882c28ba5d9e03315375e89af8e252024c355f2b2d77c079`).

## 11. Отсутствующие зависимости сборки

- 🟢 `dpkg-checkbuilddeps` по `debian/control`: не хватает **61** пакета из 105
  Build-Depends (полный список: `kde-kicker/evidence/missing-builddeps-names.txt`).
- 🟢 Дополнительно не установлен `ninja-build` (dh использует ninja по умолчанию).
- 🟢 Уже установлены: `cmake 4.2.3`, `gcc/g++ 13.2.0`, `debhelper 13.31`,
  `extra-cmake-modules 6.24.0`, `pkgconf 1.8.1`, `qt6-base-dev`, `qt6-declarative-dev`.

## 12. Объём загрузки и установки зависимостей (имитация APT)

- 🟢 Команда: `apt-get -s install <61 пакет> ninja-build`
  (полный лог: `kde-kicker/evidence/apt-sim-full.log`, 695 строк).
- 🟢 Итог APT: **«Обновлено 108 пакетов, установлено 127 новых пакетов, для удаления
  отмечено 5 пакетов, и 3056 пакетов не обновлено»** (всего в транзакции 235 пакетов).
- 🟢 Объёмы посчитаны по кэшу APT (`apt-cache show`, файл Size/Installed-Size);
  протокол: `kde-kicker/evidence/apt-sizes.txt`, разбивка: `apt-sim-packages.txt`:

  | Показатель | Значение |
  |---|---:|
  | Файлов для загрузки | **48,5 МБ** (50 900 684 байт, 235 пакетов) |
  | из них новых пакетов (127) | 13,1 МБ |
  | из них обновлений (108) | 35,5 МБ |
  | Размер после установки (сумма Installed-Size) | **198,4 МБ** (203 187 КБ) |

- 🟢 Существенные побочные обновления (это не «только dev-пакеты»):
  - `systemd` **255.4 → 259.9** (и вся его группа: `libsystemd-shared`, `systemd-resolved`,
    `libpam-systemd`, `systemd-dev` …) — побочный эффект `systemd-dev`/`libsystemd-dev`;
  - `network-manager` 1.46 → 1.54, `pipewire` 1.0.5 → 1.6.2, `wireplumber`, `ppp`, `netplan`;
  - `kwin-common/kwin-wayland/libkwin6`, `libplasma7`, `libplasmaquick7`,
    `plasma-desktoptheme` **6.6.6 → 6.6.7**;
  - библиотеки `libxcb-*` 1.15 → 1.17, `libgnutls`, `libcurl`, `libasound2`.
  При этом сам `plasma-workspace` в транзакцию **не** попадает (остаётся 6.6.6) —
  то есть возникнет рассинхрон версий Plasma 🟡.
- 🟢 Удаляемые (5): `libcanberra0t64` (заменяется на `libcanberra0`; в списке обратных
  зависимостей `plasma-workspace`, `plasma-desktop`, `kwin-x11`, `plasma-session-x11`),
  `libcurl4-openssl-dev` (заменяется на `libcurl4-gnutls-dev`; зависит `libgdal-dev`,
  `libnetcdf-dev`), а также `libgz-launch7-dev`, `libgz-sim8-dev`, `libgz-fuel-tools9-dev`
  (пакеты из `noble`).
- 🟢 Ограничения метода (сообщены самим APT): «Производится только имитация работы …
  блокировка не используется, поэтому нет полного соответствия с текущей реальной
  ситуацией». Цифры объёма — расчёт по метаданным, реальная загрузка не выполнялась.

## 13. Установка исправленного компонента только для текущего пользователя

Проверен ключевой механизм — приоритет пользовательского QML-каталога.

- 🟢 Из `libQt6Qml.so.6` извлечены имена переменных окружения: `QML2_IMPORT_PATH`,
  `QML_IMPORT_PATH`.
- 🟢 Эксперимент (каталоги `kde-kicker/qml-override`, тесты `kde-kicker/evidence/qmltest`,
  инструмент `/usr/lib/qt6/bin/qmltestrunner`, Qt 6.10.2, `QT_QPA_PLATFORM=offscreen`):

  | Условие | Результат |
  |---|---|
  | без переменной | модуль `org.example.testmod` не найден; у `org.kde.plasma.private.kicker` виден `RootModel` (системный модуль) |
  | `QML2_IMPORT_PATH=<каталог проекта>` | `TESTMOD=IMPORTED`, `KICKER_FAKE_TYPE=OVERRIDE_VISIBLE`, **`KICKER_ROOTMODEL=SYSTEM_ABSENT`** |
  | `QML_IMPORT_PATH=<каталог проекта>` | тот же результат |

  Вывод: пользовательский каталог **переопределяет** системный
  `/usr/lib/x86_64-linux-gnu/qt6/qml` для URI `org.kde.plasma.private.kicker`.

- 🟢 Значит, установка «только для пользователя» технически возможна: положить свой
  каталог `…/qt6/qml/org/kde/plasma/private/kicker/` (в нём `qmldir`, `kickerplugin.qmltypes`,
  `libkickerplugin.so`) и выставить переменную.
- 🟡 Препятствие 1: собственного `libkickerplugin.so` пока нет — для него нужна сборка
  (раздел 9–12) либо точечная правка копии установленной библиотеки (раздел «Риски»).
- 🟡 Препятствие 2: `plasmashell` (PID 7216) работает под `systemd --user`; его окружение
  сейчас содержит только `QT_*`, `KDE_*` — переменной QML-пути нет. Потребуется
  `systemctl --user set-environment` либо `~/.config/environment.d` **и перезапуск
  plasmashell** — на этом этапе запрещён, часть действий выполняет владелец
  (см. также `command-guard`).
- ⬛ Не проверено: поведение внутри самого plasmashell (у KDE собственный движок и порядок
  добавления путей; в `qmldir` присутствует строка `prefer :/qt/qml/org/kde/plasma/private/kicker/`).
  Перед применением нужна отдельная проверка в живой сессии.

## 14. Резервное копирование и полный откат

- 🟢 Создан манифест до каких-либо изменений: `kde-kicker/evidence/backup-manifest.txt`:
  - SHA-256 изучаемой библиотеки:
    `552e4e0e88a7e18e882c28ba5d9e03315375e89af8e252024c355f2b2d77c079`;
  - версии пакетов: `plasma-workspace 4:6.6.6-0ubuntu0.1`, `plasma-desktop 4:6.6.6-0ubuntu0.1`,
    `libplasma7 6.6.6-0ubuntu0.1`, `kwin-common/kwin-wayland 4:6.6.6-0ubuntu0.1`,
    `kwin-x11 4:6.6.4-0ubuntu1`;
  - `apt-mark showhold` — пусто (пакетов в hold нет);
  - снимок всех установленных пакетов: `evidence/dpkg-selection-before.txt` (5 276 строк).
- 🟢 Ничего из этого не менялось: файл библиотеки не трогался, пакеты не трогались.

Рекомендуемый порядок отката (план на следующую стадию, сейчас не выполняется):

| Способ установки | Откат |
|---|---|
| Пользовательский QML-каталог | удалить каталог `…/qt6/qml/org/kde/plasma/private/kicker` и убрать `QML2_IMPORT_PATH` → перезапуск; системные файлы не затронуты вообще |
| Замена системного файла (копия) | `sudo cp` сохранённой копии обратно; сверить SHA-256 с манифестом |
| Установка пересобранного `.deb` | `sudo apt install --reinstall plasma-workspace=<оригинальная версия>` (см. риск: версия вытеснена из пула — поэтому обязательно сохранять исходный `.so`) |

## 15. Учёт будущих обновлений системных пакетов

- 🟢 Обновление до `6.6.7` проблему **не** решает: фикса в 6.6.7 нет (раздел 16), а ветка
  Plasma 6.6 его и не получит — `FIXED-IN: 6.8.5`.
- 🟡 Если ставить пересобранный `.deb` с той же версией `4:6.6.6-0ubuntu0.1`, apt при
  переходе на 6.6.7 заменит пакет и правка исчезнет; вариант с увеличением версии
  (например `4:6.6.6-0ubuntu0.1+kicker1`, что меньше `4:6.6.7-…`) удержит пакет до
  следующего перехода, но также будет вытеснен обновлением.
- 🟡 Пользовательский QML-каталог обновления пакетов не трогают — правка переживает
  `apt upgrade`; её нужно будет снять самому, когда Ubuntu поставит фикс штатно.
- ⬛ Не оценено: как часто в `resolute-updates` выходят новые `plasma-workspace`
  (нужна история публикаций за период после 13.07.2026).

## 16. Содержит ли доступная версия Ubuntu 6.6.7 аналогичное исправление

- 🟢 Скачаны и проверены `plasma-workspace_6.6.7-0ubuntu0.1.dsc`,
  `plasma-workspace_6.6.7.orig.tar.xz` (19 353 412 байт), `…debian.tar.xz`.
- 🟢 Подпись `.dsc` действительна (тот же ключ), SHA-256 совпал со значениями из
  подписанного `.dsc`.
- 🟢 В `applets/kicker/kastatsfavoritesmodel.cpp` версии 6.6.7:
  - строка 176 — **по-прежнему `Limit(100)`**;
  - строка 782 — `Limit(100)`.
- 🟢 `debian/patches/series` 6.6.7: те же два патча (`relax-…`, `kubuntu_fix-kconf-update…`),
  поиск по `kicker|favorites|Limit(100` в `debian/patches/` — совпадений нет;
  `debian/changelog` (6.6.7) упоминает только «New upstream bugfix release (6.6.7)»,
  `Update relax-…`, `Add missing qt6-location runtime dependencies`.
- **Вывод: 🟢 обновление `4:6.6.6-0ubuntu0.1 → 4:6.6.7-0ubuntu0.1` ограничение не убирает.**

---

## Оценка сложности

| Работа | Сложность | Основание |
|---|---|---|
| Найти и проверить исходники, найти лимит | выполнена | разделы 3–7 |
| Собрать `kickerplugin` | **высокая** | 61 недостающий Build-Depends, configure всего дерева, 25 обязательных `find_package` |
| Развернуть собранную библиотеку для пользователя | средняя | механизм доказан, но нужен перезапуск plasmashell (действия владельца) |
| Обеспечить откат | низкая | манифест готов, файлы не менялись |
| Ожидание штатного фикса | низкая, но бесконечная | 6.6.7 без фикса, `FIXED-IN 6.8.5` |

## Риски

| # | Риск | Уровень | Основание / снижение |
|---|---|---|---|
| 1 | Установка build-dep тянет **обновление systemd 255→259** и ещё 107 пакетов, плюс 5 удалений | высокий | доказано имитацией (раздел 12). Снижение: не ставить в систему |
| 2 | Рассинхрон Plasma (kwin/libplasma 6.6.7 при plasma-workspace 6.6.6) | средний | то же следствие п. 1; в Ubuntu это заложено патчем relax |
| 3 | Побочный пакет `libcanberra0t64 → libcanberra0` затрагивает `plasma-workspace`, `plasma-desktop`, `kwin-x11` | средний | имитация показала замену, а не удаление зависимостей; требует проверки `apt-get -s` ещё раз перед установкой |
| 4 | Пользовательское переопределение не сработает внутри plasmashell | средний 🟡 | доказано только на штатном Qt-движке; проверить в сессии до отказа от системного файла |
| 5 | Патч копии установленной `.so` вручную (два байт-участка) | средний/высокий | участки найдены точно (см. ниже), но это вмешательство в бинарник без апстрим-поддержки; делать только после согласия владельца |
| 6 | Пересборка против 6.6.7-заголовков при запуске 6.6.6-библиотек | низкий/средний 🟡 | SONAME одинаковы, риск двоичной несовместимости мал, но требует проверки `ldd`/запуска |
| 7 | Правка будет «съедена» обновлением пакета | средний | раздел 15 |

### Дополнительно: результат разбора установленной библиотеки (для варианта с патчем)

- 🟢 В `libkickerplugin.so` найдено **6 вызовов** `KActivities::Stats::Terms::Limit::Limit(int)` —
  ровно по числу `Limit(...)` в исходниках. Значения: `0x64` (100) дважды, `0x1e` (30),
  `0xf` (15) дважды, и один вызов со значением 5 (по исключению — `actionlist.cpp:244`).
- 🟢 Участок `0x5fecc` — это лимит из **строки 176** (место фикса): рядом идут
  `Activity::global()`, `Activity::current()`, `Type::any()`, `Query::Query(Select)`,
  `Query::addAgents`, `Query::addTypes`.
- 🟢 Участок `0x553bf` — лимит из **строки 782**: рядом `Terms::Url::Url(QString)` и
  `Activity::any()`. Апстрим его не меняет.
- 🟢 Ещё один байт-паттерн `be 64 00 00 00` на `0x48be5` — это интервал `QTimer::setInterval(100 мс)`,
  менять его **нельзя**.
- 🟢 Оба целевых участка — инструкция `mov $0x64,%esi` длиной 5 байт; замена на 1000
  (`be e8 03 00 00`) **не меняет длину инструкции**. Для `.text` файла offsets = vaddr
  (сегмент LOAD: offset `0x29000` ↔ vaddr `0x29000`).
- Это делает ручной бинарный патч технически возможным, но он остаётся неофициальным
  вмешательством и **на этой стадии не выполнялся**.

## Рекомендуемый способ сборки

**Рекомендуется (Вариант А): локальная сборка без изменений системы.**

1. Скачать нужные `.deb` в каталог проекта (`apt-get download` — загрузка без установки) и
   распаковать `dpkg-deb -x` в локальный sysroot, например `kde-kicker/sysroot/usr`.
2. Настроить CMake с `CMAKE_PREFIX_PATH=<sysroot>/usr` и `PKG_CONFIG_SYSROOT_DIR=<sysroot>`
   (файлы `*Config.cmake` KF6/Qt6 используют относительные `_IMPORT_PREFIX`, поэтому
   распаковка в префикс работает).
3. Собрать **только цель `kickerplugin`** (`ninja … kickerplugin`).
4. Положить `qmldir` + `libkickerplugin.so` в пользовательский каталог
   `~/.local/…/qt6/qml/org/kde/plasma/private/kicker/` и выставить `QML2_IMPORT_PATH`.
5. Откат = удалить каталог и переменную; системные пакеты не меняются.

Плюсы: нет `sudo`, нет обновления systemd, объём ~48,5 МБ загрузки из плана п.12 (можно
меньше — только dev-пакеты), полностью обратимо, правка переживает `apt upgrade`.
Минусы: не проверено на практике 🟡 (основной риск — абсолютные пути в `pkg-config`/CMake;
снижается пошаговой проверкой configure).

**Запасной (Вариант В): точечный бинарный патч копии установленной библиотеки.**
Без компиляции и без build-dep: скопировать `libkickerplugin.so`, заменить ровно 5 байт по
смещению `0x5fecc` (`be 64 00 00 00` → `be e8 03 00 00`), положить в тот же пользовательский
каталог. Минимальный объём работы и нулевой риск для системы; минусы — нет апстрим-поддержки,
требует двойной проверки (дизассемблирование до/после) и отдельного разрешения владельца.

**Не рекомендуется без отдельного согласия (Вариант Б): системная установка build-dep
и установка пересобранного `.deb`.** Он единственный «честный» с точки зрения dpkg, но по
имитации тянет обновление systemd и ещё 107 пакетов, 5 удалений и рассинхрон версий Plasma
(раздел 12, риски 1–3).

**Бездействие (Вариант Г):** ждать фикс от Ubuntu/KDE — не сработает в ветке 6.6
(`FIXED-IN: 6.8.5`, в 6.6.7 фикса нет).

## Что не проверено

- ⬛ Работа пользовательского переопределения внутри plasmashell.
- ⬛ Фактический запуск configure/сборки (запрещён текущей стадией).
- ⬛ Реальные цифры загрузки (расчёт по метаданным APT, не фактический трафик).
- ⬛ Соответствие установленного бинарного пакета именно этим исходникам (нет старых
  индексов/`.deb`).
- ⬛ Содержимое базы избранного и точная причина расхождения 119/96 (доступ запрещён).

## Соблюдение ограничений текущего этапа

Проверено по факту выполненного: `sudo` не вызывался; репозитории APT не изменялись
(`/etc/apt/*` не трогались, `deb-src` не подключались); пакеты не устанавливались и не
обновлялись (только `apt-get -s`); сборка не запускалась; системные библиотеки не
заменялись; база избранного и настройки Plasma не менялись; Plasma не перезапускался
(процесс 7216 не трогался, читался только `/proc/7216/maps`); `/tmp` не использовался;
исходники лежат внутри проекта; в Git ничего не добавлялось и не коммитилось.

## Следующий шаг

Отчёт передаётся на независимую приёмку. Работа остановлена до вердикта приёмщика.
После приёмки потребуется решение владельца о выборе варианта (А, В или Б) и отдельное
разрешение на каждое действие, выходящее за пределы чтения.