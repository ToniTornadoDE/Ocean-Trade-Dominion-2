## Modulhülle des Liniennetzes (Liniennetz Story 005, ADR-0005 §1, TR-liniennetz-004 und 006).
##
## Tritt beim Kern nur als [Fachsystem] auf, an der Stelle `liniennetz` der Systemordnung.
## Schreiben und Lesen des Abschnitts liegen in [LiniennetzAbschnitt]. Die Prüfketten und
## Wirkungen der Kommandos `takt_setzen` und `linie_aufloesen` bauen die Stories 006 bis 018;
## bis dahin lehnt die Hülle jedes Kommando ab. Keine eigenen Ereignisarten, kein eigener
## Fehlerzähler: Fehlaufrufe laufen über [method Fachsystem.fehler_melden].
##
## Die Meldungs-APIs von Schiffe und Fracht holt die Hülle später im Hook `apis_verdrahten`
## über das [ApiRegister] (ADR-0005 §1, Nachtrag 2026-12-12), nicht per Konstruktor.
class_name Liniennetz
extends Fachsystem

## Kommandoart: Takt einer Linie setzen.
const ART_TAKT_SETZEN: StringName = &"takt_setzen"
## Kommandoart: Linie auflösen.
const ART_LINIE_AUFLOESEN: StringName = &"linie_aufloesen"
## Ablehnungsgrund, solange die Prüfkette der Art fehlt.
const GRUND_NICHT_UMGESETZT: StringName = &"nicht_umgesetzt"
## Fehlerart: ein Kommando wird ohne Annahme angewendet.
const FEHLER_ANWENDEN: StringName = &"anwenden_ohne_pruefung"
## Fehlerart: ein Ereignis erreicht das System, das keine Ereignisarten hat.
const FEHLER_EREIGNIS: StringName = &"ereignis_fremd"

var _einstellungen: KernEinstellungen
var _regeldaten: LiniennetzRegeldaten
var _welt: WeltLeser
var _abschnitt: LiniennetzAbschnitt
var _api: LiniennetzApi
var _anlegen_pruefung: LinieAnlegenPruefung
var _anlegen_wirkung: LinieAnlegenWirkung
var _aufloesen_pruefung: LinieAufloesenPruefung
var _fracht: FrachtApi = null


## [param einstellungen] nur lesen, [param regeldaten] und [param welt] sind unveränderliche
## Lesesichten (Weltdaten-Lesesicht).
func _init(einstellungen: KernEinstellungen, regeldaten: LiniennetzRegeldaten, welt: WeltLeser) -> void:
	_einstellungen = einstellungen
	_regeldaten = regeldaten
	_welt = welt
	_abschnitt = LiniennetzAbschnitt.new(regeldaten, welt)
	_api = Aufrufe.new(self)
	_anlegen_pruefung = LinieAnlegenPruefung.new(regeldaten, welt)
	_anlegen_wirkung = LinieAnlegenWirkung.new(_anlegen_pruefung)
	_aufloesen_pruefung = LinieAufloesenPruefung.new()


## Holt die [FrachtApi] für die Meldungen `linie_angelegt` und `linie_aufgeloest` (ADR-0005 §1,
## Nachtrag 2026-12-12). Der Kern ruft den Hook auch an Fork-Kopien auf.
func apis_verdrahten(register: ApiRegister) -> void:
	_fracht = register.api(&"fracht", &"FrachtApi") as FrachtApi


## Zustand des Systems, zum Lesen für Tests und Lesesichten.
func zustand() -> LiniennetzZustand:
	return _abschnitt.zustand()


## Die API, die der Host unter `liniennetz` und der Rolle `LiniennetzApi` beim Kern anmeldet.
func api() -> LiniennetzApi:
	return _api


## Zustandsschlüssel `liniennetz`.
func schluessel() -> StringName:
	return _abschnitt.schluessel()


## Version des Abschnitts: 1.
func version() -> int:
	return _abschnitt.version()


## Schreibt den Abschnitt; Format und Reihenfolge stehen in [LiniennetzAbschnitt].
func abschnitt_schreiben(schreiber: AbschnittSchreiber) -> void:
	_abschnitt.abschnitt_schreiben(schreiber)


## Liest den Abschnitt auf einer Kopie; false bei Scheitern, der Zustand bleibt dann.
func abschnitt_lesen(leser: AbschnittLeser, version_: int) -> bool:
	return _abschnitt.abschnitt_lesen(leser, version_)


## Unverdrahtete tiefe Kopie des Zustands für einen Fork.
func kopieren() -> Fachsystem:
	var kopie: Liniennetz = Liniennetz.new(_einstellungen, _regeldaten, _welt)
	for linie: Linie in _abschnitt.zustand().linien():
		kopie.zustand().setzen(linie.kopieren())
	return kopie


## Keine eigenen Ereignisarten.
func ereignisarten() -> Array[StringName]:
	return []


## Genau `takt_setzen` und `linie_aufloesen`; `linie_anlegen` ist Teil von `linie_kaufen`.
func kommandoarten() -> Array[StringName]:
	return [ART_TAKT_SETZEN, ART_LINIE_AUFLOESEN]


## Lehnt jede Art ab, bis die Prüfketten der Stories 006 bis 009 stehen. Die Prüfung ist
## wirkungsfrei und meldet auch bei einer fremden Art keinen Fehler (ADR-0005 §4,
## Wirkungsfreiheit); der Kern ordnet Kommandos über `kommandoarten()` zu.
func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
	var ergebnis: PruefErgebnis = PruefErgebnis.new()
	ergebnis.angenommen = false
	ergebnis.grund = GRUND_NICHT_UMGESETZT
	return ergebnis


## Ohne Prüfkette gibt es nichts anzuwenden: der Aufruf ist ein Programmfehler, der Zustand
## bleibt und die Wirkung ist leer.
func kommando_anwenden(kommando: Kommando) -> Wirkung:
	fehler_melden(FEHLER_ANWENDEN, kommando.besitzer)
	return Wirkung.new()


## Das System hat keine Ereignisarten; jedes Ereignis ist ein Fehlaufruf.
func ereignis_behandeln(ereignis: Ereignis) -> void:
	fehler_melden(FEHLER_EREIGNIS, ereignis.quelle)


## Startzustand einer neuen Welt: keine Linien (Annahme der Story, GDD nennt keine Startlinien).
func startzustand_anlegen(_gruendung: Gruendung, _lesesichten: LesesichtRegister) -> void:
	_abschnitt = LiniennetzAbschnitt.new(_regeldaten, _welt)


## Rümpfe der [LiniennetzApi]: lesen den Zustand, ändern ihn nicht. Die Fachlogik folgt in den
## Stories 006 bis 018. Eine unbekannte oder aufgelöste Linie wird gemeldet.
class Aufrufe:
	extends LiniennetzApi

	const FEHLER_LINIE: StringName = &"linie_unbekannt_oder_aufgeloest"

	var _haus: Liniennetz


	func _init(haus: Liniennetz) -> void:
		_haus = haus


	func abfahrt_reservieren(linie: int, _richtung: Linie.Richtung, t_bereit: int) -> Reservierung:
		_aktiv_pruefen(linie)
		var ergebnis: Reservierung = Reservierung.new()
		ergebnis.t_abfahrt = t_bereit
		return ergebnis


	func abfahrt_erfolgt(linie: int, _richtung: Linie.Richtung, _t_jetzt: int) -> void:
		_aktiv_pruefen(linie)


	func abfahrten_neu(linie: int, _richtung: Linie.Richtung, _n: int, _t_jetzt: int) -> Array[int]:
		_aktiv_pruefen(linie)
		return []


	func abfahrt_storniert(linie: int, _richtung: Linie.Richtung, _n: int, _t_jetzt: int) -> Array[int]:
		_aktiv_pruefen(linie)
		return []


	## Wirkungsfreie Prüfkette von `linie_anlegen` (Story 006); meldet keinen Fehler.
	func linie_anlegen_pruefen(besitzer: int, haefen: Array[int], stufe: int) -> PruefErgebnis:
		var ergebnis: PruefErgebnis = PruefErgebnis.new()
		ergebnis.grund = _haus._anlegen_pruefung.pruefen(_haus.zustand(), besitzer, haefen, stufe)
		ergebnis.angenommen = ergebnis.grund == &""
		return ergebnis


	## Wirkung von `linie_anlegen` (Story 007): prüft erneut; scheitert die Kette oder passt die
	## `quelle` nicht, bleibt der Zustand und der Fehlaufruf wird gemeldet. [param _t_jetzt] bleibt
	## ungenutzt: `takt_seit` startet bei −1.
	func linie_anlegen(quelle: int, besitzer: int, haefen: Array[int], stufe: int, _t_jetzt: int) -> void:
		var grund: StringName = _haus._anlegen_wirkung.anwenden(
				_haus.zustand(), _haus._fracht, quelle, besitzer, haefen, stufe)
		if grund != &"":
			_haus.fehler_melden(FEHLER_ANWENDEN, besitzer)


	## Wirkungsfreie Prüfkette von `linie_aufloesen` (Story 009); meldet keinen Fehler.
	func linie_aufloesen_pruefen(linie: int, besitzer: int) -> PruefErgebnis:
		var ergebnis: PruefErgebnis = PruefErgebnis.new()
		ergebnis.grund = _haus._aufloesen_pruefung.pruefen(_haus.zustand(), besitzer, linie)
		ergebnis.angenommen = ergebnis.grund == &""
		return ergebnis


	func linie_aufloesen(linie: int) -> void:
		_aktiv_pruefen(linie)


	func _aktiv_pruefen(quelle: int) -> void:
		var z: LiniennetzZustand = _haus.zustand()
		if not z.hat(quelle) or z.linie(quelle).status != Linie.Status.AKTIV:
			_haus.fehler_melden(FEHLER_LINIE, quelle)
