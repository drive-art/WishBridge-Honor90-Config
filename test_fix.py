import ctypes, json, time, re
from pathlib import Path

lib = ctypes.CDLL(str(Path.home() / "AI/libcactus_android.so"))
lib.cactus_init.argtypes     = [ctypes.c_char_p, ctypes.c_char_p, ctypes.c_bool]
lib.cactus_init.restype      = ctypes.c_void_p
lib.cactus_complete.argtypes = [
    ctypes.c_void_p, ctypes.c_char_p, ctypes.c_char_p,
    ctypes.c_int, ctypes.c_char_p, ctypes.c_char_p,
    ctypes.c_void_p, ctypes.c_void_p
]
lib.cactus_complete.restype  = ctypes.c_int
lib.cactus_destroy.argtypes  = [ctypes.c_void_p]

# Тест 1: qwen3-0.6b-int8 — лучше для русского
print("=== Тест: qwen3-0.6b-int8 (лучше для русского) ===")
h = lib.cactus_init(
    str(Path.home() / "AI/cactus-models/qwen3-0.6b-int8").encode(),
    None, False
)

# КОРОТКИЙ системный промпт — меньше prefill токенов = быстрее TTFT
msgs = json.dumps([
    {"role": "system", "content": "Отвечай по-русски. /nothink"},
    {"role": "user",   "content": "Назови три столицы Европы"}
]).encode()
opts = json.dumps({"max_tokens": 60, "stop_sequences": ["<|im_end|>"]}).encode()

buf = ctypes.create_string_buffer(131072)
t0 = time.time()
lib.cactus_complete(h, msgs, buf, 131072, opts, None, None, None)
t1 = time.time()

d = json.loads(buf.value.decode(errors="ignore"))
text = re.sub(r"<think>.*?</think>", "", d.get("response",""), flags=re.DOTALL).strip()

print(f"Ответ    : {text}")
print(f"prefill  : {d.get('prefill_tokens')} токенов → TTFT {d.get('time_to_first_token_ms',0):.0f}ms")
print(f"decode   : {d.get('decode_tps',0):.1f} tok/s")
print(f"RAM      : {d.get('ram_usage_mb',0):.0f}MB")
print(f"Время    : {t1-t0:.2f}s")
lib.cactus_destroy(h)

print()
print("=== Тест: 1.7b-int4 с коротким промптом ===")
h2 = lib.cactus_init(
    str(Path.home() / "AI/cactus-models/qwen3-1.7b-int4").encode(),
    None, False
)
msgs2 = json.dumps([
    {"role": "system", "content": "Отвечай по-русски. /nothink"},
    {"role": "user",   "content": "Назови три столицы Европы"}
]).encode()

buf2 = ctypes.create_string_buffer(131072)
t0 = time.time()
lib.cactus_complete(h2, msgs2, buf2, 131072, opts, None, None, None)
t1 = time.time()

d2 = json.loads(buf2.value.decode(errors="ignore"))
text2 = re.sub(r"<think>.*?</think>", "", d2.get("response",""), flags=re.DOTALL).strip()

print(f"Ответ    : {text2}")
print(f"prefill  : {d2.get('prefill_tokens')} токенов → TTFT {d2.get('time_to_first_token_ms',0):.0f}ms")
print(f"decode   : {d2.get('decode_tps',0):.1f} tok/s")
print(f"RAM      : {d2.get('ram_usage_mb',0):.0f}MB")
print(f"Время    : {t1-t0:.2f}s")
lib.cactus_destroy(h2)
