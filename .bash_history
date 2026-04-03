# Скачать и распаковать:
wget -O ~/AI/qwen3-1.7b-int4.zip   "https://huggingface.co/Cactus-Compute/Qwen3-1.7B/resolve/main/weights/qwen3-1.7b-int4.zip"
# После скачки:
unzip ~/AI/qwen3-1.7b-int4.zip -d ~/AI/cactus-models/
ls ~/AI/cactus-models/
mem
df -h ~/ && df -h /storage/emulated/0
echo "╔════════════════════════════════════╗" && echo "║       ДИАГНОСТИКА СИСТЕМЫ          ║" && echo "╚════════════════════════════════════╝" && echo "" && echo "📁 AI папка:" && ls -la ~/AI/ 2>/dev/null | tail -5 && echo "" && echo "🔧 Библиотека:" && ls -lh ~/AI/libcactus_android.so 2>/dev/null && echo "" && echo "🧠 Модели:" && ls ~/AI/cactus-models/ 2>/dev/null && echo "" && echo "🌉 Мост:" && ls ~/AI/cactus_bridge*.py 2>/dev/null && echo "" && echo "🔌 Порт 8080:" && (curl -s http://127.0.0.1:8080/health 2>/dev/null || echo "❌ Не отвечает") && echo "" && echo "💾 Память:" && free -h | grep Mem
exit
# Поиск модели 1.7b везде:
find / -name "*1.7b*" -o -name "*qwen3-1.7*" 2>/dev/null | grep -v "proc"
# Поиск больших файлов >100MB на всём устройстве:
find /storage/emulated/0 ~/ -size +100M -type f 2>/dev/null   | xargs ls -lh 2>/dev/null | sort -k5 -rh
# SD-карта отдельно (там у тебя 52MB и 48MB варианты):
find /storage/emulated -size +40M -name "*.so" -o      -size +40M -name "*.gguf" 2>/dev/null | xargs ls -lh 2>/dev/null
exit
# Распаковываем:
unzip ~/AI/qwen3-1.7b-int4.zip -d ~/AI/cactus-models/
echo "Готово!"
ls ~/AI/cactus-models/
exit
unzip -o ~/AI/qwen3-1.7b-int4.zip -d ~/AI/cactus-models/
ls ~/AI/cactus-models/
unzip -l ~/AI/qwen3-1.7b-int4.zip | head -5
echo "=== Проверка моделей ==="
for model in qwen3-0.6b-int8 qwen3-1.7b-int4; do     echo "--- $model ---";     ls ~/AI/cactus-models/$model/ 2>/dev/null | head -5 || echo "❌ Модель не найдена"; done
mem
exit
# Сколько слоёв у 0.6b:
grep "num_layers" ~/AI/cactus-models/qwen3-0.6b-int8/config.txt
# Посмотрим config.txt который лежит в корне (от 1.7b):
cat ~/AI/cactus-models/config.txt
# Создаём папку:
mkdir -p ~/AI/cactus-models/qwen3-1.7b-int4
# Перемещаем все файлы из корня (НЕ трогая папку 0.6b):
cd ~/AI/cactus-models/
mv config.txt chat_template.jinja2 merges.txt special_tokens.json    token_embeddings.weights tokenizer.json tokenizer_config.txt    vocab.txt output_norm.weights    ~/AI/cactus-models/qwen3-1.7b-int4/
# Перемещаем все layer_*.weights:
mv layer_*.weights ~/AI/cactus-models/qwen3-1.7b-int4/
# Проверяем:
ls ~/AI/cactus-models/
echo "--- 1.7b папка ---"
ls ~/AI/cactus-models/qwen3-1.7b-int4/ | wc -l
echo "файлов"
# Проверка структуры:
echo "=== Папки моделей ===" && ls ~/AI/cactus-models/
echo "" && echo "=== Файлов в 0.6b ===" && ls ~/AI/cactus-models/qwen3-0.6b-int8/ | wc -l
echo "=== Файлов в 1.7b ===" && ls ~/AI/cactus-models/qwen3-1.7b-int4/ | wc -l
echo "" && echo "=== config 1.7b ===" && grep "quantization\|num_layers\|hidden_dim" ~/AI/cactus-models/qwen3-1.7b-int4/config.txt
mem
exit
cd ~
# Убиваем старый движок:
pkill -f core_engine 2>/dev/null
sleep 2
# Запускаем движок заново:
python3 ~/WishBridge/core_engine.py --serve > ~/AI/engine.log 2>&1 &
sleep 12
# Тест 0.6b:
echo "=== ТЕСТ 0.6b ===" 
time curl -s http://127.0.0.1:8080/v1/chat/completions   -H "Content-Type: application/json"   -d '{"model":"qwen3-0.6b-int8","messages":[{"role":"user","content":"/nothink Столица Франции?"}],"max_tokens":20}'   | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['choices'][0]['message']['content']); print('TPS:',d.get('decode_tps'))"
echo ""
echo "=== ТЕСТ 1.7b ==="
time curl -s http://127.0.0.1:8080/v1/chat/completions   -H "Content-Type: application/json"   -d '{"model":"qwen3-1.7b-int4","messages":[{"role":"user","content":"/nothink Столица Франции?"}],"max_tokens":20}'   | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['choices'][0]['message']['content']); print('TPS:',d.get('decode_tps'))"
exit
curl -s http://127.0.0.1:8080/v1/chat/completions   -H "Content-Type: application/json"   -d '{"messages":[{"role":"user","content":"/nothink Привет! 1+1=?"}],"max_tokens":30}'   | python3 -m json.tool
tail -20 ~/AI/engine.log
mem
exit
# Ждём дольше и проверяем порт иначе:
sleep 5
netstat -tlnp 2>/dev/null | grep 8080 || echo "Порт свободен"
# Запускаем:
python3 ~/WishBridge/core_engine.py --serve > ~/AI/engine.log 2>&1 &
sleep 15
tail -5 ~/AI/engine.log
# Установим iproute2 и найдём кто держит порт:
pkg install iproute2 -y
ss -tlnp | grep 8080
# Или убьём всё на 8080 жёстко:
fuser -k 8080/tcp 2>/dev/null || echo "fuser недоступен"
# Проверим все python процессы:
ps aux | grep python | grep -v grep
exit
# Убиваем именно этот PID жёстко:
kill -9 13558
sleep 2
# Проверяем что умер:
ps aux | grep core_engine | grep -v grep || echo "✅ Процесс убит"
# Запускаем свежий:
python3 ~/WishBridge/core_engine.py --serve > ~/AI/engine.log 2>&1 &
sleep 12
# Тест:
curl -s http://127.0.0.1:8080/v1/chat/completions   -H "Content-Type: application/json"   -d '{"messages":[{"role":"user","content":"/nothink Столица Франции?"}],"max_tokens":20}'   | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['choices'][0]['message']['content']); print('TPS:',d.get('decode_tps'))"
echo "=== 0.6b-int8 ===" && curl -s http://127.0.0.1:8080/v1/chat/completions   -H "Content-Type: application/json"   -d '{"model":"qwen3-0.6b-int8","messages":[{"role":"user","content":"/nothink Напиши три факта о Болгарии"}],"max_tokens":60}'   | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['choices'][0]['message']['content']); print('TPS:',d.get('decode_tps'))"
echo "" && echo "=== 1.7b-int4 ===" && curl -s http://127.0.0.1:8080/v1/chat/completions   -H "Content-Type: application/json"   -d '{"model":"qwen3-1.7b-int4","messages":[{"role":"user","content":"/nothink Напиши три факта о Болгарии"}],"max_tokens":60}'   | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['choices'][0]['message']['content']); print('TPS:',d.get('decode_tps'))"
curl -s http://127.0.0.1:8080/v1/chat/completions   -H "Content-Type: application/json"   -d '{"model":"qwen3-1.7b-int4","messages":[{"role":"user","content":"/nothink Привет"}],"max_tokens":20}'   | python3 -m json.tool
mem
exit
cat ~/AI/engine.log
# Убиваем всё что держит порт 8080:
pkill -f core_engine 2>/dev/null
pkill -f cactus 2>/dev/null
sleep 3
# Проверяем что порт свободен:
ss -tlnp | grep 8080 || echo "Порт свободен"
# Запускаем:
python3 ~/WishBridge/core_engine.py --serve > ~/AI/engine.log 2>&1 &
sleep 12
# Тест:
curl -s http://127.0.0.1:8080/v1/chat/completions   -H "Content-Type: application/json"   -d '{"messages":[{"role":"user","content":"/nothink Столица Франции?"}],"max_tokens":20}'   | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['choices'][0]['message']['content']); print('TPS:',d.get('decode_tps'))"
exit
rm ~/AI/qwen3-1.7b-int4.zip
curl -s http://127.0.0.1:8080/v1/chat/completions   -H "Content-Type: application/json"   -d '{"model":"qwen3-1.7b-int4","messages":[{"role":"user","content":"/nothink Реши задачу: У Маши 3 яблока, у Пети на 2 больше. Сколько всего яблок?"}],"max_tokens":60}'   | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['choices'][0]['message']['content'])"
# Если core_engine позволяет менять потоки через аргумент, попробуй --threads 2 или 1
python3 ~/WishBridge/core_engine.py --serve --threads 2 > ~/AI/engine.log 2>&1 &
mem
tail -n 20 ~/AI/engine.log
# Жестко убиваем всё, что связано с python и движком
pkill -9 -f core_engine
pkill -9 -f python3
sleep 2
# Проверяем, не висит ли порт
netstat -tlnp | grep 8080 || echo "✅ Порт 8080 чист"
# Запуск в обычном режиме (пока без --threads, чтобы убедиться в стабильности)
python3 ~/WishBridge/core_engine.py --serve > ~/AI/engine.log 2>&1 &
sleep 10
mem
exit
ss -tlnp | grep 8080 || echo "❌ сервер не запущен"
python ~/AI/core_engine.py &
sleep 5
exit
# Тест: Чистая генерация 150 токенов на Qwen3-0.6b-int8
curl -s http://127.0.0.1:8080/v1/chat/completions   -H "Content-Type: application/json"   -d '{
    "model":"qwen3-0.6b-int8",
    "messages":[{"role":"user","content":"/nothink Напиши длинную сказку про робота Ноа в мире Termux"}],
    "max_tokens":150,
    "temperature": 0.1
  }' | python3 -c "import sys,json; d=json.load(sys.stdin); print('Текст:', d['choices'][0]['message']['content'][:50] + '...'); print('---'); print('Фактический TPS:', d.get('decode_tps'))"
exit
export OMP_NUM_THREADS=6
python3 ~/speed_check.py
mem
tail -n 20 ~/AI/engine.log
curl -s http://127.0.0.1:8080/v1/chat/completions   -H "Content-Type: application/json"   -d '{"model":"qwen3-1.7b-int4","messages":[{"role":"user","content":"/nothink Расскажи короткую шутку"}],"max_tokens":40}'   | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['choices'][0]['message']['content']); print('---'); print('TPS:', d.get('decode_tps'))"
curl -s http://127.0.0.1:8080/v1/chat/completions   -H "Content-Type: application/json"   -d '{"model":"qwen3-0.6b-int8","messages":[{"role":"user","content":"/nothink Напиши очень длинный список продуктов для похода."}],"max_tokens":150}'   | python3 -c "import sys,json; d=json.load(sys.stdin); print('TPS:', d.get('decode_tps'))"
top -n 1 | grep python
time curl -s http://127.0.0.1:8080/v1/chat/completions   -H "Content-Type: application/json"   -d '{"model":"qwen3-0.6b-int8","messages":[{"role":"user","content":"/nothink Повторяй слово ЛОДКА сто раз"}],"max_tokens":100}' > /dev/null
mem
ls -R ~/AI
mem
cat > ~/speed_check.py << 'EOF'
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
EOF

python3 ~/speed_check.py
Report issues at https://termux.dev/issues
~ $ curl -s http://127.0.0.1:8080/v1/chat/completions   -H "Content-Type: application/json"   -d '{
    "model":"qwen3-0.6b-int8",
    "messages":[{"role":"user","content":"/nothink Напиши 3 факта о Болгарии"}],
    "max_tokens":60
  }'
{"choices": [{"message": {"role": "assistant", "content": "1. Болгария находится на реке Днестр.  \n2. Болгария имеет 8 государственных музеев и 6 центров культуры с международной признательностью (Интернатив).  \n3. Боль"}, "finish_reason": "stop"}], "usage": {"prompt_tokens": 0, "completion_tokens": 60, "total_toke~ $
~ $
~ $ curl -s http://127.0.0.1:8080/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model":"qwen3-0.6b-int8",
    "messages":[{"role":"user","content":"/nothink Напиши 3 факта о Болгарии"}],
    "max_tokens":60
  }' | python3 -m json.tool
{
    "choices": [
        {
            "message": {
                "role": "assistant",
                "content": "\u0411\u043e\u043b\u0433\u0430\u0440\u0438\u044f \u2014 \u044d\u0442\u043e \u0441\u0442\u0440\u0430\u043d\u0430 \u0432 \u0415\u0432\u0440\u043e\u043f\u0435\u0439\u0441\u043a\u043e\u0439 \u0447\u0430\u0441\u0442\u0438 \u042e\u0436\u043d\u043e\u0433\u043e \u0444\u043b\u043e\u0442\u0430, \u0438\u0437\u0432\u0435\u0441\u0442\u043d\u0430\u044f \u043a\u0430\u043a \"\u0441\u0442\u0440\u0430\u043d\u0430-\u043f\u043e\u0441\u043b\u0435\u0434\u043d\u044f\u044f\" \u043f\u043e \u0447\u0438\u0441\u043b\u0443 \u0431\u043e\u0440\u043e\u0434\u0430\u0432\u043e\u043a (\u043f\u0440\u0438\u043c\u0435\u0440\u043d\u043e 500 \u0442\u044b\u0441.). \u0412"
}
~ $ cat ~/AI/engine.log | tail -n 50
[2/7] Hardware Detection...
[3/7] Thermal Manager...
2026-03-31 18:01:49,598 | [THERMAL] ThermalManager запущен (warn=45.0°C critical=48.0°C)
[4/7] Cactus Engine...
2026-03-31 18:01:50,600 | [CACTUS] Загружена libcactus_android.so (41MB)
2026-03-31 18:01:50,600 | [CACTUS] API: cactus_init / cactus_complete / cactus_destroy
2026-03-31 18:01:50,600 | [CACTUS] Загружаю модель: qwen3-1.7b-int4 ...
2026-03-31 18:01:51,200 | [CACTUS] Модель загружена: qwen3-1.7b-int4
[5/7] Secure Sandbox...
[6/7] Network Packet + HMAC...
[7/7] NetworkStack (необязательный)...
2026-03-31 18:01:51,202 | [NETWORK] NetworkStack запущен (UDP:45454 TCP:45455)
╔══════════════════════════════════════════════════════════════╗
║  ✅  Все компоненты OK  —  Engine v4.0 готов к работе        ║
╚══════════════════════════════════════════════════════════════╝
🚀 Запуск HTTP сервера на порту 8080...
2026-03-31 18:01:51,203 | [INFO] Scheduler запущен (2 воркеров)
2026-03-31 18:01:51,208 | [INFO] HTTP API запущен: http://127.0.0.1:8080
2026-03-31 18:01:51,208 | [INFO]   GET  /health
2026-03-31 18:01:51,208 | [INFO]   POST /v1/chat/completions
2026-03-31 18:05:39,726 | [CACTUS] Инференс: 4.22s · 5.2 tok/s
2026-03-31 18:08:59,308 | [CACTUS] Инференс: 25.48s · 6.3 tok/s
2026-03-31 18:11:44,070 | [CACTUS] Инференс: 6.41s · 6.4 tok/s
2026-03-31 18:35:07,176 | [CACTUS] Инференс: 28.74s · 6.0 tok/s
2026-03-31 19:22:21,604 | [CACTUS] Инференс: 4.06s · 5.7 tok/s
2026-03-31 19:25:26,554 | [CACTUS] Инференс: 11.86s · 6.5 tok/s
2026-03-31 19:25:54,170 | [CACTUS] Инференс: 10.83s · 6.8 tok/s
~ $
mem
curl -s http://127.0.0.1:8080/v1/chat/completions   -H "Content-Type: application/json"   -d '{
    "model":"qwen3-0.6b-int8",
    "messages":[{"role":"user","content":"/nothink Напиши 3 факта о Болгарии"}],
    "max_tokens":60
  }'
curl -s http://127.0.0.1:8080/v1/chat/completions   -H "Content-Type: application/json"   -d '{
    "model":"qwen3-0.6b-int8",
    "messages":[{"role":"user","content":"/nothink Напиши 3 факта о Болгарии"}],
    "max_tokens":60
  }' | python3 -m json.tool
cat ~/AI/engine.log | tail -n 50
find ~ -name "*engine*.py" 2>/dev/null
find ~ -name "*cactus*.py" 2>/dev/null
mem
curl -s http://127.0.0.1:8080/v1/chat/completions   -H "Content-Type: application/json"   -d '{
    "model":"qwen3-0.6b-int8",
    "messages":[{"role":"user","content":"/nothink 2+2"}],
    "max_tokens":10
  }'
mem
cat > ~/test_v1.py << 'EOF'
import ctypes, json, time
from pathlib import Path

# Новый кактус v1
lib = ctypes.CDLL(str(Path.home() / "AI/libcactus-poco-x3pro.so"))

# v1 API: cactus_init принимает 2 аргумента (не 3!)
lib.cactus_init.argtypes = [ctypes.c_char_p, ctypes.c_int]
lib.cactus_init.restype = ctypes.c_void_p
lib.cactus_complete.argtypes = [
    ctypes.c_void_p, ctypes.c_char_p, ctypes.c_char_p,
    ctypes.c_int, ctypes.c_char_p, ctypes.c_char_p,
    ctypes.c_void_p, ctypes.c_void_p
]
lib.cactus_complete.restype = ctypes.c_int
lib.cactus_destroy.argtypes = [ctypes.c_void_p]

print("Загружаю модель...")
h = lib.cactus_init(
    str(Path.home() / "AI/cactus-models/qwen3-0.6b-int8").encode(),
    2048
)
print(f"Handle: {h}")

if not h:
    print("❌ Модель не загрузилась — возможно API другой")
else:
    msgs = json.dumps([{"role":"user","content":"/nothink 2+2=?"}]).encode()
    opts = json.dumps({"max_tokens": 20}).encode()
    buf = ctypes.create_string_buffer(65536)
    t0 = time.time()
    lib.cactus_complete(h, msgs, buf, 65536, opts, None, None, None)
    t1 = time.time()
    print(f"Сырой ответ: {buf.value[:200]}")
    print(f"Время: {t1-t0:.2f}s")
    lib.cactus_destroy(h)
EOF

python3 ~/test_v1.py
exit
tail -30 ~/AI/engine.log
# Найдём и убьём всё на порту 8080:
ps aux | grep core_engine | grep -v grep | awk '{print $1}' | xargs kill -9 2>/dev/null
sleep 3
# Проверяем:
ps aux | grep core_engine | grep -v grep || echo "✅ Чисто"
# Запускаем:
python3 ~/WishBridge/core_engine.py --serve > ~/AI/engine.log 2>&1 &
sleep 15
tail -5 ~/AI/engine.log
kill -9 11565
sleep 3
ps aux | grep core_engine | grep -v grep || echo "✅ Чисто"
python3 ~/WishBridge/core_engine.py --serve > ~/AI/engine.log 2>&1 &
sleep 15
tail -3 ~/AI/engine.log
✅ Движок запущен! Тестируем роутинг:
echo "=== FAST (0.6b по умолчанию) ===" 
curl -s http://127.0.0.1:8080/v1/chat/completions   -H "Content-Type: application/json"   -d '{"messages":[{"role":"user","content":"/nothink Привет!"}],"max_tokens":15}'   | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['choices'][0]['message']['content']); print('TPS:',d.get('decode_tps'))"
echo ""
echo "=== SMART (1.7b по запросу) ==="
curl -s http://127.0.0.1:8080/v1/chat/completions   -H "Content-Type: application/json"   -d '{"model":"qwen3-1.7b-int4","messages":[{"role":"user","content":"/nothink Привет!"}],"max_tokens":15}'   | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['choices'][0]['message']['content']); print('TPS:',d.get('decode_tps'))"
echo ""
grep "ROUTER" ~/AI/engine.log
# Проверяем какая модель загружена в движке:
grep "model" ~/AI/engine.log | head -3
# Тест только скорости — короткий ответ:
time curl -s http://127.0.0.1:8080/v1/chat/completions   -H "Content-Type: application/json"   -d '{"messages":[{"role":"user","content":"/nothink 2+2=?"}],"max_tokens":10}'   | python3 -c "
import sys,json
d=json.load(sys.stdin)
print('Ответ:',d['choices'][0]['message']['content'])
print('TPS:',d.get('decode_tps'))
"
grep -n "model\|switch\|load" ~/WishBridge/core_engine.py | grep -i "switch\|reload\|change" | head -10
grep -n "chat/completions\|def.*handle\|def.*complete\|model_path\|MODEL"   ~/WishBridge/core_engine.py | head -20
pkg install vulkan-tools -y 2>/dev/null
vulkaninfo 2>/dev/null | grep -i "deviceName\|adreno" || echo "Vulkan недоступен"
e' to see them.
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
vulkan-tools is already the newest version (1.4.347).
0 upgraded, 0 newly installed, 0 to remove and 8 not upgraded.
        deviceName        = Turnip Adreno (TM) 640
~ $
sed -n '559,580p' ~/WishBridge/core_engine.py
echo "---"
sed -n '821,870p' ~/WishBridge/core_engine.py
sed -n '855,870p' ~/WishBridge/core_engine.py
sed -n '848,856p' ~/WishBridge/core_engine.py
# Смотрим строку с body.get("messages"):
sed -n '835,850p' ~/WishBridge/core_engine.py
cp ~/WishBridge/core_engine.py ~/WishBridge/core_engine_backup_$(date +%H%M).py
cat >> /tmp/routing_patch.py << 'PATCH'
import re as _re

# Читаем файл
f = open("/data/data/com.termux/files/home/WishBridge/core_engine.py", "r")
code = f.read()
f.close()

old = '''        try:
            text, tps = self.sched.submit_sync(messages, max_tokens, temperature)'''

new = '''        # === DYNAMIC MODEL ROUTING ===
        requested_model = body.get("model", "")
        user_text = " ".join(m.get("content","") for m in messages if m.get("role")=="user")
        
        # Определяем нужную модель
        use_heavy = (
            requested_model in ("qwen3-1.7b-int4", "heavy", "smart") or
            "/smart" in user_text or "/code" in user_text or
            len(user_text) > 500
        )
        
        target_model = (
            CONFIG.models_dir / "qwen3-1.7b-int4" if use_heavy
            else CONFIG.models_dir / "qwen3-0.6b-int8"
        )
        
        # Переключаем если нужно
        current = getattr(self.sched.engine, "_current_model", None)
        if target_model.exists() and str(target_model) != str(current):
            try:
                self.sched.engine.load_model(str(target_model))
                self.sched.engine._current_model = target_model
                log(f"[ROUTER] Модель → {target_model.name}", "INFO")
            except Exception as re:
                log(f"[ROUTER] Ошибка переключения: {re}", "WARN")
        # === END ROUTING ===

        try:
            text, tps = self.sched.submit_sync(messages, max_tokens, temperature)'''

if old in code:
    code = code.replace(old, new)
    open("/data/data/com.termux/files/home/WishBridge/core_engine.py", "w").write(code)
    print("✅ Патч применён")
else:
    print("❌ Строка не найдена")
PATCH

python3 /tmp/routing_patch.py
cat >> /tmp/routing_patch.py << 'PATCH'
import re as _re

# Читаем файл
f = open("/data/data/com.termux/files/home/WishBridge/core_engine.py", "r")
code = f.read()
f.close()

old = '''        try:
            text, tps = self.sched.submit_sync(messages, max_tokens, temperature)'''

new = '''        # === DYNAMIC MODEL ROUTING ===
        requested_model = body.get("model", "")
        user_text = " ".join(m.get("content","") for m in messages if m.get("role")=="user")
        
        # Определяем нужную модель
        use_heavy = (
            requested_model in ("qwen3-1.7b-int4", "heavy", "smart") or
            "/smart" in user_text or "/code" in user_text or
            len(user_text) > 500
        )
        
        target_model = (
            CONFIG.models_dir / "qwen3-1.7b-int4" if use_heavy
            else CONFIG.models_dir / "qwen3-0.6b-int8"
        )
        
        # Переключаем если нужно
        current = getattr(self.sched.engine, "_current_model", None)
        if target_model.exists() and str(target_model) != str(current):
            try:
                self.sched.engine.load_model(str(target_model))
                self.sched.engine._current_model = target_model
                log(f"[ROUTER] Модель → {target_model.name}", "INFO")
            except Exception as re:
                log(f"[ROUTER] Ошибка переключения: {re}", "WARN")
        # === END ROUTING ===

        try:
            text, tps = self.sched.submit_sync(messages, max_tokens, temperature)'''

if old in code:
    code = code.replace(old, new)
    open("/data/data/com.termux/files/home/WishBridge/core_engine.py", "w").write(code)
    print("✅ Патч применён")
else:
    print("❌ Строка не найдена")
PATCH

python3 /tmp/routing_patch.py
python3 << 'PATCH'
code = open("/data/data/com.termux/files/home/WishBridge/core_engine.py").read()

old = '''        try:
            text, tps = self.sched.submit_sync(messages, max_tokens, temperature)'''

new = '''        # === DYNAMIC MODEL ROUTING ===
        requested_model = body.get("model", "")
        user_text = " ".join(m.get("content","") for m in messages if m.get("role")=="user")
        use_heavy = (
            requested_model in ("qwen3-1.7b-int4", "heavy", "smart") or
            "/smart" in user_text or "/code" in user_text or
            len(user_text) > 500
        )
        target_model = (
            CONFIG.models_dir / "qwen3-1.7b-int4" if use_heavy
            else CONFIG.models_dir / "qwen3-0.6b-int8"
        )
        current = getattr(self.sched.engine, "_current_model", None)
        if target_model.exists() and str(target_model) != str(current):
            try:
                self.sched.engine.load_model(str(target_model))
                self.sched.engine._current_model = target_model
                log(f"[ROUTER] Модель → {target_model.name}", "INFO")
            except Exception as re:
                log(f"[ROUTER] Ошибка переключения: {re}", "WARN")
        # === END ROUTING ===

        try:
            text, tps = self.sched.submit_sync(messages, max_tokens, temperature)'''

if old in code:
    open("/data/data/com.termux/files/home/WishBridge/core_engine.py","w").write(code.replace(old,new))
    print("✅ Патч применён")
else:
    print("❌ Строка не найдена — проверим вручную")
PATCH

mem
# Убиваем старый движок:
pkill -f core_engine 2>/dev/null
sleep 3
# Запускаем с новым патчем:
python3 ~/WishBridge/core_engine.py --serve > ~/AI/engine.log 2>&1 &
sleep 12
# Тест 1 — лёгкая модель (по умолчанию):
echo "=== FAST (0.6b) ===" 
curl -s http://127.0.0.1:8080/v1/chat/completions   -H "Content-Type: application/json"   -d '{"messages":[{"role":"user","content":"/nothink Привет!"}],"max_tokens":15}'   | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['choices'][0]['message']['content'])"
# Тест 2 — тяжёлая модель по команде:
echo "=== SMART (1.7b) ==="
curl -s http://127.0.0.1:8080/v1/chat/completions   -H "Content-Type: application/json"   -d '{"model":"qwen3-1.7b-int4","messages":[{"role":"user","content":"/nothink Привет!"}],"max_tokens":15}'   | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['choices'][0]['message']['content'])"
# Смотрим лог роутера:
grep "ROUTER" ~/AI/engine.log
