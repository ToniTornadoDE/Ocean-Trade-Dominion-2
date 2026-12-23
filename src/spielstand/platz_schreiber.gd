## Platzschreiben des Spielstands (GDD spielstand.md Regeln 3, 8 und 10; ADR-0002 §3, §6;
## Story 012).
##
## Baut den Platz mit [PlatzFormat], wählt den Platz nach Regel 8 und schreibt ihn in genau
## einer Transaktion auf genau einen Store. Ein Schreiben gilt erst als bestätigt, wenn der
## [SpeicherAdapter] &"ok" meldet (`oncomplete`). Höchstens eine Platztransaktion ist offen,
## auch nach Ablauf von `platz_frist_ms`; dann gilt „nicht gesichert“, die Transaktion bleibt
## offen, und es beginnt keine zweite.
##
## Die Frist zählt sichtbare Zeit (ADR-0003 §6, Nachtrag V7): der Host meldet je Iteration den
## Stand über [method sichtbare_zeit_setzen]; der Beginn des Schreibens merkt sich den
## zuletzt gezählten Stand. Je Meldung zählen höchstens `frist_bild_max_ms`
## ([method bild_max_setzen]), damit lange Bilder nicht als Ausfall des Speichers gelten.
class_name PlatzSchreiber
extends RefCounted

## Ein Platzschreiben ist beendet. [param ergebnis]: &"ok", &"gescheitert", &"speicher_voll"
## oder &"woanders_geoeffnet". Bei einem verspätet bestätigten Schreiben kommt es auch nach
## Ablauf der Frist.
signal geschrieben(auftrag_id: int, ergebnis: StringName)

## Ein Platz ist bestätigt (`oncomplete`). [param platz] ist 0 (A) oder 1 (B), [param log_ende]
## das Log-Ende, das der Aufrufer beim Schreiben nannte (-1, wenn er keines nannte). Das
## [Journal] kürzt damit nach Regel 9. Kommt vor [signal geschrieben].
signal platz_bestaetigt(platz: int, log_ende: int)

## Platznamen im Store `plaetze`, Index 0 und 1 (ADR-0002 §2).
const PLATZNAMEN: Array[String] = ["A", "B"]

## Ist ein Journal-Eintrag offen? Der Journal-Schreiber (Story 013) setzt es; solange es
## wahr ist, beginnt kein Platzschreiben (Regel 8).
var eintrag_offen: bool = false

## Ist der Spielstand gesperrt (ohne Speicher, gesperrt, Laden gescheitert)? Dann beginnt kein
## Platzschreiben; [method schreiben] liefert -1 (Story 022). Der [Spielstand] setzt es.
var gesperrt: bool = false

var _adapter: SpeicherAdapter
var _uhr: UhrPort
var _platz_frist_ms: int
var _generation: int
var _nummern: Array[int] = [SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG]
var _zaehler: AuftragsZaehler
var _offenes_log_ende: int = -1
var _offene_id: int = -1
var _offener_platz: int = -1
var _offene_nummer: int = 0
# Zuletzt gemeldeter Stand des Hosts und der daraus gekürzt gezählte Stand der Frist.
var _t_gemeldet_ms: int = 0
var _t_sichtbar_ms: int = 0
var _t_start_ms: int = 0
# Höchstwert je Meldung in ms; unter 1 zählt jede Meldung voll.
var _bild_max_ms: int = -1
var _gescheitert: bool = false
## Der Kodierer eines Platzes in Scheiben (Story 041); null, wenn keiner läuft.
var _kodierer: PlatzKodierer = null
## Die größte Scheibe des zuletzt beendeten Kodierens in Mikrosekunden (Story 048, zur Prüfung von `c_max_us`).
var _groesste_scheibe_us: int = 0


## [param adapter] ist der rohe Speicher, [param uhr] liefert die Sicherungszeit,
## [param platz_frist_ms] kommt aus Klasse B, [param generation] ist die beanspruchte
## Generation. [param nummer_a] und [param nummer_b] sind die Sicherungsnummern der Plätze
## nach dem Laden ([constant SicherungRegeln.UNGUELTIG] für einen ungültigen Platz).
## [param zaehler] teilt die Auftrags-IDs mit den anderen Schreibern des [Spielstand]
## (siehe [AuftragsZaehler]); ohne ihn zählt der Schreiber allein ab [param erste_auftrag_id].
func _init(adapter: SpeicherAdapter, uhr: UhrPort, platz_frist_ms: int, generation: int,
		nummer_a: int = SicherungRegeln.UNGUELTIG, nummer_b: int = SicherungRegeln.UNGUELTIG,
		erste_auftrag_id: int = 1,
		zaehler: AuftragsZaehler = null) -> void:
	_adapter = adapter
	_uhr = uhr
	_platz_frist_ms = platz_frist_ms
	_generation = generation
	_nummern = [nummer_a, nummer_b]
	_zaehler = zaehler if zaehler != null else AuftragsZaehler.new(erste_auftrag_id)
	_adapter.fertig.connect(_on_fertig)


## Setzt `frist_bild_max_ms` (Klasse B; ADR-0003 §6, Nachtrag „Lange Bilder“): So viele ms zählt eine Meldung
## höchstens auf die Frist. Ohne Aufruf oder mit einem Wert unter 1 zählt jede Meldung voll.
func bild_max_setzen(ms: int) -> void:
	_bild_max_ms = ms


## Der Host meldet den Stand seines Zählers sichtbarer Zeit (ms); er steigt nur bei
## sichtbarem Tab und läuft nur vorwärts.
func sichtbare_zeit_setzen(ms: int) -> void:
	var zuwachs_ms: int = maxi(0, ms - _t_gemeldet_ms)
	_t_gemeldet_ms = ms
	_t_sichtbar_ms += mini(zuwachs_ms, _bild_max_ms) if _bild_max_ms > 0 else zuwachs_ms


## Die Sicherungsnummern der Plätze A und B, wie dieser Schreiber sie kennt (nach jedem bestätigten Platz
## nachgeführt; [constant SicherungRegeln.UNGUELTIG] für einen ungültigen Platz). Eine Kopie.
func nummern() -> Array[int]:
	return _nummern.duplicate()


## Die Generation, unter der dieser Schreiber schreibt.
func generation() -> int:
	return _generation


## Die Auftrags-ID, die der nächste Schreibauftrag erhält.
func naechste_auftrag_id() -> int:
	return _zaehler.vorschau()


## Ist eine Platztransaktion offen? Bleibt wahr auch nach Ablauf der Frist.
func schreibt() -> bool:
	return _offene_id >= 0


## Gilt „nicht gesichert“? Wahr nach einem gescheiterten Platzschreiben bis zum nächsten
## bestätigten Platz, und solange ein offenes Schreiben die Frist überschritten hat (Regel 10).
func nicht_gesichert() -> bool:
	return _gescheitert or SicherungRegeln.platz_frist_abgelaufen(
			schreibt(), _t_sichtbar_ms, _t_start_ms, _platz_frist_ms)


## Ist ein Platz zu sichern? Formel `platz_faellig` mit dem Zustand dieses Schreibers
## (offener Journal-Eintrag, offene Platztransaktion). Der Aufrufer fragt am Ereignisrand.
func platz_faellig(sichtbar: bool, live: bool, t_uhr_s: int, t_platz_ok_s: int,
		platz_takt_s: int, journal_ungesichert: int, journal_platz_max: int) -> bool:
	return SicherungRegeln.platz_faellig(sichtbar, live, eintrag_offen, schreibt(),
			t_uhr_s, t_platz_ok_s, platz_takt_s, journal_ungesichert, journal_platz_max)


## Beginnt ein Platzschreiben und liefert die Auftrags-ID. Liefert -1, wenn nichts beginnt:
## eine Platztransaktion ist offen (auch nach Fristablauf), ein Journal-Eintrag ist offen oder
## [member gesperrt] ist wahr.
## [param abschnitte]: Schlüssel auf [PlatzFormat.Abschnitt]. Scheitert das Kodieren, beginnt
## keine Transaktion; [signal geschrieben] meldet &"gescheitert" und „nicht gesichert“ gilt.
## [param log_ende] ist das Log-Ende des Zustands im Platz; [signal platz_bestaetigt] reicht
## es weiter.
func schreiben(abschnitte: Dictionary, kopf: PlatzKopf, log_ende: int = -1) -> int:
	if gesperrt or schreibt() or eintrag_offen:
		return -1
	var id: int = _zaehler.naechste()
	if id < 0:
		return -1
	var platz: int = SicherungRegeln.platz_waehlen(_nummern)
	var nummer: int = SicherungRegeln.naechste_nummer(_nummern)

	var k: PlatzFormat.Kopf = PlatzFormat.Kopf.new()
	k.schema_version = kopf.schema_version
	k.regeldaten_version = kopf.regeldaten_version
	k.generation = _generation
	k.journal_basis = kopf.journal_basis
	k.sicherungsnummer = nummer
	k.spielzeit = kopf.spielzeit_s
	k.gruendungszeit = kopf.gruendungszeit_s
	var gebaut: PlatzFormat.Ergebnis = PlatzFormat.bauen(k, abschnitte, _uhr)
	if not gebaut.ok:
		_gescheitert = true
		geschrieben.emit(id, &"gescheitert")
		return id

	# Zustand vor dem Aufruf setzen: der Fake meldet noch innerhalb des Aufrufs.
	_offene_id = id
	_offener_platz = platz
	_offene_nummer = nummer
	_offenes_log_ende = log_ende
	_t_start_ms = _t_sichtbar_ms
	_adapter.schreiben(id, AdapterFormat.STORE_PLAETZE, PLATZNAMEN[platz].to_utf8_buffer(),
			gebaut.bytes, _generation)
	return id


## Ist ein Platz in Scheiben in Arbeit ([method schreiben_in_scheiben])? Dann gilt auch [method schreibt].
func kodiert() -> bool:
	return _kodierer != null


## Beginnt ein Platzschreiben mit dem Kodieren in Scheiben (ADR-0002 §10, Story 041): wie [method schreiben], aber der
## Platz wird nicht in einem Zug kodiert. [param abschnitte] wird am Aufruf (dem Ereignisrand) tief kopiert; die Zeit des
## Platzes ist die der Kopie. Die Arbeit läuft über [method scheibe]. Eine zweite Platztransaktion beginnt erst, wenn
## diese bestätigt oder gescheitert ist (auch [method schreiben] liefert bis dahin -1). Die Frist
## ([method nicht_gesichert]) zählt ab diesem Aufruf. [param c_max_us] (Kern, Klasse B) deckelt jede Scheibe. Der Snapshot
## und [param log_ende] stammen beide vom Ereignisrand dieses Aufrufs; ein Journal-Eintrag, der sich danach öffnet,
## liegt hinter `log_ende` und bleibt nach Regel 9 im Store. Liefert die Auftrags-ID oder -1, wenn nichts beginnt.
func schreiben_in_scheiben(abschnitte: Dictionary, kopf: PlatzKopf, c_max_us: int, log_ende: int = -1) -> int:
	if gesperrt or schreibt() or eintrag_offen:
		return -1
	var id: int = _zaehler.naechste()
	if id < 0:
		return -1
	var platz: int = SicherungRegeln.platz_waehlen(_nummern)
	var nummer: int = SicherungRegeln.naechste_nummer(_nummern)
	var k: PlatzFormat.Kopf = PlatzFormat.Kopf.new()
	k.schema_version = kopf.schema_version
	k.regeldaten_version = kopf.regeldaten_version
	k.generation = _generation
	k.journal_basis = kopf.journal_basis
	k.sicherungsnummer = nummer
	k.spielzeit = kopf.spielzeit_s
	k.gruendungszeit = kopf.gruendungszeit_s
	_kodierer = PlatzKodierer.new(k, abschnitte, _uhr, c_max_us)
	_offene_id = id
	_offener_platz = platz
	_offene_nummer = nummer
	_offenes_log_ende = log_ende
	_t_start_ms = _t_sichtbar_ms
	return id


## Verwirft ein laufendes Kodieren, damit der Aufrufer den aktuellen Stand sofort in einem Zug schreiben kann (Kern beim
## Verstecken, Story 048). Das Kodieren hat noch nichts an den Adapter gegeben, es bleibt also nichts offen. Tut nichts
## und liefert false, wenn keines läuft oder wenn ein neuer Platz ohnehin nicht beginnen dürfte ([member gesperrt] oder
## [member eintrag_offen]); dann läuft das Kodieren weiter. Liefert true, wenn es verworfen wurde.
func kodieren_verwerfen() -> bool:
	if _kodierer == null or gesperrt or eintrag_offen:
		return false
	_kodierer = null
	_offene_id = -1
	_offener_platz = -1
	return true


## Die größte Scheibe des zuletzt beendeten Kodierens in Mikrosekunden; 0, solange keines endete.
func groesste_scheibe_us() -> int:
	return _groesste_scheibe_us


## Eine Scheibe des Kodierens aus dem Restbudget [param budget_us] (Kern: `c_max_us`), nach Live und vor Prognose.
## Ist der Block fertig, geht er an den Adapter; scheitert das Kodieren, meldet [signal geschrieben] &"gescheitert" und
## „nicht gesichert“ gilt. Tut nichts, wenn kein Platz in Arbeit ist. Liefert true, wenn das Kodieren damit endete.
func scheibe(scheiben: ScheibenPort, budget_us: int) -> bool:
	if _kodierer == null:
		return false
	if not _kodierer.schritt(scheiben, budget_us):
		return false
	var ergebnis: PlatzFormat.Ergebnis = _kodierer.ergebnis()
	_groesste_scheibe_us = _kodierer.groesste_scheibe_us()
	_kodierer = null
	var id: int = _offene_id
	if not ergebnis.ok:
		_offene_id = -1
		_offener_platz = -1
		_gescheitert = true
		geschrieben.emit(id, &"gescheitert")
		return true
	if gesperrt:
		_offene_id = -1
		_offener_platz = -1
		_gescheitert = true
		geschrieben.emit(id, &"gescheitert")
		return true
	_adapter.schreiben(id, AdapterFormat.STORE_PLAETZE, PLATZNAMEN[_offener_platz].to_utf8_buffer(),
			ergebnis.bytes, _generation)
	return true


func _on_fertig(auftrag_id: int, ergebnis: StringName, _daten: PackedByteArray) -> void:
	if auftrag_id != _offene_id:
		return
	var platz: int = _offener_platz
	_offene_id = -1
	_offener_platz = -1
	if ergebnis == &"ok":
		_nummern[platz] = _offene_nummer
		_gescheitert = false
		platz_bestaetigt.emit(platz, _offenes_log_ende)
	else:
		_gescheitert = true
	geschrieben.emit(auftrag_id, ergebnis)
