## Import-Weg des Hosts (Spielstand-Story 050; ADR-0002 §19 Abschnitte 2 und 3; GDD Spielstand Regeln 16 und 17).
##
## Die Oberfläche (Import-Sheet, Menü Spielstand) prüft einen Block mit [method pruefen] und ersetzt danach mit
## [method ersetzen]. Das Ersetzen läuft über [SpielstandErsetzen] auf dem Speicher-Adapter des laufenden Spiels; sein
## Signal `neu_laden_angefordert` ruft die Neulade-Callable genau einmal (Web: `location.reload()` im Host, ADR-0009 §2;
## headless und im Test ein Fake). Nach dem Scheitern im Beanspruchen oder im ersten Platz und bei `woanders_geoeffnet`
## meldet [SpielstandErsetzen] kein Neuladen, also ruft der Weg die Callable nicht. Nach dem Neuladen meldet der
## Spielstand den Import über [member LadeErgebnis.import_geladen].
class_name HostImport
extends RefCounted

## Ein Ersetzen ist beendet; [param ergebnis] wie [signal SpielstandErsetzen.ersetzt].
signal ersetzt(ergebnis: StringName)

var _spielstand: Spielstand
var _adapter: SpeicherAdapter
var _fachabschnitte: Callable
var _quellen: Callable
var _neuladen: Callable
var _lokal: Callable
var _laufend: SpielstandErsetzen = null


## [param fachabschnitte] liefert `Array[AbschnittMigration.Fachabschnitt]` und [param quellen] das Dictionary der
## Eigenabschnitt-Quellen des laufenden Spiels (Ladereihenfolge Schritt 5). [param neuladen] ist die Neulade-Callable
## der Host-Eingaben. [param lokal] liefert den gemerkten Stand (`func() -> SpielstandExport`) für den Vergleich
## (Regel 16); ohne ihn gilt ein leerer Stand.
func _init(spielstand: Spielstand, adapter: SpeicherAdapter, fachabschnitte: Callable, quellen: Callable,
		neuladen: Callable, lokal: Callable = Callable()) -> void:
	_spielstand = spielstand
	_adapter = adapter
	_fachabschnitte = fachabschnitte
	_quellen = quellen
	_neuladen = neuladen
	_lokal = lokal


## Prüft [param block] auf einer Kopie mit den Systemen und Quellen des laufenden Spiels; schreibt nichts.
func pruefen(block: PackedByteArray) -> ImportPruefung:
	var systeme: Array[AbschnittMigration.Fachabschnitt] = []
	if _fachabschnitte.is_valid():
		systeme.assign(_fachabschnitte.call() as Array)
	var quellen: Dictionary = _quellen.call() as Dictionary if _quellen.is_valid() else {}
	var lokal: SpielstandExport = _lokal.call() as SpielstandExport if _lokal.is_valid() else SpielstandExport.new()
	return lokal.importieren_pruefen(block, systeme, quellen)


## Ersetzt den lokalen Stand mit [param pruefung]. Liefert die Auftrags-ID von [signal SpielstandErsetzen.ersetzt]
## oder -1, wenn nichts beginnt (Prüfung verbietet es, ein Ersetzen läuft schon, Spielstand gesperrt).
func ersetzen(pruefung: ImportPruefung) -> int:
	if pruefung == null or (_laufend != null and _laufend.offen()):
		return -1
	var nummern: Array[int] = [SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG]
	var schreiber: PlatzSchreiber = _spielstand.platz_schreiber()
	if schreiber != null:
		nummern = schreiber.nummern()
	var ablauf: SpielstandErsetzen = SpielstandErsetzen.new(_spielstand, _adapter, nummern[0], nummern[1])
	ablauf.ersetzt.connect(func(_id: int, ergebnis: StringName) -> void: ersetzt.emit(ergebnis))
	ablauf.neu_laden_angefordert.connect(_auf_neu_laden, CONNECT_ONE_SHOT)
	_laufend = ablauf
	return ablauf.ersetzen(pruefung)


## Das laufende oder zuletzt beendete Ersetzen; `null` vor dem ersten Aufruf (für die Frist, AC-33).
func ablauf() -> SpielstandErsetzen:
	return _laufend


func _auf_neu_laden() -> void:
	if _neuladen.is_valid():
		_neuladen.call()
