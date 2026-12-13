## Smoke-Lauf der Brücke `idb_bruecke.js` im Browser (Spielstand-Story 025, ADR-0002 §2, §4, §17, §18).
## Die Szene lädt das Brücken-Skript zur Laufzeit aus `res://` (`FileAccess.get_file_as_string` und
## `JavaScriptBridge.eval`) und prüft in Chromium:
## - `laden`: Skript aus dem Export lesbar, `LWBruecke` danach vorhanden.
## - `keine_datenbank`: `open` wirft, und `open` scheitert mit VersionError: beides meldet `keine_datenbank`.
## - `oeffnen`: Datenbank `linienwerk_spielstand` mit den Stores `klein`, `journal`, `plaetze`.
## - `beanspruchen`: Generation +1, beide Wächterkopien, Marke `ersetzen_offen` lesen und löschen,
##   bei `ersetzen_marke` mit neuer Generation schreiben; Antwortbytes.
## - `bigint`: Generation 2^53+1 wird exakt erhöht, 2^63-1 und ein beschädigter Eintrag scheitern ohne Schreiben.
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
const PRUEFUNGEN: Array[String] = ["laden", "keine_datenbank", "oeffnen", "beanspruchen", "bigint", "durability"]
## Wartegrenze je Schritt in Sekunden.
const WARTE_SEKUNDEN: float = 15.0
## Hilfsskript nur für den Test: Antworten sammeln, Datenbank säubern, füllen und lesen, Optionen
## von `transaction` mitschreiben. Die Brücke selbst bleibt frei von Testcode.
const HILFE_JS: String = """
window.BS = { antw: {}, fertig: false, json: "", optionen: [], roh: IDBDatabase.prototype.transaction };
(function () {
  const alt = IDBDatabase.prototype.transaction;
  IDBDatabase.prototype.transaction = function (stores, modus, opt) {
    if (modus === "readwrite") BS.optionen.push(JSON.stringify(opt === undefined ? null : opt));
    return alt.apply(this, arguments);
  };
  LWBruecke.antwortAn(function (a) { BS.antw[a[0]] = [a[1], a[2]]; });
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


## Gesamturteil: BESTANDEN nur, wenn alle sechs Prüfungen bestanden sind.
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
