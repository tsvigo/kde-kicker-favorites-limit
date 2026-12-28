#!/bin/sh
# KDE-KICKER-02 · пункт 13
# Полный откат пользовательского переопределения Kicker.
# Работает из текстовой консоли (TTY), не требует запущенного Plasma,
# графики и прав суперпользователя: удаляются только файлы в $HOME.
#
# Статус: ПОДГОТОВЛЕНО, НЕ ЗАПУСКАЛОСЬ.

set -u

QML_ROOT="${HOME}/.local/lib/qt6/qml"
MOD="$QML_ROOT/org/kde/plasma/private/kicker"
UNIT_DIR="$HOME/.config/systemd/user/plasma-plasmashell.service.d"
DROPIN="$UNIT_DIR/kicker-override.conf"
STATE="${HOME}/.local/state/kicker-override"
SYS_LIB="/usr/lib/x86_64-linux-gnu/qt6/qml/org/kde/plasma/private/kicker/libkickerplugin.so"

echo "== KDE-KICKER-02: откат переопределения Kicker =="

# 1. Убираем drop-in юнита (снимает Environment и ExecStartPre)
if [ -f "$DROPIN" ]; then
    rm -f "$DROPIN" && echo "[ok] удалён $DROPIN"
else
    echo "[—] drop-in отсутствовал"
fi
rmdir "$UNIT_DIR" 2>/dev/null || true

# 2. Убираем пользовательский модуль
if [ -d "$MOD" ]; then
    bak="$MOD.removed-$(date +%Y%m%d-%H%M%S)"
    mv "$MOD" "$bak" && echo "[ok] модуль переименован в $bak (можно удалить позже)"
else
    # Возможно, уже отключён guard-скриптом
    ls -d "$MOD".disabled-* "$MOD".removed-* 2>/dev/null | head -5 || echo "[—] модуля нет"
fi

# 3. Очищаем пустые родительские каталоги (безопасно: только свои)
rmdir "$QML_ROOT/org/kde/plasma/private" 2>/dev/null || true
rmdir "$QML_ROOT/org/kde/plasma" 2>/dev/null || true
rmdir "$QML_ROOT/org/kde" 2>/dev/null || true
rmdir "$QML_ROOT/org" 2>/dev/null || true

# 4. Показываем состояние системы (для отчёта)
echo
echo "-- состояние системной библиотеки (read-only) --"
sha256sum "$SYS_LIB" 2>/dev/null || echo "файл не найден"
dpkg-query -W -f='plasma-workspace ${Version} (${Status})\n' plasma-workspace 2>/dev/null || true

# 5. Перезагрузка конфигурации systemd --user (если сессия доступна)
if [ -n "${XDG_RUNTIME_DIR:-}" ] && [ -S "${XDG_RUNTIME_DIR}/bus" ]; then
    if command -v systemctl >/dev/null 2>&1; then
        systemctl --user daemon-reload && echo "[ok] daemon-reload выполнен"
        echo "Для вступления в силу (из этого же TTY, при активной сессии пользователя):"
        echo "    systemctl --user restart plasma-plasmashell.service"
        echo "либо просто выйти из сеанса KDE и войти снова."
    fi
else
    echo "[!] Сессия systemd --user недоступна из этого TTY."
    echo "    Перезагрузка конфигурации выполнится автоматически при следующем входе."
    echo "    Ручная команда (после входа): systemctl --user daemon-reload"
fi

if [ -n "${STATE:-}" ] && [ -d "$STATE" ]; then
    printf '%s откат выполнен\n' "$(date '+%F %T')" >> "$STATE/guard.log" 2>/dev/null || true
fi

echo
echo "== Откат завершён. В плазме снова используется системная библиотека. =="