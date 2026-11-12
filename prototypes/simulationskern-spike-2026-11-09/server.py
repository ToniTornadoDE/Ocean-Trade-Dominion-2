#!/usr/bin/env python3
# PROTOTYPE - NOT FOR PRODUCTION
"""Liefert nur build/ aus und nimmt Ergebnisse an.
HTTP auf 127.0.0.1 (Secure Context fuer Chromium), HTTPS im Heimnetz fuer das iPhone.
Aufruf: server.py HTTP_PORT HTTPS_PORT CERT KEY"""
import datetime
import functools
import http.server
import pathlib
import ssl
import sys
import threading

HIER = pathlib.Path(__file__).resolve().parent
MAX_BYTES = 200_000


class H(http.server.SimpleHTTPRequestHandler):
    def do_POST(self):
        n = int(self.headers.get("Content-Length", 0))
        if self.path != "/ergebnis" or not 0 < n <= MAX_BYTES:
            self.send_error(400)
            return
        ziel = HIER / "ergebnisse"
        ziel.mkdir(exist_ok=True)
        stempel = datetime.datetime.now().strftime("%Y%m%d-%H%M%S-%f")
        (ziel / f"{stempel}.json").write_bytes(self.rfile.read(n))
        print("ERGEBNIS angekommen von", self.client_address[0], flush=True)
        self.send_response(204)
        self.end_headers()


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
