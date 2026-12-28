#!/usr/bin/env python3
"""KDE-KICKER: точечная правка лимита избранного в libkickerplugin.so.

Методика (применяется заново для каждой версии, смещения не наследуются):

1. Разобрать .so и найти ВСЕ вызовы KActivities::Stats::Terms::Limit::Limit(int).
2. Для каждого вызова определить границы содержащей его функции.
3. Опознать конструктор KAStatsFavoritesModel::Private по набору признаков:
     - вызов QAbstractListModel::QAbstractListModel(QObject*)   (база класса Private);
     - вызов Query::Query(Select)                                (сборка m_query);
     - вызовы Activity::global(), Activity::current(), Type::any();
     - вызов ResultWatcher::ResultWatcher(Query, QObject*)       (m_watcher(m_query));
   и единственного вызывающего, который делает operator new(sizeof(Private)).
4. Внутри этой функции найти инструкцию mov $imm,%esi непосредственно перед вызовом Limit.
5. Проверить, что это 5-байтовая инструкция be 64 00 00 00 (лимит 100),
   заменить на be e8 03 00 00 (лимит 1000).
6. Прочие вхождения шаблона (таймер, linkedActivitiesFor) НЕ трогать.

Использование:
    python3 tools/patch-limit.py <входной.so> <выходной.so> [--apply]
Без --apply файл не изменяется (только анализ).
"""

import re
import subprocess
import sys

OLD = bytes.fromhex("be64000000")      # mov $0x64,%esi   (100)
NEW = bytes.fromhex("bee8030000")      # mov $0x3e8,%esi  (1000)

REQUIRED_CALLS = [
    "_ZN18QAbstractListModelC2EP7QObject",   # база Private
    "_ZN11KActivities5Stats5QueryC1ENS0_5Terms6SelectE",  # сборка m_query
    "_ZN11KActivities5Stats5Terms8Activity6globalEv",
    "_ZN11KActivities5Stats5Terms8Activity7currentEv",
    "_ZN11KActivities5Stats5Terms4Type3anyEv",
    "_ZN11KActivities5Stats13ResultWatcherC1ENS0_5QueryEP7QObject",  # m_watcher(m_query)
]


def objdump(path):
    out = subprocess.run(["objdump", "-d", "--no-show-raw-insn", path],
                         capture_output=True, text=True, check=True).stdout
    return out.splitlines()


def line_index(lines, addr_hex):
    pat = re.compile(r"\s*" + re.escape(addr_hex) + r":")
    for i, l in enumerate(lines):
        if pat.match(l):
            return i
    return None


def func_bounds(lines, i):
    start = i
    for j in range(i, max(0, i - 60), -1):
        if "endbr64" in lines[j]:
            start = j
            break
    end = None
    for j in range(i, min(len(lines), i + 4000)):
        if re.search(r"\s+ret\s*$", lines[j]):
            end = j
            break
    if end is None:
        raise RuntimeError("не найден конец функции")
    return start, end


def calls_in(lines, s, e):
    res = []
    for j in range(s, e + 1):
        m = re.search(r"call\s+([0-9a-f]+)\s+<([^>+]+)", lines[j])
        if m:
            res.append((lines[j].strip().split(":")[0], m.group(1), m.group(2)))
    return res


def preceding_imm(lines, i, window=80):
    for j in range(i - 1, max(0, i - window), -1):
        m = re.search(r"mov\s+\$0x([0-9a-f]+),%esi", lines[j])
        if m:
            return lines[j].strip().split(":")[0].strip(), int(m.group(1), 16)
    return None, None


def file_offset(path, addr):
    """Перевести виртуальный адрес в смещение файла по сегментам PT_LOAD."""
    # Колонки PT_LOAD: Смещ., Вирт.адр, Физ.адр, Размер файла, Размер памяти, ...
    out = subprocess.run(["readelf", "-lW", path], capture_output=True, text=True, check=True).stdout
    best = None
    for line in out.splitlines():
        m = re.match(r"\s*LOAD\s+0x([0-9a-f]+)\s+0x([0-9a-f]+)\s+0x([0-9a-f]+)\s+0x([0-9a-f]+)", line)
        if m:
            off = int(m.group(1), 16)
            vaddr = int(m.group(2), 16)
            filesz = int(m.group(4), 16)
            if vaddr <= addr < vaddr + filesz:
                best = off + (addr - vaddr)
    return best


def main():
    if len(sys.argv) < 3:
        print(__doc__)
        return 2
    src, dst = sys.argv[1], sys.argv[2]
    apply = "--apply" in sys.argv

    data = open(src, "rb").read()
    lines = objdump(src)

    print(f"Анализируем: {src} ({len(data)} байт)")

    # 1. все вызовы Limit(int)
    sites = []
    for i, l in enumerate(lines):
        if "Terms5LimitC1Ei@plt" in l and "call" in l:
            addr = int(l.strip().split(":")[0].strip(), 16)
            mov_addr, imm = preceding_imm(lines, i)
            sites.append((i, addr, mov_addr, imm))
    print(f"\n1) Вызовов Terms::Limit::Limit(int): {len(sites)}")
    for i, addr, mov_addr, imm in sites:
        print(f"   вызов 0x{addr:x}  <- {mov_addr} = {imm}")

    # 2-3. опознание конструктора Private
    candidates = []
    for i, addr, mov_addr, imm in sites:
        s, e = func_bounds(lines, i)
        names = [c[2] for c in calls_in(lines, s, e)]
        missing = [r for r in REQUIRED_CALLS if not any(r in n for n in names)]
        if not missing:
            candidates.append((i, addr, s, e, mov_addr, imm))
    print(f"\n2) Функций с полным набором признаков конструктора Private: {len(candidates)}")
    if len(candidates) != 1:
        print("   ОШИБКА: однозначность не достигнута, патч не применяется")
        return 3

    i, addr, s, e, mov_addr, imm = candidates[0]
    print(f"   -> функция 0x{lines[s].strip().split(':')[0].strip()} … 0x{lines[e].strip().split(':')[0].strip()}")
    print(f"   -> вызов Limit по адресу 0x{addr:x}, предшествующий mov: {mov_addr} = {imm}")

    # 4. дополнительная проверка вызывающего: operator new(sizeof(Private))
    start_hex = lines[s].strip().split(":")[0].strip()
    callers = [k for k, l in enumerate(lines) if re.search(r"call\s+" + start_hex + r"\b", l)]
    print(f"   -> вызывающих функций: {len(callers)}")
    new_size = None
    if callers:
        k = callers[0]
        for l in lines[max(0, k - 12):k + 1]:
            m = re.search(r"mov\s+\$0x([0-9a-f]+),%edi", l)
            if m:
                new_size = int(m.group(1), 16)
        print(f"   -> оператор new(sizeof) в вызывающей: {new_size} байт" if new_size else
              "   -> sizeof в вызывающей не найден")

    # 5. адрес инструкции mov и проверка байтов
    if imm != 100:
        print(f"   ОШИБКА: ожидался лимит 100, найдено {imm} — патч не применяется")
        return 4
    mov_off = file_offset(src, int(mov_addr, 16))
    if mov_off is None:
        print("   ОШИБКА: не удалось перевести адрес в смещение файла")
        return 5
    got = data[mov_off:mov_off + 5]
    if got != OLD:
        print(f"   ОШИБКА: байты по смещению 0x{mov_off:x} = {got.hex()}, ожидалось {OLD.hex()}")
        return 6
    print(f"   -> смещение в файле: 0x{mov_off:x}, байты {got.hex()} -> {NEW.hex()}")

    # 6. прочие вхождения шаблона
    others = []
    p = 0
    while True:
        p = data.find(OLD, p)
        if p < 0:
            break
        if p != mov_off:
            others.append(p)
        p += 1
    print(f"   -> прочие вхождения шаблона (НЕ изменяются): {[hex(o) for o in others]}")

    if not apply:
        print("\nРежим анализа: файл не изменён (для правки укажите --apply)")
        return 0

    out = bytearray(data)
    out[mov_off:mov_off + 5] = NEW
    with open(dst, "wb") as f:
        f.write(out)
    diff = [k for k in range(len(data)) if data[k] != out[k]]
    print(f"\nЗаписан: {dst}")
    print(f"Изменено байт: {len(diff)} ({', '.join('0x%x' % d for d in diff)})")
    print(f"SHA-256 входа : {sha256(data)}")
    print(f"SHA-256 выхода: {sha256(bytes(out))}")
    return 0


def sha256(b):
    import hashlib
    return hashlib.sha256(b).hexdigest()


if __name__ == "__main__":
    sys.exit(main())