#!/usr/bin/env python3
# PROTOTYPE - NOT FOR PRODUCTION
"""Liefert web/ ohne Cache aus und nimmt Zaehlerereignisse (/ledger) und Berichte (/ergebnis) an.
HTTP auf 127.0.0.1 (Desktop-Pruefung), HTTPS im Heimnetz fuer das iPhone.
Aufruf: server.py HTTP_PORT HTTPS_PORT CERT KEY   (Cert aus ../simulationskern-spike3-2026-11-09/cert/)"""
import datetime, functools, http.server, json, pathlib, ssl, sys, threading

HIER = pathlib.Path(__file__).resolve().parent
ERG = HIER / "ergebnisse"
LEDGER = ERG / "ledger.jsonl"
SPERRE = threading.Lock()


class H(http.server.SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header("Cache-Control", "no-store")
        super().end_headers()

    def do_POST(self):
        n = int(self.headers.get("Content-Length", 0))
        if self.path not in ("/ergebnis", "/ledger") or not 0 < n <= 200_000:
            self.send_error(400)
            return
        roh = self.rfile.read(n)
        ERG.mkdir(exist_ok=True)
        jetzt = datetime.datetime.now()
        if self.path == "/ledger":
            try:
                zeile = json.loads(roh)
            except ValueError:
                self.send_error(400)
                return
            zeile["server_ts"] = jetzt.isoformat()
            zeile["server_ms"] = int(jetzt.timestamp() * 1000)
            with SPERRE, LEDGER.open("a", encoding="utf-8") as f:
                f.write(json.dumps(zeile) + "\n")
        else:
            (ERG / f"bericht-{jetzt.strftime('%Y%m%d-%H%M%S-%f')}.json").write_bytes(roh)
        self.send_response(204)
        self.end_headers()

    def log_message(self, *args):
        pass


def main():
    hp, sp, cert, key = int(sys.argv[1]), int(sys.argv[2]), sys.argv[3], sys.argv[4]
    handler = functools.partial(H, directory=str(HIER / "web"))
    lokal = http.server.ThreadingHTTPServer(("127.0.0.1", hp), handler)
    threading.Thread(target=lokal.serve_forever, daemon=True).start()
    netz = http.server.ThreadingHTTPServer(("0.0.0.0", sp), handler)
    ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    ctx.load_cert_chain(cert, key)
    netz.socket = ctx.wrap_socket(netz.socket, server_side=True)
    print("bereit", flush=True)
    netz.serve_forever()


if __name__ == "__main__":
    main()
