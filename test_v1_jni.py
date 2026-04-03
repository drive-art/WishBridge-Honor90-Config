import ctypes, ctypes.util, json, time
from pathlib import Path

# Сначала загружаем libc и libandroid для JNI контекста
print("Загружаем зависимости...")
try:
    ctypes.CDLL("liblog.so", mode=ctypes.RTLD_GLOBAL)
    print("✅ liblog.so")
except:
    print("⚠️  liblog.so не загружена")

try:
    ctypes.CDLL("libdl.so", mode=ctypes.RTLD_GLOBAL)
    print("✅ libdl.so")
except:
    print("⚠️  libdl.so не загружена")

# Загружаем нашу .so с RTLD_GLOBAL
print("Загружаем libcactus v1...")
lib = ctypes.CDLL(
    str(Path.home() / "AI/libcactus-poco-x3pro.so"),
    mode=ctypes.RTLD_GLOBAL
)
print("✅ загружена")

# Пробуем вызвать cactus_log_set_level — простая функция без аргументов-указателей
lib.cactus_log_set_level.argtypes = [ctypes.c_int]
lib.cactus_log_set_level.restype = None
lib.cactus_log_set_level(0)  # 0 = silent
print("✅ log_set_level OK")

# Теперь init
lib.cactus_init.argtypes = [ctypes.c_char_p, ctypes.c_int]
lib.cactus_init.restype = ctypes.c_void_p
print("Вызываем cactus_init...")
h = lib.cactus_init(
    str(Path.home() / "AI/cactus-models/qwen3-0.6b-int8").encode(),
    2048
)
print(f"Handle: {h}")
