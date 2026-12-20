## Modulhülle von Investitionen und Netzstile (Story 001, GDD Regeln 15 und 18; ADR-0005 §1, §2, §6).
##
## Sitzt in der Systemordnung an der Stelle `investitionen`. Der Zustand ist je Besitzer die aufsteigend
## sortierte Liste der erschlossenen Regionen (GDD Regel 18); die Hülle legt sie leer an. Kaufkommandos,
## Startbesitz (Heimatregion, Linie, Schiff) und Lesesicht sind spätere Stories. Ab Story 005 besitzt die Hülle
## `schiff_kaufen` und verkettet Prüfung und Wirkung über den [InvestitionenKauf]-Rahmen; die übrigen Kaufkommandos
## folgen mit den Stories 007 bis 009. Ereignisarten hat sie keine.
## Format v1, Feldreihenfolge: Anzahl der Besitzer, dann je Besitzer (aufsteigend): Besitzer, Anzahl der
## Regionen, die Regionskennungen (aufsteigend, ohne Doppelte).
## Fehlaufrufe gehen über [method Fachsystem.fehler_melden]; die Hülle hat keinen eigenen Zähler.
class_name Investitionen
extends Fachsystem

## Zustandsschlüssel in der Systemordnung.
const SCHLUESSEL: StringName = &"investitionen"
## Version des Abschnitts (endgültiges Format v1).
const VERSION: int = 1
## Fehlaufruf: Kommando an Investitionen; die Hülle besitzt noch keines.
const FEHLER_KOMMANDOART: StringName = &"investitionen_unbekannte_kommandoart"
## Fehlaufruf: Ereignis an Investitionen; die Hülle besitzt noch keines.
const FEHLER_EREIGNISART: StringName = &"investitionen_unbekannte_ereignisart"
## Fehlaufruf: Ein Spielerkauf scheitert in der wiederholten Prüfung der Wirkung (GDD Regel 3).
const FEHLER_KAUF_ANWENDEN: StringName = &"investitionen_kauf_anwenden"
## Fehlaufruf: Ein Spielerkauf scheitert an einem Programmfehler (fehlende `quelle`, Buchung trotz Prüfung abgelehnt).
const FEHLER_KAUF_PROGRAMM: StringName = &"investitionen_kauf_programmfehler"
## Fehlaufruf: Ein Kauf trifft die Hülle vor [method apis_verdrahten] (Programmfehler des Aufbaus).
const FEHLER_NICHT_VERDRAHTET: StringName = &"investitionen_nicht_verdrahtet"
## Fehlaufruf: Der Startzustand eines Besitzers scheitert (Heimathafen ohne Region, `quelle` nicht vergeben).
const FEHLER_STARTZUSTAND: StringName = &"investitionen_startzustand"
## Schiffsklasse des Startschiffs: 1 ist der Küstenfrachter (GDD Regel 15, Weltdaten `klasse`).
const KLASSE_KUESTENFRACHTER: int = 1
## Heimathafen von Besitzer 1, wenn Reederei-Identität keinen liefert (GDD Edge Cases, Regel 15).
const HEIMATHAFEN_RUECKFALL: int = 1
## Besitzer des Spielers: nur sein gescheiterter Kauf zählt in E (GDD Regel 3).
const BESITZER_SPIELER: int = 1
## Grund der Ablehnung jedes unbekannten Kommandos.
const GRUND_UNBEKANNTE_ART: StringName = &"unbekannte_art"
## Grund der Ablehnung, solange [method apis_verdrahten] nicht lief (Programmfehler des Aufbaus).
const GRUND_NICHT_VERDRAHTET: StringName = &"nicht_verdrahtet"

# Besitzer der Gründung, wie übergeben (Besitzer 0 und Doppelte ergeben keine Liste).
var _besitzer_der_gruendung: Array[int]
# Geprüfte Regeldaten (Story 002); null, wenn der Host keine übergibt (Tests der Hülle).
var _regeldaten: InvestitionenRegeldaten = null
# Weltdaten-Lesesicht (Schiffspreise je Klasse); null, wenn der Host keine übergibt (Tests der Hülle).
var _welt: WeltLeser = null
# Kaufrahmen; null bis [method apis_verdrahten].
var _kauf: InvestitionenKauf = null
# Heimathafen je KI-Besitzer (Besitzer -> Hafen); Besitzer 1 liest der Startzustand aus Reederei-Identität.
var _heimathaefen: Dictionary = {}
# Liniennetz und Schiffe für den Startzustand; null bis [method apis_verdrahten] (oder ohne Anmeldung durch den Host).
var _liniennetz: LiniennetzApi = null
var _schiffe: SchiffeApi = null
# Besitzer (aufsteigend) auf seine aufsteigend sortierte Regionsliste (Array[int]).
var _regionen: Dictionary = {}


## [param besitzer] sind die Besitzer der Gründung (ab 1); Besitzer 0 und doppelte Einträge ergeben keine Liste.
## [param regeldaten] sind die geprüften Regeldaten des Abschnitts `investitionen` (ADR-0005 §1, Konstruktor-Abhängigkeit).
## [param welt] ist das Weltdaten-Lesesicht für `kaufpreis` der Schiffsklassen (ADR-0005 §1, Konstruktor-Abhängigkeit).
## [param heimathaefen] ordnet KI-Besitzern ihren Heimathafen zu (Besitzer -> Hafen, Ganzzahlen); ein Besitzer ohne Eintrag
## (und nicht Besitzer 1) bekommt im Startzustand nur eine leere Regionsliste.
func _init(besitzer: Array[int], regeldaten: InvestitionenRegeldaten = null, welt: WeltLeser = null,
		heimathaefen: Dictionary = {}) -> void:
	_besitzer_der_gruendung = besitzer.duplicate()
	_regeldaten = regeldaten
	_welt = welt
	_heimathaefen = heimathaefen.duplicate()


## Die Regeldaten des Systems; `null`, wenn keine übergeben wurden.
func regeldaten() -> InvestitionenRegeldaten:
	return _regeldaten


func schluessel() -> StringName:
	return SCHLUESSEL


func version() -> int:
	return VERSION


## Die Besitzer mit Regionsliste, aufsteigend; leer vor Startzustand oder Laden.
func besitzer() -> Array[int]:
	var ergebnis: Array[int] = []
	for b: int in _regionen:
		ergebnis.append(b)
	ergebnis.sort()
	return ergebnis


## Kopie der erschlossenen Regionen von [param besitzer], aufsteigend; leer, wenn er keine Liste hat.
func regionen(besitzer_: int) -> Array[int]:
	var ergebnis: Array[int] = []
	ergebnis.assign(_regionen.get(besitzer_, []))
	return ergebnis


## Format v1: siehe Kopf der Datei.
func abschnitt_schreiben(schreiber: AbschnittSchreiber) -> void:
	var geordnet: Array[int] = besitzer()
	schreiber.ganzzahl(geordnet.size())
	for b: int in geordnet:
		var liste: Array[int] = regionen(b)
		schreiber.ganzzahl(b)
		schreiber.ganzzahl(liste.size())
		for region: int in liste:
			schreiber.ganzzahl(region)


## Liest v1 auf einer Kopie. Eine unbekannte Version, ein fehlendes oder überzähliges Feld, ein Besitzer
## unter 1 oder nicht aufsteigend, eine negative Anzahl oder eine nicht aufsteigende Regionsliste liefert false
## und lässt den Zustand unverändert.
func abschnitt_lesen(leser: AbschnittLeser, version_: int) -> bool:
	if version_ != VERSION:
		return false
	var anzahl: int = leser.ganzzahl()
	var gelesen: Dictionary = {}
	var letzter: int = 0
	for i: int in maxi(anzahl, 0):
		var b: int = leser.ganzzahl()
		var laenge: int = leser.ganzzahl()
		if not leser.ok() or b <= letzter or laenge < 0:
			return false
		letzter = b
		var liste: Array[int] = []
		for j: int in laenge:
			var region: int = leser.ganzzahl()
			if not leser.ok() or (not liste.is_empty() and region <= liste[-1]):
				return false
			liste.append(region)
		gelesen[b] = liste
	if anzahl < 0 or not leser.ok() or not leser.am_ende():
		return false
	_regionen = gelesen
	return true


func kopieren() -> Fachsystem:
	var kopie: Investitionen = Investitionen.new(_besitzer_der_gruendung, _regeldaten, _welt, _heimathaefen)
	for b: int in _regionen:
		kopie._regionen[b] = (_regionen[b] as Array).duplicate()
	return kopie


func ereignisarten() -> Array[StringName]:
	return []


## Holt die [WirtschaftApi] und die [SchiffeApi] (ADR-0005 §8, Matrix `investitionen>wirtschaft` und
## `investitionen>schiffe`) und baut den Kaufrahmen. Der Kern ruft den Hook auch an Fork-Kopien auf. Liefert das Register
## eine der APIs nicht, bleibt der Rahmen aus; der Kern lässt den Start dann scheitern.
func apis_verdrahten(register: ApiRegister) -> void:
	var wirtschaft: WirtschaftApi = register.api(&"wirtschaft", &"WirtschaftApi") as WirtschaftApi
	var schiffe: SchiffeApi = register.api(&"schiffe", &"SchiffeApi") as SchiffeApi
	_liniennetz = register.api_wenn_angemeldet(&"liniennetz", &"LiniennetzApi") as LiniennetzApi
	_schiffe = schiffe
	if wirtschaft == null or schiffe == null:
		push_warning("Investitionen: WirtschaftApi oder SchiffeApi fehlt im Register: %s" % register.fehler())
		return
	if _welt == null:
		push_warning("Investitionen: ohne Weltdaten gibt es keinen Schiffspreis; jeder Schiffskauf lautet klasse_unbekannt")
	var arten: Array[InvestitionenKauf.Kaufart] = [InvestitionenKauf.SchiffKaufen.new(schiffe, _welt)]
	_kauf = InvestitionenKauf.new(wirtschaft, arten)


## Genau `schiff_kaufen`; die übrigen Kaufkommandos folgen mit den Stories 007 bis 009.
func kommandoarten() -> Array[StringName]:
	return [InvestitionenKauf.ART_SCHIFF_KAUFEN]


## Prüft [param kommando] wirkungsfrei mit der Kette des Kaufrahmens: eigene Nutzdaten, Zielsystem, Kasse; der erste
## Grund gilt (GDD Regel 2). Eine fremde Art lehnt es mit [constant GRUND_UNBEKANNTE_ART] ab.
func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
	var ergebnis: PruefErgebnis = PruefErgebnis.new()
	if not kommandoarten().has(kommando.art):
		ergebnis.grund = GRUND_UNBEKANNTE_ART
	elif _kauf == null:
		ergebnis.grund = GRUND_NICHT_VERDRAHTET
	else:
		ergebnis.grund = _kauf.pruefen(kommando)
	ergebnis.angenommen = ergebnis.grund == &""
	return ergebnis


## Wiederholt die Prüfung, bucht und wirkt (GDD Regel 3). Scheitert sie, bleibt der Zustand; E steigt nur bei einem
## Spielerkommando ([constant BESITZER_SPIELER]), bei der KI bleibt es ein stiller Verlust, auch bei einem Programmfehler
## (fehlende `quelle`, Buchung trotz Prüfung abgelehnt). Ein Kommando vor der Verdrahtung meldet für jeden Besitzer
## [constant FEHLER_NICHT_VERDRAHTET]; eine fremde Art [constant FEHLER_KOMMANDOART]. [member Wirkung.alter_wert] bleibt 0:
## Käufe tragen laut Nachweis (UI Requirements) keinen Platzhalter {alt}.
func kommando_anwenden(kommando: Kommando) -> Wirkung:
	if not kommandoarten().has(kommando.art):
		fehler_melden(FEHLER_KOMMANDOART, kommando.besitzer)
		return Wirkung.new()
	if _kauf == null:
		fehler_melden(FEHLER_NICHT_VERDRAHTET, kommando.besitzer)
		return Wirkung.new()
	var ergebnis: InvestitionenKauf.Ergebnis = _kauf.anwenden(kommando)
	if ergebnis.grund != &"" and kommando.besitzer == BESITZER_SPIELER:
		fehler_melden(FEHLER_KAUF_PROGRAMM if ergebnis.programmfehler else FEHLER_KAUF_ANWENDEN, kommando.besitzer)
	return ergebnis.wirkung


## Wirkt nie; ein Aufruf ist ein Fehlaufruf.
func ereignis_behandeln(ereignis: Ereignis) -> void:
	fehler_melden(FEHLER_EREIGNISART, ereignis.nummer)


## Legt den Startzustand nach GDD Regel 15 an, in Bereich 1, ohne Kosten und ohne Kommando-Log. Besitzer in aufsteigender
## Reihenfolge, je Besitzer: Heimatregion erschlossen, Linie Heimathafen zum nächsten Hafen der Region auf
## `start_takt_stufe` (`quelle` aus [method Gruendung.stammobjekt_vergeben]), Küstenfrachter am Heimathafen (nächste
## `quelle`), Zuteilung mit der Teilwirkung `schiffszahl_setzen(linie, 1)`. Hat die Region nur einen Hafen, entstehen
## Schiff und Linie nicht zugeteilt: das Schiff bleibt unzugeteilt, es gibt keine Linie. Ohne Regeldaten, Weltdaten oder
## verdrahtete APIs (Tests der Hülle) bleibt es bei leeren Regionslisten.
func startzustand_anlegen(gruendung: Gruendung, lesesichten: LesesichtRegister) -> void:
	_regionen.clear()
	var aufbau: bool = _regeldaten != null and _welt != null and _liniennetz != null and _schiffe != null \
			and gruendung != null and lesesichten != null
	if not aufbau and _regeldaten != null and _welt != null and _liniennetz == null:
		push_warning("Investitionen: ohne LiniennetzApi gibt es keinen Startzustand nach Regel 15 (nur leere Regionslisten)")
	var geordnet: Array[int] = []
	for b: int in _besitzer_der_gruendung:
		if b >= 1 and not geordnet.has(b):
			geordnet.append(b)
	geordnet.sort()
	for b: int in geordnet:
		var leer: Array[int] = []
		_regionen[b] = leer
		var hafen: int = _heimathafen_von(b, lesesichten) if aufbau else 0
		if hafen >= 1:
			_besitzer_anlegen(gruendung, lesesichten, b, hafen)


## Verwirft den Startzustand einer gescheiterten Gründung: alle Regionslisten sind leer (kein Besitzer, kein Eintrag).
func startzustand_verwerfen() -> void:
	_regionen.clear()


# Heimathafen von [param b]: Besitzer 1 aus der Lesesicht von Reederei-Identität (Rückfall Hafen 1), die KI aus der Tabelle
# des Konstruktors; 0, wenn der Besitzer keinen hat.
func _heimathafen_von(b: int, lesesichten: LesesichtRegister) -> int:
	if b == BESITZER_SPIELER:
		var sicht: IdentitaetLesesicht = lesesichten.sicht(&"identitaet") as IdentitaetLesesicht
		return sicht.heimathafen if sicht != null and sicht.heimathafen >= 1 else HEIMATHAFEN_RUECKFALL
	var eintrag: Variant = _heimathaefen.get(b, 0)
	return eintrag as int if typeof(eintrag) == TYPE_INT else 0


# Regel 15 für einen Besitzer.
func _besitzer_anlegen(gruendung: Gruendung, lesesichten: LesesichtRegister, b: int, hafen: int) -> void:
	var region: int = _welt.feld(WeltLeser.ART_HAFEN, hafen, &"region_id")
	if region < 1:
		fehler_melden(FEHLER_STARTZUSTAND, b)
		return
	var liste: Array[int] = [region]
	_regionen[b] = liste
	var ziel: int = _naechster_hafen(hafen, region)
	var linie: int = Kennungen.KEINE_QUELLE
	if ziel >= 1:
		linie = gruendung.stammobjekt_vergeben(b, Kennungen.BEREICH_ANDERE)
		if linie == Kennungen.KEINE_QUELLE:
			return
		var haefen: Array[int] = [hafen, ziel]
		_liniennetz.linie_anlegen(linie, b, haefen, _regeldaten.start_takt_stufe(), lesesichten.laufzeit_s())
	var schiff: int = gruendung.stammobjekt_vergeben(b, Kennungen.BEREICH_ANDERE)
	if schiff == Kennungen.KEINE_QUELLE:
		return
	_schiffe.schiff_anlegen(schiff, b, hafen, KLASSE_KUESTENFRACHTER)
	if linie != Kennungen.KEINE_QUELLE:
		_schiffe.startzuteilung_setzen(b, linie, 1)


# Nächster anderer Hafen der Region nach Distanz, bei Gleichstand die kleinere Kennung; 0, wenn es keinen gibt.
func _naechster_hafen(hafen: int, region: int) -> int:
	var bester: int = 0
	var beste_distanz: int = 0
	for kandidat: int in _welt.haefen():
		if kandidat == hafen or _welt.feld(WeltLeser.ART_HAFEN, kandidat, &"region_id") != region \
				or not _welt.hat_distanz(hafen, kandidat):
			continue
		var d: int = _welt.distanz(hafen, kandidat)
		if bester == 0 or d < beste_distanz or (d == beste_distanz and kandidat < bester):
			bester = kandidat
			beste_distanz = d
	return bester
