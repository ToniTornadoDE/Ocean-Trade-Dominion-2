## Modulhülle von Schiffe und Reisen (Schiffe Story 007, ADR-0005 §1, §4, §5, §8 und §13,
## TR-schiffe-003 und 004).
##
## Sitzt an der Stelle `schiffe` der Systemordnung (dritte Stelle) und tritt beim Kern nur als
## [Fachsystem] auf. Die Hülle nennt Ereignisarten und die Kommandoart nur als Namen; IDs, Phasen
## und Nummern stehen in den Regeldaten. Fehlaufrufe gehen über [method Fachsystem.fehler_melden]
## an E des Kerns; es gibt keinen eigenen Fehlerzähler (ADR-0005 §13).
##
## Die APIs anderer Systeme holt die Hülle im Hook `apis_verdrahten` über das [ApiRegister]
## (ADR-0005 §1, Nachtrag 2026-12-12), nicht per Konstruktor. [EngpassApi] kommt in Story 016,
## der ersten Story, die Engpass aufruft. Rümpfe ohne Fachlogik tragen ein explizites `return`.
## Anlegen (010) steht in [SchiffAnlegen], die Prüfkette von `schiffszahl_setzen` (011) in
## [SchiffszahlPruefung]. Fachlogik folgt: Anwenden und Ereignisse und Rückrufe (015 bis 026).
class_name SchiffeSystem
extends Fachsystem

## Zustandsschlüssel in der Systemordnung.
const SCHLUESSEL: StringName = &"schiffe"
## Version des Abschnitts `schiffe`.
const VERSION: int = 1
## Ereignisart: die Liegezeit am Kai endet.
const EREIGNIS_LIEGEZEIT_ENDE: StringName = &"liegezeit_ende"
## Ereignisart: ein Schiff legt ab.
const EREIGNIS_ABFAHRT: StringName = &"abfahrt"
## Ereignisart: ein Schiff erreicht den Hafen.
const EREIGNIS_ANKUNFT: StringName = &"ankunft"
## Kommandoart: Zahl der Schiffe einer Linie setzen (Spieler und KI, derselbe Eintrag).
const ART_SCHIFFSZAHL_SETZEN: StringName = &"schiffszahl_setzen"
## Ablehnungsgrund für eine fremde Kommandoart.
const GRUND_NICHT_UMGESETZT: StringName = &"nicht_umgesetzt"
## Fehlerart: ein Kommando wird ohne Annahme angewendet.
const FEHLER_ANWENDEN: StringName = &"schiffe_anwenden_ohne_pruefung"
## Fehlerart: `schiff_anlegen` wird mit unbekanntem Hafen oder unbekannter Klasse, fremder oder belegter `quelle` gerufen.
const FEHLER_ANLEGEN: StringName = &"schiffe_anlegen_fehlaufruf"
## Schlüssel der Nutzdaten von `schiffszahl_setzen`: die Linie (`quelle`).
const NUTZ_LINIE: String = "linie"
## Schlüssel der Nutzdaten von `schiffszahl_setzen`: die Zielzahl zugeteilter Schiffe.
const NUTZ_SOLL: String = "soll"
## Fehlerart: ein Ereignis erreicht die Hülle, bevor die Behandlung steht (Stories 017 bis 026).
const FEHLER_EREIGNIS: StringName = &"schiffe_ereignis_nicht_behandelt"

var _einstellungen: KernEinstellungen
var _regeldaten: SchiffeRegeldaten
var _welt: WeltLeser
var _api: SchiffeApi
var _umlauf_quelle: SchiffeUmlaufQuelle
var _liniennetz: LiniennetzApi = null
var _fracht: FrachtApi = null
var _engpass: EngpassApi = null
var _lesesichten: LesesichtRegister = null
var _abschnitt: SchiffeAbschnitt = SchiffeAbschnitt.new()


## [param einstellungen] wird nur gelesen; [param regeldaten] und [param welt] sind
## unveränderliche Lesesichten.
func _init(einstellungen: KernEinstellungen, regeldaten: SchiffeRegeldaten, welt: WeltLeser) -> void:
	_einstellungen = einstellungen
	_regeldaten = regeldaten
	_welt = welt
	_api = Aufrufe.new(self)
	_umlauf_quelle = SchiffeUmlaufQuelle.new(welt, regeldaten)


## Holt [LiniennetzApi] und [FrachtApi] (ADR-0005 §1, Nachtrag 2026-12-12). Der Kern ruft den
## Hook auch an Fork-Kopien auf.
func apis_verdrahten(register: ApiRegister) -> void:
	_liniennetz = register.api(&"liniennetz", &"LiniennetzApi") as LiniennetzApi
	_fracht = register.api(&"fracht", &"FrachtApi") as FrachtApi
	_engpass = register.api(&"engpass", &"EngpassApi") as EngpassApi


## Die API, die der Host unter `schiffe` und der Rolle `SchiffeApi` beim Kern anmeldet.
func api() -> SchiffeApi:
	return _api


## Der Port [UmlaufQuelle], den der Host unter `schiffe` und der Rolle `UmlaufQuelle` anmeldet.
func umlauf_quelle() -> UmlaufQuelle:
	return _umlauf_quelle


## Beginnt mit einem leeren Abschnitt (ADR-0005 §1; über einer laufenden Welt blieben sonst deren Schiffe) und merkt das
## Register für die Lesesicht des Liniennetzes. Die Startschiffe legt danach Investitionen an.
func startzustand_anlegen(_gruendung: Gruendung, lesesichten: LesesichtRegister) -> void:
	_abschnitt = SchiffeAbschnitt.new()
	_lesesichten = lesesichten


## Verwirft den Startzustand einer gescheiterten Gründung: der Abschnitt ist wieder leer (keine Schiffe).
func startzustand_verwerfen() -> void:
	_abschnitt = SchiffeAbschnitt.new()


## Merkt das Register (nach Laden, Gründung und Fork).
func nach_laden_ableiten(lesesichten: LesesichtRegister) -> void:
	_lesesichten = lesesichten


## Lesesicht der Schiffe (ADR-0005 §3): baut aus dem eigenen Zustand und der Liniennetz-Sicht des [param register]
## (Hafenfolge für `ziel_hafen`, freie Abfahrten für `t_abfahrt`). Fragt das Liniennetz selbst nach den Schiffen, liefert die
## Zyklus-Sperre des Registers hier null; dann bleibt `ziel_hafen` fahrender Schiffe 0, das Liniennetz liest ihn nicht.
func lesesicht(register: LesesichtRegister) -> Lesesicht:
	var netz: LiniennetzLesesicht = register.sicht(&"liniennetz") as LiniennetzLesesicht
	return SchiffeLesesicht.aufbauen(_abschnitt, _welt, _regeldaten, netz, register.laufzeit_s())


## Zustandsschlüssel `schiffe`.
func schluessel() -> StringName:
	return SCHLUESSEL


## Version des Abschnitts.
func version() -> int:
	return VERSION


## Der Zustand des Systems (Schiffe und Wartezeit-Zähler), Quelle für Lesesicht und Folgestories.
func zustand() -> SchiffeAbschnitt:
	return _abschnitt


## Schreibt den Abschnitt `schiffe`, Version 1; Feldreihenfolge in [SchiffeAbschnitt].
func abschnitt_schreiben(schreiber: AbschnittSchreiber) -> void:
	_abschnitt.schreiben(schreiber)


## Liest den Abschnitt; bei false bleibt der Zustand unverändert.
func abschnitt_lesen(leser: AbschnittLeser, version_: int) -> bool:
	return _abschnitt.lesen(leser, version_)


## Unverdrahtete Kopie mit tiefer Kopie des Zustands.
func kopieren() -> Fachsystem:
	var kopie: SchiffeSystem = SchiffeSystem.new(_einstellungen, _regeldaten, _welt)
	kopie._abschnitt = _abschnitt.kopieren()
	return kopie


## Genau die drei Namen, ohne IDs und Phasen.
func ereignisarten() -> Array[StringName]:
	return [EREIGNIS_LIEGEZEIT_ENDE, EREIGNIS_ABFAHRT, EREIGNIS_ANKUNFT]


## Genau `schiffszahl_setzen`; `schiff_anlegen` ist Teil von `schiff_kaufen`.
func kommandoarten() -> Array[StringName]:
	return [ART_SCHIFFSZAHL_SETZEN]


## Prüft `schiffszahl_setzen` mit der Kette der [SchiffszahlPruefung] (Nutzdaten `linie` und `soll`,
## beide Ganzzahlen; fehlt eine oder hat sie einen anderen Typ, gilt 0 für `linie` und −1 für `soll`).
## Eine fremde Art lehnt es mit [constant GRUND_NICHT_UMGESETZT] ab. Wirkungsfrei, ohne Fehlermeldung.
## Die Lesesicht des Liniennetzes kommt aus dem [LesesichtRegister] (Schlüssel `liniennetz`); fehlt sie,
## ist die Linie unbekannt.
func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
	var ergebnis: PruefErgebnis = PruefErgebnis.new()
	if kommando.art != ART_SCHIFFSZAHL_SETZEN:
		ergebnis.grund = GRUND_NICHT_UMGESETZT
		return ergebnis
	var sicht: LiniennetzLesesicht = null
	if _lesesichten != null:
		sicht = _lesesichten.sicht(&"liniennetz") as LiniennetzLesesicht
	ergebnis.grund = SchiffszahlPruefung.pruefen(_abschnitt, _regeldaten, sicht, kommando.besitzer,
			_nutz_ganzzahl(kommando, NUTZ_LINIE, 0), _nutz_ganzzahl(kommando, NUTZ_SOLL, -1))
	ergebnis.angenommen = ergebnis.grund == &""
	return ergebnis


## Wiederholt die volle Prüfung (ADR-0005 §4). Bei Annahme gilt die Teilwirkung
## [method schiffszahl_teilwirkung] zur Laufzeit des Registers; sonst steigt E und die Wirkung bleibt leer.
func kommando_anwenden(kommando: Kommando) -> Wirkung:
	if not kommando_pruefen(kommando).angenommen:
		fehler_melden(FEHLER_ANWENDEN, kommando.besitzer)
		return Wirkung.new()
	var wirkung: Wirkung = Wirkung.new()
	var linie: int = _nutz_ganzzahl(kommando, NUTZ_LINIE, 0)
	# Alter Wert vor der Änderung, nur aus dem eigenen Zustand (ADR-0015 Lücke 1, Option 1a): Zahl der
	# zugeteilten Schiffe der Linie.
	wirkung.alter_wert = SchiffszahlPruefung.zugeteilt(_abschnitt, linie)
	schiffszahl_teilwirkung(kommando.besitzer, linie, _nutz_ganzzahl(kommando, NUTZ_SOLL, -1))
	return wirkung


## Teilwirkung des Zuteilens ohne Kommando: setzt die Zahl der zugeteilten Schiffe von [param linie] auf [param soll]:
## Zuteilen beim Erhöhen (Story 015), sofortiges Unzugeteilt beim Senken (Story 022). Prüft nichts; ohne verdrahtete
## Nachbarn oder Lesesicht geschieht nichts als ein Fehlaufruf.
func schiffszahl_teilwirkung(besitzer: int, linie: int, soll: int) -> void:
	if _fracht == null or _engpass == null or _lesesichten == null:
		fehler_melden(FEHLER_ANWENDEN, besitzer)
		return
	var zaehler: Fehlerzaehler = _fehler_port.zaehler() if _fehler_port != null else Fehlerzaehler.new()
	var zuteilung: SchiffeZuteilung = SchiffeZuteilung.new(_abschnitt, _welt, _regeldaten, _fracht, _engpass,
			fehler_melden, zaehler, _liniennetz)
	if soll < SchiffszahlPruefung.zugeteilt(_abschnitt, linie):
		zuteilung.senken(besitzer, linie, soll, _lesesichten.laufzeit_s())
		return
	zuteilung.zuteilen(_lesesichten.sicht(&"liniennetz") as LiniennetzLesesicht, besitzer, linie, soll,
			_lesesichten.laufzeit_s())


## Startzuteilung bei der Gründung (Investitionen und Netzstile Regel 15): wie [method schiffszahl_teilwirkung] beim
## Erhöhen, aber das Schiff am Wendehafen legt in der Gründungssekunde ab, ohne Kai und ohne Liegezeit, mit [param posten]
## an Bord (Story 037) oder leer bei `null`. Ohne
## verdrahtete Nachbarn oder Lesesicht geschieht nichts als ein Fehlaufruf.
func startzuteilung(besitzer: int, linie: int, soll: int, posten: Posten = null) -> void:
	if _fracht == null or _engpass == null or _liniennetz == null or _lesesichten == null:
		fehler_melden(FEHLER_ANWENDEN, besitzer)
		return
	var zaehler: Fehlerzaehler = _fehler_port.zaehler() if _fehler_port != null else Fehlerzaehler.new()
	SchiffeZuteilung.new(_abschnitt, _welt, _regeldaten, _fracht, _engpass, fehler_melden, zaehler, _liniennetz).zuteilen(
			_lesesichten.sicht(&"liniennetz") as LiniennetzLesesicht, besitzer, linie, soll, _lesesichten.laufzeit_s(), true,
			posten)


## Je Schiff in Überführung oder Fahrt ein `ankunft` zu `t_ankunft` (Quelle = Schiff, Nummer = Zähler der
## laufenden Reise), je Schiff Am Kai ein `liegezeit_ende` und je Schiff Wartet auf Abfahrt ein `abfahrt`, beide zu `t_abfahrt` (Nummer = `planungsnummer`), aufsteigend nach Quelle. Der Kern reiht nur über diese Liste ein.
func geplante_ereignisse() -> Array[Ereignis]:
	var liste: Array[Ereignis] = []
	for s: Schiff in _abschnitt.schiffe():
		var e: Ereignis = Ereignis.new()
		e.quelle = s.quelle
		if s.zustand == SchiffZustand.Wert.UEBERFUEHRUNG or s.zustand == SchiffZustand.Wert.FAEHRT:
			e.zeit = s.t_ankunft
			e.art = EREIGNIS_ANKUNFT
			e.nummer = s.reisezaehler - 1
		elif s.zustand == SchiffZustand.Wert.AM_KAI:
			e.zeit = s.t_abfahrt
			e.art = EREIGNIS_LIEGEZEIT_ENDE
			e.nummer = s.planungsnummer
		elif s.zustand == SchiffZustand.Wert.WARTET_AUF_ABFAHRT:
			e.zeit = s.t_abfahrt
			e.art = EREIGNIS_ABFAHRT
			e.nummer = s.planungsnummer
		else:
			continue
		liste.append(e)
	return liste


## Behandelt `ankunft` mit [SchiffeAnkunft] (Story 016), `liegezeit_ende` mit [SchiffeLiegezeitEnde]
## (Story 019) und `abfahrt` mit [SchiffeAbfahrt] (Story 020). Die übrigen Arten sind bis zu ihren Stories (021 bis 026) ein Fehlaufruf, ebenso jede Art ohne
## verdrahtete Nachbarn.
func ereignis_behandeln(ereignis: Ereignis) -> void:
	if ereignis.art == EREIGNIS_LIEGEZEIT_ENDE and _engpass != null and _liniennetz != null \
			and _lesesichten != null:
		var zaehler: Fehlerzaehler = _fehler_port.zaehler() if _fehler_port != null else Fehlerzaehler.new()
		SchiffeLiegezeitEnde.new(_abschnitt, _welt, _regeldaten, _engpass, _liniennetz, fehler_melden,
				zaehler, _ausscheiden_ende()).behandeln(_lesesichten.sicht(&"liniennetz") as LiniennetzLesesicht, ereignis)
		return
	if ereignis.art == EREIGNIS_ABFAHRT and _liniennetz != null and _lesesichten != null:
		var zaehler_a: Fehlerzaehler = _fehler_port.zaehler() if _fehler_port != null else Fehlerzaehler.new()
		SchiffeAbfahrt.new(_abschnitt, _welt, _regeldaten, _liniennetz, fehler_melden, zaehler_a).behandeln(
				_lesesichten.sicht(&"liniennetz") as LiniennetzLesesicht, ereignis)
		return
	if ereignis.art != EREIGNIS_ANKUNFT or _engpass == null or _lesesichten == null:
		fehler_melden(FEHLER_EREIGNIS, ereignis.quelle)
		return
	var kai: SchiffeKai = SchiffeKai.new(_abschnitt, _welt, _regeldaten, _fracht, fehler_melden)
	SchiffeAnkunft.new(_abschnitt, _engpass, kai, fehler_melden, _ausscheiden_ende()).behandeln(
			_lesesichten.sicht(&"liniennetz") as LiniennetzLesesicht, ereignis)


# `takt_geaendert` von Liniennetz (Story 025): die Wartenden übernehmen die neuen Zeiten. Ohne verdrahtetes
# Liniennetz oder Lesesicht geschieht nichts.
func _takt_geaendert(linie: int) -> void:
	if _liniennetz == null or _lesesichten == null:
		return
	SchiffeAbfahrtenNeu.new(_abschnitt, _liniennetz, fehler_melden).anwenden(linie, _lesesichten.laufzeit_s())


# `linie_aufgeloest` von Liniennetz (Story 026). Ohne verdrahtete Nachbarn oder Lesesicht ein Fehlaufruf.
func _linie_aufgeloest(linie: int) -> void:
	if _fracht == null or _engpass == null or _lesesichten == null:
		fehler_melden(FEHLER_ANWENDEN, linie)
		return
	var zaehler: Fehlerzaehler = _fehler_port.zaehler() if _fehler_port != null else Fehlerzaehler.new()
	var zuteilung: SchiffeZuteilung = SchiffeZuteilung.new(_abschnitt, _welt, _regeldaten, _fracht, _engpass,
			fehler_melden, zaehler, _liniennetz)
	SchiffeLinieAufgeloest.new(_abschnitt, _fracht, zuteilung).anwenden(linie, _lesesichten.laufzeit_s())


# Ende des Ausscheidens (Story 024); null, solange Fracht nicht verdrahtet ist.
func _ausscheiden_ende() -> SchiffeAusscheidenEnde:
	return SchiffeAusscheidenEnde.new(_fracht) if _fracht != null else null


# Rückruf von Engpass (Story 017): löscht und lädt das Schiff, das den Kai erhalten hat. Ohne verdrahtete
# Nachbarn ist der Aufruf ein Fehlaufruf.
func _kai_zugewiesen(schiff: int) -> void:
	if _fracht == null or _lesesichten == null:
		fehler_melden(SchiffeKai.FEHLER_ZUWEISUNG, schiff)
		return
	SchiffeKai.new(_abschnitt, _welt, _regeldaten, _fracht, fehler_melden).zugewiesen(
			_lesesichten.sicht(&"liniennetz") as LiniennetzLesesicht, schiff, _lesesichten.laufzeit_s())


# Liest eine Ganzzahl aus den Nutzdaten; sonst [param vorgabe] (die Kette lehnt das dann ab).
func _nutz_ganzzahl(kommando: Kommando, schluessel: String, vorgabe: int) -> int:
	var wert: Variant = kommando.nutzdaten.get(schluessel, vorgabe)
	if typeof(wert) == TYPE_INT:
		return wert as int
	return vorgabe


## Rümpfe der [SchiffeApi]; die Fachlogik folgt in den Stories 010 bis 026.
class Aufrufe:
	extends SchiffeApi

	var _haus: SchiffeSystem


	func _init(haus: SchiffeSystem) -> void:
		_haus = haus


	func kai_zugewiesen(schiff: int) -> void:
		_haus._kai_zugewiesen(schiff)


	func takt_geaendert(linie: int) -> void:
		_haus._takt_geaendert(linie)


	func linie_aufgeloest(linie: int) -> void:
		_haus._linie_aufgeloest(linie)


	func schiff_anlegen_pruefen(besitzer: int, hafen: int, klasse: int) -> PruefErgebnis:
		return SchiffAnlegen.pruefen(_haus._abschnitt, _haus._welt, _haus._regeldaten, besitzer, hafen, klasse)


	func schiff_anlegen(quelle: int, besitzer: int, hafen: int, klasse: int) -> void:
		if not SchiffAnlegen.anlegen(_haus._abschnitt, _haus._welt, quelle, besitzer, hafen, klasse):
			_haus.fehler_melden(SchiffeSystem.FEHLER_ANLEGEN, quelle)


	func startzuteilung_setzen(besitzer: int, linie: int, soll: int, posten: Posten = null) -> void:
		_haus.startzuteilung(besitzer, linie, soll, posten)
