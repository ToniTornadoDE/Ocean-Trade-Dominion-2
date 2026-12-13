## Prüftest Brücke B (Spielstand-Story 024, ADR-0002 §3 und "Verification Required" 3 bis 5).
## Vier Prüfungen, je eine Protokollzeile:
## - `laden`: das Brücken-Skript lässt sich im Export aus `res://` lesen und mit eval ausführen.
## - `reihenfolge`: binäre IndexedDB-Schlüssel (Log-Index und Generation, je 8 Byte Big Endian)
##   kommen in numerischer Reihenfolge zurück; die Text-Schlüssel `waechter` und `ersetzen_offen`
##   stehen davor.
## - `bigint`: `DataView.getBigInt64` liest und vergleicht int64 bis 2^63-1 ohne Abweichung.
## - `laenge`: `Marshalls.raw_to_base64` liefert für n = 0, 1, 2, 3, 4, 1000 Byte 0, 4, 4, 4, 8,
##   1336 Zeichen (Spielstand AC-11), ohne Zeilenumbruch, und JS dekodiert sie zur Länge n zurück.
## Bytes gehen als Base64 über die Brücke (vorläufiger Entscheid aus Story 023).
## Die Szene läuft nur im Preset `testbau`, erreichbar über `?szene=schluessel`. Sie nutzt das
## Mini-Brücken-Skript `rollback_bruecke.js`, nicht die spätere `idb_bruecke.js`.
## Die statischen Funktionen sind reine Logik und laufen headless in gdUnit.
extends Control

## Pfad des Brücken-Skripts im Export.
const BRUECKE_PFAD: String = "res://tests/web/rollback_bruecke.js"
## Größter int64.
const INT64_MAX: int = 9223372036854775807
## Werte für Log-Index und Generation: Byte-Grenzen, 2^53 (Grenze der JS-Number), 2^62 und 2^63-1.
const WERTE: Array[int] = [
	0, 1, 255, 256, 65535, 65536, 4294967295, 4294967296,
	9007199254740991, 9007199254740993, 4611686018427387905, 9223372036854775806, INT64_MAX,
]
## Werte für den BigInt-Vergleich in der vorgesehenen Reihenfolge; die letzten beiden prüfen "=" und ">".
const BIGINT_FOLGE: Array[int] = [
	0, 1, 9007199254740991, 9007199254740992, 9007199254740993, 4611686018427387904,
	4611686018427387905, 9223372036854775806, INT64_MAX, INT64_MAX, 9223372036854775806,
]
## Blocklängen aus Spielstand AC-11 und die geforderten Base64-Längen.
const AC11_N: Array[int] = [0, 1, 2, 3, 4, 1000]
const AC11_SOLL: Array[int] = [0, 4, 4, 4, 8, 1336]
## Text-Schlüssel des Stores `journal`, wie sie IndexedDB ordnet (Text vor Binär, Text aufsteigend).
const TEXT_SCHLUESSEL: Array[String] = ["ersetzen_offen", "waechter"]
## Länge eines Journal-Schlüssels in Byte: Log-Index und Generation, je 8 Byte.
const SCHLUESSEL_BYTES: int = 16
## Namen der Prüfungen; zugleich Teil der Versuchskennung.
const PRUEFUNGEN: Array[String] = ["laden", "reihenfolge", "bigint", "laenge"]
## Art der Protokollzeile (eine je Prüfung und Lauf).
const ART_ZEILE: String = "bruecke_schluessel"
## Wartegrenze je Schritt in Sekunden.
const WARTE_SEKUNDEN: float = 15.0

@onready var _anzeige: Label = %Anzeige

var _zeilen: PackedStringArray = []
var _post_nr: int = 0


func _ready() -> void:
	_zeige("Prüftest Brücke B (Spielstand-Story 024)")
	if not OS.has_feature("web"):
		_zeige("NICHT GEMESSEN: IndexedDB und JavaScriptBridge gibt es nur im Web-Build.")
		print("SCHLUESSEL_BRUECKE: NICHT GEMESSEN (kein Web-Build)")
		return
	await _lauf()


# --- Reine Logik (headless prüfbar) ------------------------------------------

## `wert` als 8 Byte Big Endian (höchstes Byte zuerst); negative Werte als Zweierkomplement.
static func be8(wert: int) -> PackedByteArray:
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(8)
	for i: int in range(8):
		bytes[i] = (wert >> (56 - 8 * i)) & 0xFF
	return bytes


## Journal-Schlüssel: Log-Index (8 Byte Big Endian), dann Generation (8 Byte Big Endian).
static func schluessel_bytes(log_index: int, generation: int) -> PackedByteArray:
	return be8(log_index) + be8(generation)


## Alle Paare (Log-Index, Generation) aus `WERTE` mal `WERTE`, als `[index, generation]`.
## Die Reihenfolge ist absichtlich nicht sortiert (feste Streuung), damit Einfügen und
## Sortieren der Datenbank unterscheidbar bleiben.
static func einlege_reihenfolge() -> Array:
	var paare: Array = []
	var anzahl: int = WERTE.size() * WERTE.size()
	for i: int in range(anzahl):
		var k: int = (i * 7 + 5) % anzahl
		paare.append([WERTE[k / WERTE.size()], WERTE[k % WERTE.size()]])
	return paare


## Die erwartete Antwort von `schluesselLesen`: erst die Text-Schlüssel (`T:<name>`), dann
## je Paar `B:<Log-Index>:<Generation>` aufsteigend nach Log-Index, dann Generation.
static func erwartete_reihenfolge(paare: Array) -> PackedStringArray:
	var sortiert: Array = paare.duplicate()
	sortiert.sort_custom(func(a: Array, b: Array) -> bool:
		return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	var erwartet: PackedStringArray = PackedStringArray()
	for name: String in TEXT_SCHLUESSEL:
		erwartet.append("T:" + name)
	for paar: Array in sortiert:
		erwartet.append("B:%d:%d" % [paar[0], paar[1]])
	return erwartet


## Bewertet die Reihenfolge der Schlüssel aus IndexedDB. Ergebnis `{bestanden, befund}`; der
## Befund nennt die erste Abweichung oder die Längen.
static func bewerte_reihenfolge(erwartet: PackedStringArray, gelesen: Array) -> Dictionary:
	for i: int in range(mini(erwartet.size(), gelesen.size())):
		if str(gelesen[i]) != erwartet[i]:
			return {"bestanden": false, "befund": "Stelle %d: erwartet %s, gelesen %s" % [i, erwartet[i], gelesen[i]]}
	if gelesen.size() != erwartet.size():
		return {"bestanden": false, "befund": "%d Schlüssel gelesen statt %d" % [gelesen.size(), erwartet.size()]}
	return {"bestanden": true, "befund": ""}


## Bewertet die Antwort von `bigintPruefen`: `werte` (Dezimaltext je Eintrag von `folge`) und
## `vergleich` (`<`, `=`, `>` für benachbarte Werte). Ergebnis `{bestanden, befund}`.
static func bewerte_bigint(folge: Array[int], antwort: Dictionary) -> Dictionary:
	var werte: Array = antwort.get("werte", [])
	var vergleich: Array = antwort.get("vergleich", [])
	if werte.size() != folge.size() or vergleich.size() != folge.size() - 1:
		return {"bestanden": false, "befund": "Antwort unvollständig (%d Werte, %d Vergleiche)" % [werte.size(), vergleich.size()]}
	for i: int in range(folge.size()):
		if str(werte[i]) != str(folge[i]):
			return {"bestanden": false, "befund": "Wert %d: erwartet %d, JS las %s" % [i, folge[i], werte[i]]}
	for i: int in range(1, folge.size()):
		var soll: String = "<" if folge[i - 1] < folge[i] else ("=" if folge[i - 1] == folge[i] else ">")
		if str(vergleich[i - 1]) != soll:
			return {"bestanden": false, "befund": "Vergleich %d und %d: erwartet %s, JS sagte %s" % [i - 1, i, soll, vergleich[i - 1]]}
	return {"bestanden": true, "befund": ""}


## Länge des Base64-Texts mit Auffüllung für `n` Byte: 4 * aufrunden(n / 3).
static func base64_laenge_soll(n: int) -> int:
	return 4 * ((n + 2) / 3)


## Prüft einen Block der Länge `n`: Länge des Texts gegen `soll`, kein Zeilenumbruch, bei
## n = 1000 Endung "=" und die von JS zurückgelesene Bytelänge `js_bytes` gleich `n`. "" bei Bestanden.
static func befund_laenge(n: int, soll: int, text: String, js_bytes: int) -> String:
	if text.length() != soll:
		return "n=%d: Länge %d statt %d" % [n, text.length(), soll]
	if text.contains("\n") or text.contains("\r"):
		return "n=%d: Zeilenumbruch im Text" % n
	if n == 1000 and not text.ends_with("="):
		return "n=1000: Text endet nicht auf =, sondern auf '%s'" % text.right(2)
	if js_bytes != n:
		return "n=%d: JS dekodierte %d Byte" % [n, js_bytes]
	return ""


## Eine Protokollzeile je Prüfung. `detail` hält Messwerte, etwa die Auffüllung für n = 1, 2, 3.
static func protokollzeile(lauf: String, pruefung: String, zaehler: int, bewertung: Dictionary, detail: String, user_agent: String) -> Dictionary:
	return {
		"versuch": "schluessel-%s-%s" % [lauf, pruefung],
		"art": ART_ZEILE,
		"lauf": lauf,
		"pruefung": pruefung,
		"zaehler": zaehler,
		"bestanden": bool(bewertung["bestanden"]),
		"befund": str(bewertung["befund"]),
		"detail": detail,
		"user_agent": user_agent,
	}


## Urteil einer Prüfung in einem Lauf: "BESTANDEN", "BEFUND" oder "UNVOLLSTAENDIG" (Zeile fehlt).
## Gleiche Regel wie `auswerten.py --fall schluessel`.
static func werte_pruefung_aus(zeilen: Array, lauf: String, pruefung: String) -> String:
	var urteil: String = "UNVOLLSTAENDIG"
	for zeile: Variant in zeilen:
		if not zeile is Dictionary:
			continue
		var z: Dictionary = zeile
		if z.get("art") != ART_ZEILE or str(z.get("lauf")) != lauf or z.get("pruefung") != pruefung:
			continue
		if not bool(z.get("bestanden", false)):
			return "BEFUND"
		urteil = "BESTANDEN"
	return urteil


## Urteil eines Laufs: "BESTANDEN" nur, wenn alle vier Prüfungen bestehen; "BEFUND" bei
## mindestens einem Befund; sonst "UNVOLLSTAENDIG".
static func werte_lauf_aus(zeilen: Array, lauf: String) -> String:
	var urteile: Array[String] = []
	for pruefung: String in PRUEFUNGEN:
		urteile.append(werte_pruefung_aus(zeilen, lauf, pruefung))
	if urteile.has("BEFUND"):
		return "BEFUND"
	return "BESTANDEN" if urteile.all(func(u: String) -> bool: return u == "BESTANDEN") else "UNVOLLSTAENDIG"


# --- Szene (nur im Web-Build) -------------------------------------------------

## Der ganze Lauf: Skript laden, Zähler bestätigen, vier Prüfungen.
func _lauf() -> void:
	var bruecke_text: String = FileAccess.get_file_as_string(BRUECKE_PFAD)
	var laden: Dictionary = {"bestanden": false, "befund": "Brücken-Skript aus res:// nicht lesbar"}
	var laden_detail: String = "Weg: FileAccess.get_file_as_string(res://) + JavaScriptBridge.eval, nicht in die Seite eingebettet"
	if not bruecke_text.is_empty():
		laden_detail += "; %d Zeichen" % bruecke_text.length()
		_js(bruecke_text)
		if not await _warte("RB.S.bereit||RB.S.fehler") or str(_js("RB.S.fehler")) != "":
			laden["befund"] = "Skript lief, IndexedDB nicht bereit: " + str(_js("RB.S.fehler"))
		elif str(_js("typeof RB.schluesselOeffnen+typeof RB.bigintPruefen")) != "functionfunction":
			laden["befund"] = "Skript gelesen, aber RB-Funktionen fehlen nach eval"
		else:
			laden = {"bestanden": true, "befund": ""}
	if not laden["bestanden"]:
		_ende_fehler(str(laden["befund"]))
		return
	_js("RB.zaehlerErhoehen()")
	if not await _warte("RB.S.zaehlerFertig") or _js("RB.S.zaehler") == null:
		_ende_fehler("Lauf-Zähler nicht bestätigt: " + str(_js("RB.S.fehler")))
		return
	var zaehler: int = int(_js("RB.S.zaehler"))
	var lauf: String = str(int(Time.get_unix_time_from_system()))
	var user_agent: String = str(JSON.parse_string(str(_js("RB.umgebung()"))).get("user_agent", ""))
	_zeige("Lauf %s, Zähler %d" % [lauf, zaehler])
	print("SCHLUESSEL_BRUECKE: START lauf=%s" % lauf)

	var ergebnisse: Array = [
		["laden", laden, laden_detail],
		["reihenfolge"] + await _pruefe_reihenfolge(),
		["bigint"] + _pruefe_bigint(),
		["laenge"] + _pruefe_laenge(),
	]
	var urteile: Array = []
	for e: Array in ergebnisse:
		var zeile: Dictionary = protokollzeile(lauf, str(e[0]), zaehler, e[1], str(e[2]), user_agent)
		if await _post(zeile) == "":
			_ende_fehler("Protokollzeile (%s) nicht beim Server" % e[0])
			return
		var urteil: String = werte_pruefung_aus([zeile], lauf, str(e[0]))
		urteile.append(urteil)
		var text: String = urteil + (", Befund: " + str(e[1]["befund"]) if str(e[1]["befund"]) != "" else "")
		_zeige("%s: %s" % [e[0], text])
		print("SCHLUESSEL_BRUECKE: PRUEFUNG %s - %s | %s" % [e[0], text, e[2]])
	var gesamt: String = werte_lauf_aus(ergebnisse.map(func(e: Array) -> Dictionary:
		return protokollzeile(lauf, str(e[0]), zaehler, e[1], "", "")), lauf)
	_zeige("Urteil dieses Geräts: %s" % gesamt)
	print("SCHLUESSEL_BRUECKE: ENDE urteil=%s" % gesamt)


## Legt alle Schlüssel in gestreuter Reihenfolge ab, liest sie zurück und bewertet. Liefert `[Bewertung, Detail]`.
func _pruefe_reihenfolge() -> Array:
	var paare: Array = einlege_reihenfolge()
	var liste: Array = []
	for paar: Array in paare:
		liste.append(Marshalls.raw_to_base64(schluessel_bytes(paar[0], paar[1])))
	_js("RB.schluesselOeffnen()")
	if not await _warte("RB.S.sBereit") or str(_js("RB.S.sFehler")) != "":
		return [{"bestanden": false, "befund": "Datenbank: " + str(_js("RB.S.sFehler"))}, ""]
	_js("RB.schluesselAblegen(%s)" % JSON.stringify(JSON.stringify(liste)))
	if not await _warte("RB.S.sAbgelegt") or str(_js("RB.S.sFehler")) != "":
		return [{"bestanden": false, "befund": "Ablegen: " + str(_js("RB.S.sFehler"))}, ""]
	_js("RB.schluesselLesen()")
	if not await _warte("RB.S.sGelesen") or str(_js("RB.S.sFehler")) != "":
		return [{"bestanden": false, "befund": "Lesen: " + str(_js("RB.S.sFehler"))}, ""]
	var gelesen: Variant = JSON.parse_string(str(_js("RB.S.sKeysJson")))
	if not gelesen is Array:
		return [{"bestanden": false, "befund": "Antwort von JS nicht lesbar"}, ""]
	var bewertung: Dictionary = bewerte_reihenfolge(erwartete_reihenfolge(paare), gelesen)
	return [bewertung, "%d Schlüssel, 16 Byte, Text zuerst" % (gelesen as Array).size()]


## Schickt `BIGINT_FOLGE` als 8 Byte Big Endian an JS und bewertet Werte und Vergleiche.
func _pruefe_bigint() -> Array:
	var liste: Array = []
	for wert: int in BIGINT_FOLGE:
		liste.append(Marshalls.raw_to_base64(be8(wert)))
	_js("RB.bigintPruefen(%s)" % JSON.stringify(JSON.stringify(liste)))
	var antwort: Variant = JSON.parse_string(str(_js("RB.S.bigJson")))
	if not antwort is Dictionary:
		return [{"bestanden": false, "befund": "Antwort von JS nicht lesbar"}, ""]
	return [bewerte_bigint(BIGINT_FOLGE, antwort), "%d Werte bis 2^63-1" % BIGINT_FOLGE.size()]


## Prüft die Base64-Längen aus AC-11 und hält die Auffüllung (Endzeichen) für alle n fest.
func _pruefe_laenge() -> Array:
	var tails: PackedStringArray = PackedStringArray()
	for i: int in range(AC11_N.size()):
		var n: int = AC11_N[i]
		var block: PackedByteArray = PackedByteArray()
		block.resize(n)
		for b: int in range(n):
			block[b] = (b * 31 + 7) & 0xFF
		var text: String = Marshalls.raw_to_base64(block)
		var js_bytes: int = int(_js("RB.base64Laenge(%s)" % JSON.stringify(text)))
		tails.append("n=%d:len=%d:ende='%s'" % [n, text.length(), text.right(2)])
		var befund: String = befund_laenge(n, AC11_SOLL[i], text, js_bytes)
		if befund != "":
			return [{"bestanden": false, "befund": befund}, ", ".join(tails)]
	return [{"bestanden": true, "befund": ""}, ", ".join(tails)]


## Zeigt eine Zeile an und schreibt sie in die Konsole.
func _zeige(text: String) -> void:
	_zeilen.append(text)
	_anzeige.text = "\n".join(_zeilen)
	print(text)


## Meldet einen Fehler vor den Prüfungen sichtbar und in der Konsole.
func _ende_fehler(text: String) -> void:
	_zeige("FEHLER: " + text)
	print("SCHLUESSEL_BRUECKE: FEHLER - " + text)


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


## Schickt die Zeile an den Server; liefert den Dateinamen oder "" bei Fehlschlag.
func _post(zeile: Dictionary) -> String:
	_post_nr += 1
	var k: String = JSON.stringify("p%d" % _post_nr)
	_js("RB.post(%s,%s)" % [JSON.stringify(zeile), k])
	if not await _warte("RB.S.ok[%s]!==undefined" % k) or not bool(_js("RB.S.ok[%s]===true" % k)):
		return ""
	await _warte("RB.S.datei[%s]!==undefined" % k)
	var datei: String = str(_js("RB.S.datei[%s]||''" % k))
	return datei if datei != "" else "(ohne Dateiname)"
