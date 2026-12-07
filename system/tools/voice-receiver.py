"""Motion Styles · приёмник озвучки из браузера (ElevenLabs в панели браузера не сохраняет файлы на диск).
Запуск:  python <плагин>/system/tools/voice-receiver.py video-projects/01-tema/voice [порт]
Слушает только 127.0.0.1:8765. В странице ElevenLabs:
  fetch(audio.src).then(r=>r.blob()).then(b=>fetch('http://127.0.0.1:8765/take1.mp3',{method:'POST',body:b}))
Файл сохраняется в указанную папку. Имя — из пути запроса (только буквы, цифры, _ - .).
"""
import os, re, sys
from http.server import BaseHTTPRequestHandler, HTTPServer

OUT = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else ".")
os.makedirs(OUT, exist_ok=True)


class H(BaseHTTPRequestHandler):
    def _cors(self):
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "POST, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "*")
        self.send_header("Access-Control-Allow-Private-Network", "true")

    def do_OPTIONS(self):
        self.send_response(204); self._cors(); self.end_headers()

    def do_POST(self):
        name = re.sub(r"[^\w.\-]", "", self.path.strip("/").split("?")[0]) or "voice.mp3"
        n = int(self.headers.get("Content-Length", 0))
        data = self.rfile.read(n)
        with open(os.path.join(OUT, name), "wb") as f:
            f.write(data)
        print("saved", name, len(data), "bytes", flush=True)
        self.send_response(200); self._cors(); self.end_headers(); self.wfile.write(b"ok")

    def log_message(self, *a):
        pass


class Exclusive(HTTPServer):
    # На Windows HTTPServer по умолчанию разрешает второй процесс на том же порту:
    # тогда файлы уходят СТАРОМУ приёмнику в чужую папку (так затёрлись дубли ролика 12). Запрещаем.
    allow_reuse_address = False


PORT = int(sys.argv[2]) if len(sys.argv) > 2 else 8765  # второй аргумент — свой порт, если 8765 занят
try:
    srv = Exclusive(("127.0.0.1", PORT), H)
except OSError:
    sys.exit(f"Порт {PORT} занят: где-то работает старый приёмник. Останови его или дай другой порт вторым аргументом.")
print(f"listening 127.0.0.1:{PORT} ->", OUT, flush=True)
srv.serve_forever()
