## Spielstand: setzt den SpeicherPort um (ADR-0002). Diese Datei trägt bisher die
## Anmeldung der Eigenabschnitt-Quellen (Story 009); Platzbau und Laden folgen in
## späteren Stories und rufen `eigenabschnitte_ziehen` und `eigenabschnitte_uebernehmen`.
class_name Spielstand
extends RefCounted

## Die drei reservierten Schlüssel, die nie über den Kern gehen (ADR-0002 §15).
const EIGENE_SCHLUESSEL: Array[StringName] = [&"einstieg", &"logbuch", &"messung"]

## Alle reservierten Schlüssel; kein Fachsystem darf einen davon anmelden (Spielstand AC-13).
const RESERVIERTE_SCHLUESSEL: Array[StringName] = [
	&"log", &"verwaltung", &"messung", &"einstieg", &"logbuch",
]

var _quellen: Dictionary = {}  # StringName -> EigenabschnittQuelle
var _reihenfolge: Array[StringName] = []
var _anmeldefehler: PackedStringArray = PackedStringArray()
var _schreiber: PlatzSchreiber = null
var _sichtbare_zeit_ms: int = 0
var _zaehler: AuftragsZaehler = AuftragsZaehler.new()
var _journal: Journal = null


## Meldet eine Quelle an; der Host tut das vor `laden_starten`. Ein anderer Schlüssel als
## die drei eigenen oder eine zweite Quelle für denselben Schlüssel ist ein Programmfehler:
## Sie wird nicht angenommen und der Fehler in `anmeldefehler()` vermerkt.
func eigenabschnitt_anmelden(quelle: EigenabschnittQuelle) -> void:
	var schluessel: StringName = quelle.schluessel()
	if not EIGENE_SCHLUESSEL.has(schluessel):
		_anmeldefehler.append("Schlüssel '%s' ist kein Eigenabschnitt" % schluessel)
		return
	if _quellen.has(schluessel):
		_anmeldefehler.append("Zweite Quelle für Schlüssel '%s'" % schluessel)
		return
	_quellen[schluessel] = quelle
	_reihenfolge.append(schluessel)


## Baut die Ladepipeline für Schritte 1 bis 3 (Story 010) über [param adapter] und dem Port
## zur Regeldaten-Prüfung. Der Aufrufer verbindet [signal LadePipeline.fertig] und ruft `starten()`.
func lade_pipeline_bauen(adapter: SpeicherAdapter, pruefer: RegeldatenPruefer) -> LadePipeline:
	return LadePipeline.new(adapter, pruefer)


## Der Host meldet je Iteration den Stand seines Zählers sichtbarer Zeit (ADR-0003 §6,
## Nachtrag V7), vor der Scheibe des Kerns. Der Spielstand merkt sich den Stand, wenn eine
## Platztransaktion beginnt, und vergleicht ihn mit `platz_frist_ms`.
func sichtbare_zeit_setzen(ms: int) -> void:
	_sichtbare_zeit_ms = ms
	if _schreiber != null:
		_schreiber.sichtbare_zeit_setzen(ms)


## Legt den Platzschreiber an (nach dem Laden bekannt: Generation und Sicherungsnummern der
## Plätze, [constant SicherungRegeln.UNGUELTIG] für einen ungültigen Platz). Ersetzt einen
## früheren Schreiber.
func platz_schreiber_bauen(adapter: SpeicherAdapter, uhr: UhrPort, platz_frist_ms: int,
		generation: int, nummer_a: int, nummer_b: int) -> PlatzSchreiber:
	_schreiber = PlatzSchreiber.new(adapter, uhr, platz_frist_ms, generation, nummer_a, nummer_b,
			1, _zaehler)
	_schreiber.sichtbare_zeit_setzen(_sichtbare_zeit_ms)
	return _schreiber


## Der Platzschreiber; null, bevor [method platz_schreiber_bauen] lief.
func platz_schreiber() -> PlatzSchreiber:
	return _schreiber


## Der Zähler der Auftrags-IDs; er lebt so lang wie der Spielstand (Story 013).
func auftraege() -> AuftragsZaehler:
	return _zaehler


## Legt das Journal an (Story 013) und verbindet es mit dem Platzschreiber, falls einer da ist.
## [param ende_a] und [param ende_b] sind die Log-Enden der geladenen Plätze
## ([constant SicherungRegeln.UNGUELTIG] für einen ungültigen Platz). Ersetzt ein früheres Journal.
func journal_bauen(adapter: SpeicherAdapter, generation: int, ende_a: int, ende_b: int,
		eintraege_max: int = Journal.EINTRAEGE_MAX_VORSCHLAG) -> Journal:
	_journal = Journal.new(adapter, _zaehler, generation, _schreiber, ende_a, ende_b, eintraege_max)
	return _journal


## Das Journal; null, bevor [method journal_bauen] lief.
func journal() -> Journal:
	return _journal


## Programmfehler der Anmeldung; nicht leer heißt: der Start muss scheitern.
func anmeldefehler() -> PackedStringArray:
	return _anmeldefehler


## Zieht `wert_lesen()` jeder angemeldeten Quelle und liefert tiefe Kopien unter ihren
## Schlüsseln, in Reihenfolge der Anmeldung. Ändert keinen Zustand der Quellen.
func eigenabschnitte_ziehen() -> Dictionary:
	var werte: Dictionary = {}
	for schluessel: StringName in _reihenfolge:
		var quelle: EigenabschnittQuelle = _quellen[schluessel]
		werte[schluessel] = _tief_kopieren(quelle.wert_lesen())
	return werte


## Gibt jeder angemeldeten Quelle ihren geprüften Wert (`laden(wert)`), in Reihenfolge der
## Anmeldung. Nur nach gelungenem Laden aufrufen; fehlt ein Schlüssel, bleibt die Quelle unberührt.
func eigenabschnitte_uebernehmen(werte: Dictionary) -> void:
	for schluessel: StringName in _reihenfolge:
		if werte.has(schluessel):
			var quelle: EigenabschnittQuelle = _quellen[schluessel]
			quelle.laden(_tief_kopieren(werte[schluessel]))


## Zieht `neue_welt_wert()` jeder angemeldeten Quelle und liefert sie als
## [PlatzFormat.Abschnitt] mit der Version der Quelle, in Reihenfolge der Anmeldung (Story 021,
## ADR-0002 §16). Ändert keinen Zustand der Quellen.
func neue_welt_abschnitte() -> Dictionary:
	var abschnitte: Dictionary = {}
	for schluessel: StringName in _reihenfolge:
		var quelle: EigenabschnittQuelle = _quellen[schluessel]
		abschnitte[schluessel] = PlatzFormat.Abschnitt.new(quelle.version(),
				_tief_kopieren(quelle.neue_welt_wert()))
	return abschnitte


## Prüft die Schlüssel, die Fachsysteme anmelden (Build-Prüfung, Spielstand AC-13).
## Liefert die verbotenen Schlüssel; leer heißt: bestanden.
static func reservierte_schluessel_finden(fachsystem_schluessel: Array[StringName]) -> Array[StringName]:
	var treffer: Array[StringName] = []
	for schluessel: StringName in fachsystem_schluessel:
		if RESERVIERTE_SCHLUESSEL.has(schluessel) and not treffer.has(schluessel):
			treffer.append(schluessel)
	return treffer


static func _tief_kopieren(wert: Variant) -> Variant:
	if wert is Array or wert is Dictionary:
		return wert.duplicate(true)
	return wert
