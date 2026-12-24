## Modulhülle von Investitionen und Netzstile (Story 001, GDD Regeln 15 und 18; ADR-0005 §1, §2, §6).
##
## Sitzt in der Systemordnung an der Stelle `investitionen`. Der Zustand ist je Besitzer die aufsteigend
## sortierte Liste der erschlossenen Regionen (GDD Regel 18); die Hülle legt sie leer an. Die
## Lesesicht (Story 010, [InvestitionenLesesicht]) liest den Zustand nur. Die Hülle besitzt `schiff_kaufen` (Story 005), `region_erschliessen` (Story 007,
## Ziel ist der eigene Zustand) und `linie_kaufen` (Story 008, Ziel ist Liniennetz) und verkettet Prüfung und Wirkung über
## den [InvestitionenKauf]-Rahmen; `kai_kaufen` (Story 009, Ziel ist Engpass). Den Startbesitz legt Story 006 an. Ereignisarten
## hat sie keine.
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
## Heimathafen von Besitzer 1, wenn Reederei-Identität keinen liefert (GDD Edge Cases, Regel 15, AC-22).
const HEIMATHAFEN_RUECKFALL: int = 1
## Besitzer des Spielers: nur sein gescheiterter Kauf zählt in E (GDD Regel 3).
const BESITZER_SPIELER: int = 1
## Kommandoart `region_erschliessen` (GDD Kommandotabelle, Eingriffs-ID 0, keine `quelle`).
const ART_REGION_ERSCHLIESSEN: StringName = &"region_erschliessen"
## Nutzdaten-Schlüssel: Region (Ganzzahl) von `region_erschliessen`.
const NUTZ_REGION: String = "region"
## Kaufart `region` im Argument `art` von `kauf_buchen` (GDD Regel 3; Reihenfolge schiff 0, linie 1, kai 2, region 3).
const KAUFART_REGION: int = 3
## Kommandoart `linie_kaufen` (GDD Kommandotabelle; Eingriffs-ID über `eingriff_anfordern`, eine `quelle`).
const ART_LINIE_KAUFEN: StringName = &"linie_kaufen"
## Nutzdaten-Schlüssel: Hafenfolge (Liste von Ganzzahlen) von `linie_kaufen`.
const NUTZ_HAEFEN: String = "haefen"
## Nutzdaten-Schlüssel: Taktstufe (Ganzzahl) von `linie_kaufen`.
const NUTZ_STUFE: String = "stufe"
## Nutzdaten-Schlüssel: Kaufpreis (Ganzzahl) von `linie_kaufen`; der Preis, den der Nachweis ablegt (ADR-0005 §4).
const NUTZ_KAUFPREIS: String = "kaufpreis"
## Kaufart `linie` im Argument `art` von `kauf_buchen` (Reihenfolge schiff 0, linie 1, kai 2, region 3).
const KAUFART_LINIE: int = 1
## Kommandoart `kai_kaufen` (GDD Kommandotabelle; Eingriffs-ID über den Sender, keine `quelle`).
const ART_KAI_KAUFEN: StringName = &"kai_kaufen"
## Nutzdaten-Schlüssel: Hafen (Ganzzahl) von `kai_kaufen`; derselbe Schlüssel wie bei `schiff_kaufen`.
const NUTZ_HAFEN: String = InvestitionenKauf.NUTZ_HAFEN
## Nutzdaten-Schlüssel: neue absolute Kaizahl (Ganzzahl) von `kai_kaufen`.
const NUTZ_ZAHL: String = "zahl"
## Kaufart `kai` im Argument `art` von `kauf_buchen` (Reihenfolge schiff 0, linie 1, kai 2, region 3).
const KAUFART_KAI: int = 2
## Grund: Die Zielzahl liegt nicht über der aktuellen Kaizahl (Kais werden nie zurückgebaut, GDD Regel 7).
const GRUND_KEIN_RUECKBAU: StringName = &"kein_rueckbau"
## Grund von Engpass: Der Hafen steht nicht in den Weltdaten; geht `kein_rueckbau` voran.
const GRUND_HAFEN_UNBEKANNT: StringName = &"hafen_unbekannt"
## Grund: Der Kaufpreis in den Nutzdaten weicht von `kaufpreis_von(linie)` ab (GDD Kommandotabelle).
const GRUND_PREIS_ABWEICHEND: StringName = &"preis_abweichend"
## Grund: Die Region steht nicht in den Weltdaten.
const GRUND_REGION_UNBEKANNT: StringName = &"region_unbekannt"
## Grund: Der Besitzer hat die Region schon erschlossen.
const GRUND_REGION_ERSCHLOSSEN: StringName = &"region_erschlossen"
## Grund: Ohne Regeldaten gibt es keinen Regionspreis (Programmfehler des Aufbaus).
const GRUND_REGELDATEN_FEHLEN: StringName = &"regeldaten_fehlen"
## Fehlaufruf: Der Bau der Lesesicht findet die Lesesicht der Wirtschaft oder des Liniennetzes nicht im Register (Programmfehler des Aufbaus).
const FEHLER_LESESICHT_FEHLT: StringName = &"investitionen_lesesicht_fehlt"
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
# Ersatzhafen der KI (ki/003, GDD ki-reederei Regel 2): gilt, wenn ihr Heimathafen in der Region des Spielers liegt; 0 ohne.
var _ersatzhafen: int = 0
# Reederei-Identität (Rolle `IdentitaetApi`, ADR-0005 §8, Nachtrag 2026-12-20): nur `identitaet_lesen().heimathafen`
# im Startzustand; null, solange der Host keine angemeldet hat (Tests der Hülle).
var _identitaet: IdentitaetApi = null
# Liniennetz und Schiffe für den Startzustand; null bis [method apis_verdrahten] (oder ohne Anmeldung durch den Host).
var _liniennetz: LiniennetzApi = null
var _schiffe: SchiffeApi = null
# Fracht für die Startladung (Story 018); null bis [method apis_verdrahten].
var _fracht: FrachtApi = null
# Besitzer (aufsteigend) auf seine aufsteigend sortierte Regionsliste (Array[int]).
var _regionen: Dictionary = {}


## [param besitzer] sind die Besitzer der Gründung (ab 1); Besitzer 0 und doppelte Einträge ergeben keine Liste.
## [param regeldaten] sind die geprüften Regeldaten des Abschnitts `investitionen` (ADR-0005 §1, Konstruktor-Abhängigkeit).
## [param welt] ist das Weltdaten-Lesesicht für `kaufpreis` der Schiffsklassen (ADR-0005 §1, Konstruktor-Abhängigkeit).
## [param heimathaefen] ordnet KI-Besitzern ihren Heimathafen zu (Besitzer -> Hafen, Ganzzahlen); ein Besitzer ohne Eintrag
## (und nicht Besitzer 1) bekommt im Startzustand nur eine leere Regionsliste. [param ersatzhafen] ersetzt den Heimathafen
## eines KI-Besitzers, wenn dieser in der Region des Heimathafens von Besitzer 1 liegt (0: kein Ersatz).
func _init(besitzer: Array[int], regeldaten: InvestitionenRegeldaten = null, welt: WeltLeser = null,
		heimathaefen: Dictionary = {}, ersatzhafen: int = 0) -> void:
	_besitzer_der_gruendung = besitzer.duplicate()
	_regeldaten = regeldaten
	_welt = welt
	_heimathaefen = heimathaefen.duplicate()
	_ersatzhafen = ersatzhafen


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


## Zahl der erschlossenen Regionen von [param besitzer], die in den aktuellen Weltdaten bekannt sind (`n` der Formel
## `region_preis`). Eine entfernte Kennung bleibt im Zustand, zählt hier aber nicht; ohne Weltdaten zählt keine. Der Wert
## kann 0 sein; der Preis rechnet dann mit n = 1 ([method InvestitionenFormeln.region_preis]).
func bekannte_regionen_zahl(besitzer_: int) -> int:
	if _welt == null:
		return 0
	var zahl: int = 0
	for region: int in regionen(besitzer_):
		if _welt.hat_kennung(WeltLeser.ART_REGION, region):
			zahl += 1
	return zahl


## Preis der nächsten Region von [param besitzer]; [constant InvestitionenFormeln.PREIS_UNGUELTIG], wenn alle Regionen
## der Weltdaten erschlossen sind, es keine Regeldaten oder Weltdaten gibt (GDD Regel 19: „keine“).
func naechster_regionspreis(besitzer_: int) -> int:
	if _regeldaten == null or _welt == null:
		return InvestitionenFormeln.PREIS_UNGUELTIG
	var n: int = bekannte_regionen_zahl(besitzer_)
	if n >= _welt.regionen().size():
		return InvestitionenFormeln.PREIS_UNGUELTIG
	return InvestitionenFormeln.kaufpreis_region(_regeldaten, n)


## Ob [param hafen] in einer erschlossenen Region von [param besitzer] liegt. Ein unbekannter Hafen oder eine entfernte
## Region ergibt false; die Vorprüfung von Story 010 baut darauf auf.
func erschlossen(besitzer_: int, hafen: int) -> bool:
	if _welt == null or not _welt.hat_kennung(WeltLeser.ART_HAFEN, hafen):
		return false
	var region: int = _welt.feld(WeltLeser.ART_HAFEN, hafen, &"region_id")
	return _welt.hat_kennung(WeltLeser.ART_REGION, region) and regionen(besitzer_).has(region)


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


## Holt die [WirtschaftApi], die [SchiffeApi], die [LiniennetzApi] und für die Startladung die [FrachtApi] (ADR-0005 §8, Matrix `investitionen>wirtschaft`,
## `investitionen>schiffe` und `investitionen>liniennetz`) und baut den Kaufrahmen. Der Kern ruft den Hook auch an
## Fork-Kopien auf. Liefert das Register eine der APIs nicht, bleibt der Rahmen aus; der Kern lässt den Start dann
## scheitern (ADR-0005 §1, Nachtrag 2026-12-16).
func apis_verdrahten(register: ApiRegister) -> void:
	var wirtschaft: WirtschaftApi = register.api(&"wirtschaft", &"WirtschaftApi") as WirtschaftApi
	var schiffe: SchiffeApi = register.api(&"schiffe", &"SchiffeApi") as SchiffeApi
	_liniennetz = register.api(&"liniennetz", &"LiniennetzApi") as LiniennetzApi
	var engpass: EngpassApi = register.api(&"engpass", &"EngpassApi") as EngpassApi
	_schiffe = schiffe
	_fracht = register.api(&"fracht", &"FrachtApi") as FrachtApi
	_identitaet = register.api_wenn_angemeldet(&"identitaet", &"IdentitaetApi") as IdentitaetApi
	if wirtschaft == null or schiffe == null or _liniennetz == null or engpass == null:
		push_warning("Investitionen: WirtschaftApi, SchiffeApi, LiniennetzApi oder EngpassApi fehlt im Register: %s" % register.fehler())
		return
	if _welt == null:
		push_warning("Investitionen: ohne Weltdaten gibt es keinen Schiffspreis; jeder Schiffskauf lautet klasse_unbekannt")
	var arten: Array[InvestitionenKauf.Kaufart] = [InvestitionenKauf.SchiffKaufen.new(schiffe, _welt),
			LinieKaufen.new(_liniennetz, _regeldaten), KaiKaufen.new(engpass, _regeldaten),
			RegionErschliessen.new(_welt, regionen, naechster_regionspreis, _region_eintragen)]
	_kauf = InvestitionenKauf.new(wirtschaft, arten)


## `schiff_kaufen`, `linie_kaufen`, `region_erschliessen` und `kai_kaufen`.
func kommandoarten() -> Array[StringName]:
	return [InvestitionenKauf.ART_SCHIFF_KAUFEN, ART_LINIE_KAUFEN, ART_REGION_ERSCHLIESSEN, ART_KAI_KAUFEN]


## Nutzdaten eines `linie_kaufen` samt der Anforderung einer `quelle` (ein neues Stammobjekt). Die Eingriffs-ID fordert der
## Sender zusätzlich über [constant KommandoDienst.NUTZ_EINGRIFF] an (nur Spielerkommandos). [param kaufpreis] ist der Preis,
## den der Sender dem Spieler gezeigt hat; er steht in den Nutzdaten, damit das Journal nie einen anderen bucht.
static func linie_nutzdaten(haefen: Array, stufe: int, kaufpreis: int) -> Dictionary:
	return {NUTZ_HAEFEN: haefen.duplicate(), NUTZ_STUFE: stufe, NUTZ_KAUFPREIS: kaufpreis,
			InvestitionenKauf.NUTZ_STAMM_NEU: 1}


## Nutzdaten eines `kai_kaufen`: Hafen, neue absolute Kaizahl und der Kaufpreis, den der Sender dem Spieler gezeigt hat. Es gibt
## keine Anforderung einer `quelle` (kein Stammobjekt); die Eingriffs-ID fordert der Sender über [constant KommandoDienst.NUTZ_EINGRIFF].
static func kai_nutzdaten(hafen: int, zahl: int, kaufpreis: int) -> Dictionary:
	return {NUTZ_HAFEN: hafen, NUTZ_ZAHL: zahl, NUTZ_KAUFPREIS: kaufpreis}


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
## `quelle`), Zuteilung mit der Teilwirkung `schiffszahl_setzen(linie, 1)`; das Schiff legt dabei sofort ab, beladen mit
## `startladung_teu` zum zweiten Hafen (Story 018) oder leer bei 0. Hat die Region nur einen Hafen, entstehen
## Schiff und Linie nicht zugeteilt: das Schiff bleibt unzugeteilt, es gibt keine Linie. Ohne Regeldaten, Weltdaten oder
## verdrahtete APIs (Tests der Hülle) bleibt es bei leeren Regionslisten.
func startzustand_anlegen(gruendung: Gruendung, lesesichten: LesesichtRegister) -> void:
	_regionen.clear()
	var aufbau: bool = _regeldaten != null and _welt != null and _liniennetz != null and _schiffe != null \
			and gruendung != null and lesesichten != null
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


# Trägt [param region] sortiert und ohne Doppelte in die Liste von [param besitzer_] ein; legt die Liste an, wenn nötig.
func _region_eintragen(besitzer_: int, region: int) -> void:
	var liste: Array[int] = regionen(besitzer_)
	if liste.has(region):
		return
	liste.append(region)
	liste.sort()
	_regionen[besitzer_] = liste


# Heimathafen von [param b]: Besitzer 1 aus Reederei-Identität über `identitaet_lesen()` (ADR-0005 §8, Nachtrag
# 2026-12-20), sonst aus deren Lesesicht im Register, Rückfall Hafen 1 (GDD AC-22); die KI aus der Tabelle des
# Konstruktors; 0, wenn der Besitzer keinen hat. Investitionen schreibt die Identität nie.
func _heimathafen_von(b: int, lesesichten: LesesichtRegister) -> int:
	if b == BESITZER_SPIELER:
		var sicht: IdentitaetLesesicht = _identitaet.identitaet_lesen() if _identitaet != null \
				else lesesichten.sicht(&"identitaet") as IdentitaetLesesicht
		return sicht.heimathafen if sicht != null and sicht.heimathafen >= 1 else HEIMATHAFEN_RUECKFALL
	var eintrag: Variant = _heimathaefen.get(b, 0)
	if typeof(eintrag) != TYPE_INT:
		return 0
	if _ersatzhafen >= 1 and eintrag as int >= 1:
		var spieler: int = _heimathafen_von(BESITZER_SPIELER, lesesichten)
		if _welt.feld(WeltLeser.ART_HAFEN, eintrag as int, &"region_id") \
				== _welt.feld(WeltLeser.ART_HAFEN, spieler, &"region_id"):
			return _ersatzhafen
	return eintrag as int


# Regel 15 für einen Besitzer.
func _besitzer_anlegen(gruendung: Gruendung, lesesichten: LesesichtRegister, b: int, hafen: int) -> void:
	var region: int = _welt.feld(WeltLeser.ART_HAFEN, hafen, &"region_id")
	if region < 1:
		fehler_melden(FEHLER_STARTZUSTAND, b)
		return
	var liste: Array[int] = [region]
	_regionen[b] = liste
	var ziel: int = _naechster_hafen(_welt, hafen, region)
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
		var menge: int = _regeldaten.startladung_teu()
		if menge < 1:
			_schiffe.startzuteilung_setzen(b, linie, 1)
		elif _fracht == null:
			fehler_melden(FEHLER_STARTZUSTAND, b)
			_schiffe.startzuteilung_setzen(b, linie, 1)
		else:
			# Den Posten reicht Investitionen nur durch; er bleibt Sache von Fracht und Schiffe (ADR-0005 §8).
			_schiffe.startzuteilung_setzen(b, linie, 1, _fracht.startladung(b, hafen, ziel, menge))


## Vorlauf der Gründung in Sekunden (Story 018, GDD Formel `vorlauf_s`): die Fahrzeit des Küstenfrachters auf der Startlinie
## von Besitzer 1 mit [param heimathafen]; unter 1 gilt derselbe Rückfall wie im Startzustand. 0 ohne Startlinie, ohne
## Weltdaten oder ohne Fahrzeit. [param reise] ist [code]func(distanz: int, geschwindigkeit: int) -> int[/code] von
## Schiffe und Reisen. Reine Funktion: Der Host setzt damit `vorlauf_s` der [Gruendung] (ADR-0003 §2, Nachtrag 2026-12-24).
static func vorlauf_s(welt: WeltLeser, heimathafen: int, reise: Callable) -> int:
	if welt == null or not reise.is_valid():
		return 0
	var hafen: int = heimathafen if heimathafen >= 1 else HEIMATHAFEN_RUECKFALL
	if not welt.hat_kennung(WeltLeser.ART_HAFEN, hafen) \
			or not welt.hat_kennung(WeltLeser.ART_KLASSE, KLASSE_KUESTENFRACHTER):
		return 0
	var ziel: int = _naechster_hafen(welt, hafen, welt.feld(WeltLeser.ART_HAFEN, hafen, &"region_id"))
	if ziel < 1:
		return 0
	return reise.call(welt.distanz(hafen, ziel), welt.feld(WeltLeser.ART_KLASSE, KLASSE_KUESTENFRACHTER, &"geschwindigkeit"))


# Nächster anderer Hafen der Region nach Distanz, bei Gleichstand die kleinere Kennung; 0, wenn es keinen gibt.
static func _naechster_hafen(welt: WeltLeser, hafen: int, region: int) -> int:
	var bester: int = 0
	var beste_distanz: int = 0
	for kandidat: int in welt.haefen():
		if kandidat == hafen or welt.feld(WeltLeser.ART_HAFEN, kandidat, &"region_id") != region \
				or not welt.hat_distanz(hafen, kandidat):
			continue
		var d: int = welt.distanz(hafen, kandidat)
		if bester == 0 or d < beste_distanz or (d == beste_distanz and kandidat < bester):
			bester = kandidat
			beste_distanz = d
	return bester


## `region_erschliessen(region)`: Prüfung `region_unbekannt`, dann `region_erschlossen`, dann der Regionspreis mit `n` der
## bekannten erschlossenen Regionen und `kauf_pruefen` im Rahmen. Wirkung: `kauf_buchen(region)`, danach trägt die Teilwirkung
## die Region sortiert in die Liste des Besitzers ein. Eingriffs-ID 0, keine `quelle`. Es gibt kein Gegenstück.
class RegionErschliessen:
	extends InvestitionenKauf.Kaufart

	var _welt: WeltLeser
	# (besitzer: int) -> Array[int]
	var _regionen_lesen: Callable
	# (besitzer: int) -> int
	var _preis_lesen: Callable
	# (besitzer: int, region: int) -> void
	var _eintragen: Callable

	## [param welt] liefert die bekannten Regionen (null: jede Region ist unbekannt). [param regionen_lesen] gibt die
	## erschlossenen Regionen eines Besitzers, [param preis_lesen] den Preis seiner nächsten Region, [param eintragen]
	## trägt eine Region für einen Besitzer ein; alle drei gehören der Hülle.
	func _init(welt: WeltLeser, regionen_lesen: Callable, preis_lesen: Callable, eintragen: Callable) -> void:
		_welt = welt
		_regionen_lesen = regionen_lesen
		_preis_lesen = preis_lesen
		_eintragen = eintragen

	func kommandoart() -> StringName:
		return ART_REGION_ERSCHLIESSEN

	func nutzdaten_grund(kommando: Kommando) -> StringName:
		if typeof(kommando.nutzdaten.get(NUTZ_REGION)) != TYPE_INT:
			return InvestitionenKauf.GRUND_NUTZDATEN
		return &""

	func ziel_grund(kommando: Kommando) -> StringName:
		var region: int = _region(kommando)
		if _welt == null or not _welt.hat_kennung(WeltLeser.ART_REGION, region):
			return GRUND_REGION_UNBEKANNT
		if (_regionen_lesen.call(kommando.besitzer) as Array[int]).has(region):
			return GRUND_REGION_ERSCHLOSSEN
		return &""

	func preis(kommando: Kommando) -> int:
		return _preis_lesen.call(kommando.besitzer) as int

	func preis_grund() -> StringName:
		return GRUND_REGELDATEN_FEHLEN

	func kaufart() -> int:
		return KAUFART_REGION

	func teilwirkung(kommando: Kommando, _quelle: int) -> void:
		_eintragen.call(kommando.besitzer, _region(kommando))

	func _region(kommando: Kommando) -> int:
		return kommando.nutzdaten.get(NUTZ_REGION, 0) as int


## `linie_kaufen(haefen, stufe, kaufpreis)`: Teilprüfung `linie_anlegen_pruefen` von Liniennetz mit deren Gründen, dann
## `preis_abweichend` (Kaufpreis der Nutzdaten ungleich `kaufpreis_von(linie)`), dann `kauf_pruefen` im Rahmen. Wirkung:
## `kauf_buchen(linie)` mit dem Preis aus den Nutzdaten, danach die Teilwirkung `linie_anlegen` mit der vorgemerkten `quelle`
## und der Sekunde des Kommandos. „Erschlossen“ prüft das Kommando nicht (GDD Regel 11). Die Eingriffs-ID speichert die
## Kaufart nicht; sie steht nur im Kommando.
class LinieKaufen:
	extends InvestitionenKauf.Kaufart

	var _liniennetz: LiniennetzApi
	var _regeldaten: InvestitionenRegeldaten

	## [param liniennetz] ist die Schnittstelle von Liniennetz und Takt, [param regeldaten] liefert `linie_preis`
	## (null: kein Preis, jede Linie lautet `preis_abweichend`).
	func _init(liniennetz: LiniennetzApi, regeldaten: InvestitionenRegeldaten) -> void:
		_liniennetz = liniennetz
		_regeldaten = regeldaten

	func kommandoart() -> StringName:
		return ART_LINIE_KAUFEN

	func nutzdaten_grund(kommando: Kommando) -> StringName:
		var folge: Variant = kommando.nutzdaten.get(NUTZ_HAEFEN)
		if not (folge is Array):
			return InvestitionenKauf.GRUND_NUTZDATEN
		for hafen: Variant in folge as Array:
			if typeof(hafen) != TYPE_INT:
				return InvestitionenKauf.GRUND_NUTZDATEN
		if typeof(kommando.nutzdaten.get(NUTZ_STUFE)) != TYPE_INT \
				or typeof(kommando.nutzdaten.get(NUTZ_KAUFPREIS)) != TYPE_INT:
			return InvestitionenKauf.GRUND_NUTZDATEN
		return &""

	func ziel_grund(kommando: Kommando) -> StringName:
		var ergebnis: PruefErgebnis = _liniennetz.linie_anlegen_pruefen(kommando.besitzer, _haefen(kommando), _stufe(kommando))
		return &"" if ergebnis.angenommen else ergebnis.grund

	func preis(kommando: Kommando) -> int:
		if _regeldaten == null:
			return InvestitionenFormeln.PREIS_UNGUELTIG
		var soll: int = InvestitionenFormeln.kaufpreis_linie(_regeldaten)
		if (kommando.nutzdaten.get(NUTZ_KAUFPREIS, 0) as int) != soll:
			return InvestitionenFormeln.PREIS_UNGUELTIG
		return soll

	func preis_grund() -> StringName:
		return GRUND_REGELDATEN_FEHLEN if _regeldaten == null else GRUND_PREIS_ABWEICHEND

	func kaufart() -> int:
		return KAUFART_LINIE

	func braucht_quelle() -> bool:
		return true

	func teilwirkung(kommando: Kommando, quelle: int) -> void:
		_liniennetz.linie_anlegen(quelle, kommando.besitzer, _haefen(kommando), _stufe(kommando), kommando.zeitstempel)

	func _haefen(kommando: Kommando) -> Array[int]:
		var liste: Array[int] = []
		liste.assign(kommando.nutzdaten.get(NUTZ_HAEFEN, []) as Array)
		return liste

	func _stufe(kommando: Kommando) -> int:
		return kommando.nutzdaten.get(NUTZ_STUFE, 0) as int


## `kai_kaufen(hafen, zahl, kaufpreis)`: `zahl` ist die neue absolute Kaizahl. Prüfreihenfolge: `hafen_unbekannt` von Engpass,
## `kein_rueckbau` (Zahl nicht über der aktuellen), die übrigen Gründe von `kais_setzen_pruefen` (`kais_ungueltig`;
## `kais_unveraendert` bleibt durch `kein_rueckbau` verdeckt), `preis_abweichend` (Kaufpreis ungleich `kai_preis · (zahl − aktuell)`),
## dann `kauf_pruefen` im Rahmen. Wirkung: `kauf_buchen(kai)`, danach `kais_setzen`. Keine `quelle`; die Kaizahl liest das System
## über [method EngpassApi.kais_setzen_zuwachs] (Teil der Teilprüfung von `kais_setzen`, Matrixzeile `investitionen>engpass`).
class KaiKaufen:
	extends InvestitionenKauf.Kaufart

	var _engpass: EngpassApi
	var _regeldaten: InvestitionenRegeldaten

	## [param engpass] ist die Schnittstelle von Engpass und Grundsätze, [param regeldaten] liefert `kai_preis`
	## (null: kein Preis, jedes Kommando lautet `regeldaten_fehlen`).
	func _init(engpass: EngpassApi, regeldaten: InvestitionenRegeldaten) -> void:
		_engpass = engpass
		_regeldaten = regeldaten

	func kommandoart() -> StringName:
		return ART_KAI_KAUFEN

	func nutzdaten_grund(kommando: Kommando) -> StringName:
		for schluessel: String in [NUTZ_HAFEN, NUTZ_ZAHL, NUTZ_KAUFPREIS]:
			if typeof(kommando.nutzdaten.get(schluessel)) != TYPE_INT:
				return InvestitionenKauf.GRUND_NUTZDATEN
		return &""

	func ziel_grund(kommando: Kommando) -> StringName:
		var ergebnis: PruefErgebnis = _engpass.kais_setzen_pruefen(kommando.besitzer, _hafen(kommando), _zahl(kommando))
		if not ergebnis.angenommen and ergebnis.grund == GRUND_HAFEN_UNBEKANNT:
			return ergebnis.grund
		if _zuwachs(kommando) <= 0:
			return GRUND_KEIN_RUECKBAU
		return &"" if ergebnis.angenommen else ergebnis.grund

	func preis(kommando: Kommando) -> int:
		if _regeldaten == null:
			return InvestitionenFormeln.PREIS_UNGUELTIG
		var soll: int = InvestitionenFormeln.kaufpreis_kai(_regeldaten, 0, _zuwachs(kommando))
		var genannt: int = kommando.nutzdaten.get(NUTZ_KAUFPREIS, 0) as int
		if soll == InvestitionenFormeln.PREIS_UNGUELTIG or genannt != soll:
			return InvestitionenFormeln.PREIS_UNGUELTIG
		return soll

	func preis_grund() -> StringName:
		return GRUND_REGELDATEN_FEHLEN if _regeldaten == null else GRUND_PREIS_ABWEICHEND

	func kaufart() -> int:
		return KAUFART_KAI

	func teilwirkung(kommando: Kommando, _quelle: int) -> void:
		_engpass.kais_setzen(kommando.besitzer, _hafen(kommando), _zahl(kommando))

	func _hafen(kommando: Kommando) -> int:
		return kommando.nutzdaten.get(NUTZ_HAFEN, 0) as int

	func _zahl(kommando: Kommando) -> int:
		return kommando.nutzdaten.get(NUTZ_ZAHL, 0) as int

	func _zuwachs(kommando: Kommando) -> int:
		return _engpass.kais_setzen_zuwachs(kommando.besitzer, _hafen(kommando), _zahl(kommando))


## Lesesicht von Investitionen (Story 010, ADR-0005 §3): je Besitzer mit Regionsliste Regionen, `erschlossen(hafen)`, Preise,
## Deckung der Kasse und Stilmaß; dazu `kauf_vorpruefen`. Die Kasse liest die Sicht aus der Lesesicht der Wirtschaft des
## [param register], die Hafenfolgen der aktiven Linien aus der Lesesicht des Liniennetzes; fehlt eine, ist nichts gedeckt
## oder das Stilmaß „zu klein“. Liest nur, baut bei jedem Aufruf neu und zählt keinen Fehler. Null ohne Regeldaten oder Weltdaten.
func lesesicht(register: LesesichtRegister) -> Lesesicht:
	if _regeldaten == null or _welt == null:
		return null
	var wirtschaft: WirtschaftLesesicht = register.sicht(&"wirtschaft") as WirtschaftLesesicht if register != null else null
	var netz: LiniennetzLesesicht = register.sicht(&"liniennetz") as LiniennetzLesesicht if register != null else null
	if wirtschaft == null or netz == null:
		fehler_melden(FEHLER_LESESICHT_FEHLT, 0)
	var sicht: InvestitionenLesesicht = InvestitionenLesesicht.new()
	sicht.gueltig_ab_s = register.laufzeit_s() if register != null else 0
	sicht.haefen_eintragen(_welt.haefen())
	for b: int in besitzer():
		sicht.besitzer_eintragen(_besitzer_sicht(b, wirtschaft, netz))
	return sicht


# Sicht eines Besitzers aus Zustand, Regeldaten, Weltdaten und den fremden Lesesichten (nur lesend).
func _besitzer_sicht(b: int, wirtschaft: WirtschaftLesesicht, netz: LiniennetzLesesicht) -> InvestitionenLesesicht.BesitzerSicht:
	var s: InvestitionenLesesicht.BesitzerSicht = InvestitionenLesesicht.BesitzerSicht.new()
	s.besitzer = b
	s.regionen = regionen(b)
	for hafen: int in _welt.haefen():
		if erschlossen(b, hafen):
			s._erschlossene_haefen[hafen] = true
	for klasse: int in _welt.klassen():
		s.preis_schiff[klasse] = InvestitionenFormeln.kaufpreis_schiff(_welt.feld(WeltLeser.ART_KLASSE, klasse, &"kaufpreis"))
	s.preis_linie = InvestitionenFormeln.kaufpreis_linie(_regeldaten)
	s.preis_kai = InvestitionenFormeln.kaufpreis_kai(_regeldaten, 0, 1)
	s.preis_naechste_region = naechster_regionspreis(b)
	if wirtschaft != null and wirtschaft.hat_konto(b):
		s.kasse_bekannt = true
		s.kasse = wirtschaft.kasse_von(b)
		for klasse: int in s.preis_schiff:
			s.gedeckt_schiff[klasse] = wirtschaft.deckt_von(b, klasse)
		s.gedeckt_linie = wirtschaft.deckt_betrag(b, s.preis_linie)
		s.gedeckt_kai = wirtschaft.deckt_betrag(b, s.preis_kai)
		s.gedeckt_region = wirtschaft.deckt_betrag(b, s.preis_naechste_region)
	var folgen: Array[PackedInt32Array] = []
	if netz != null:
		for linie: LiniennetzLesesicht.LinienSicht in netz.linien():
			if linie.besitzer == b and linie.status == LiniennetzApi.Status.AKTIV:
				folgen.append(PackedInt32Array(linie.haefen))
	s.hub_pm = InvestitionenFormeln.hub_pm(_regeldaten, folgen)
	s.stil_etikett = InvestitionenFormeln.stil_etikett(_regeldaten, s.hub_pm)
	return s
