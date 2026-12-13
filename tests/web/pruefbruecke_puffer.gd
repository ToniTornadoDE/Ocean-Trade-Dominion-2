## Prüftest Brücke A (Spielstand-Story 023, ADR-0002 §5 und "Validation Criteria"):
## Geht ein `PackedByteArray` als Argument in einen JS-Puffer, und kommt int64 über
## IndexedDB bytegleich zurück? Je Weg (Puffer, Base64) laufen `runden` Rundwege
## GDScript -> JS -> IndexedDB -> JS -> GDScript mit einem Block aus 2^62+1, 2^63-1 und der
## Rundennummer. Das Ergebnis entscheidet, welchen Weg `IdbAdapter` nutzt (Puffer, sonst Base64).
## Die Szene läuft nur im Preset `testbau`, erreichbar über `?szene=puffer[&runden=N]`. Sie nutzt
## das Mini-Brücken-Skript `rollback_bruecke.js` aus Story 001, nicht die spätere `idb_bruecke.js`.
## Die statischen Funktionen sind reine Logik und laufen headless in gdUnit.
extends Control

## Pfad des Brücken-Skripts im Export.
const BRUECKE_PFAD: String = "res://tests/web/rollback_bruecke.js"
## Erster int64-Wert des Blocks: 2^62 + 1.
const WERT_A: int = (1 << 62) + 1
## Zweiter int64-Wert des Blocks: 2^63 - 1 (größter int64).
const WERT_B: int = 9223372036854775807
## Länge des Blocks in Byte: drei int64-Wörter (WERT_A, WERT_B, Rundennummer).
const BLOCK_BYTES: int = 24
## Rundwege je Weg (ADR-0002, Validation Criteria).
const RUNDEN_STANDARD: int = 100
## Obergrenze für `runden=`.
const RUNDEN_MAX: int = 1000
## Namen der beiden Wege; zugleich Teil des Schlüssels in IndexedDB.
const WEG_PUFFER: String = "puffer"
const WEG_BASE64: String = "base64"
## Art der Protokollzeile (eine je Weg und Lauf).
const ART_ZEILE: String = "bruecke_puffer"
## Wartegrenze je Schritt in Sekunden.
const WARTE_SEKUNDEN: float = 15.0

@onready var _anzeige: Label = %Anzeige

var _zeilen: PackedStringArray = []
var _post_nr: int = 0


func _ready() -> void:
	_zeige("Prüftest Brücke A (Spielstand-Story 023)")
	if not OS.has_feature("web"):
		_zeige("NICHT GEMESSEN: IndexedDB und JavaScriptBridge gibt es nur im Web-Build.")
		print("PUFFER_BRUECKE: NICHT GEMESSEN (kein Web-Build)")
		return
	await _lauf(int(parameter(str(_js("location.search")))["runden"]))


# --- Reine Logik (headless prüfbar) ------------------------------------------

## Liest `runden=N` aus `location.search`. Fehlend, ungültig oder kleiner als 1 ergibt
## `RUNDEN_STANDARD`, größer als `RUNDEN_MAX` ergibt `RUNDEN_MAX`.
static func parameter(suche: String) -> Dictionary:
	var runden: int = RUNDEN_STANDARD
	for teil: String in suche.trim_prefix("?").split("&", false):
		if teil.begins_with("runden=") and teil.trim_prefix("runden=").is_valid_int():
			var n: int = teil.trim_prefix("runden=").to_int()
			if n >= 1:
				runden = mini(n, RUNDEN_MAX)
	return {"runden": runden}


## Der Prüfblock der Runde `nr`: `WERT_A`, `WERT_B` und `nr` als int64, little endian.
## Die Rundennummer verhindert, dass ein alter Wert aus der Vorrunde als Treffer gilt.
static func baue_block(nr: int) -> PackedByteArray:
	var block: PackedByteArray = PackedByteArray()
	block.resize(BLOCK_BYTES)
	block.encode_s64(0, WERT_A)
	block.encode_s64(8, WERT_B)
	block.encode_s64(16, nr)
	return block


## Bewertet eine Runde: `gesendet` ist der Block, den GDScript abschickte, `gelesen` das,
## was nach IndexedDB zurückkam. Ergebnis `{bestanden: bool, befund: String}`; `befund` ist
## bei Bestanden leer. Leere oder falsch lange Antworten sind ein Befund, nie eine Ausnahme.
static func bewerte_runde(gesendet: PackedByteArray, gelesen: PackedByteArray) -> Dictionary:
	if gelesen.is_empty():
		return {"bestanden": false, "befund": "nichts zurückgelesen"}
	if gelesen.size() != gesendet.size():
		return {"bestanden": false, "befund": "Länge %d statt %d Byte" % [gelesen.size(), gesendet.size()]}
	if gelesen != gesendet:
		var stelle: int = 0
		while gelesen[stelle] == gesendet[stelle]:
			stelle += 1
		return {"bestanden": false, "befund": "nicht bytegleich, erste Abweichung bei Byte %d" % stelle}
	if gelesen.decode_s64(0) != WERT_A or gelesen.decode_s64(8) != WERT_B:
		return {"bestanden": false, "befund": "int64-Werte nach dem Rückweg verändert"}
	return {"bestanden": true, "befund": ""}


## Wahr, wenn `typ` (aus `RB.S.pTyp`) ein Byte-Puffer ist, den die Brücke kopieren kann.
static func ist_puffer_typ(typ: String) -> bool:
	return typ == "ArrayBuffer" or typ == "Uint8Array"


## Eine Protokollzeile je Weg. `ergebnis`: `runden` (gelaufene), `abweichungen`, `befund`
## (erster) und `empfangen` (Typ, den JS sah). `soll` ist die geforderte Rundenzahl.
## `zaehler` ist der in IndexedDB bestätigte Lauf-Zähler (wie bei den Rollback-Zeilen).
static func protokollzeile(lauf: String, weg: String, zaehler: int, soll: int, ergebnis: Dictionary, user_agent: String) -> Dictionary:
	return {
		"versuch": "puffer-%s-%s" % [lauf, weg],
		"art": ART_ZEILE,
		"lauf": lauf,
		"weg": weg,
		"zaehler": zaehler,
		"soll": soll,
		"runden": int(ergebnis["runden"]),
		"abweichungen": int(ergebnis["abweichungen"]),
		"befund": str(ergebnis["befund"]),
		"empfangen": str(ergebnis["empfangen"]),
		"user_agent": user_agent,
	}


## Urteil eines Wegs in einem Lauf aus den Zeilen: "BESTANDEN" (Soll erreicht, keine
## Abweichung), "BEFUND" (mindestens eine Abweichung) oder "UNVOLLSTAENDIG" (Zeile fehlt
## oder zu wenige Runden). Gleiche Regel wie `auswerten.py --fall puffer`.
static func werte_weg_aus(zeilen: Array, lauf: String, weg: String, soll: int) -> String:
	var gefunden: bool = false
	for zeile: Variant in zeilen:
		if not zeile is Dictionary:
			continue
		var z: Dictionary = zeile
		if z.get("art") != ART_ZEILE or str(z.get("lauf")) != lauf or z.get("weg") != weg:
			continue
		gefunden = true
		if int(z.get("abweichungen", 1)) > 0:
			return "BEFUND"
		if int(z.get("runden", 0)) < soll:
			return "UNVOLLSTAENDIG"
	return "BESTANDEN" if gefunden else "UNVOLLSTAENDIG"


## Entscheidet den Weg für `IdbAdapter` über alle Geräte (je Gerät das Urteil des Wegs):
## "puffer", wenn der Pufferweg auf jedem Gerät bestand; sonst "base64", wenn der
## Base64-Weg auf jedem bestand; sonst "keiner". Ohne Gerät: "keiner".
static func entscheide_weg(urteile_puffer: Array, urteile_base64: Array) -> String:
	if not urteile_puffer.is_empty() and urteile_puffer.all(func(u: Variant) -> bool: return u == "BESTANDEN"):
		return WEG_PUFFER
	if not urteile_base64.is_empty() and urteile_base64.all(func(u: Variant) -> bool: return u == "BESTANDEN"):
		return WEG_BASE64
	return "keiner"


# --- Szene (nur im Web-Build) -------------------------------------------------

## Der ganze Lauf: Brücke laden, Zähler bestätigen, beide Wege, Entscheid.
func _lauf(runden: int) -> void:
	var bruecke_text: String = FileAccess.get_file_as_string(BRUECKE_PFAD)
	if bruecke_text.is_empty():
		_ende_fehler("Brücken-Skript aus res:// nicht lesbar")
		return
	_js(bruecke_text)
	if not await _warte("RB.S.bereit||RB.S.fehler") or str(_js("RB.S.fehler")) != "":
		_ende_fehler("IndexedDB nicht bereit: " + str(_js("RB.S.fehler")))
		return
	_js("RB.zaehlerErhoehen()")
	if not await _warte("RB.S.zaehlerFertig") or _js("RB.S.zaehler") == null:
		_ende_fehler("Lauf-Zähler nicht bestätigt: " + str(_js("RB.S.fehler")))
		return
	var zaehler: int = int(_js("RB.S.zaehler"))
	var lauf: String = str(int(Time.get_unix_time_from_system()))
	var user_agent: String = str(JSON.parse_string(str(_js("RB.umgebung()"))).get("user_agent", ""))
	_zeige("Lauf %s, Zähler %d, %d Runden je Weg" % [lauf, zaehler, runden])
	print("PUFFER_BRUECKE: START lauf=%s runden=%d" % [lauf, runden])

	var urteile: Dictionary = {}
	for weg: String in [WEG_PUFFER, WEG_BASE64]:
		var ergebnis: Dictionary = await _weg(weg, runden)
		var zeile: Dictionary = protokollzeile(lauf, weg, zaehler, runden, ergebnis, user_agent)
		if await _post(zeile) == "":
			_ende_fehler("Protokollzeile (%s) nicht beim Server" % weg)
			return
		var urteil: String = werte_weg_aus([zeile], lauf, weg, runden)
		urteile[weg] = urteil
		var text: String = "%s %d von %d Runden" % [urteil, int(ergebnis["runden"]) - int(ergebnis["abweichungen"]), runden]
		if str(ergebnis["befund"]) != "":
			text += ", Befund: %s (JS sah: %s)" % [ergebnis["befund"], ergebnis["empfangen"]]
		_zeige("Weg %s: %s" % [weg, text])
		print("PUFFER_BRUECKE: WEG %s - %s" % [weg, text])
	var entscheid: String = entscheide_weg([urteile[WEG_PUFFER]], [urteile[WEG_BASE64]])
	_zeige("Entscheid dieses Geräts: Weg %s" % entscheid)
	print("PUFFER_BRUECKE: ENDE weg=%s puffer=%s base64=%s" % [entscheid, urteile[WEG_PUFFER], urteile[WEG_BASE64]])


## Läuft `runden` Rundwege auf einem Weg; bricht bei der ersten Abweichung ab (weitere
## Runden würden denselben Fehler nur wiederholen). Liefert `runden`, `abweichungen`,
## `befund` und `empfangen`.
func _weg(weg: String, runden: int) -> Dictionary:
	var ergebnis: Dictionary = {"runden": 0, "abweichungen": 0, "befund": "", "empfangen": ""}
	var bruecke: JavaScriptObject = JavaScriptBridge.get_interface("RB")
	for nr: int in range(1, runden + 1):
		var block: PackedByteArray = baue_block(nr)
		_js("RB.pufferZuruecksetzen()")
		if weg == WEG_PUFFER:
			bruecke.call("pufferAnnehmen", block)
		else:
			_js("RB.base64Annehmen(%s)" % JSON.stringify(Marshalls.raw_to_base64(block)))
		ergebnis["empfangen"] = str(_js("RB.S.pTyp"))
		ergebnis["runden"] = nr
		var befund: String = await _runde_ausfuehren(weg, block)
		if befund != "":
			ergebnis["abweichungen"] = 1
			ergebnis["befund"] = "Runde %d: %s" % [nr, befund]
			return ergebnis
	return ergebnis


## Eine Runde nach dem Annehmen: ablegen, neu lesen, vergleichen. "" bei Bestanden, sonst Befund.
func _runde_ausfuehren(weg: String, block: PackedByteArray) -> String:
	if weg == WEG_PUFFER and not ist_puffer_typ(str(_js("RB.S.pTyp"))):
		return "JS erhielt keinen Puffer, sondern: " + str(_js("RB.S.pTyp"))
	if int(_js("RB.S.pLaenge")) != block.size():
		return "JS erhielt %d statt %d Byte" % [int(_js("RB.S.pLaenge")), block.size()]
	_js("RB.pufferAblegen(%s)" % JSON.stringify(weg))
	if not await _warte("RB.S.pAbgelegt") or str(_js("RB.S.fehler")) != "":
		return "Ablegen nicht bestätigt: " + str(_js("RB.S.fehler"))
	_js("RB.pufferLesen(%s)" % JSON.stringify(weg))
	if not await _warte("RB.S.pGelesen") or str(_js("RB.S.fehler")) != "":
		return "Lesen nicht bestätigt: " + str(_js("RB.S.fehler"))
	var roh: Variant = _js("RB.S.pGelesenBytes")
	var gelesen: PackedByteArray = roh if roh is PackedByteArray else PackedByteArray()
	return str(bewerte_runde(block, gelesen)["befund"])


## Zeigt eine Zeile an und schreibt sie in die Konsole.
func _zeige(text: String) -> void:
	_zeilen.append(text)
	_anzeige.text = "\n".join(_zeilen)
	print(text)


## Meldet einen Fehler vor dem Entscheid sichtbar und in der Konsole.
func _ende_fehler(text: String) -> void:
	_zeige("FEHLER: " + text)
	print("PUFFER_BRUECKE: FEHLER - " + text)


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
