#!/usr/bin/env python3
# -*- coding: utf-8 -*-
# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║  ПАТЧ для core_engine_v4.py                                                  ║
# ║  Основан на реальном выводе cactus_complete из теста 31.03.2026              ║
# ║                                                                              ║
# ║  Что изменилось:                                                             ║
# ║  1. infer() проверяет "success" вместо ret >= 0                              ║
# ║  2. Метрики теперь полные: prefill_tps, ram_mb, confidence, ttft             ║
# ║  3. options_json — только max_tokens + stop_sequences (официальный формат)   ║
# ║  4. /nothink без подчёркивания в системном промпте                           ║
# ║  5. HttpServer возвращает полную статистику в ответе                         ║
# ╚══════════════════════════════════════════════════════════════════════════════╝
#
# Применение:
#   Скопируй методы ниже в соответствующие классы core_engine.py
#   Или запусти как standalone (для теста):
#   python3 cactus_patch.py
# ─────────────────────────────────────────────────────────────────────────────

# ══════════════════════════════════════════════════════════════════════════════
# 1. ОБНОВЛЁННЫЙ КЛАСС Metrics
#    Заменяет старый Metrics в core_engine.py
# ══════════════════════════════════════════════════════════════════════════════

"""
class Metrics:
    # Теперь собираем всё что возвращает Cactus

    def __init__(self):
        self._lock      = threading.Lock()
        self.lat        = deque(maxlen=CONFIG.METRICS_WINDOW)
        self.decode_tps = deque(maxlen=CONFIG.METRICS_WINDOW)
        self.prefill_tps= deque(maxlen=CONFIG.METRICS_WINDOW)
        self.ram_mb     = deque(maxlen=CONFIG.METRICS_WINDOW)
        self.confidence = deque(maxlen=CONFIG.METRICS_WINDOW)
        self.ttft_ms    = deque(maxlen=CONFIG.METRICS_WINDOW)
        self.total      = 0
        self.errors     = 0

    def record(self, lat: float, data: dict):
        # data — это полный JSON ответ от cactus_complete
        with self._lock:
            self.total += 1
            self.lat.append(lat)
            if v := data.get("decode_tps"):    self.decode_tps.append(float(v))
            if v := data.get("prefill_tps"):   self.prefill_tps.append(float(v))
            if v := data.get("ram_usage_mb"):  self.ram_mb.append(float(v))
            if v := data.get("confidence"):    self.confidence.append(float(v))
            if v := data.get("time_to_first_token_ms"):
                self.ttft_ms.append(float(v))

    def error(self):
        with self._lock:
            self.total  += 1
            self.errors += 1

    @staticmethod
    def _avg(d):
        return round(sum(d) / len(d), 3) if d else 0

    def snapshot(self) -> dict:
        with self._lock:
            return {
                "total":        self.total,
                "errors":       self.errors,
                "error_rate":   round(self.errors / self.total, 3) if self.total else 0,
                "avg_lat_s":    self._avg(self.lat),
                "avg_decode_tps":  self._avg(self.decode_tps),
                "avg_prefill_tps": self._avg(self.prefill_tps),
                "avg_ram_mb":      self._avg(self.ram_mb),
                "avg_confidence":  self._avg(self.confidence),
                "avg_ttft_ms":     self._avg(self.ttft_ms),
            }
"""

# ══════════════════════════════════════════════════════════════════════════════
# 2. ОБНОВЛЁННЫЙ МЕТОД CactusEngine.infer()
#    Заменяет старый infer() в классе CactusEngine
# ══════════════════════════════════════════════════════════════════════════════

"""
    def infer(self,
              messages:    List[Dict],
              max_tokens:  int   = CONFIG.DEFAULT_MAX_TOKENS,
              temperature: float = CONFIG.DEFAULT_TEMPERATURE,
              strip_think: bool  = True) -> Tuple[str, dict]:
        # Возвращает (текст, полный_словарь_статистики)
        # Второй элемент теперь содержит все метрики — decode_tps, ram_mb и т.д.

        if self._closed:
            raise CactusError("Engine закрыт")
        if not self._handle:
            raise CactusError("Модель не загружена")

        ok, reason = THERMAL.can_run(heavy=True)
        if not ok:
            raise ThermalError(reason)

        msgs_json = json.dumps(messages, ensure_ascii=False).encode("utf-8")

        # Официальный формат options — только max_tokens и stop_sequences.
        # temperature и threads движок берёт из своей инициализации,
        # передача их через options игнорируется.
        opts_json = json.dumps({
            "max_tokens":     max_tokens,
            "stop_sequences": ["<|im_end|>"],
        }).encode("utf-8")

        buf = ctypes.create_string_buffer(CONFIG.RESPONSE_BUF)

        with self._lock:
            t0  = time.time()
            ret = self._lib.cactus_complete(
                self._handle,
                msgs_json,
                buf,
                CONFIG.INFER_BUF,
                opts_json,
                None, None, None,
            )
            lat = time.time() - t0

        # Парсим JSON ответ
        raw = buf.value.decode("utf-8", errors="ignore")
        try:
            data = json.loads(raw)
        except (json.JSONDecodeError, ValueError):
            METRICS.error()
            raise CactusError(f"Ответ Cactus не JSON: {raw[:100]}")

        # Проверяем success (не ret >= 0 — это менее надёжно)
        if not data.get("success", False):
            METRICS.error()
            raise CactusError(f"Cactus error: {data.get('error', 'unknown')}")

        text = data.get("response", "")

        # Убираем <think>...</think> если модель всё равно их добавила
        if strip_think:
            text = re.sub(r"<think>.*?</think>", "", text, flags=re.DOTALL).strip()

        METRICS.record(lat, data)

        log(
            f"decode={data.get('decode_tps',0):.1f} tok/s  "
            f"prefill={data.get('prefill_tps',0):.1f} tok/s  "
            f"ram={data.get('ram_usage_mb',0):.0f}MB  "
            f"conf={data.get('confidence',0):.3f}",
            "CACTUS"
        )

        return text, data
"""

# ══════════════════════════════════════════════════════════════════════════════
# 3. ОБНОВЛЁННЫЙ Scheduler.submit_sync()
#    Возвращает (text, stats_dict) вместо (text, tps_float)
# ══════════════════════════════════════════════════════════════════════════════

"""
    def submit_sync(self, messages, max_tokens=512, temperature=0.7, timeout=120.0):
        result = {}
        event  = threading.Event()

        def cb(r):
            result.update(r)
            event.set()

        task = Task(messages, max_tokens, temperature, callback=cb)
        if not self.submit(task):
            raise RuntimeError("Очередь задач переполнена")

        if not event.wait(timeout=timeout):
            raise TimeoutError(f"Таймаут {timeout}s")

        if not result.get("ok"):
            raise CactusError(result.get("error", "Неизвестная ошибка"))

        return result["text"], result.get("stats", {})
"""

# ══════════════════════════════════════════════════════════════════════════════
# 4. ОБНОВЛЁННЫЙ _Handler.do_POST()
#    Возвращает полную статистику в HTTP ответе
# ══════════════════════════════════════════════════════════════════════════════

"""
    def do_POST(self):
        if self.path != "/v1/chat/completions":
            self._send(404, {"error": "not found"})
            return

        try:
            length = int(self.headers.get("Content-Length", 0))
            body   = json.loads(self.rfile.read(length))
        except Exception as e:
            self._send(400, {"error": f"bad request: {e}"})
            return

        messages    = body.get("messages", [])
        max_tokens  = int(body.get("max_tokens",  512))
        temperature = float(body.get("temperature", 0.7))

        # Дефолтный системный промпт с /nothink (без подчёркивания — официально)
        has_system = any(m.get("role") == "system" for m in messages)
        if not has_system:
            messages = [{
                "role":    "system",
                "content": "Ты Atlas — AI агент WishBridge. "
                           "Отвечай кратко и только по-русски. /nothink"
            }] + messages

        try:
            text, stats = self.sched.submit_sync(messages, max_tokens, temperature)
        except ThermalError as e:
            self._send(503, {"error": f"Thermal: {e}"})
            return
        except Exception as e:
            self._send(500, {"error": str(e)})
            return

        self._send(200, {
            "choices": [{
                "message":       {"role": "assistant", "content": text},
                "finish_reason": "stop",
            }],
            "usage": {
                "prompt_tokens":     stats.get("prefill_tokens", 0),
                "completion_tokens": stats.get("decode_tokens",  0),
                "total_tokens":      stats.get("total_tokens",   0),
            },
            # Полная статистика для отладки и мониторинга агентов:
            "perf": {
                "decode_tps":           stats.get("decode_tps",            0),
                "prefill_tps":          stats.get("prefill_tps",           0),
                "time_to_first_token_ms": stats.get("time_to_first_token_ms", 0),
                "total_time_ms":        stats.get("total_time_ms",         0),
                "ram_usage_mb":         stats.get("ram_usage_mb",          0),
                "confidence":           stats.get("confidence",            0),
            },
        })
"""

# ══════════════════════════════════════════════════════════════════════════════
# 5. СИСТЕМНЫЙ ПРОМПТ — правильный для кластера
#    /nothink без подчёркивания, раздельно для каждого агента
# ══════════════════════════════════════════════════════════════════════════════

SYSTEM_PROMPTS = {
    "atlas": (
        "Ты Atlas — главный агент WishBridge AI OS на Honor 90. "
        "Управляешь кластером. Отвечай кратко по-русски. /nothink"
    ),
    "noah": (
        "Ты Noah — агент WishBridge на Poco X3 Pro. "
        "Выполняешь задачи кластера. Отвечай кратко по-русски. /nothink"
    ),
    "noema": (
        "Ты Noema — аналитический агент WishBridge на Poco F1. "
        "Анализируешь данные. Отвечай кратко по-русски. /nothink"
    ),
    "aletheia": (
        "Ты Aletheia — агент знаний WishBridge. "
        "Отвечай точно и по-русски. /nothink"
    ),
}

# ══════════════════════════════════════════════════════════════════════════════
# STANDALONE ТЕСТ — запускается напрямую
# ══════════════════════════════════════════════════════════════════════════════

if __name__ == "__main__":
    import ctypes, json, time, re
    from pathlib import Path

    LIB   = Path.home() / "AI/libcactus_android.so"
    MODEL = Path.home() / "AI/cactus-models/qwen3-1.7b-int4"

    lib = ctypes.CDLL(str(LIB))
    lib.cactus_init.argtypes     = [ctypes.c_char_p, ctypes.c_char_p, ctypes.c_bool]
    lib.cactus_init.restype      = ctypes.c_void_p
    lib.cactus_complete.argtypes = [
        ctypes.c_void_p, ctypes.c_char_p, ctypes.c_char_p,
        ctypes.c_int, ctypes.c_char_p, ctypes.c_char_p,
        ctypes.c_void_p, ctypes.c_void_p
    ]
    lib.cactus_complete.restype  = ctypes.c_int
    lib.cactus_destroy.argtypes  = [ctypes.c_void_p]

    print(f"Загружаю модель: {MODEL.name} ...")
    handle = lib.cactus_init(str(MODEL).encode(), None, False)
    if not handle:
        print("❌ Модель не загружена")
        exit(1)
    print("✅ Модель загружена\n")

    tests = [
        ("Математика",    "/nothink 2+2=?",               20),
        ("Русский язык",  "Назови три столицы Европы",     80),
        ("Агент",         "Ты Atlas. Что ты умеешь?",      60),
        ("Код",           "/nothink Напиши print hello",   40),
    ]

    print("=" * 60)
    total_decode = []
    total_ram    = []

    for name, prompt, max_tok in tests:
        msgs = json.dumps([
            {"role": "system", "content": SYSTEM_PROMPTS["atlas"]},
            {"role": "user",   "content": prompt},
        ]).encode()
        opts = json.dumps({
            "max_tokens":     max_tok,
            "stop_sequences": ["<|im_end|>"],
        }).encode()

        buf = ctypes.create_string_buffer(131072)
        t0  = time.time()
        lib.cactus_complete(handle, msgs, buf, 131072, opts, None, None, None)
        t1  = time.time()

        try:
            d = json.loads(buf.value.decode(errors="ignore"))
        except Exception:
            print(f"[{name}] ❌ Ошибка парсинга ответа")
            continue

        text = d.get("response", "")
        text = re.sub(r"<think>.*?</think>", "", text, flags=re.DOTALL).strip()

        ok       = "✅" if d.get("success") else "❌"
        dtps     = d.get("decode_tps", 0)
        ptps     = d.get("prefill_tps", 0)
        ram      = d.get("ram_usage_mb", 0)
        conf     = d.get("confidence", 0)
        ttft     = d.get("time_to_first_token_ms", 0)
        total_t  = d.get("total_tokens", 0)

        total_decode.append(dtps)
        total_ram.append(ram)

        print(f"{ok} [{name}]")
        print(f"   Ответ    : {text[:80]}")
        print(f"   Токены   : prefill={d.get('prefill_tokens',0)} "
              f"decode={d.get('decode_tokens',0)} total={total_t}")
        print(f"   Скорость : decode={dtps:.1f} tok/s  prefill={ptps:.1f} tok/s")
        print(f"   RAM      : {ram:.0f}MB")
        print(f"   TTFT     : {ttft:.0f}ms")
        print(f"   Уверен.  : {conf:.3f}")
        print(f"   Время    : {t1-t0:.2f}s")
        print()

    print("=" * 60)
    if total_decode:
        print(f"Среднее decode_tps : {sum(total_decode)/len(total_decode):.1f} tok/s")
        print(f"Среднее RAM        : {sum(total_ram)/len(total_ram):.0f} MB")
    print("=" * 60)

    lib.cactus_destroy(handle)
    print("\n✅ Тест завершён. Движок освобождён.")

# Скопировать и запустить (без сервера, напрямую):
