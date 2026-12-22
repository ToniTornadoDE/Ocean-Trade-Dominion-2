## Speicher-Adapter des Web-Builds (ADR-0002 §1, §3, §5; Spielstand-Story 027).
##
## Übersetzt die Aufrufe des [SpeicherAdapter] in Aufrufe an das Brücken-Skript
## [code]idb_bruecke.js[/code] ([code]window.LWBruecke[/code]) und dessen Antworten
## [code][auftragId, ergebnis, datenBase64][/code] zurück in [signal SpeicherAdapter.fertig].
## Er enthält keine Logik außer dieser Übersetzung: keine Platzwahl, keine Migration, keine
## Prüfsumme. Welcher Adapter läuft, wählt der Host (Epic host).
##
## Bytes und Generationen gehen in beiden Richtungen als Base64-Text über die Brücke (§5,
## Nachtrag 2026-12-13): Ein leerer Puffer wird ohne [method Marshalls.raw_to_base64] zum leeren
## Text, ein leerer Antworttext ohne Dekodieren zum leeren [PackedByteArray]. Generationen gehen
## als 8 Byte Big Endian ([method AdapterFormat.int_zu_bytes]), nie als JS-Zahl.
##
## Das Brücken-Skript wird beim ersten [method oeffnen] oder bei der ersten Abfrage der Umgebung
## ([method anzeigeart_abfragen], [method persist_anfragen], [method speicher_schaetzen]) aus [code]res://[/code]
## gelesen und einmal ausgewertet. Diese Abfragen brauchen keine offene Datenbank; der Host stellt sie davor. Die Brücke kennt genau einen Antwort-Callback; es darf daher nur ein
## [IdbAdapter] je Seite leben. Ohne Brücke (etwa außerhalb des Web-Builds) scheitert jeder
## Auftrag mit [code]&"gescheitert"[/code], noch innerhalb des Aufrufs.
class_name IdbAdapter
extends SpeicherAdapter

## Pfad des Brücken-Skripts im Export (Export-Filter [code]src/*.js[/code]).
const BRUECKE_PFAD: String = "res://src/spielstand/adapter/idb_bruecke.js"
## Name des globalen Objekts, das das Brücken-Skript anlegt.
const BRUECKE_NAME: String = "LWBruecke"
## Ergebnis eines gelungenen Auftrags.
const OK: StringName = &"ok"
## Ergebnis eines gescheiterten Auftrags; auch für [code]keine_datenbank[/code] und jeden
## unbekannten Text der Brücke.
const GESCHEITERT: StringName = &"gescheitert"
## Ergebniswerte des [SpeicherAdapter], die die Brücke unverändert durchreicht (Key Interfaces).
const ERGEBNISSE: Array[StringName] = [&"ok", &"gescheitert", &"speicher_voll", &"woanders_geoeffnet"]

## [code]window.LWBruecke[/code], sobald das Skript geladen ist; sonst null.
var _bruecke: JavaScriptObject = null
## Callback aus [method JavaScriptBridge.create_callback] für alle Antworten der Brücke. Er bleibt
## als Mitgliedsvariable am Leben, solange der Adapter lebt (ADR-0002 §3).
var _antwort_callback: JavaScriptObject = null


## Öffnet die Datenbank mit den drei Stores. Lädt beim ersten Aufruf das Brücken-Skript. Das
## Ergebnis kommt über [signal SpeicherAdapter.fertig]: [code]&"ok"[/code] oder
## [code]&"gescheitert"[/code] (Brückenantwort [code]keine_datenbank[/code]), stets ohne Daten.
## Nach dem Schließen der Verbindung (§17) darf es erneut gerufen werden.
func oeffnen(auftrag_id: int) -> void:
	if not _bruecke_bereit():
		_scheitern(auftrag_id)
		return
	_bruecke.call("oeffnen", auftrag_id)


## Schließt die Verbindung über die Brücke (ADR-0002 §17), synchron und ohne Antwort. Ohne
## Brücke tut es nichts.
func schliessen() -> void:
	if _bruecke != null:
		_bruecke.call("schliessen")


## Reicht das Beanspruchen an die Brücke weiter; die Antwortbytes kommen als Base64 zurück.
func beanspruchen(auftrag_id: int, ersetzen_marke: bool) -> void:
	if _bruecke == null:
		_scheitern(auftrag_id)
		return
	_bruecke.call("beanspruchen", auftrag_id, ersetzen_marke)


## Reicht ein Schreiben an die Brücke weiter; Schlüssel, Wert und Generation als Base64.
func schreiben(auftrag_id: int, store: StringName, schluessel: PackedByteArray,
		daten: PackedByteArray, generation: int) -> void:
	if _bruecke == null:
		_scheitern(auftrag_id)
		return
	_bruecke.call("schreiben", auftrag_id, String(store), nach_base64(schluessel),
			nach_base64(daten), nach_base64(AdapterFormat.int_zu_bytes(generation)))


## Reicht das Löschen eines Schlüssels an die Brücke weiter (ADR-0015); Schlüssel und Generation als Base64.
func loeschen(auftrag_id: int, store: StringName, schluessel: PackedByteArray,
		generation: int) -> void:
	if _bruecke == null:
		_scheitern(auftrag_id)
		return
	_bruecke.call("loeschen", auftrag_id, String(store), nach_base64(schluessel),
			nach_base64(AdapterFormat.int_zu_bytes(generation)))


## Reicht ein Löschen bis einschließlich [param schluessel_bis] an die Brücke weiter.
func loeschen_bis(auftrag_id: int, store: StringName, schluessel_bis: PackedByteArray,
		generation: int) -> void:
	if _bruecke == null:
		_scheitern(auftrag_id)
		return
	_bruecke.call("loeschen_bis", auftrag_id, String(store), nach_base64(schluessel_bis),
			nach_base64(AdapterFormat.int_zu_bytes(generation)))


## Reicht das Ersetzen des Journals an die Brücke weiter (eine Transaktion, Story 019); die
## Paare gehen gebündelt ([method AdapterFormat.paare_buendeln]) als ein Base64-Text.
func journal_ersetzen(auftrag_id: int, schluessel: Array[PackedByteArray],
		werte: Array[PackedByteArray], generation: int) -> void:
	if _bruecke == null:
		_scheitern(auftrag_id)
		return
	_bruecke.call("journal_ersetzen", auftrag_id,
			nach_base64(AdapterFormat.paare_buendeln(schluessel, werte)),
			nach_base64(AdapterFormat.int_zu_bytes(generation)))


## Reicht das Lesen eines Stores an die Brücke weiter; die Antwort kommt im Format
## [AdapterFormat] als Base64.
func lesen_alle(auftrag_id: int, store: StringName) -> void:
	if _bruecke == null:
		_scheitern(auftrag_id)
		return
	_bruecke.call("lesen_alle", auftrag_id, String(store))


## Fragt die Brücke nach [code]display-mode: standalone[/code] (Story 028).
func anzeigeart_abfragen(auftrag_id: int) -> void:
	if not _bruecke_bereit():
		fertig.emit(auftrag_id, OK, PackedByteArray([0]))
		return
	_bruecke.call("anzeigeart", auftrag_id)


## Ruft über die Brücke [code]navigator.storage.persist()[/code] (Story 028). Ohne Brücke: nicht gewährt.
func persist_anfragen(auftrag_id: int) -> void:
	if not _bruecke_bereit():
		fertig.emit(auftrag_id, OK, PackedByteArray([0]))
		return
	_bruecke.call("persist", auftrag_id)


## Ruft über die Brücke [code]navigator.storage.estimate()[/code]; 16 Byte Antwort (Story 028).
func speicher_schaetzen(auftrag_id: int) -> void:
	if not _bruecke_bereit():
		_scheitern(auftrag_id)
		return
	_bruecke.call("schaetzen", auftrag_id)


## Bytes als Base64-Text für die Brücke. Ein leerer Puffer ergibt den leeren Text, ohne
## [method Marshalls.raw_to_base64] zu rufen (ADR-0002 §5, Wächter gegen die Engine-Fehlerzeile).
static func nach_base64(bytes: PackedByteArray) -> String:
	if bytes.is_empty():
		return ""
	return Marshalls.raw_to_base64(bytes)


## Antworttext der Brücke als Bytes. Der leere Text heißt "keine Daten" und wird nicht
## dekodiert (ADR-0002 §5).
static func aus_base64(text: String) -> PackedByteArray:
	if text.is_empty():
		return PackedByteArray()
	return Marshalls.base64_to_raw(text)


## Ergebnistext der Brücke als Ergebniswert des [SpeicherAdapter]. [code]keine_datenbank[/code]
## und jeder unbekannte Text werden zu [constant GESCHEITERT] (ADR-0002 V8).
static func ergebnis_uebersetzen(text: String) -> StringName:
	var ergebnis: StringName = StringName(text)
	return ergebnis if ERGEBNISSE.has(ergebnis) else GESCHEITERT


# Lädt das Brücken-Skript (einmal je Seite), holt window.LWBruecke und setzt den Callback.
# false, wenn es keine Brücke gibt.
func _bruecke_bereit() -> bool:
	if _bruecke != null:
		return true
	if str(JavaScriptBridge.eval("typeof window.%s" % BRUECKE_NAME, true)) != "object":
		var text: String = FileAccess.get_file_as_string(BRUECKE_PFAD)
		if text.is_empty():
			return false
		JavaScriptBridge.eval(text, true)
		if str(JavaScriptBridge.eval("typeof window.%s" % BRUECKE_NAME, true)) != "object":
			return false
	_bruecke = JavaScriptBridge.get_interface(BRUECKE_NAME)
	if _bruecke == null:
		return false
	_antwort_callback = JavaScriptBridge.create_callback(_auf_antwort)
	_bruecke.call("antwortAn", _antwort_callback)
	return true


## Prüft die Felder einer Brückenantwort [code][auftragId, ergebnis, datenBase64][/code].
## Ergibt [code][auftrag_id: int, ergebnis: StringName, daten: PackedByteArray][/code], oder ein
## leeres Array, wenn weniger als drei Felder da sind oder die Auftrags-ID keine Zahl ist.
static func antwort_aus_feldern(felder: Array) -> Array:
	if felder.size() < 3 or not (felder[0] is int or felder[0] is float):
		return []
	return [int(felder[0]), ergebnis_uebersetzen(str(felder[1])), aus_base64(str(felder[2]))]


## Die Auftrags-ID aus dem ersten Feld einer Brückenantwort, oder -1, wenn das Feld fehlt oder
## keine Zahl ist. Damit kann eine zu kurze Antwort ihren Auftrag als gescheitert beenden.
static func auftrag_id_aus_feldern(felder: Array) -> int:
	if felder.is_empty() or not (felder[0] is int or felder[0] is float):
		return -1
	return int(felder[0])


# Callback der Brücke: genau ein Parameter args: Array; args[0] ist das JS-Array
# [auftragId, ergebnis, datenBase64] (ADR-0002 §3). Die Auftrags-ID kommt als JS-Zahl.
func _auf_antwort(args: Array) -> void:
	if args.is_empty() or not args[0] is JavaScriptObject:
		push_error("IdbAdapter: Antwort der Brücke ohne Array")
		return
	var antwort: JavaScriptObject = args[0] as JavaScriptObject
	var laenge: Variant = antwort.get("length")
	var felder: Array = []
	if (laenge is int or laenge is float) and int(laenge) >= 3:
		felder = [antwort.get("0"), antwort.get("1"), antwort.get("2")]
	var gelesen: Array = antwort_aus_feldern(felder)
	if gelesen.is_empty():
		push_error("IdbAdapter: Antwort der Brücke ohne drei gültige Felder")
		# Der Auftrag bleibt sonst für immer offen: mit lesbarer ID als gescheitert schließen.
		var id: int = -1
		if (laenge is int or laenge is float) and int(laenge) >= 1:
			id = auftrag_id_aus_feldern([antwort.get("0")])
		if id >= 0:
			fertig.emit(id, GESCHEITERT, PackedByteArray())
		return
	fertig.emit(gelesen[0] as int, gelesen[1] as StringName, gelesen[2] as PackedByteArray)


func _scheitern(auftrag_id: int) -> void:
	fertig.emit(auftrag_id, GESCHEITERT, PackedByteArray())
