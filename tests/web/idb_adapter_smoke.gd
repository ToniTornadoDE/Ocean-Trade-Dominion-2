## Smoke-Lauf des IdbAdapter im Browser (Spielstand-Story 027, ADR-0002 §1, §3, §5, V8).
## Die Szene treibt den echten [IdbAdapter] gegen IndexedDB und prüft in Chromium:
## - `oeffnen`: asynchron, Ergebnis &"ok" über fertig, ohne Daten.
## - `beanspruchen`: Antwortbytes kommen dekodiert an (neue Generation 1).
## - `int64`: schreiben mit Wert und Generation 2^62+1, lesen_alle liefert den Wert bitgleich.
## - `ergebnisse`: woanders_geoeffnet und gescheitert gehen durch, Scheitern ohne Daten.
## - `wiederoeffnen`: zweites oeffnen nach LWBruecke.schliessen() (§17) ergibt &"ok", Daten noch da.
## - `keine_datenbank`: scheiterndes Öffnen ergibt &"gescheitert", danach scheitert ein Schreiben.
## - `antworten`: jeder Auftrag erhält genau eine fertig-Meldung.
## Erreichbar im Preset `testbau` über `?szene=idb_adapter`; Konsolenzeilen `IDB_ADAPTER_SMOKE: ...`.
extends Control

## 2^62 + 1.
const ZAHL_2_62_PLUS_1: int = 4611686018427387905
## Namen der Prüfungen in Reihenfolge der Konsolenausgabe.
const PRUEFUNGEN: Array[String] = ["oeffnen", "beanspruchen", "int64", "ergebnisse", "wiederoeffnen",
		"keine_datenbank", "antworten"]
## Wartegrenze je Auftrag in Sekunden.
const WARTE_SEKUNDEN: float = 15.0

@onready var _anzeige: Label = %Anzeige

var _adapter: IdbAdapter = null
var _auftrag: int = 0
## Auftrags-ID -> [ergebnis: String, daten: PackedByteArray] der letzten Meldung.
var _antworten: Dictionary = {}
## Auftrags-ID -> Anzahl der fertig-Meldungen.
var _anzahl: Dictionary = {}
var _ergebnis: Dictionary = {}
var _zeilen: PackedStringArray = []


func _ready() -> void:
	_zeige("Smoke-Lauf IdbAdapter (Spielstand-Story 027)")
	if not OS.has_feature("web"):
		print("IDB_ADAPTER_SMOKE: NICHT GEMESSEN (kein Web-Build)")
		return
	await _lauf()


func _lauf() -> void:
	JavaScriptBridge.eval("window.IA={fertig:false};var r=indexedDB.deleteDatabase('linienwerk_spielstand');" +
			"r.onsuccess=r.onerror=r.onblocked=function(){IA.fertig=true;};", true)
	await _warte_js("IA.fertig")
	_adapter = IdbAdapter.new()
	_adapter.fertig.connect(_auf_fertig)

	var a: Array = await _auftrag_warten(func(id: int) -> void: _adapter.oeffnen(id))
	_melde("oeffnen", _befund(a, "ok", PackedByteArray()), "fertig asynchron")
	if a[0] != "ok":
		_ende()
		return

	var b: Array = await _auftrag_warten(func(id: int) -> void: _adapter.beanspruchen(id, false))
	_melde("beanspruchen", _befund(b, "ok", AdapterFormat.int_zu_bytes(1)), "Generation 1 als Bytes")

	var wert: PackedByteArray = AdapterFormat.int_zu_bytes(ZAHL_2_62_PLUS_1)
	var schluessel: PackedByteArray = AdapterFormat.text_schluessel("A")
	var soll_plaetze: PackedByteArray = AdapterFormat.antwort_bauen(
			{"A": wert, "waechter": AdapterFormat.int_zu_bytes(1)}, [])
	var s: Array = await _auftrag_warten(func(id: int) -> void:
			_adapter.schreiben(id, AdapterFormat.STORE_PLAETZE, schluessel, wert, ZAHL_2_62_PLUS_1))
	var l: Array = await _auftrag_warten(func(id: int) -> void: _adapter.lesen_alle(id, AdapterFormat.STORE_PLAETZE))
	var befund_int64: String = _befund(s, "ok", PackedByteArray())
	if befund_int64 == "":
		befund_int64 = _befund(l, "ok", soll_plaetze)
	var gelesen: AdapterFormat.LesenAntwort = AdapterFormat.antwort_lesen(l[1] as PackedByteArray)
	_melde("int64", befund_int64, "Wert %s, gelesen %s" % [wert.hex_encode(), (l[1] as PackedByteArray).hex_encode()])

	var w: Array = await _auftrag_warten(func(id: int) -> void:
			_adapter.schreiben(id, AdapterFormat.STORE_PLAETZE, schluessel, PackedByteArray([9]), 0))
	var f: Array = await _auftrag_warten(func(id: int) -> void: _adapter.lesen_alle(id, &"fremd"))
	var befund_erg: String = _befund(w, "woanders_geoeffnet", PackedByteArray())
	if befund_erg == "":
		befund_erg = _befund(f, "gescheitert", PackedByteArray())
	_melde("ergebnisse", befund_erg, "Generation 0 unter Wächter 1; fremder Store")

	JavaScriptBridge.eval("LWBruecke.schliessen()", true)
	var o2: Array = await _auftrag_warten(func(id: int) -> void: _adapter.oeffnen(id))
	var l2: Array = await _auftrag_warten(func(id: int) -> void: _adapter.lesen_alle(id, AdapterFormat.STORE_PLAETZE))
	var befund_wieder: String = _befund(o2, "ok", PackedByteArray())
	if befund_wieder == "":
		befund_wieder = _befund(l2, "ok", soll_plaetze)
	_melde("wiederoeffnen", befund_wieder, "schliessen, oeffnen, lesen_alle")

	JavaScriptBridge.eval("LWBruecke.schliessen();window.__open=IDBFactory.prototype.open;" +
			"IDBFactory.prototype.open=function(){throw new Error('gesperrt');};", true)
	var k: Array = await _auftrag_warten(func(id: int) -> void: _adapter.oeffnen(id))
	JavaScriptBridge.eval("IDBFactory.prototype.open=window.__open;", true)
	var k2: Array = await _auftrag_warten(func(id: int) -> void:
			_adapter.schreiben(id, AdapterFormat.STORE_PLAETZE, schluessel, wert, 1))
	var befund_kd: String = _befund(k, "gescheitert", PackedByteArray())
	if befund_kd == "":
		befund_kd = _befund(k2, "gescheitert", PackedByteArray())
	_melde("keine_datenbank", befund_kd, "open wirft; danach schreiben")

	for i: int in 30:
		await get_tree().process_frame
	_melde("antworten", befund_antworten(_anzahl, _auftrag), "%d Aufträge" % _auftrag)
	if gelesen == null:
		_zeige("Hinweis: Antwort von lesen_alle nicht lesbar")
	_ende()


## "" wenn jede Auftrags-ID 1..[param auftraege] genau eine Meldung hat, sonst der Befund.
static func befund_antworten(anzahl: Dictionary, auftraege: int) -> String:
	var fehler: PackedStringArray = []
	for id: int in range(1, auftraege + 1):
		if int(anzahl.get(id, 0)) != 1:
			fehler.append("%d:%d" % [id, int(anzahl.get(id, 0))])
	return "" if fehler.is_empty() else "Aufträge mit anderer Anzahl Antworten: " + ", ".join(fehler)


func _befund(antwort: Array, ergebnis_soll: String, daten_soll: PackedByteArray) -> String:
	if antwort[0] != ergebnis_soll:
		return "Ergebnis %s statt %s" % [antwort[0], ergebnis_soll]
	if antwort[1] != daten_soll:
		return "Daten %s statt %s" % [(antwort[1] as PackedByteArray).hex_encode(), daten_soll.hex_encode()]
	return ""


func _auf_fertig(auftrag_id: int, ergebnis: StringName, daten: PackedByteArray) -> void:
	_anzahl[auftrag_id] = int(_anzahl.get(auftrag_id, 0)) + 1
	_antworten[auftrag_id] = [String(ergebnis), daten]


# Vergibt die nächste Auftrags-ID, ruft [param aufruf] und wartet auf fertig.
func _auftrag_warten(aufruf: Callable) -> Array:
	_auftrag += 1
	var id: int = _auftrag
	aufruf.call(id)
	var ende: int = Time.get_ticks_msec() + int(WARTE_SEKUNDEN * 1000.0)
	while not _antworten.has(id) and Time.get_ticks_msec() < ende:
		await get_tree().process_frame
	return _antworten.get(id, ["zeitueberschreitung", PackedByteArray()])


func _warte_js(bedingung: String) -> void:
	var ende: int = Time.get_ticks_msec() + int(WARTE_SEKUNDEN * 1000.0)
	while not bool(JavaScriptBridge.eval("!!(%s)" % bedingung, true)) and Time.get_ticks_msec() < ende:
		await get_tree().process_frame


func _melde(name: String, befund: String, detail: String) -> void:
	_ergebnis[name] = befund == ""
	var urteil: String = "BESTANDEN" if befund == "" else "BEFUND, " + befund
	_zeige("%s: %s" % [name, urteil])
	print("IDB_ADAPTER_SMOKE: PRUEFUNG %s - %s | %s" % [name, urteil, detail])


func _ende() -> void:
	var gesamt: bool = PRUEFUNGEN.all(func(n: String) -> bool: return _ergebnis.get(n, false))
	var urteil: String = "BESTANDEN" if gesamt else "BEFUND"
	_zeige("Urteil: %s" % urteil)
	print("IDB_ADAPTER_SMOKE: ENDE urteil=%s" % urteil)


func _zeige(text: String) -> void:
	_zeilen.append(text)
	_anzeige.text = "\n".join(_zeilen)
