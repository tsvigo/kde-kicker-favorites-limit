#!/bin/sh
# KDE-KICKER-02 · пункт 11
# Установка исправленного модуля Kicker ТОЛЬКО для пользователя v
# и ТОЛЬКО на процесс plasmashell.
#
# Статус: ПОДГОТОВЛЕНО, НЕ ЗАПУСКАЛОСЬ.
# Запуск требует отдельного разрешения владельца (действия: запись в $HOME
# и правка юнита systemd --user, перезапуск plasmashell).

set -eu

# --- Параметры (значения зафиксированы по результатам KDE-KICKER-01/02) ---
SYS_LIB="/usr/lib/x86_64-linux-gnu/qt6/qml/org/kde/plasma/private/kicker/libkickerplugin.so"
# Версия и контрольные суммы обновлены 2026-12-20 (KDE-KICKER-04, Plasma 6.6.7)
EXPECTED_PKG="4:6.6.7-0ubuntu0.1"
EXPECTED_SHA="60cb890e588b6d039ddca1ea8f8419196774c0151b3f8931c8069d6bb321e69c"
PATCHED_SHA="5d7496167b00058130c3e397f0ee9c501cdc22c77458308215f45897de8dd572"

# Откуда брать исправленный модуль (готовая копия из этой задачи)
SRC_DIR="$(CDPATH= cd -- "$(dirname -- "$0")/../isolate-67/qml/org/kde/plasma/private/kicker" && pwd)"

# Куда ставить: корень пользовательских QML-путей
QML_ROOT="$HOME/.local/lib/qt6/qml"
DST_DIR="$QML_ROOT/org/kde/plasma/private/kicker"

# Юнит, к которому применяем ограничение (только plasmashell)
UNIT_DIR="$HOME/.config/systemd/user/plasma-plasmashell.service.d"
DROPIN="$UNIT_DIR/kicker-override.conf"

STATE_DIR="$HOME/.local/state/kicker-override"
LOG="$STATE_DIR/install.log"

log() { printf '%s %s\n' "$(date '+%F %T')" "$*" >> "$LOG" 2>/dev/null || true; }

echo "== KDE-KICKER-02: установка пользовательского переопределения Kicker =="

# 1. Проверка, что система не менялась с момента подготовки
pkg=$(dpkg-query -W -f='${Version}' plasma-workspace 2>/dev/null || echo "нет")
sha=$(sha256sum "$SYS_LIB" | cut -d' ' -f1)

if [ "$pkg" != "$EXPECTED_PKG" ] || [ "$sha" != "$EXPECTED_SHA" ]; then
    echo "ОТКАЗ: система изменилась."
    echo "  версия пакета : $pkg (ожидалась $EXPECTED_PKG)"
    echo "  SHA-256 .so   : $sha"
    echo "  (ожидалась    : $EXPECTED_SHA)"
    echo "Ничего не установлено. Пересоберите копию по новым исходным данным."
    log "REFUSED pkg=$pkg sha=$sha"
    exit 1
fi
echo "[ok] система неизменна: $pkg, SHA-256 совпадает"

# 2. Проверка самой исправленной копии
patched_sha=$(sha256sum "$SRC_DIR/libkickerplugin.so" | cut -d' ' -f1)
if [ "$patched_sha" != "$PATCHED_SHA" ]; then
    echo "ОТКАЗ: исправленная копия повреждена: $patched_sha"
    log "REFUSED patched=$patched_sha"
    exit 1
fi
echo "[ok] исправленная копия цела: $patched_sha"

# 3. Копирование модуля (только каталог пользователя)
mkdir -p "$DST_DIR"
for f in libkickerplugin.so qmldir kickerplugin.qmltypes kde-qmlmodule.version; do
    cp -f "$SRC_DIR/$f" "$DST_DIR/$f"
done
chmod u+w "$DST_DIR"/*.so "$DST_DIR"/qmldir "$DST_DIR"/kickerplugin.qmltypes 2>/dev/null || true
echo "[ok] модуль установлен в $DST_DIR"

# 4. Ограничение действием plasmashell (drop-in юнита systemd --user)
mkdir -p "$UNIT_DIR"
cat > "$DROPIN" <<EOF
# KDE-KICKER-02: переопределение модуля Kicker только для plasmashell.
# Автоотключение при смене версии пакета или SHA-256 штатной библиотеки.
[Service]
Environment=QML2_IMPORT_PATH=$QML_ROOT
ExecStartPre=$HOME/.local/libexec/kicker-override/guard.sh
EOF
echo "[ok] drop-in записан: $DROPIN"

# 5. Скрипт автоотключения рядом с юнитом (пункт 12)
mkdir -p "$HOME/.local/libexec/kicker-override"
cp -f "$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)/guard-plasmashell.sh" \
      "$HOME/.local/libexec/kicker-override/guard.sh"
chmod 755 "$HOME/.local/libexec/kicker-override/guard.sh"
echo "[ok] guard установлен: $HOME/.local/libexec/kicker-override/guard.sh"

mkdir -p "$STATE_DIR"
log "INSTALLED pkg=$pkg sys_sha=$sha patched_sha=$patched_sha"

echo
echo "Установлено. Для вступления в силу (действия владельца, не выполняются скриптом):"
echo "  systemctl --user daemon-reload"
echo "  systemctl --user restart plasma-plasmashell.service"
echo "Откат в любой момент (в т.ч. из текстовой консоли):"
echo "  sh \"$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)/rollback.sh\""