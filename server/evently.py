"""Serve build/web and an optional, same-origin directory of professionals."""
import hashlib
import json
import os
from pathlib import Path
import re
import sqlite3
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer

ROOT = Path(__file__).resolve().parents[1]
DB = Path(os.getenv("EVENTLY_DB", ROOT / "profiles.sqlite3"))
ROLES = {"Ведущий мероприятий": "present", "Фотограф": "photo",
         "Диджей": "dj", "Организатор мероприятий": "host",
         "Видеограф": "video", "Мобилограф": "social", "Модель": "model", "Хостес": "welcome", "Вокалистка": "singer", "Кавер-группа": "guitar"}


def validate(data):
    if not isinstance(data, dict):
        raise ValueError
    row = {}
    for field, limit in dict(name=60, city=45, events=160, description=600, title=60, contact=90).items():
        value = data.get(field)
        if not isinstance(value, str) or not 1 <= len(value.strip()) <= limit:
            raise ValueError
        row[field] = value.strip()
    for field, limit in dict(years=80, price=100000000).items():
        value = data.get(field)
        if type(value) not in (int, float) or not 0 <= value <= limit or int(value) != value:
            raise ValueError
        row[field] = int(value)
    return dict(row, kind="service", image=ROLES[row["title"]])


class Handler(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=str(ROOT / "build/web"), **kwargs)

    def reply(self, data, status=200):
        body = json.dumps(data, ensure_ascii=False).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Cache-Control", "no-store")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path != "/api/profiles":
            return super().do_GET()
        with sqlite3.connect(DB) as db:
            rows = db.execute("SELECT id, body FROM profiles ORDER BY id DESC")
            self.reply([dict(json.loads(body), id=i+10000) for i, body in rows])

    def do_POST(self):
        if self.path != "/api/profiles":
            return self.reply(None, 404)
        key = self.headers.get("Authorization", "")
        if not re.fullmatch(r"Bearer [A-Za-z0-9_=-]{44}", key):
            return self.reply(None, 401)
        owner = hashlib.sha256(key.encode()).hexdigest()
        try:
            size = int(self.headers.get("Content-Length", "0"))
            if not 1 <= size <= 16384:
                raise ValueError
            data = json.loads(self.rfile.read(size))
            row = validate(data) if data is not None else None
        except (ValueError, KeyError, RecursionError):
            return self.reply(None, 400)
        with sqlite3.connect(DB) as db:
            if row is None:
                db.execute("DELETE FROM profiles WHERE owner=?", (owner,))
            else:
                db.execute("INSERT INTO profiles(owner,body) VALUES (?,?) "
                           "ON CONFLICT(owner) DO UPDATE SET body=excluded.body",
                           (owner, json.dumps(row)))
                row["id"] = 10000 + db.execute("SELECT id FROM profiles WHERE owner=?", (owner,)).fetchone()[0]
        self.reply(row)


if __name__ == "__main__":
    with sqlite3.connect(DB) as connection:
        connection.execute("CREATE TABLE IF NOT EXISTS profiles("
                           "id INTEGER PRIMARY KEY AUTOINCREMENT, owner TEXT UNIQUE, body TEXT)")
    ThreadingHTTPServer((os.getenv("EVENTLY_HOST", "127.0.0.1"), int(os.getenv("PORT", "3000"))), Handler).serve_forever()
