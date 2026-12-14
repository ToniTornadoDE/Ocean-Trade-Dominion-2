## Ersetzen des lokalen Stands durch einen geprüften Importblock (GDD spielstand.md Regel 17;
## ADR-0002 §13, §18; Story 019).
##
## Ablauf: eine neue Generation g beanspruchen (mit der Marke `ersetzen_offen`, wenn der Block
## mindestens einen Journal-Eintrag trägt), den Platz des Blocks mit Generation g und
## `journal_basis` g nacheinander in beide Plätze schreiben (je bestätigt; Sicherungsnummern
## höchste lokale gültige plus 1 und plus 2; Datenprüfsumme neu), dann in einer einzigen
## Journal-Transaktion das alte Journal durch die Einträge des Blocks ersetzen (Generation g,
## Log-Index unverändert) und die Marke löschen. Danach endet der Ablauf mit
## [signal neu_laden_angefordert]; das Neuladen löst der Host aus.
##
## Beide Plätze tragen die Sicherungszeit des Blocks, nie die der Geräteuhr: Die Bytes des
## Platzes bleiben bis auf Generation, `journal_basis`, Sicherungsnummer und Prüfsumme
## unverändert. Jedes Ende meldet [signal ersetzt] mit dem Ergebnis.
##
## Wartet ein Journal-Eintrag auf seine Bestätigung ([method Journal.eintrag_offen]), beginnt das
## Ersetzen erst nach dessen Bestätigung oder Scheitern, oder wenn der Host [method frist_abgelaufen]
## meldet (AC-33). Mit dem Beginn sperrt es Platz und Journal ([method Spielstand.ersetzen_sperren]);
## danach lehnt der Kern jedes Spielerkommando bis zum Neuladen ab. Endet das Ersetzen ohne
## Neuladen, fällt die Sperre wieder.
##
## Scheitern (GDD Edge Cases, AC-32; ADR-0002 §18): Ist der erste Platz bestätigt, trägt der
## lokale Speicher schon den Stand des Blocks; scheitert danach der zweite Platz oder die
## Journal-Transaktion, folgt auf [signal ersetzt] (`gescheitert`) ebenfalls
## [signal neu_laden_angefordert]. Die Marke `ersetzen_offen` bleibt und überlebt das
## Neuladen; die nächste Ladepipeline liest sie ([method LadePipeline.Ergebnis.eintraege_fehlen]).
## Scheitert schon der erste Platz, bleibt die alte Welt unverändert: kein Neuladen.
## `woanders_geoeffnet` löst nie ein Neuladen aus; das andere Fenster besitzt den Speicher.
class_name SpielstandErsetzen
extends RefCounted

## Das Ersetzen ist beendet. [param ergebnis]: &"ok", &"gescheitert" oder &"woanders_geoeffnet".
signal ersetzt(auftrag_id: int, ergebnis: StringName)

## Der Host lädt neu (Regel 17): nach gelungenem Ablauf oder nach dem Scheitern, nachdem der
## erste Platz bestätigt war (AC-32). Kommt nach [signal ersetzt].
signal neu_laden_angefordert

# Kopffelder des Platzes (Index der int64-Felder nach der Kennung, siehe PlatzFormat.Kopf).
const _FELD_GENERATION: int = 3
const _FELD_JOURNAL_BASIS: int = 4
const _FELD_SICHERUNGSNUMMER: int = 5
# Byte-Versätze im Kopf eines Journal-Eintragswerts (siehe Journal.eintrag_bauen).
const _EINTRAG_OFFSET_GENERATION: int = 8
const _EINTRAG_OFFSET_PRUEFSUMME: int = 24

enum _Schritt { RUHT, WARTEN, BEANSPRUCHEN, PLATZ_ERSTER, PLATZ_ZWEITER, JOURNAL }

var _spielstand: Spielstand
var _adapter: SpeicherAdapter
var _nummern: Array[int]
var _zaehler: AuftragsZaehler
var _schritt: _Schritt = _Schritt.RUHT
var _ersetzen_id: int = -1
var _offene_id: int = -1
var _generation: int = 0
var _pruefung: ImportPruefung = null


## [param spielstand] liefert Auftragszähler und Sperre ([method Spielstand.schreiben_gesperrt]).
## [param adapter] ist der rohe Speicher. [param nummer_a] und [param nummer_b] sind die
## Sicherungsnummern der lokalen Plätze ([constant SicherungRegeln.UNGUELTIG] für einen
## ungültigen Platz).
func _init(spielstand: Spielstand, adapter: SpeicherAdapter,
		nummer_a: int = SicherungRegeln.UNGUELTIG, nummer_b: int = SicherungRegeln.UNGUELTIG) -> void:
	_spielstand = spielstand
	_adapter = adapter
	_nummern = [nummer_a, nummer_b]
	_zaehler = spielstand.auftraege()


## Läuft ein Ersetzen?
func offen() -> bool:
	return _schritt != _Schritt.RUHT


## Beginnt das Ersetzen mit [param pruefung] (Ergebnis von [method SpielstandExport.importieren_pruefen])
## und liefert die Auftrags-ID, die [signal ersetzt] trägt. Liefert -1, wenn nichts beginnt:
## die Prüfung erlaubt es nicht ([method ImportPruefung.ersetzen_erlaubt]), ein Ersetzen läuft
## schon oder der Spielstand ist gesperrt.
func ersetzen(pruefung: ImportPruefung) -> int:
	if _schritt != _Schritt.RUHT or _spielstand.schreiben_gesperrt() \
			or not pruefung.ersetzen_erlaubt() or pruefung.platz == null:
		return -1
	_ersetzen_id = _zaehler.naechste()
	_offene_id = _zaehler.naechste()
	if _ersetzen_id < 0 or _offene_id < 0:
		return -1
	_pruefung = pruefung
	var journal: Journal = _spielstand.journal()
	if journal != null and journal.eintrag_offen():
		_schritt = _Schritt.WARTEN
		journal.angehaengt.connect(_on_eintrag_beendet)
		return _ersetzen_id
	_beginnen()
	return _ersetzen_id


## Die Frist des offenen Journal-Eintrags ist abgelaufen ([signal JournalFrist.haengt_gemeldet]):
## Das Ersetzen beginnt, auch wenn der Eintrag noch nicht beantwortet ist. Ohne Wartezustand ohne Wirkung.
func frist_abgelaufen() -> void:
	if _schritt == _Schritt.WARTEN:
		_beginnen()


## Der Platz des Blocks mit neuer Generation, `journal_basis` und Sicherungsnummer; die
## Sicherungszeit bleibt die des Blocks. Datenprüfsumme neu berechnet.
static func platz_umstempeln(platz: PackedByteArray, generation: int, nummer: int) -> PackedByteArray:
	var aus: PackedByteArray = platz.duplicate()
	aus.encode_s64(_feld(_FELD_GENERATION), generation)
	aus.encode_s64(_feld(_FELD_JOURNAL_BASIS), generation)
	aus.encode_s64(_feld(_FELD_SICHERUNGSNUMMER), nummer)
	aus.encode_s64(PlatzFormat.OFFSET_PRUEFSUMME, 0)
	aus.encode_s64(PlatzFormat.OFFSET_PRUEFSUMME, DatenPruefsumme.fuer_platz(aus))
	return aus


## Ein Journal-Eintragswert des Blocks mit Generation [param generation]; Log-Index und
## Wertbaum bleiben, die Datenprüfsumme ist neu berechnet. Leer, wenn der Wert nicht lesbar ist.
static func eintrag_umstempeln(eintrag: PackedByteArray, generation: int) -> PackedByteArray:
	if not Journal.eintrag_lesen(eintrag).ok:
		return PackedByteArray()
	var aus: PackedByteArray = eintrag.duplicate()
	aus.encode_s64(_EINTRAG_OFFSET_GENERATION, generation)
	aus.encode_s64(_EINTRAG_OFFSET_PRUEFSUMME, DatenPruefsumme.ueber_bytes(aus.slice(Journal.KOPF_BYTES)))
	return aus


static func _feld(index: int) -> int:
	return 4 + 8 * index


# Sperrt, beansprucht die neue Generation. Zustand vor dem Aufruf gesetzt: der Fake meldet noch innerhalb des Aufrufs.
func _beginnen() -> void:
	var journal: Journal = _spielstand.journal()
	if journal != null and journal.angehaengt.is_connected(_on_eintrag_beendet):
		journal.angehaengt.disconnect(_on_eintrag_beendet)
	_spielstand.ersetzen_sperren()
	_schritt = _Schritt.BEANSPRUCHEN
	_adapter.fertig.connect(_on_fertig)
	_adapter.beanspruchen(_offene_id, not _pruefung.eintraege.is_empty())


func _on_eintrag_beendet(_auftrag_id: int, _log_index: int, _ergebnis: StringName) -> void:
	var journal: Journal = _spielstand.journal()
	if _schritt == _Schritt.WARTEN and (journal == null or not journal.eintrag_offen()):
		_beginnen()


func _on_fertig(auftrag_id: int, ergebnis: StringName, daten: PackedByteArray) -> void:
	if auftrag_id != _offene_id or _schritt == _Schritt.RUHT:
		return
	if ergebnis != &"ok":
		_ende(&"woanders_geoeffnet" if ergebnis == &"woanders_geoeffnet" else &"gescheitert")
		return
	match _schritt:
		_Schritt.BEANSPRUCHEN:
			_generation = AdapterFormat.bytes_zu_int(daten, 0)
			_schritt = _Schritt.PLATZ_ERSTER
			_platz_schreiben()
		_Schritt.PLATZ_ERSTER:
			_schritt = _Schritt.PLATZ_ZWEITER
			_platz_schreiben()
		_Schritt.PLATZ_ZWEITER:
			_schritt = _Schritt.JOURNAL
			_journal_ersetzen()
		_Schritt.JOURNAL:
			_ende(&"ok")


# Schreibt den Platz des Blocks auf den nach Regel 8 gewählten Platz und wartet auf die Bestätigung.
func _platz_schreiben() -> void:
	var platz: int = SicherungRegeln.platz_waehlen(_nummern)
	var nummer: int = SicherungRegeln.naechste_nummer(_nummern)
	_nummern[platz] = nummer
	_offene_id = _zaehler.naechste()
	if _offene_id < 0:
		_ende(&"gescheitert")
		return
	_adapter.schreiben(_offene_id, AdapterFormat.STORE_PLAETZE,
			PlatzSchreiber.PLATZNAMEN[platz].to_utf8_buffer(),
			platz_umstempeln(_pruefung.platz.bytes, _generation, nummer), _generation)


func _journal_ersetzen() -> void:
	var schluessel: Array[PackedByteArray] = []
	var werte: Array[PackedByteArray] = []
	for eintrag: PackedByteArray in _pruefung.eintraege:
		var neu: PackedByteArray = eintrag_umstempeln(eintrag, _generation)
		if neu.is_empty():
			_ende(&"gescheitert")
			return
		schluessel.append(AdapterFormat.journal_schluessel(neu.decode_s64(0), _generation))
		werte.append(neu)
	_offene_id = _zaehler.naechste()
	if _offene_id < 0:
		_ende(&"gescheitert")
		return
	_adapter.journal_ersetzen(_offene_id, schluessel, werte, _generation)


func _ende(ergebnis: StringName) -> void:
	# Nach dem ersten Platz gilt lokal schon der Stand des Blocks (Story 020).
	var neu_laden: bool = ergebnis == &"ok" or (ergebnis == &"gescheitert"
			and (_schritt == _Schritt.PLATZ_ZWEITER or _schritt == _Schritt.JOURNAL))
	_adapter.fertig.disconnect(_on_fertig)
	if not neu_laden and ergebnis != &"woanders_geoeffnet":
		_spielstand.ersetzen_freigeben()
	_schritt = _Schritt.RUHT
	_pruefung = null
	ersetzt.emit(_ersetzen_id, ergebnis)
	if neu_laden:
		neu_laden_angefordert.emit()
