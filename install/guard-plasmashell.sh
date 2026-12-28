#!/bin/sh
# KDE-KICKER-02 · пункт 12
# Автоматическое отключение пользовательского переопределения Kicker,
# если изменилась версия системного пакета plasma-workspace или
# контрольная сумма штатной библиотеки libkickerplugin.so.
#
# Запускается как ExecStartPre юнита plasma-plasmashell.service,
# то есть проверка выполняется при каждом старте plasmashell
# и затрагивает только этот процесс.
#
# Правило безопасности: скрипт ВСЕГДА завершается с кодом 0,
# чтобы не помешать запуску plasmashell при любых отказах.

set -u

SYS_LIB="/usr/lib/x86_64-linux-gnu/qt6/qml/org/kde/plasma/private/kicker/libkickerplugin.so"
# Версия и контрольная сумма обновлены 2026-12-20 (KDE-KICKER-04, Plasma 6.6.7).
# При любом будущем изменении пакета или файла проверка не пройдёт и
# переопределение будет отключено автоматически (см. ветку ниже).
EXPECTED_PKG="4:6.6.7-0ubuntu0.1"
EXPECTED_SHA="60cb890e588b6d039ddca1ea8f8419196774c0151b3f8931c8069d6bb321e69c"

QML_ROOT="${HOME}/.local/lib/qt6/qml"
MOD="$QML_ROOT/org/kde/plasma/private/kicker"
STATE="${HOME}/.local/state/kicker-override"
LOG="$STATE/guard.log"

mkdir -p "$STATE" 2>/dev/null || true

say() { printf '%s %s\n' "$(date '+%F %T')" "$*" >> "$LOG" 2>/dev/null || true; }

# Нет переопределения — проверять нечего.
if [ ! -d "$MOD" ]; then
    say "нет переопределения — без действий"
    exit 0
fi

pkg=$(dpkg-query -W -f='${Version}' plasma-workspace 2>/dev/null || echo "нет-пакета")
sha=$(sha256sum "$SYS_LIB" 2>/dev/null | cut -d' ' -f1)
sha=${sha:-"нет-файла"}

if [ "$pkg" = "$EXPECTED_PKG" ] && [ "$sha" = "$EXPECTED_SHA" ]; then
    say "система неизменна (pkg=$pkg) — переопределение активно"
    exit 0
fi

# Система изменилась: убираем переопределение в сторону.
bak="$MOD.disabled-$(date +%Y%m%d-%H%M%S)"
if mv "$MOD" "$bak" 2>/dev/null; then
    say "ОТКЛЮЧЕНО: пакет=$pkg sha=$sha -> $bak"
else
    say "ПРЕДУПРЕЖДЕНИЕ: не удалось переименовать $MOD (пакет=$pkg sha=$sha)"
fi
# Даже если переименование не удалось, код возврата 0:
# plasmashell должен запуститься (системный модуль используется по умолчанию).
exit 0