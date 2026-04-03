import ctypes, json, time
from pathlib import Path

lib = ctypes.CDLL(str(Path.home() / "AI/libcactus-poco-x3pro.so"))
lib.cactus_log_set_level.argtypes = [ctypes.c_int]
lib.cactus_log_set_level.restype = None
lib.cactus_log_set_level(2)  # verbose

# Пробуем старый API: 3 аргумента
lib.cactus_init.argtypes = [ctypes.c_char_p, ctypes.c_char_p, ctypes.c_bool]
lib.cactus_init.restype = ctypes.c_void_p

print("Пробуем старый API (3 args)...")
h = lib.cactus_init(
    str(Path.home() / "AI/cactus-models/qwen3-0.6b-int8").encode(),
    None,
    False
)
print(f"Handle: {h}")
