import ctypes, json, time
from pathlib import Path

lib = ctypes.CDLL(str(Path.home() / "AI/libcactus-poco-x3pro.so"))

# v1: cactus_init(path, context_size) — возвращает opaque pointer
lib.cactus_init.argtypes = [ctypes.c_char_p, ctypes.c_int]
lib.cactus_init.restype  = ctypes.c_void_p

lib.cactus_complete.argtypes = [
    ctypes.c_void_p,  # model
    ctypes.c_char_p,  # messages JSON
    ctypes.c_char_p,  # response buffer
    ctypes.c_int,     # buffer size
    ctypes.c_char_p,  # options JSON
    ctypes.c_char_p,  # tools JSON (NULL)
    ctypes.c_void_p,  # callback (NULL)
    ctypes.c_void_p,  # userdata (NULL)
]
lib.cactus_complete.restype = ctypes.c_int
lib.cactus_destroy.argtypes = [ctypes.c_void_p]
lib.cactus_destroy.restype  = None

print("Загружаю модель v1...")
h = lib.cactus_init(
    str(Path.home() / "AI/cactus-models/qwen3-0.6b-int8").encode(),
    2048
)
print(f"Handle: {h}")

if not h:
    print("❌ Не загрузилась")
else:
    msgs = json.dumps([{"role":"user","content":"/nothink 2+2=?"}]).encode()
    opts = json.dumps({"max_tokens": 20, "stop_sequences": ["<|im_end|>"]}).encode()
    buf  = ctypes.create_string_buffer(65536)

    t0 = time.time()
    ret = lib.cactus_complete(h, msgs, buf, 65536, opts, None, None, None)
    t1 = time.time()

    raw = buf.value.decode(errors="ignore")
    print(f"ret={ret}")
    print(f"Ответ: {raw[:300]}")
    print(f"Время: {t1-t0:.2f}s")
    lib.cactus_destroy(h)
    print("✅ Done")
