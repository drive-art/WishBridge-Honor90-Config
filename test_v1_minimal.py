import ctypes
from pathlib import Path

print("Шаг 1: загружаем .so...")
try:
    lib = ctypes.CDLL(str(Path.home() / "AI/libcactus-poco-x3pro.so"))
    print("✅ .so загружена")
except Exception as e:
    print(f"❌ Ошибка загрузки: {e}")
    exit(1)

print("Шаг 2: проверяем cactus_init...")
try:
    fn = lib.cactus_init
    print(f"✅ функция найдена: {fn}")
except Exception as e:
    print(f"❌ {e}")
    exit(1)

print("Шаг 3: пробуем cactus_set_app_id (безопасная функция)...")
try:
    lib.cactus_set_app_id.argtypes = [ctypes.c_char_p]
    lib.cactus_set_app_id.restype = None
    lib.cactus_set_app_id(b"test")
    print("✅ cactus_set_app_id OK")
except Exception as e:
    print(f"❌ {e}")

print("Шаг 4: вызываем cactus_init с NULL...")
lib.cactus_init.argtypes = [ctypes.c_char_p, ctypes.c_int]
lib.cactus_init.restype = ctypes.c_void_p
h = lib.cactus_init(None, 0)
print(f"handle с NULL: {h}")
