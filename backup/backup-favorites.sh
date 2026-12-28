#!/bin/sh
# KDE-KICKER-02 · пункт 14
# Резервное копирование избранного, порядка избранного и настроек меню.
# Скрипт ПОДГОТОВЛЕН, НЕ ЗАПУСКАЛСЯ. Запуск — по разрешению владельца.
#
# Создаёт только файлы внутри каталога проекта, исходные данные не изменяет.

set -eu

OUT_DIR="${1:-$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)/snapshots}"
STAMP=$(date +%Y%m%d-%H%M%S)
NAME="favorites-backup-$STAMP"
WORK="$OUT_DIR/$NAME"
ARCHIVE="$OUT_DIR/$NAME.tar"

DB="$HOME/.local/share/kactivitymanagerd/resources/database"

mkdir -p "$WORK"

echo "== KDE-KICKER-02: резервная копия избранного и меню =="
echo "Каталог: $WORK"

# --- 1. База избранного: согласованный снимок через sqlite3 .backup ---
# Путь внутри копии зеркалит исходный абсолютный путь ($WORK + $DB),
# чтобы восстановление одним распаковыванием в «/» давало исходную структуру.
DB_DST="$WORK$DB"
if [ -f "$DB" ]; then
    mkdir -p "$(dirname "$DB_DST")"
    if command -v sqlite3 >/dev/null 2>&1 && sqlite3 "$DB" ".backup '$DB_DST'"; then
        echo "[ok] база снята через sqlite3 .backup (согласованный снимок)"
    else
        # Запасной вариант: три файла сразу подряд (минимум расхождения WAL)
        cp -p "$DB" "$DB-wal" "$DB-shm" "$(dirname "$DB_DST")/" 2>/dev/null \
            || cp -p "$DB" "$DB_DST"
        echo "[ok] база скопирована файлами (запасной способ)"
    fi
else
    echo "[!] база не найдена: $DB"
fi

# --- 2. Остальные объекты: посимвольные копии с сохранением атрибутов ---
copy_one() {
    src="$1"
    if [ -e "$src" ]; then
        mkdir -p "$WORK/$(dirname "$src")"
        cp -a "$src" "$WORK/$src"
        echo "[ok] $src"
    else
        echo "[—] отсутствует: $src"
    fi
}

copy_one "$HOME/.config/kactivitymanagerd-statsrc"
copy_one "$HOME/.local/share/applications"
copy_one "$HOME/.config/menus"
copy_one "$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc"
copy_one "$HOME/.config/plasmashellrc"
copy_one "$HOME/.local/share/plasma/plasmoids"

# --- 3. Манифест: контрольные суммы и счётчики ---
{
    echo "дата: $(date -Iseconds)"
    echo "домашний каталог: $HOME"
    echo
    echo "-- база избранного --"
    if [ -f "$DB_DST" ]; then
        sha256sum "$DB_DST"
        sqlite3 "$DB_DST" \
            "SELECT 'ResourceLink всего: ' || count(*) FROM ResourceLink;
             SELECT 'избранное приложений: ' || count(*) FROM ResourceLink
              WHERE initiatingAgent='org.kde.plasma.favorites.applications';" 2>/dev/null || true
    fi
    echo
    echo "-- файлы --"
    ( cd "$WORK" && find . -type f -print0 | sort -z | xargs -0 sha256sum 2>/dev/null )
} > "$WORK/MANIFEST.txt"

echo "[ok] манифест: $WORK/MANIFEST.txt"

# --- 4. Архив с полным набором атрибутов ---
tar --create --file "$ARCHIVE" --acls --xattrs --numeric-owner --one-file-system \
    -C "$OUT_DIR" "$NAME"
sha256sum "$ARCHIVE" > "$ARCHIVE.sha256"

echo "[ok] архив: $ARCHIVE"
cat "$ARCHIVE.sha256"
echo
echo "== Готово. Восстановление: см. backup/BACKUP-PLAN.md =="