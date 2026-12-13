## Smoke-Lauf der Brücke `idb_bruecke.js` im Browser (Spielstand-Story 025 und 026, ADR-0002 §2–§5, §17, §18).
## Die Szene lädt das Brücken-Skript zur Laufzeit aus `res://` (`FileAccess.get_file_as_string` und
## `JavaScriptBridge.eval`) und prüft in Chromium:
## - `laden`: Skript aus dem Export lesbar, `LWBruecke` danach vorhanden.
## - `keine_datenbank`: `open` wirft, und `open` scheitert mit VersionError: beides meldet `keine_datenbank`.
## - `oeffnen`: Datenbank `linienwerk_spielstand` mit den Stores `klein`, `journal`, `plaetze`.
## - `beanspruchen`: Generation +1, beide Wächterkopien, Marke `ersetzen_offen` lesen und löschen,
##   bei `ersetzen_marke` mit neuer Generation schreiben; Antwortbytes.
## - `bigint`: Generation 2^53+1 wird exakt erhöht, 2^63-1 und ein beschädigter Eintrag scheitern ohne Schreiben.
## - `schreiben` (Story 026): Wächter desselben Stores gelesen; niedrigere eigene Generation ergibt
##   `woanders_geoeffnet` ohne Schreiben; Journal-Schlüssel mit 16 Byte binär, sonst Text; leerer Wert.
## - `bestaetigung` (Story 026): `ok` nur nach `oncomplete` (Wert danach lesbar); `onerror` und `onabort`
##   ergeben `gescheitert`, `QuotaExceededError` (geworfen oder als Abbruchfehler) `speicher_voll`.
## - `loeschen_bis` (Story 026): löscht im Journal bis einschließlich Grenze, Text-Schlüssel bleiben.
## - `lesen_alle` (Story 026): ein Base64-Text im Format `AdapterFormat`, leerer Store ergibt `""`.
## - `callback` (Story 026): ein Callback aus `JavaScriptBridge.create_callback` erhält genau ein
##   Argument, ein Array mit drei Feldern.
## - `antworten` (Review 026): jeder Auftrag erhält genau eine Antwort (Zähler `BS.anzahl`).
## - `durability`: jede Lese-Schreib-Transaktion bittet um `durability: 'strict'`.
## Die Szene läuft nur im Preset `testbau`, erreichbar über `?szene=bruecke`. Der Lauf zeigt jede
## Prüfung an und schreibt `BRUECKE_SMOKE: ...` in die Konsole. Die statischen Funktionen sind
## reine Logik und laufen headless in gdUnit.
extends Control

## Pfad des Brücken-Skripts im Export.
const BRUECKE_PFAD: String = "res://src/spielstand/adapter/idb_bruecke.js"
## Größter int64.
const INT64_MAX: int = 9223372036854775807
## Erste Zahl, die eine JS-Number nicht mehr genau hält (2^53 + 1).
const ZAHL_2_53_PLUS_1: int = 9007199254740993
## Namen der Prüfungen in Reihenfolge der Konsolenausgabe.
const PRUEFUNGEN: Array[String] = ["laden", "keine_datenbank", "oeffnen", "beanspruchen", "bigint",
		"schreiben", "bestaetigung", "loeschen_bis", "lesen_alle", "callback", "antworten", "durability"]
## Wartegrenze je Schritt in Sekunden.
const WARTE_SEKUNDEN: float = 15.0
## Hilfsskript nur für den Test: Antworten sammeln, Datenbank säubern, füllen und lesen, Optionen
## von `transaction` mitschreiben. Die Brücke selbst bleibt frei von Testcode.
const HILFE_JS: String = """
window.BS = { antw: {}, anzahl: {}, fertig: false, json: "", optionen: [], roh: IDBDatabase.prototype.transaction };
(function () {
  const alt = IDBDatabase.prototype.transaction;
  IDBDatabase.prototype.transaction = function (stores, modus, opt) {
    if (modus === "readwrite") BS.optionen.push(JSON.stringify(opt === undefined ? null : opt));
    return alt.apply(this, arguments);
  };
  // Zählt je Auftrag die Antworten (Review 026: genau eine Antwort je Auftrag).
  BS.zaehle = function (a) { BS.anzahl[a[0]] = (BS.anzahl[a[0]] || 0) + 1; BS.antw[a[0]] = [a[1], a[2]]; };
  LWBruecke.antwortAn(BS.zaehle);
  function zahl(r) {
    if (r.result === undefined) return null;
    return r.result.byteLength === 8 ? new DataView(r.result).getBigInt64(0, false).toString() : "ungueltig";
  }
  function puffer(text) { const p = new ArrayBuffer(8); new DataView(p).setBigInt64(0, BigInt(text), false); return p; }
  BS.loesche = function () {
    BS.fertig = false; LWBruecke.schliessen();
    const r = indexedDB.deleteDatabase("linienwerk_spielstand");
    r.onsuccess = r.onerror = r.onblocked = function () { BS.fertig = true; };
  };
  BS.version2 = function () {
    BS.fertig = false;
    const r = indexedDB.open("linienwerk_spielstand", 2);
    r.onsuccess = function () { r.result.close(); BS.fertig = true; };
    r.onerror = function () { BS.fertig = true; };
  };
  BS.setze = function (gen, marke, beschaedigt) {
    BS.fertig = false;
    const t = BS.roh.call(LWBruecke.S.db, ["klein", "journal", "plaetze"], "readwrite");
    ["klein", "journal", "plaetze"].forEach(function (n) { t.objectStore(n).clear(); });
    if (gen !== null) t.objectStore("klein").put(beschaedigt ? new ArrayBuffer(3) : puffer(gen), "generation");
    if (marke !== null) t.objectStore("journal").put(puffer(marke), "ersetzen_offen");
    t.oncomplete = function () { BS.fertig = true; };
  };
  function hexZuBytes(h) {
    const b = new Uint8Array(h.length / 2);
    for (let i = 0; i < b.length; i++) b[i] = parseInt(h.substr(i * 2, 2), 16);
    return b;
  }
  function bytesZuHex(p) {
    return Array.from(new Uint8Array(p)).map(function (x) { return (x < 16 ? "0" : "") + x.toString(16); }).join("");
  }
  BS.fuelle = function (store, zeilen) {
    BS.fertig = false;
    const t = BS.roh.call(LWBruecke.S.db, [store], "readwrite");
    const os = t.objectStore(store);
    os.clear();
    zeilen.forEach(function (z) { os.put(hexZuBytes(z[2]).buffer, z[0] === "t" ? z[1] : hexZuBytes(z[1]).buffer); });
    t.oncomplete = function () { BS.fertig = true; };
  };
  BS.inhalt = function (store) {
    BS.fertig = false;
    const t = BS.roh.call(LWBruecke.S.db, [store], "readonly");
    const zeilen = [];
    const c = t.objectStore(store).openCursor();
    c.onsuccess = function () {
      const k = c.result;
      if (!k) return;
      zeilen.push((typeof k.key === "string" ? "t:" + k.key : "b:" + bytesZuHex(k.key)) + "=" + bytesZuHex(k.value));
      k.continue();
    };
    t.oncomplete = function () { BS.json = JSON.stringify(zeilen); BS.fertig = true; };
  };
  BS.stoerung = function (art) {
    const put = IDBObjectStore.prototype.put;
    IDBObjectStore.prototype.put = function (wert, schluessel) {
      IDBObjectStore.prototype.put = put;
      const t = this.transaction;
      if (art === "wirft_quota") throw new DOMException("voll", "QuotaExceededError");
      if (art === "onerror") return IDBObjectStore.prototype.add.call(this, wert, schluessel);
      const r = put.call(this, wert, schluessel);
      if (art === "abbruch_quota") {
        Object.defineProperty(t, "error", { get: function () { return new DOMException("voll", "QuotaExceededError"); } });
      }
      t.abort();
      return r;
    };
  };
  BS.lese = function () {
    BS.fertig = false;
    const t = BS.roh.call(LWBruecke.S.db, ["klein", "journal", "plaetze"], "readonly");
    const g = t.objectStore("klein").get("generation"), wj = t.objectStore("journal").get("waechter");
    const wp = t.objectStore("plaetze").get("waechter"), m = t.objectStore("journal").get("ersetzen_offen");
    t.oncomplete = function () { BS.json = JSON.stringify({ gen: zahl(g), wj: zahl(wj), wp: zahl(wp), marke: zahl(m) }); BS.fertig = true; };
  };
})();
"""

@onready var _anzeige: Label = %Anzeige

var _zeilen: PackedStringArray = []
var _auftrag: int = 0
var _ergebnis: Dictionary = {}
## Callback aus `JavaScriptBridge.create_callback`; muss leben, solange die Brücke ihn rufen kann.
var _callback: JavaScriptObject = null
var _callback_args: Array = []
## Auftrags-ID der Callback-Prüfung; ihre Antwort geht an GDScript, nicht an `BS`.
var _callback_auftrag: int = -1


func _ready() -> void:
	_zeige("Smoke-Lauf Brücke (Spielstand-Story 025)")
	if not OS.has_feature("web"):
		_zeige("NICHT GEMESSEN: IndexedDB und JavaScriptBridge gibt es nur im Web-Build.")
		print("BRUECKE_SMOKE: NICHT GEMESSEN (kein Web-Build)")
		return
	await _lauf()


# --- Reine Logik (headless prüfbar) ------------------------------------------

## Erwartete Antwortbytes des Beanspruchens: neue Generation (8 Byte BE), danach die gelesene
## Marke (8 Byte BE); `marke` -1 heißt "keine Marke gelesen".
static func erwartete_daten(generation: int, marke: int = -1) -> PackedByteArray:
	var daten: PackedByteArray = AdapterFormat.int_zu_bytes(generation)
	if marke >= 0:
		daten.append_array(AdapterFormat.int_zu_bytes(marke))
	return daten


## Vergleicht die Base64-Antwort mit den erwarteten Bytes. "" bei Bestanden, sonst der Befund.
static func befund_antwort(base64: String, erwartet: PackedByteArray) -> String:
	if base64.is_empty():
		return "keine Daten, erwartet %s" % erwartet.hex_encode()
	var bytes: PackedByteArray = Marshalls.base64_to_raw(base64)
	if bytes != erwartet:
		return "Daten %s, erwartet %s" % [bytes.hex_encode(), erwartet.hex_encode()]
	return ""


## Vergleicht den gelesenen Zustand (`BS.lese`, Dezimaltext oder null je Feld) mit dem erwarteten.
## `soll` hat die Schlüssel gen, wj, wp, marke (Zahl oder null). "" bei Bestanden.
static func befund_zustand(gelesen: Dictionary, soll: Dictionary) -> String:
	for feld: String in ["gen", "wj", "wp", "marke"]:
		var ist: String = "-" if gelesen.get(feld) == null else str(gelesen[feld])
		var erwartet: String = "-" if soll.get(feld) == null else str(soll[feld])
		if ist != erwartet:
			return "%s: gelesen %s, erwartet %s" % [feld, ist, erwartet]
	return ""


## Bewertet die gemerkten `transaction`-Optionen (JSON-Text je Lese-Schreib-Transaktion).
## "" bei Bestanden: mindestens eine Transaktion, jede mit durability "strict".
static func befund_durability(optionen: Array) -> String:
	if optionen.is_empty():
		return "keine Lese-Schreib-Transaktion beobachtet"
	for text: Variant in optionen:
		var opt: Variant = JSON.parse_string(str(text))
		if not opt is Dictionary or (opt as Dictionary).get("durability") != "strict":
			return "Transaktion ohne durability strict: %s" % str(text)
	return ""


## Base64 für die Brücke; ein leerer Puffer wird nie an `raw_to_base64` gegeben (ADR-0002 §5).
static func b64(bytes: PackedByteArray) -> String:
	return "" if bytes.is_empty() else Marshalls.raw_to_base64(bytes)


## JS-Aufruf `LWBruecke.schreiben`; `%d` bleibt für die Auftrags-ID stehen.
static func aufruf_schreiben(store: String, schluessel: PackedByteArray, daten: PackedByteArray,
		generation: int) -> String:
	return "LWBruecke.schreiben(%%d,'%s','%s','%s','%s')" % [store, b64(schluessel), b64(daten),
			b64(AdapterFormat.int_zu_bytes(generation))]


## JS-Aufruf `LWBruecke.loeschen_bis`; `%d` bleibt für die Auftrags-ID stehen.
static func aufruf_loeschen_bis(store: String, schluessel_bis: PackedByteArray, generation: int) -> String:
	return "LWBruecke.loeschen_bis(%%d,'%s','%s','%s')" % [store, b64(schluessel_bis),
			b64(AdapterFormat.int_zu_bytes(generation))]


## Zeile von `BS.inhalt` für einen Text-Schlüssel.
static func zeile_text(name: String, wert: PackedByteArray) -> String:
	return "t:%s=%s" % [name, wert.hex_encode()]


## Zeile von `BS.inhalt` für einen binären Schlüssel.
static func zeile_eintrag(schluessel: PackedByteArray, wert: PackedByteArray) -> String:
	return "b:%s=%s" % [schluessel.hex_encode(), wert.hex_encode()]


## Vergleicht den Inhalt eines Stores (Zeilen in Cursor-Reihenfolge) mit dem erwarteten. "" bei Gleichheit.
static func befund_inhalt(gelesen: Array, soll: Array) -> String:
	if gelesen != soll:
		return "Inhalt %s, erwartet %s" % [str(gelesen), str(soll)]
	return ""


## Prüft die Antwort von `lesen_alle`: leer erwartet heißt leerer Text ohne Dekodieren, sonst
## bytegleich und mit `AdapterFormat.antwort_lesen` lesbar. "" bei Bestanden.
static func befund_lesen(base64: String, soll: PackedByteArray) -> String:
	if soll.is_empty():
		return "" if base64 == "" else "Daten '%s' statt leerem Text" % base64
	var befund: String = befund_antwort(base64, soll)
	if befund != "":
		return befund
	if AdapterFormat.antwort_lesen(Marshalls.base64_to_raw(base64)) == null:
		return "Antwort nicht im Format AdapterFormat"
	return ""


## Bewertet den Aufruf des GDScript-Callbacks: genau ein Argument, ein Array mit drei Feldern.
static func befund_callback(anzahl: int, laenge: int) -> String:
	if anzahl != 1:
		return "%d Argumente statt 1" % anzahl
	if laenge != 3:
		return "Array mit %d Feldern statt 3" % laenge
	return ""


## Prüft den Antwortzähler: Jede Auftrags-ID 1..[param auftraege] außer [param ohne] hat genau
## eine Antwort. [param anzahl] kommt aus JSON (Schlüssel als Text). "" bei Bestanden.
static func befund_antworten(anzahl: Dictionary, auftraege: int, ohne: int) -> String:
	var fehler: PackedStringArray = []
	for id: int in range(1, auftraege + 1):
		if id == ohne:
			continue
		var n: int = int(anzahl.get(str(id), 0))
		if n != 1:
			fehler.append("%d:%d" % [id, n])
	return "" if fehler.is_empty() else "Aufträge mit anderer Anzahl Antworten: " + ", ".join(fehler)


# --- Szene (nur im Web-Build) -------------------------------------------------

func _lauf() -> void:
	var text: String = FileAccess.get_file_as_string(BRUECKE_PFAD)
	if text.is_empty():
		_melde("laden", "Brücken-Skript aus res:// nicht lesbar: " + BRUECKE_PFAD, "")
		_ende()
		return
	_js(text)
	if str(_js("typeof window.LWBruecke")) != "object":
		_melde("laden", "LWBruecke fehlt nach eval", "")
		_ende()
		return
	_js(HILFE_JS)
	_melde("laden", "", "%d Zeichen aus res://, eval" % text.length())

	await _bereinige()
	_melde("keine_datenbank", await _pruefe_keine_datenbank(), "open wirft; open scheitert mit VersionError")
	await _bereinige()
	var offen: Array = await _auftrag_senden("LWBruecke.oeffnen(%d)")
	var namen: String = str(_js("Array.from(LWBruecke.S.db.objectStoreNames).sort().join(',')"))
	var befund_offen: String = "" if offen[0] == "ok" and namen == "journal,klein,plaetze" else "Antwort %s, Stores '%s'" % [offen[0], namen]
	_melde("oeffnen", befund_offen, "Stores " + namen)
	if befund_offen != "":
		_ende()
		return
	_js("BS.optionen = []")

	var befund: String = await _pruefe_beanspruchen()
	_melde("beanspruchen", befund, "5 Fälle: leer, zweimal, mit Marke, Marke schreiben, Marke lesen")
	_melde("bigint", await _pruefe_bigint(), "2^53+1, 2^63-1, beschädigter Eintrag")
	_melde("schreiben", await _pruefe_schreiben(), "7 Fälle: plaetze, Wächter höher, leerer Wert, Journal 16 Byte, klein, Wächter klein, fremder Store")
	_melde("bestaetigung", await _pruefe_bestaetigung(), "Quota geworfen, Quota als Abbruch, onerror, abort, danach ok")
	_melde("loeschen_bis", await _pruefe_loeschen_bis(), "Wächter höher, bis Eintrag 2, fremder Store, 8-Byte-Grenze, bis 2^63-1")
	_melde("lesen_alle", await _pruefe_lesen_alle(), "journal mit Text-Schlüsseln und 4 Einträgen, klein, leer, fremder Store")
	_melde("callback", await _pruefe_callback(), "create_callback(func(args: Array))")
	for i: int in 30:
		await get_tree().process_frame
	var anzahl: Variant = JSON.parse_string(str(_js("JSON.stringify(BS.anzahl)")))
	_melde("antworten", befund_antworten(anzahl if anzahl is Dictionary else {}, _auftrag, _callback_auftrag),
			"%d Aufträge, genau eine Antwort je Auftrag" % _auftrag)
	var optionen: Array = JSON.parse_string(str(_js("JSON.stringify(BS.optionen)")))
	_melde("durability", befund_durability(optionen),
			"%d Transaktionen angefragt; Browser meldet durability=%s" % [optionen.size(), str(_js("LWBruecke.S.durability"))])
	_ende()


## Prüft `keine_datenbank` für einen werfenden `open` und für einen scheiternden `open` (VersionError).
func _pruefe_keine_datenbank() -> String:
	_js("window.__open = IDBFactory.prototype.open; IDBFactory.prototype.open = function () { throw new Error('gesperrt'); }")
	var a: Array = await _auftrag_senden("LWBruecke.oeffnen(%d)")
	_js("IDBFactory.prototype.open = window.__open")
	if a[0] != "keine_datenbank":
		return "open wirft: Antwort %s statt keine_datenbank" % a[0]
	_js("BS.version2()")
	await _warte("BS.fertig")
	var b: Array = await _auftrag_senden("LWBruecke.oeffnen(%d)")
	if b[0] != "keine_datenbank":
		return "VersionError: Antwort %s statt keine_datenbank" % b[0]
	return ""


## Fünf Fälle des Beanspruchens; liefert den ersten Befund oder "".
func _pruefe_beanspruchen() -> String:
	var fall: String = await _fall("leere Datenbank", "null,null", "LWBruecke.beanspruchen(%d,false)", "ok",
			erwartete_daten(1), {"gen": 1, "wj": 1, "wp": 1, "marke": null})
	if fall == "":
		fall = await _fall("zweites Beanspruchen", "", "LWBruecke.beanspruchen(%d,false)", "ok",
				erwartete_daten(2), {"gen": 2, "wj": 2, "wp": 2, "marke": null})
	if fall == "":
		fall = await _fall("Marke lesen und löschen", "'5','3'", "LWBruecke.beanspruchen(%d,false)", "ok",
				erwartete_daten(6, 3), {"gen": 6, "wj": 6, "wp": 6, "marke": null})
	if fall == "":
		fall = await _fall("ersetzen_marke schreibt Marke", "'5',null", "LWBruecke.beanspruchen(%d,true)", "ok",
				erwartete_daten(6), {"gen": 6, "wj": 6, "wp": 6, "marke": 6})
	if fall == "":
		fall = await _fall("geschriebene Marke wird gelesen und gelöscht", "", "LWBruecke.beanspruchen(%d,false)", "ok",
				erwartete_daten(7, 6), {"gen": 7, "wj": 7, "wp": 7, "marke": null})
	return fall


## Genauigkeit über 2^53 und die Fälle, in denen nichts geschrieben werden darf.
func _pruefe_bigint() -> String:
	var fall: String = await _fall("2^53+1", "'%d',null" % ZAHL_2_53_PLUS_1, "LWBruecke.beanspruchen(%d,false)", "ok",
			erwartete_daten(ZAHL_2_53_PLUS_1 + 1), {"gen": ZAHL_2_53_PLUS_1 + 1, "wj": ZAHL_2_53_PLUS_1 + 1, "wp": ZAHL_2_53_PLUS_1 + 1, "marke": null})
	if fall == "":
		fall = await _fall("2^63-1", "'%d','4'" % INT64_MAX, "LWBruecke.beanspruchen(%d,true)", "gescheitert",
				PackedByteArray(), {"gen": INT64_MAX, "wj": null, "wp": null, "marke": 4})
	if fall == "":
		fall = await _fall("beschädigter Eintrag", "'1',null,true", "LWBruecke.beanspruchen(%d,false)", "gescheitert",
				PackedByteArray(), {"gen": "ungueltig", "wj": null, "wp": null, "marke": null})
	return fall


## Schreiben mit Wächterprüfung je Store. Ausgang: Generation 5 in allen drei Wächtern.
func _pruefe_schreiben() -> String:
	_js("BS.setze('4',null)")
	await _warte("BS.fertig")
	var vorbereitung: Array = await _auftrag_senden("LWBruecke.beanspruchen(%d,false)")
	if vorbereitung[0] != "ok":
		return "Vorbereitung: Beanspruchen %s" % vorbereitung[0]
	var g5: PackedByteArray = AdapterFormat.int_zu_bytes(5)
	var w5: String = zeile_text("waechter", g5)
	var wert_a: PackedByteArray = AdapterFormat.int_zu_bytes(INT64_MAX)
	wert_a.append_array(AdapterFormat.int_zu_bytes(ZAHL_2_53_PLUS_1))
	var js_1: PackedByteArray = AdapterFormat.journal_schluessel(1, 5)
	var a: String = zeile_text("A", wert_a)
	var faelle: Array = [
		["plaetze A", aufruf_schreiben("plaetze", "A".to_utf8_buffer(), wert_a, 5), "ok", "plaetze", [a, w5]],
		["Wächter höher", aufruf_schreiben("plaetze", "B".to_utf8_buffer(), g5, 4), "woanders_geoeffnet", "plaetze", [a, w5]],
		["leerer Wert, Generation 6", aufruf_schreiben("plaetze", "B".to_utf8_buffer(), PackedByteArray(), 6), "ok", "plaetze", [a, "t:B=", w5]],
		["Journal 16 Byte", aufruf_schreiben("journal", js_1, PackedByteArray([1, 2, 3]), 5), "ok", "journal", [w5, zeile_eintrag(js_1, PackedByteArray([1, 2, 3]))]],
		["klein", aufruf_schreiben("klein", "zuletzt_aktiv".to_utf8_buffer(), g5, 5), "ok", "klein", [zeile_text("generation", g5), zeile_text("zuletzt_aktiv", g5)]],
		["Wächter klein höher", aufruf_schreiben("klein", "zielzeit".to_utf8_buffer(), g5, 4), "woanders_geoeffnet", "klein", [zeile_text("generation", g5), zeile_text("zuletzt_aktiv", g5)]],
		["fremder Store", aufruf_schreiben("fremd", "A".to_utf8_buffer(), g5, 5), "gescheitert", "", []],
	]
	return await _faelle(faelle)


## Bestätigung und Fehlerwege eines Schreibens auf plaetze B. Jede Störung gilt für genau ein `put`.
func _pruefe_bestaetigung() -> String:
	var g5: PackedByteArray = AdapterFormat.int_zu_bytes(5)
	var alt: PackedByteArray = "alt".to_utf8_buffer()
	var neu: PackedByteArray = "neu".to_utf8_buffer()
	var wert_a: PackedByteArray = AdapterFormat.int_zu_bytes(INT64_MAX)
	wert_a.append_array(AdapterFormat.int_zu_bytes(ZAHL_2_53_PLUS_1))
	var mit_alt: Array = [zeile_text("A", wert_a), zeile_text("B", alt), zeile_text("waechter", g5)]
	var mit_neu: Array = [zeile_text("A", wert_a), zeile_text("B", neu), zeile_text("waechter", g5)]
	var schreib_neu: String = aufruf_schreiben("plaetze", "B".to_utf8_buffer(), neu, 5)
	var faelle: Array = [
		["B alt", aufruf_schreiben("plaetze", "B".to_utf8_buffer(), alt, 5), "ok", "plaetze", mit_alt],
		["Quota geworfen", "BS.stoerung('wirft_quota');" + schreib_neu, "speicher_voll", "plaetze", mit_alt],
		["Quota als Abbruch", "BS.stoerung('abbruch_quota');" + schreib_neu, "speicher_voll", "plaetze", mit_alt],
		["onerror", "BS.stoerung('onerror');" + schreib_neu, "gescheitert", "plaetze", mit_alt],
		["abort", "BS.stoerung('abbruch');" + schreib_neu, "gescheitert", "plaetze", mit_alt],
		["ok nach oncomplete", schreib_neu, "ok", "plaetze", mit_neu],
	]
	return await _faelle(faelle)


## Kürzen des Journals; Text-Schlüssel bleiben.
func _pruefe_loeschen_bis() -> String:
	var g5: PackedByteArray = AdapterFormat.int_zu_bytes(5)
	var marke: String = zeile_text("ersetzen_offen", AdapterFormat.int_zu_bytes(3))
	var w5: String = zeile_text("waechter", g5)
	var e: Array = []
	for i: int in [1, 2, 3]:
		e.append(zeile_eintrag(AdapterFormat.journal_schluessel(i, 5), PackedByteArray([i])))
	_js("BS.fuelle('journal', %s)" % JSON.stringify([
		["t", "ersetzen_offen", AdapterFormat.int_zu_bytes(3).hex_encode()],
		["t", "waechter", g5.hex_encode()],
		["b", AdapterFormat.journal_schluessel(3, 5).hex_encode(), "03"],
		["b", AdapterFormat.journal_schluessel(1, 5).hex_encode(), "01"],
		["b", AdapterFormat.journal_schluessel(2, 5).hex_encode(), "02"]]))
	await _warte("BS.fertig")
	var bis_2: PackedByteArray = AdapterFormat.journal_schluessel(2, 5)
	var faelle: Array = [
		["Wächter höher", aufruf_loeschen_bis("journal", bis_2, 4), "woanders_geoeffnet", "journal", [marke, w5, e[0], e[1], e[2]]],
		["bis Eintrag 2", aufruf_loeschen_bis("journal", bis_2, 5), "ok", "journal", [marke, w5, e[2]]],
		["fremder Store", aufruf_loeschen_bis("plaetze", bis_2, 5), "gescheitert", "journal", [marke, w5, e[2]]],
		["8-Byte-Grenze", aufruf_loeschen_bis("journal", g5, 5), "gescheitert", "journal", [marke, w5, e[2]]],
		["bis 2^63-1", aufruf_loeschen_bis("journal", AdapterFormat.journal_schluessel(INT64_MAX, INT64_MAX), 5), "ok", "journal", [marke, w5]],
	]
	return await _faelle(faelle)


## Lesen aller Einträge im Format AdapterFormat.
func _pruefe_lesen_alle() -> String:
	var g5: PackedByteArray = AdapterFormat.int_zu_bytes(5)
	var drei: PackedByteArray = AdapterFormat.int_zu_bytes(3)
	var s_max: PackedByteArray = AdapterFormat.journal_schluessel(INT64_MAX, 5)
	var s_2_7: PackedByteArray = AdapterFormat.journal_schluessel(2, 7)
	var s_2_5: PackedByteArray = AdapterFormat.journal_schluessel(2, 5)
	var s_53: PackedByteArray = AdapterFormat.journal_schluessel(ZAHL_2_53_PLUS_1, 5)
	_js("BS.fuelle('journal', %s)" % JSON.stringify([
		["t", "waechter", g5.hex_encode()], ["b", s_max.hex_encode(), "ff"], ["b", s_2_7.hex_encode(), "02"],
		["t", "ersetzen_offen", drei.hex_encode()], ["b", s_2_5.hex_encode(), "01"], ["b", s_53.hex_encode(), "03"]]))
	await _warte("BS.fertig")
	var soll_journal: PackedByteArray = AdapterFormat.antwort_bauen({"ersetzen_offen": drei, "waechter": g5},
			[[s_2_5, PackedByteArray([1])], [s_2_7, PackedByteArray([2])], [s_53, PackedByteArray([3])], [s_max, PackedByteArray([255])]])
	var befund: String = await _lese_fall("journal", "journal", "ok", soll_journal)
	if befund == "":
		_js("BS.fuelle('klein', %s)" % JSON.stringify([["t", "zuletzt_aktiv", drei.hex_encode()], ["t", "generation", g5.hex_encode()]]))
		await _warte("BS.fertig")
		befund = await _lese_fall("klein", "klein", "ok", AdapterFormat.antwort_bauen({"generation": g5, "zuletzt_aktiv": drei}, []))
	if befund == "":
		_js("BS.fuelle('plaetze', [])")
		await _warte("BS.fertig")
		befund = await _lese_fall("leerer Store", "plaetze", "ok", PackedByteArray())
	if befund == "":
		befund = await _lese_fall("fremder Store", "fremd", "gescheitert", PackedByteArray())
	return befund


func _lese_fall(name: String, store: String, ergebnis_soll: String, soll: PackedByteArray) -> String:
	var antwort: Array = await _auftrag_senden("LWBruecke.lesen_alle(%%d,'%s')" % store)
	if antwort[0] != ergebnis_soll:
		return "%s: Ergebnis %s statt %s" % [name, antwort[0], ergebnis_soll]
	var befund: String = befund_lesen(str(antwort[1]), soll)
	return "" if befund == "" else "%s: %s" % [name, befund]


## Ruft einen Callback aus `create_callback` über die Brücke und zählt seine Argumente.
func _pruefe_callback() -> String:
	_callback_args = []
	_callback = JavaScriptBridge.create_callback(_auf_antwort)
	var bruecke: JavaScriptObject = JavaScriptBridge.get_interface("LWBruecke")
	bruecke.call("antwortAn", _callback)
	_auftrag += 1
	_callback_auftrag = _auftrag
	_js("LWBruecke.lesen_alle(%d,'klein')" % _auftrag)
	var ende: int = Time.get_ticks_msec() + int(WARTE_SEKUNDEN * 1000.0)
	while _callback_args.is_empty() and Time.get_ticks_msec() < ende:
		await get_tree().process_frame
	_js("LWBruecke.antwortAn(BS.zaehle)")
	if _callback_args.is_empty():
		return "Callback nicht gerufen"
	var laenge: int = -1
	if _callback_args[0] is JavaScriptObject:
		laenge = int((_callback_args[0] as JavaScriptObject).get("length"))
	return befund_callback(_callback_args.size(), laenge)


## Callback der Brücke: genau ein Parameter `args: Array` (ADR-0002 §3).
func _auf_antwort(args: Array) -> void:
	_callback_args = args


## Arbeitet Fälle [Name, Aufruf, Ergebnis, Store für BS.inhalt ("" ohne), erwarteter Inhalt] ab.
## Prüft Ergebnis, leere Daten und den Inhalt des Stores; liefert den ersten Befund oder "".
func _faelle(faelle: Array) -> String:
	for f: Array in faelle:
		var antwort: Array = await _auftrag_senden(str(f[1]))
		if antwort[0] != f[2]:
			return "%s: Ergebnis %s statt %s" % [f[0], antwort[0], f[2]]
		if str(antwort[1]) != "":
			return "%s: Daten in der Antwort: %s" % [f[0], antwort[1]]
		if str(f[3]) != "":
			_js("BS.inhalt('%s')" % f[3])
			await _warte("BS.fertig")
			var gelesen: Variant = JSON.parse_string(str(_js("BS.json")))
			var befund: String = befund_inhalt(gelesen if gelesen is Array else [], f[4] as Array)
			if befund != "":
				return "%s: %s" % [f[0], befund]
	return ""


## Ein Fall: Datenbank mit `setze_args` füllen (leer: Zustand bleibt, "null,null": leeren), Auftrag senden,
## Ergebnis, Antwortbytes und gelesenen Zustand prüfen. Liefert "" oder "<Fall>: <Befund>".
func _fall(name: String, setze_args: String, aufruf: String, ergebnis_soll: String,
		daten_soll: PackedByteArray, zustand_soll: Dictionary) -> String:
	if setze_args != "":
		_js("BS.setze(%s)" % setze_args)
		await _warte("BS.fertig")
	var antwort: Array = await _auftrag_senden(aufruf)
	if antwort[0] != ergebnis_soll:
		return "%s: Ergebnis %s statt %s" % [name, antwort[0], ergebnis_soll]
	if not daten_soll.is_empty():
		var befund: String = befund_antwort(str(antwort[1]), daten_soll)
		if befund != "":
			return "%s: %s" % [name, befund]
	elif str(antwort[1]) != "":
		return "%s: Daten trotz Scheitern: %s" % [name, str(antwort[1])]
	_js("BS.lese()")
	await _warte("BS.fertig")
	var gelesen: Variant = JSON.parse_string(str(_js("BS.json")))
	if not gelesen is Dictionary:
		return "%s: Zustand nicht lesbar" % name
	var zustand: String = befund_zustand(gelesen, zustand_soll)
	return "" if zustand == "" else "%s: %s" % [name, zustand]


## Räumt Datenbank und Verbindung ab, damit jeder Lauf bei null beginnt.
func _bereinige() -> void:
	_js("BS.loesche()")
	await _warte("BS.fertig")


## Sendet einen Auftrag (`%d` im Aufruf wird durch die Auftrags-ID ersetzt) und wartet auf die Antwort.
## Liefert [ergebnis, base64]; bei Zeitüberschreitung ["zeitueberschreitung", ""].
func _auftrag_senden(aufruf: String) -> Array:
	_auftrag += 1
	_js(aufruf % _auftrag)
	if not await _warte("BS.antw[%d]!==undefined" % _auftrag):
		return ["zeitueberschreitung", ""]
	var antwort: Array = JSON.parse_string(str(_js("JSON.stringify(BS.antw[%d])" % _auftrag)))
	return antwort


## Hält das Urteil einer Prüfung fest. `befund` "" heißt bestanden.
func _melde(name: String, befund: String, detail: String) -> void:
	_ergebnis[name] = befund == ""
	var urteil: String = "BESTANDEN" if befund == "" else "BEFUND, " + befund
	_zeige("%s: %s" % [name, urteil])
	print("BRUECKE_SMOKE: PRUEFUNG %s - %s | %s" % [name, urteil, detail])


## Gesamturteil: BESTANDEN nur, wenn alle Prüfungen bestanden sind.
func _ende() -> void:
	var gesamt: bool = PRUEFUNGEN.all(func(n: String) -> bool: return _ergebnis.get(n, false))
	var urteil: String = "BESTANDEN" if gesamt else "BEFUND"
	_zeige("Urteil: %s" % urteil)
	print("BRUECKE_SMOKE: ENDE urteil=%s" % urteil)


func _zeige(text: String) -> void:
	_zeilen.append(text)
	_anzeige.text = "\n".join(_zeilen)
	print(text)


func _js(code: String) -> Variant:
	return JavaScriptBridge.eval(code, true)


## Wartet, bis der JS-Ausdruck wahr ist; false bei Zeitüberschreitung.
func _warte(bedingung: String, sekunden: float = WARTE_SEKUNDEN) -> bool:
	var ende: int = Time.get_ticks_msec() + int(sekunden * 1000.0)
	while Time.get_ticks_msec() < ende:
		if bool(_js("!!(%s)" % bedingung)):
			return true
		await get_tree().process_frame
	return false
