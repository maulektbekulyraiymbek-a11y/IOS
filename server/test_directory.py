import json
import os
import secrets
import subprocess
import sys
import tempfile
import time
import unittest
import urllib.request
from urllib.error import HTTPError
from pathlib import Path


class DirectoryTest(unittest.TestCase):
    url = "http://127.0.0.1:3157/api/profiles"

    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        server = subprocess.Popen(
            [sys.executable, str(Path(__file__).with_name("evently.py"))],
            env=dict(os.environ, PORT="3157", EVENTLY_DB=folder.name + "/db"),
        )
        self.addCleanup(server.wait)
        self.addCleanup(server.terminate)
        for _ in range(50):
            try:
                self.request()
                return
            except OSError:
                time.sleep(.1)
        self.fail("Directory did not start")

    def request(self, key=None, data=None):
        req = urllib.request.Request(self.url)
        if key:
            req.data = json.dumps(data).encode()
            req.add_header("Authorization", "Bearer " + key)
        with urllib.request.urlopen(req, timeout=3) as response:
            return json.load(response)

    def test_profile_ownership(self):
        key, other = (secrets.token_urlsafe(33) for _ in range(2))
        profile = dict(title="Хостес", city="Алматы", events="Выставки", price=24000,
                       name="Демо", years=2, description="Встреча гостей", contact="demo@example.org")
        first = self.request(key, profile)
        self.assertEqual([first], self.request())
        self.request(other, None)
        self.assertEqual([first], self.request())
        edited = self.request(key, dict(profile, price=26000))
        self.assertEqual(edited["id"], first["id"])
        self.assertEqual(self.request(), [edited])
        with self.assertRaises(HTTPError) as exc:
            self.request(key, dict(profile, price=-1))
        self.assertEqual(exc.exception.code, 400)
        self.request(key)
        self.assertEqual(self.request(), [])


if __name__ == "__main__":
    unittest.main()
