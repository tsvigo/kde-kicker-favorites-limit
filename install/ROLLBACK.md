# Откат исправления Kicker — процедура для текстовой консоли

Дата подготовки: 2026-12-12 (KDE-KICKER-02).
Статус: **подготовлено, не выполнялось.** Установка не производилась.

Эта процедура нужна, если Plasma не запустится или меню избранного
будет вести себя не так, как ожидалось. Она не требует графики,
прав суперпользователя и запущенного рабочего окружения KDE.

## Способ 1 — готовый скрипт

Из текстовой консоли (TTY или любой терминал):

```sh
sh "$HOME/projects/настройка Убунты/kde-kicker/install/rollback.sh"
```

Скрипт удаляет drop-in юнита, переименовывает пользовательский модуль,
показывает контрольную сумму системной библиотеки и перезагружает
конфигурацию `systemd --user`, если сессия доступна.

## Способ 2 — ручные команды (если скрипт недоступен)

```sh
# 1. Снять ограничение «только для plasmashell»
rm -f ~/.config/systemd/user/plasma-plasmashell.service.d/kicker-override.conf
rmdir ~/.config/systemd/user/plasma-plasmashell.service.d 2>/dev/null

# 2. Убрать пользовательский модуль
mv ~/.local/lib/qt6/qml/org/kde/plasma/private/kicker \
   ~/.local/lib/qt6/qml/org/kde/plasma/private/kicker.disabled-$(date +%Y%m%d-%H%M%S)

# 3. Перезагрузить конфигурацию (при активной сессии пользователя)
systemctl --user daemon-reload
systemctl --user restart plasma-plasmashell.service
```

Если `systemctl --user` недоступен из TTY (нет `$XDG_RUNTIME_DIR`),
достаточно выполнить шаги 1–2: изменения применяются при следующем входе
в KDE. Восстановление переменной окружения в юните не требуется —
переменная задавалась только в удалённом drop-in.

## Проверка после отката

```sh
# Должна вернуться исходная контрольная сумма
sha256sum /usr/lib/x86_64-linux-gnu/qt6/qml/org/kde/plasma/private/kicker/libkickerplugin.so
# Ожидается: 552e4e0e88a7e18e882c28ba5d9e03315375e89af8e252024c355f2b2d77c079

# Должно отсутствовать
ls ~/.config/systemd/user/plasma-plasmashell.service.d/kicker-override.conf 2>&1
ls ~/.local/lib/qt6/qml/org/kde/plasma/private/kicker 2>&1

# Версия пакета
dpkg-query -W -f='${Version}\n' plasma-workspace
# Ожидается: 4:6.6.6-0ubuntu0.1
```

## Откат резервной копии избранного

См. `../backup/backup-favorites.sh` и план в `../backup/BACKUP-PLAN.md`.
Восстановление базы избранного выполняется только при фактическом
повреждении данных; само исправление Kicker базу не изменяет.

## Замечания

- Системная библиотека на данном этапе **не изменялась**, поэтому
  откатывать на уровне `/usr` нечего. Если позже потребуется восстановить
  системный файл, исходная копия сохранена в `../backup/libkickerplugin.so.original`
  (контрольная сумма выше), но замена системного файла требует `sudo`
  и отдельного разрешения владельца.
- Действия с `systemctl` может блокировать `command-guard`; в этом случае
  владелец выполняет команды самостоятельно.