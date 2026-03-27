#!/usr/bin/env python3
"""
wb_memory.py — Авто-память WishBridge
══════════════════════════════════════
Читает ~/.bash_history автоматически.
Хранит 7 активных дней + долгосрочные темы навсегда.
День = календарный день (не сессия).
Если день не активен — не считается и не удаляется.

Команды:
  python3 ~/wb_memory.py          → показать всю память (для вставки в чат)
  python3 ~/wb_memory.py update   → обновить из bash_history (запускать раз в день)
  python3 ~/wb_memory.py add "текст"  → добавить вручную
  python3 ~/wb_memory.py topics   → только долгосрочные темы
  python3 ~/wb_memory.py status   → одна строка статуса
  python3 ~/wb_memory.py help     → помощь

Автозапуск: добавь в cron или вызывай каждое утро.
"""

import json, sys, os, re
from pathlib import Path
from datetime import datetime

# ═══════════════════════════════════════════════
DB_FILE       = Path.home() / ".wishbridge" / "wb_memory.json"
HISTORY_FILE  = Path.home() / ".bash_history"
SNAPSHOT_FILE = Path.home() / ".wishbridge" / "wb_memory_snapshot.txt"

MAX_ACTIVE_DAYS  = 7    # дней с полными событиями
MAX_EVENTS_DAY   = 20   # событий на день (самые важные)
MAX_TOPICS       = 100  # долгосрочных тем (никогда не удаляются)

# ═══════════════════════════════════════════════
# Что считаем важным — фильтр команд
IMPORTANT_PATTERNS = [
    # python агенты и скрипты
    (r"python3?\s+.*\.py",          "🐍 python"),
    (r"python3?\s+~/wb_",           "🔧 wb-утилита"),
    # git
    (r"git\s+(commit|push|pull|clone|add)", "📦 git"),
    # установка
    (r"pip\s+install",              "📥 pip install"),
    (r"pkg\s+install",              "📥 pkg install"),
    (r"bash\s+.*install",           "⚙️  установка"),
    # запуск системы
    (r"wb\s+(start|stop|status)",   "🚀 wb команда"),
    (r"llama.server",               "🧠 LLM"),
    (r"pkill",                      "🛑 pkill"),
    # файловые операции
    (r"nano\s+|vim\s+|cat\s+>",     "✏️  редактирование"),
    (r"cp\s+|mv\s+|rm\s+",         "📁 файл"),
    (r"mkdir",                      "📁 mkdir"),
    (r"chmod",                      "🔑 chmod"),
    # сканы и диагностика
    (r"scan|doctor|check",          "🔍 диагностика"),
    (r"curl\s+http",                "🌐 curl/api"),
    (r"free\s+-|du\s+-|df\s+-",    "💾 диск/RAM"),
]

SKIP_PATTERNS = [
    r"^ls\s*$", r"^cd\s", r"^pwd$", r"^echo\s+", r"^cat\s+~/\.",
    r"^history", r"^clear$", r"^exit$", r"^\s*$",
    r"^#", r"source\s+~/\.",
]

# ═══════════════════════════════════════════════
def load() -> dict:
    DB_FILE.parent.mkdir(parents=True, exist_ok=True)
    if DB_FILE.exists():
        try:
            return json.loads(DB_FILE.read_text())
        except:
            pass
    return {"days": [], "topics": [], "last_history_line": 0}

def save(data: dict):
    DB_FILE.write_text(json.dumps(data, indent=2, ensure_ascii=False))

# ═══════════════════════════════════════════════
def should_skip(cmd: str) -> bool:
    for pat in SKIP_PATTERNS:
        if re.search(pat, cmd.strip()):
            return True
    return False

def classify(cmd: str) -> str:
    """Превращает команду в краткое описание."""
    cmd = cmd.strip()
    for pattern, label in IMPORTANT_PATTERNS:
        if re.search(pattern, cmd, re.IGNORECASE):
            # Берём имя файла если есть
            file_match = re.search(r"([\w_]+\.py|[\w_]+\.sh)", cmd)
            fname = f" [{file_match.group(1)}]" if file_match else ""
            return f"{label}{fname}"
    # Не важная команда — берём сокращённо
    return cmd[:50] if len(cmd) <= 50 else cmd[:47] + "…"

def auto_topic(events: list) -> str:
    """Определяет тему дня по событиям."""
    text = " ".join(events).lower()
    
    if "install" in text or "установка" in text:
        return "установка / настройка системы"
    if "noah_v7" in text:
        return "разработка Noah агента"
    if "kernel" in text:
        return "работа с Kernel NoahOS"
    if "memory" in text or "память" in text:
        return "система памяти"
    if "scan" in text or "диагностика" in text:
        return "диагностика системы"
    if "git" in text:
        return "git / синхронизация"
    if "llm" in text or "model" in text or "llama" in text:
        return "LLM / модели"
    if "agent" in text:
        return "агенты системы"
    if "clean" in text or "чист" in text:
        return "чистка системы"
    return "работа с WishBridge"

# ═══════════════════════════════════════════════
def read_history_new(last_line: int) -> tuple:
    """Читает новые строки из bash_history."""
    if not HISTORY_FILE.exists():
        return [], last_line
    
    lines = HISTORY_FILE.read_text(errors="ignore").splitlines()
    new_lines = lines[last_line:]
    
    events = []
    for cmd in new_lines:
        cmd = cmd.strip()
        if not cmd or should_skip(cmd):
            continue
        events.append(classify(cmd))
    
    # Уникальные, порядок сохранён
    seen = set()
    unique = []
    for e in events:
        if e not in seen:
            seen.add(e)
            unique.append(e)
    
    return unique, len(lines)

# ═══════════════════════════════════════════════
def rotate_if_needed(data: dict):
    """Если активных дней > MAX — старейший → в долгосрочную память."""
    while len(data["days"]) > MAX_ACTIVE_DAYS:
        oldest = data["days"].pop(0)
        topic_entry = {
            "date":   oldest["date"],
            "topic":  oldest.get("topic", "работа с WishBridge"),
            "events": len(oldest.get("events", [])),
        }
        data["topics"].append(topic_entry)
    
    # Обрезаем долгосрочные темы
    if len(data["topics"]) > MAX_TOPICS:
        data["topics"] = data["topics"][-MAX_TOPICS:]

def get_or_create_today(data: dict) -> dict:
    """Возвращает запись текущего дня, создаёт если нет."""
    today_str = datetime.now().strftime("%Y-%m-%d")
    
    for day in data["days"]:
        if day["date"] == today_str:
            return day
    
    # Нового дня нет — создаём
    new_day = {
        "date":   today_str,
        "topic":  "",
        "events": [],
    }
    data["days"].append(new_day)
    rotate_if_needed(data)
    return data["days"][-1]  # после rotate индекс мог сдвинуться

# ═══════════════════════════════════════════════
# КОМАНДЫ
# ═══════════════════════════════════════════════

def cmd_update():
    """Читает bash_history и обновляет память автоматически."""
    data  = load()
    last  = data.get("last_history_line", 0)
    
    new_events, new_last = read_history_new(last)
    
    if not new_events:
        print("📋 Нет новых команд в истории")
        _print_status(data)
        return
    
    today = get_or_create_today(data)
    today["events"].extend(new_events)
    
    # Обрезаем до MAX_EVENTS_DAY — оставляем самые новые
    if len(today["events"]) > MAX_EVENTS_DAY:
        today["events"] = today["events"][-MAX_EVENTS_DAY:]
    
    # Обновляем тему дня
    today["topic"] = auto_topic(today["events"])
    
    data["last_history_line"] = new_last
    save(data)
    
    print(f"✅ Обновлено: {len(new_events)} новых событий")
    print(f"   День: {today['date']} | {today['topic']}")
    _print_status(data)

def cmd_add(text: str):
    """Добавить событие вручную."""
    data  = load()
    today = get_or_create_today(data)
    
    entry = f"✋ {text[:150]}"
    today["events"].append(entry)
    today["topic"] = auto_topic(today["events"])
    
    save(data)
    print(f"✅ Добавлено в {today['date']}: {text[:60]}")

def cmd_show():
    """Полная сводка для вставки в чат к Claude."""
    data = load()
    
    lines = []
    lines.append("╔══════════════════════════════════════════╗")
    lines.append("║     📋 WishBridge Memory — 7 дней        ║")
    lines.append("╚══════════════════════════════════════════╝")
    lines.append(f"Снимок: {datetime.now().strftime('%Y-%m-%d %H:%M')}")
    lines.append("")
    
    if not data["days"]:
        lines.append("Память пуста. Запусти: python3 ~/wb_memory.py update")
    else:
        lines.append(f"━━━ АКТИВНАЯ ПАМЯТЬ ({len(data['days'])}/{MAX_ACTIVE_DAYS} дней) ━━━")
        for day in data["days"]:
            today_mark = " ◀ СЕГОДНЯ" if day["date"] == datetime.now().strftime("%Y-%m-%d") else ""
            lines.append(f"\n📅 {day['date']} | {day.get('topic','?')}{today_mark}")
            events = day.get("events", [])
            if events:
                for e in events[-10:]:  # последние 10 на день
                    lines.append(f"   • {e}")
            else:
                lines.append("   (нет событий)")
    
    if data.get("topics"):
        lines.append("")
        lines.append(f"━━━ ДОЛГОСРОЧНАЯ ПАМЯТЬ ({len(data['topics'])} тем) ━━━")
        for t in data["topics"][-20:]:
            lines.append(f"  📌 {t['date']} | {t['topic']} ({t.get('events',0)} событий)")
    
    lines.append("")
    lines.append("══ КОНЕЦ ПАМЯТИ ══")
    
    output = "\n".join(lines)
    print(output)
    
    SNAPSHOT_FILE.parent.mkdir(parents=True, exist_ok=True)
    SNAPSHOT_FILE.write_text(output, encoding="utf-8")
    print(f"\n💾 Снимок сохранён: {SNAPSHOT_FILE}")

def cmd_topics():
    data = load()
    if not data.get("topics"):
        print("Долгосрочная память пуста")
        return
    print(f"📌 Долгосрочная память ({len(data['topics'])} тем):")
    for t in data["topics"]:
        print(f"  {t['date']} | {t['topic']}")

def _print_status(data: dict):
    days = len(data["days"])
    today_str = datetime.now().strftime("%Y-%m-%d")
    today = next((d for d in data["days"] if d["date"] == today_str), None)
    events_today = len(today["events"]) if today else 0
    topics = len(data.get("topics", []))
    print(f"📋 Дней: {days}/{MAX_ACTIVE_DAYS} | Сегодня событий: {events_today} | Тем: {topics}")

def cmd_status():
    _print_status(load())

# ═══════════════════════════════════════════════
if __name__ == "__main__":
    args = sys.argv[1:]
    
    if not args:
        # Без аргументов — обновляем И показываем
        cmd_update()
        print()
        cmd_show()
        sys.exit(0)
    
    cmd  = args[0].lower()
    rest = " ".join(args[1:]).strip()
    
    if cmd == "update":
        cmd_update()
    elif cmd == "add":
        if not rest:
            print("Использование: wb_memory.py add 'что сделали'")
        else:
            cmd_add(rest)
    elif cmd in ("show", "s"):
        cmd_show()
    elif cmd in ("topics", "t"):
        cmd_topics()
    elif cmd in ("status", "st"):
        cmd_status()
    elif cmd == "help":
        print(__doc__)
    else:
        # Всё что не команда — добавляем как событие
        cmd_add(" ".join(args))
