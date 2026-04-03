import ctypes, json, time
from pathlib import Path

# Загружаем библиотеку
lib = ctypes.CDLL(str(Path.home() / "AI/libcactus_android.so"))
lib.cactus_init.argtypes = [ctypes.c_char_p, ctypes.c_char_p, ctypes.c_bool]
lib.cactus_init.restype = ctypes.c_void_p
lib.cactus_complete.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_char_p, ctypes.c_int, ctypes.c_char_p, ctypes.c_void_p, ctypes.c_void_p, ctypes.c_void_p]

# Инициализация 0.6b-int8
model_path = str(Path.home() / "AI/cactus-models/qwen3-0.6b-int8").encode()
ctx = lib.cactus_init(model_path, None, False)

# Промпт на 100 токенов для замера
msgs = json.dumps([{"role":"user","content":"Напиши очень длинный текст про космос"}]).encode()
opts = json.dumps({"max_tokens": 100}).encode()
buf = ctypes.create_string_buffer(131072)

t0 = time.perf_counter()
lib.cactus_complete(ctx, msgs, buf, 131072, opts, None, None, None)
t1 = time.perf_counter()

res = json.loads(buf.value.decode(errors="ignore"))
print(f"Скорость (decode_tps): {res.get('decode_tps')}")
print(f"Реальное время выполнения: {t1-t0:.2f}s")
