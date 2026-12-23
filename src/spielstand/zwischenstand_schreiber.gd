## Schreibt Zwischenstand-Datensätze und die Versuchsmarken des Kerns (ADR-0015 Lücke 4a, Regeln 1, 3 und 4; Story
## spielstand/049).
##
## Ein Zwischenstand liegt als eigener Datensatz im Platzformat unter dem Text-Schlüssel `zwischenstand/<t_z>` im Store
## `plaetze` (ADR-0002 §2, §7). Er wird einmal geschrieben, in Scheiben kodiert wie ein Platz ([PlatzKodierer], §10) und
## mit Wächterprüfung in derselben Transaktion abgelegt (§4). Er beeinflusst die Platzwahl A/B nicht: Die Ladepipeline wählt
## nur unter den Namen `A` und `B`. Die Versuchsmarken sind eine Liste mit einem Satz aus drei Werten je Auftrag (je
## 8 Byte Big Endian) unter `kontroll_versuch` im Store `klein`, in einer Transaktion. Ein Eintrag von vor dem 2026-12-23
## (24 Byte) ist eine Liste mit einem Satz.
##
## Mehrere Zwischenstände können nacheinander auf das Kodieren warten; die Scheiben laufen in der Reihenfolge des Aufrufs. Die
## Auftrags-IDs kommen vom gemeinsamen [AuftragsZaehler]; [signal geschrieben] meldet nur eigene Aufträge.
class_name ZwischenstandSchreiber
extends RefCounted

## Ein Auftrag dieses Schreibers ist beendet: &"ok", &"gescheitert", &"speicher_voll" oder &"woanders_geoeffnet".
signal geschrieben(auftrag_id: int, ergebnis: StringName)

## Schlüssel-Vorsatz eines Datensatzes im Store `plaetze`.
const VORSATZ: String = "zwischenstand/"
## Text-Schlüssel der Versuchsmarken im Store `klein`.
const SCHLUESSEL_MARKE: String = "kontroll_versuch"
## Werte je Satz einer Versuchsmarke: t_z, eingriff_id, versuche.
const MARKE_WERTE: int = 3
## Bytes je Satz (8 je Wert).
const MARKE_BYTES: int = 8 * MARKE_WERTE


## Ein Zwischenstand, der auf das Kodieren wartet oder kodiert wird.
class _Auftrag:
	extends RefCounted
	var id: int = 0
	var t_z: int = 0
	var kodierer: PlatzKodierer = null


var _adapter: SpeicherAdapter
var _uhr: UhrPort
var _generation: int
var _zaehler: AuftragsZaehler
var _platz_schreiber: PlatzSchreiber
var _warteschlange: Array[_Auftrag] = []
var _offene: Dictionary = {}


## [param platz_schreiber] liefert nur den Zustand [member PlatzSchreiber.gesperrt]; bei gesperrtem Spielstand beginnt nichts.
## [param zaehler] ist der Zähler des [Spielstand]; er darf nicht null sein, damit IDs nicht kollidieren.
func _init(adapter: SpeicherAdapter, uhr: UhrPort, generation: int, zaehler: AuftragsZaehler,
		platz_schreiber: PlatzSchreiber = null) -> void:
	_adapter = adapter
	_uhr = uhr
	_generation = generation
	_zaehler = zaehler
	_platz_schreiber = platz_schreiber
	_adapter.fertig.connect(_on_fertig)


## Löst die Verbindung zum Adapter, wenn ein neuer Schreiber diesen ersetzt (kein doppeltes Melden).
func trennen() -> void:
	if _adapter.fertig.is_connected(_on_fertig):
		_adapter.fertig.disconnect(_on_fertig)


## Der Text-Schlüssel des Datensatzes für [param t_z].
static func schluessel_fuer(t_z: int) -> String:
	return "%s%d" % [VORSATZ, t_z]


## Gehört [param schluessel] zu einem Zwischenstand-Datensatz? Dann liefert [param t_z] sein Fenster (sonst -1).
static func t_z_aus_schluessel(schluessel: String) -> int:
	if not schluessel.begins_with(VORSATZ):
		return -1
	var rest: String = schluessel.substr(VORSATZ.length())
	if not rest.is_valid_int():
		return -1
	return rest.to_int()


## Beginnt einen Zwischenstand-Datensatz. [param abschnitte] ([PlatzFormat.Abschnitt]e) wird hier tief kopiert (Ereignisrand),
## das Kodieren läuft in Scheiben über [method scheibe]. Liefert die Auftrags-ID oder -1, wenn nichts beginnt (gesperrt oder
## keine ID mehr). Scheitert das Kodieren, meldet [signal geschrieben] &"gescheitert".
##
## [param c_max_us] ≤ 0 heißt wie beim Platz ([method Laden.platz_sichern]) „in einem Zug“: Der Datensatz geht noch in diesem
## Aufruf an den Adapter. Der Kern übergibt 0 ohne den Klasse-B-Wert und bei verstecktem Tab (Story spielstand/052).
func schreiben_in_scheiben(t_z: int, abschnitte: Dictionary, kopf: PlatzKopf, c_max_us: int) -> int:
	if t_z < 0 or _gesperrt():
		return -1
	var id: int = _zaehler.naechste()
	if id < 0:
		return -1
	var k: PlatzFormat.Kopf = PlatzFormat.Kopf.new()
	k.schema_version = kopf.schema_version
	k.regeldaten_version = kopf.regeldaten_version
	k.generation = _generation
	k.journal_basis = kopf.journal_basis
	k.sicherungsnummer = 0
	k.spielzeit = kopf.spielzeit_s
	k.gruendungszeit = kopf.gruendungszeit_s
	var auftrag: _Auftrag = _Auftrag.new()
	auftrag.id = id
	auftrag.t_z = t_z
	auftrag.kodierer = PlatzKodierer.new(k, abschnitte, _uhr, c_max_us)
	if c_max_us <= 0:
		_wartende_verwerfen(t_z)
		_in_einem_zug(auftrag)
	else:
		_warteschlange.append(auftrag)
	return id


## Wartet ein Zwischenstand auf das Kodieren?
func kodiert() -> bool:
	return not _warteschlange.is_empty()


## Eine Scheibe des Kodierens aus [param budget_us] für den ältesten wartenden Zwischenstand. Ist der Block fertig, geht er an
## den Adapter. Liefert true, wenn das Kodieren dieses Zwischenstands damit endete; ohne Auftrag false.
func scheibe(scheiben: ScheibenPort, budget_us: int) -> bool:
	if _warteschlange.is_empty():
		return false
	var auftrag: _Auftrag = _warteschlange[0]
	if not auftrag.kodierer.schritt(scheiben, budget_us):
		return false
	_warteschlange.pop_front()
	_ablegen(auftrag)
	return true


## Kodiert alle wartenden Zwischenstände zu Ende und gibt sie in der Reihenfolge des Aufrufs an den Adapter. Die
## [SpeicherBruecke] ruft es vor einem Platz in einem Zug: Beim Verstecken kommen keine Bilder mehr, und der Platz nennt
## die Zwischenstände schon ([code]fenster.kontrolle[/code]); ohne Datensatz endeten ihre Aufträge nach dem Laden mit
## `zwischenstand_fehlt` (Story spielstand/052).
func abschliessen() -> void:
	while not _warteschlange.is_empty():
		var auftrag: _Auftrag = _warteschlange.pop_front()
		_in_einem_zug(auftrag)


## Löscht den Datensatz für [param t_z] in einer Transaktion mit Wächterprüfung; ohne Datensatz ist das Ergebnis &"ok" und nichts
## ändert sich. Liefert die Auftrags-ID oder -1.
func loeschen(t_z: int) -> int:
	if _gesperrt():
		return -1
	# Serialisierung: Ein Zwischenstand, der noch auf das Kodieren wartet, würde den Datensatz nach dem Löschen anlegen.
	# Er wird verworfen und als &"gescheitert" gemeldet; ein schon an den Adapter gegebener Auftrag liegt vor dem Löschen.
	_wartende_verwerfen(t_z)
	var id: int = _zaehler.naechste()
	if id < 0:
		return -1
	_offene[id] = true
	_adapter.loeschen(id, AdapterFormat.STORE_PLAETZE, schluessel_fuer(t_z).to_utf8_buffer(), _generation)
	return id


## Schreibt [param marken] (je Auftrag `[t_z, eingriff_id, versuche]`) als einen Wert nach `klein`; eine zweite Liste ersetzt
## die erste ganz, eine leere Liste löscht den Eintrag. Liefert die Auftrags-ID oder -1 bei ungültiger Liste und
## gesperrtem Spielstand.
func marken_schreiben(marken: Array[PackedInt64Array]) -> int:
	if _gesperrt():
		return -1
	var wert: PackedByteArray = PackedByteArray()
	for satz: PackedInt64Array in marken:
		if satz.size() != MARKE_WERTE or satz[0] < 0:
			return -1
		for zahl: int in satz:
			wert.append_array(AdapterFormat.int_zu_bytes(zahl))
	var id: int = _zaehler.naechste()
	if id < 0:
		return -1
	_offene[id] = true
	if marken.is_empty():
		_adapter.loeschen(id, AdapterFormat.STORE_KLEIN, SCHLUESSEL_MARKE.to_utf8_buffer(), _generation)
	else:
		_adapter.schreiben(id, AdapterFormat.STORE_KLEIN, SCHLUESSEL_MARKE.to_utf8_buffer(), wert, _generation)
	return id


## Schlüssel im Store `klein`, die der Kern über [method SpeicherPort.klein_schreiben] setzen darf (ADR-0002, Tabelle der
## Stores; §9 Schritt 3 liest sie in [LadeErgebnis]). `generation` gehört dem Wächter, `kontroll_versuch` dieser Klasse.
const KLEIN_SCHLUESSEL: Array[String] = ["zuletzt_aktiv", "zielzeit"]


## Schreibt [param wert] als 8 Byte Big Endian unter [param schluessel] nach `klein` (ADR-0002 Key Interfaces
## `klein_schreiben`), mit Wächterprüfung in einer Transaktion; ein zweiter Wert ersetzt den ersten. Liefert die
## Auftrags-ID oder -1 bei fremdem Schlüssel oder gesperrtem Spielstand.
func klein_wert_schreiben(schluessel: String, wert: int) -> int:
	if not KLEIN_SCHLUESSEL.has(schluessel) or _gesperrt():
		return -1
	var id: int = _zaehler.naechste()
	if id < 0:
		return -1
	_offene[id] = true
	_adapter.schreiben(id, AdapterFormat.STORE_KLEIN, schluessel.to_utf8_buffer(), AdapterFormat.int_zu_bytes(wert),
			_generation)
	return id


## Liest die Versuchsmarken, je Auftrag `[t_z, eingriff_id, versuche]`. Leer, wenn die Länge kein Vielfaches von
## [constant MARKE_BYTES] ist, mehr als [param hoechstens] Sätze dastehen oder ein Auftrag doppelt vorkommt (ADR-0015 Regel 4).
static func marken_lesen(wert: PackedByteArray, hoechstens: int) -> Array[PackedInt64Array]:
	var aus: Array[PackedInt64Array] = []
	if wert.size() % MARKE_BYTES != 0 or wert.size() > hoechstens * MARKE_BYTES:
		return aus
	var gesehen: Dictionary = {}
	for anfang: int in range(0, wert.size(), MARKE_BYTES):
		var satz: PackedInt64Array = PackedInt64Array()
		for i: int in MARKE_WERTE:
			satz.append(AdapterFormat.bytes_zu_int(wert, anfang + 8 * i))
		var auftrag: Array[int] = [satz[0], satz[1]]
		if gesehen.has(auftrag):
			return [] as Array[PackedInt64Array]
		gesehen[auftrag] = true
		aus.append(satz)
	return aus


func _in_einem_zug(auftrag: _Auftrag) -> void:
	auftrag.kodierer.abschliessen()
	_ablegen(auftrag)


# Gibt den fertigen Block an den Adapter; ein gescheitertes Kodieren und ein gesperrter Spielstand melden &"gescheitert".
func _ablegen(auftrag: _Auftrag) -> void:
	var ergebnis: PlatzFormat.Ergebnis = auftrag.kodierer.ergebnis()
	if not ergebnis.ok or _gesperrt():
		geschrieben.emit(auftrag.id, &"gescheitert")
		return
	_offene[auftrag.id] = true
	_adapter.schreiben(auftrag.id, AdapterFormat.STORE_PLAETZE, schluessel_fuer(auftrag.t_z).to_utf8_buffer(),
			ergebnis.bytes, _generation)


# Verwirft wartende Aufträge für [param t_z] und meldet sie als &"gescheitert".
func _wartende_verwerfen(t_z: int) -> void:
	var verworfen: Array[_Auftrag] = []
	for auftrag: _Auftrag in _warteschlange:
		if auftrag.t_z == t_z:
			verworfen.append(auftrag)
	for auftrag: _Auftrag in verworfen:
		_warteschlange.erase(auftrag)
	for auftrag: _Auftrag in verworfen:
		geschrieben.emit(auftrag.id, &"gescheitert")


func _gesperrt() -> bool:
	return _platz_schreiber != null and _platz_schreiber.gesperrt


func _on_fertig(auftrag_id: int, ergebnis: StringName, _daten: PackedByteArray) -> void:
	if not _offene.has(auftrag_id):
		return
	_offene.erase(auftrag_id)
	geschrieben.emit(auftrag_id, ergebnis)
