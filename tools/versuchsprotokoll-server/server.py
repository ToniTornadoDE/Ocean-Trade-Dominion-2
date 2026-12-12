#!/usr/bin/env python3
"""Versuchsprotokoll-Server für den Abbruchtest am iPhone (Spielstand-Story 001).

Hilfswerkzeug unter tools/: liefert einen Web-Export ohne Cache aus und schreibt
je Versuch eine Protokolldatei. Es schreibt nur in das Protokollverzeichnis.
Das Protokoll liegt bewusst auf dem Server und nicht im geprüften Speicher.

HTTP lauscht auf 127.0.0.1 (für Chromium ein sicherer Kontext). HTTPS lauscht
auf 0.0.0.0 (für das iPhone) und startet nur, wenn Zertifikat und Schlüssel
angegeben sind. Die Zertifikatspfade sind Parameter; der Server bringt keins mit.

Aufruf siehe README.md in diesem Ordner.
"""
import argparse
import datetime
import functools
import http.server
import json
import pathlib
import re
import ssl
import sys
import threading

MAX_BYTES = 200_000
ID_MUSTER = re.compile(r"^[A-Za-z0-9_-]{1,80}$")
SPERRE = threading.Lock()


def sichere_id(roh):
    """Liefert die Versuchs-ID, wenn sie nur harmlose Zeichen enthält, sonst None."""
    return roh if isinstance(roh, str) and ID_MUSTER.match(roh) else None


def schreibe_protokoll(verzeichnis, zeile, jetzt=None):
    """Schreibt die Zeile in eine neue Datei <Zeitstempel>-<ID>.json und gibt ihren Namen zurück.

    Jede Zeile bekommt eine eigene Datei; eine bestehende wird nie überschrieben.
    """
    jetzt = jetzt or datetime.datetime.now()
    zeile = dict(zeile)
    zeile["server_ts"] = jetzt.isoformat()
    versuch = sichere_id(zeile.get("versuch"))
    if versuch is None:
        raise ValueError("Versuchs-ID fehlt oder enthält ungültige Zeichen")
    verzeichnis.mkdir(parents=True, exist_ok=True)
    stempel = jetzt.strftime("%Y%m%d-%H%M%S-%f")
    name = f"{stempel}-{versuch}.json"
    with SPERRE:
        with (verzeichnis / name).open("x", encoding="utf-8") as f:
            json.dump(zeile, f, ensure_ascii=False, indent=2)
    return name


class Handler(http.server.SimpleHTTPRequestHandler):
    protokoll_dir = None

    def end_headers(self):
        self.send_header("Cache-Control", "no-store")
        super().end_headers()

    def do_POST(self):
        laenge = int(self.headers.get("Content-Length", 0))
        if self.path != "/protokoll" or not 0 < laenge <= MAX_BYTES:
            self.send_error(400)
            return
        try:
            zeile = json.loads(self.rfile.read(laenge))
            if not isinstance(zeile, dict):
                raise ValueError("kein Objekt")
            name = schreibe_protokoll(self.protokoll_dir, zeile)
        except ValueError as fehler:  # json.JSONDecodeError ist ein ValueError
            self.send_error(400, str(fehler)[:100])
            return
        roh = json.dumps({"datei": name}).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(roh)))
        self.end_headers()
        self.wfile.write(roh)
        print("PROTOKOLL", name, "von", self.client_address[0], flush=True)

    def log_message(self, *args):
        pass


def main():
    p = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    p.add_argument("--root", required=True, help="Ordner des Web-Exports (mit index.html)")
    p.add_argument("--protokoll", required=True, help="Ordner für die Protokolldateien")
    p.add_argument("--http-port", type=int, default=8942)
    p.add_argument("--https-port", type=int, default=8943)
    p.add_argument("--cert", help="Zertifikat (PEM); ohne --cert und --key kein HTTPS")
    p.add_argument("--key", help="Schlüssel (PEM)")
    a = p.parse_args()
    if bool(a.cert) != bool(a.key):
        sys.exit("--cert und --key nur zusammen angeben")
    root = pathlib.Path(a.root).resolve()
    if not (root / "index.html").is_file():
        sys.exit(f"{root}/index.html fehlt: erst exportieren")

    class H(Handler):
        protokoll_dir = pathlib.Path(a.protokoll).resolve()

    handler = functools.partial(H, directory=str(root))
    lokal = http.server.ThreadingHTTPServer(("127.0.0.1", a.http_port), handler)
    threading.Thread(target=lokal.serve_forever, daemon=True).start()
    print(f"HTTP bereit auf http://127.0.0.1:{a.http_port}/", flush=True)
    if not a.cert:
        print("HTTPS aus (kein --cert)", flush=True)
        lokal.serve_forever()
        return
    netz = http.server.ThreadingHTTPServer(("0.0.0.0", a.https_port), handler)
    ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    ctx.load_cert_chain(a.cert, a.key)
    netz.socket = ctx.wrap_socket(netz.socket, server_side=True)
    print(f"HTTPS bereit auf Port {a.https_port}", flush=True)
    netz.serve_forever()


if __name__ == "__main__":
    main()
