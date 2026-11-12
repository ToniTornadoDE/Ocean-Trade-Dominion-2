#!/usr/bin/env python3
# PROTOTYPE - NOT FOR PRODUCTION
"""Liefert build/ ohne Cache aus, fuehrt das Versuchsprotokoll und nimmt Ergebnisse an.
Das Protokoll liegt bewusst auf dem Server: Es darf nicht im geprueften Speicher stehen.
HTTP auf 127.0.0.1 (Secure Context fuer Chromium), HTTPS im Heimnetz fuer das iPhone.
Aufruf: server.py HTTP_PORT HTTPS_PORT CERT KEY"""
import datetime
import functools
import http.server
import json
import pathlib
import ssl
import sys
import threading
import urllib.parse

HIER = pathlib.Path(__file__).resolve().parent
ERGEBNISSE = HIER / "ergebnisse"
LEDGER = ERGEBNISSE / "ledger.jsonl"
MAX_BYTES = 200_000
SPERRE = threading.Lock()


class H(http.server.SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header("Cache-Control", "no-store")
        super().end_headers()

    def _json(self, daten):
        roh = json.dumps(daten).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(roh)))
        self.end_headers()
        self.wfile.write(roh)

    def do_GET(self):
        teile = urllib.parse.urlsplit(self.path)
        if teile.path == "/ledger":
            ziel = urllib.parse.parse_qs(teile.query).get("ziel", [""])[0]
            zeilen = []
            with SPERRE:
                if LEDGER.exists():
                    for z in LEDGER.read_text(encoding="utf-8").splitlines():
                        zeile = json.loads(z)
                        if zeile.get("ziel") == ziel:
                            zeilen.append(zeile)
            self._json(zeilen)
            return
        if teile.path == "/manifest.json":
            roh = (HIER / "manifest.json").read_bytes()
            self.send_response(200)
            self.send_header("Content-Type", "application/manifest+json")
            self.send_header("Content-Length", str(len(roh)))
            self.end_headers()
            self.wfile.write(roh)
            return
        super().do_GET()

    def do_POST(self):
        n = int(self.headers.get("Content-Length", 0))
        if self.path not in ("/ergebnis", "/ledger") or not 0 < n <= MAX_BYTES:
            self.send_error(400)
            return
        roh = self.rfile.read(n)
        ERGEBNISSE.mkdir(exist_ok=True)
        if self.path == "/ledger":
            zeile = json.loads(roh)
            zeile["server_ts"] = datetime.datetime.now().isoformat()
            with SPERRE, LEDGER.open("a", encoding="utf-8") as f:
                f.write(json.dumps(zeile) + "\n")
        else:
            stempel = datetime.datetime.now().strftime("%Y%m%d-%H%M%S-%f")
            (ERGEBNISSE / f"{stempel}.json").write_bytes(roh)
            print("ERGEBNIS angekommen von", self.client_address[0], flush=True)
        self.send_response(204)
        self.end_headers()

    def log_message(self, *args):
        pass


def main():
    http_port, https_port, cert, key = int(sys.argv[1]), int(sys.argv[2]), sys.argv[3], sys.argv[4]
    handler = functools.partial(H, directory=str(HIER / "build"))
    lokal = http.server.ThreadingHTTPServer(("127.0.0.1", http_port), handler)
    threading.Thread(target=lokal.serve_forever, daemon=True).start()
    netz = http.server.ThreadingHTTPServer(("0.0.0.0", https_port), handler)
    ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    ctx.load_cert_chain(cert, key)
    netz.socket = ctx.wrap_socket(netz.socket, server_side=True)
    print("bereit", flush=True)
    netz.serve_forever()


if __name__ == "__main__":
    main()
