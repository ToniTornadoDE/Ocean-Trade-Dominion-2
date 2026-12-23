## Gründung einer neuen Welt auf dem Spielstand (GDD spielstand.md Regel 1, ADR-0002 §16;
## Story 021).
##
## Ablauf: eine neue Generation g beanspruchen, den Platz mit Generation g und `journal_basis`
## g bauen, nacheinander Platz A und B bestätigt schreiben (Sicherungsnummern höchste lokale
## gültige plus 1 und plus 2), danach `laden(wert)` jeder Quelle mit dem gezogenen
## `neue_welt_wert()` und zuletzt [signal welt_angelegt]. Alte Journal-Einträge tragen eine
## kleinere Generation und werden nie wiedergegeben; sie werden nicht gelöscht.
##
## Hier endet die Gründung am Port: Gründungsblatt, Bestätigungsstreifen und Abbruch gehören
## dem Epic Identität/Einstieg.
class_name SpielstandGruendung
extends RefCounted

## Die Gründung ist beendet. [param ergebnis]: &"ok", &"gescheitert", &"woanders_geoeffnet"
## oder &"nicht_verfuegbar".
signal welt_angelegt(auftrag_id: int, ergebnis: StringName)

enum _Schritt { RUHT, BEANSPRUCHEN, PLATZ_ERSTER, PLATZ_ZWEITER }

var _spielstand: Spielstand
var _adapter: SpeicherAdapter
var _uhr: UhrPort
var _platz_frist_ms: int
var _nummern: Array[int]
var _ohne_speicher: bool
var _zaehler: AuftragsZaehler
var _schritt: _Schritt = _Schritt.RUHT
var _gescheitert: bool = false
var _gesperrt: bool = false
var _offene_id: int = -1
var _gruendungs_id: int = -1
var _generation: int = 0
var _kopf: PlatzKopf = null
var _abschnitte: Dictionary = {}
var _werte: Dictionary = {}
var _schreiber: PlatzSchreiber = null
var _t_sichtbar_ms: int = 0
var _frist_bild_max_ms: int = -1


## [param spielstand] hält die angemeldeten Quellen. [param adapter] ist der rohe Speicher,
## [param uhr] liefert die Sicherungszeit, [param platz_frist_ms] kommt aus Klasse B.
## [param nummer_a] und [param nummer_b] sind die lokalen Sicherungsnummern der Plätze nach
## dem Laden ([constant SicherungRegeln.UNGUELTIG] für einen ungültigen Platz).
## [param ohne_speicher] ist wahr, wenn der Spielstand ohne Datenbank läuft (L10, §17).
## Die Auftrags-IDs kommen aus dem Zähler des Spielstands ([method Spielstand.auftraege]).
func _init(spielstand: Spielstand, adapter: SpeicherAdapter, uhr: UhrPort, platz_frist_ms: int,
		nummer_a: int = SicherungRegeln.UNGUELTIG, nummer_b: int = SicherungRegeln.UNGUELTIG,
		ohne_speicher: bool = false) -> void:
	_spielstand = spielstand
	_adapter = adapter
	_uhr = uhr
	_platz_frist_ms = platz_frist_ms
	_nummern = [nummer_a, nummer_b]
	_ohne_speicher = ohne_speicher
	_zaehler = spielstand.auftraege()


## Der Host meldet den Stand des Zählers sichtbarer Zeit (ADR-0003 §6, Nachtrag V7). Läuft
## ein Platzschreiben länger als `platz_frist_ms`, endet die Gründung mit &"gescheitert".
func sichtbare_zeit_setzen(ms: int) -> void:
	_t_sichtbar_ms = ms
	if _schreiber == null:
		return
	_schreiber.sichtbare_zeit_setzen(ms)
	if _schritt in [_Schritt.PLATZ_ERSTER, _Schritt.PLATZ_ZWEITER] and _schreiber.schreibt() \
			and _schreiber.nicht_gesichert():
		_ende(&"gescheitert")


## Setzt `frist_bild_max_ms` (Klasse B): So viele ms zählt eine Meldung der sichtbaren Zeit höchstens auf
## `platz_frist_ms` (ADR-0003 §6, Nachtrag „Lange Bilder“). Ohne Aufruf zählt jede Meldung voll.
func frist_bild_max_setzen(ms: int) -> void:
	_frist_bild_max_ms = ms
	if _schreiber != null:
		_schreiber.bild_max_setzen(ms)


## Ist eine Gründung offen?
func offen() -> bool:
	return _schritt != _Schritt.RUHT


## Legt eine neue Welt an. [param abschnitte] sind die Abschnitte des Kerns (Schlüssel auf
## [PlatzFormat.Abschnitt]); die drei eigenen Abschnitte zieht der Spielstand aus
## `neue_welt_wert()`. [param kopf] trägt Schema, Regeldaten und Spielzeit; Generation und
## `journal_basis` setzt die Gründung. Liefert die Auftrags-ID, die [signal welt_angelegt]
## trägt, oder -1, wenn eine Gründung offen ist oder eine gescheitert ist (bis zum Neuladen).
func welt_anlegen(abschnitte: Dictionary, kopf: PlatzKopf) -> int:
	if _schritt != _Schritt.RUHT or _gesperrt:
		return -1
	# Gesperrt („woanders geöffnet“): keine Generation, kein Platz (simulationskern/story-051 AC-5). „Laden
	# gescheitert“ sperrt die Gründung nicht: die bestätigte neue Welt ist dort der Weg nach Bereit (GDD
	# spielstand.md, States and Transitions). Ohne Speicher endet die Gründung selbst mit nicht_verfuegbar (L10).
	if _spielstand.status() == SpeicherStatus.Wert.GESPERRT:
		return -1
	_gruendungs_id = _zaehler.naechste()
	if _gruendungs_id < 0:
		return -1
	_abschnitte = abschnitte.duplicate()
	_abschnitte.merge(_spielstand.neue_welt_abschnitte(), true)
	_werte = {}
	for schluessel: StringName in Spielstand.EIGENE_SCHLUESSEL:
		if _abschnitte.has(schluessel):
			_werte[schluessel] = (_abschnitte[schluessel] as PlatzFormat.Abschnitt).inhalt
	_kopf = PlatzKopf.new()
	_kopf.spielzeit_s = kopf.spielzeit_s
	_kopf.gruendungszeit_s = kopf.gruendungszeit_s
	_kopf.schema_version = kopf.schema_version
	_kopf.regeldaten_version = kopf.regeldaten_version

	if _ohne_speicher:
		_schritt = _Schritt.BEANSPRUCHEN
		_ende(&"nicht_verfuegbar")
		return _gruendungs_id

	_schritt = _Schritt.BEANSPRUCHEN
	_offene_id = _zaehler.naechste()
	if _offene_id < 0:
		_schritt = _Schritt.RUHT
		return -1
	# Platz und Journal der alten Welt beginnen nichts mehr: Nach dem Beanspruchen trügen sie die alte Generation, und der
	# Speicher meldete der neuen Welt „woanders geöffnet“. Nach einem Scheitern bleibt die Sperre bis zum Neuladen.
	_spielstand.ersetzen_sperren()
	_adapter.fertig.connect(_on_fertig)
	_adapter.beanspruchen(_offene_id, false)
	return _gruendungs_id


func _on_fertig(auftrag_id: int, ergebnis: StringName, daten: PackedByteArray) -> void:
	if _schritt != _Schritt.BEANSPRUCHEN or auftrag_id != _offene_id:
		return
	_adapter.fertig.disconnect(_on_fertig)
	if ergebnis != &"ok":
		_ende(&"woanders_geoeffnet" if ergebnis == &"woanders_geoeffnet" else &"gescheitert")
		return
	_generation = AdapterFormat.bytes_zu_int(daten, 0)
	_kopf.journal_basis = _generation
	_schreiber = PlatzSchreiber.new(_adapter, _uhr, _platz_frist_ms, _generation,
			_nummern[0], _nummern[1], 1, _zaehler)
	_schreiber.bild_max_setzen(_frist_bild_max_ms)
	_schreiber.sichtbare_zeit_setzen(_t_sichtbar_ms)
	_schreiber.geschrieben.connect(_on_platz_geschrieben)
	_schritt = _Schritt.PLATZ_ERSTER
	_platz_schreiben()


func _platz_schreiben() -> void:
	_schreiber.schreiben(_abschnitte, _kopf)


func _on_platz_geschrieben(_auftrag_id: int, ergebnis: StringName) -> void:
	if _schritt == _Schritt.RUHT:
		return
	if ergebnis != &"ok":
		_ende(&"woanders_geoeffnet" if ergebnis == &"woanders_geoeffnet" else &"gescheitert")
		return
	if _schritt == _Schritt.PLATZ_ERSTER:
		_schritt = _Schritt.PLATZ_ZWEITER
		_platz_schreiben()
		return
	_spielstand.eigenabschnitte_uebernehmen(_werte)
	_schreiber_uebergeben()
	_ende(&"ok")


# Nach zwei bestätigten Plätzen gehören Platzschreiber und Journal dem Spielstand (ADR-0002 §16): Generation g und die
# eben geschriebenen Sicherungsnummern. Ohne diesen Schritt fehlte das Journal, und der Kern lehnte jedes
# Spielerkommando mit `nicht_gesichert` ab. Die Log-Enden bleiben ungültig: Gekürzt wird erst, wenn beide Plätze
# unter dem neuen Schreiber bestätigt sind (Regel 9).
func _schreiber_uebergeben() -> void:
	var nummern: Array[int] = _schreiber.nummern()
	_spielstand.ersetzen_freigeben()
	_spielstand.platz_schreiber_bauen(_adapter, _uhr, _platz_frist_ms, _generation, nummern[0], nummern[1])
	_spielstand.journal_bauen(_adapter, _generation, SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG)


func _ende(ergebnis: StringName) -> void:
	if ergebnis == &"nicht_verfuegbar":
		_spielstand.eigenabschnitte_uebernehmen(_werte)
	elif ergebnis == &"gescheitert" or ergebnis == &"woanders_geoeffnet":
		_gesperrt = true
	_schritt = _Schritt.RUHT
	welt_angelegt.emit(_gruendungs_id, ergebnis)
