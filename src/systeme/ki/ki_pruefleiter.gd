## Prüfleiter S1 bis S8 der KI (Story ki/006, GDD Regel 5; ADR-0005 §7).
##
## Der Zug geht die Stufen in Reihenfolge durch. Greift eine Stufe, baut sie ihr Kommando, ruft bei Käufen
## [method InvestitionenLesesicht.kauf_vorpruefen] und dann [method KommandoPort.kommando_pruefen]. Besteht beides,
## liefert [method laufen] das Kommando (Besitzer der KI, Eingriffs-ID 0) und der Zug endet; sonst geht er weiter.
## Diese Story füllt S7 (Region); S1 bis S6 und S8 sind leer und greifen nie. Die Leiter sendet nichts selbst.
## Nutzdaten nach Vertrag von Investitionen als Wörterbuch (ADR-0005 §8: keine Klasse eines anderen Systems).
class_name KiPruefleiter
extends RefCounted

## Kommandoart `region_erschliessen` und Nutzdatenschlüssel der Region (Vertrag von Investitionen und Netzstile).
const ART_REGION_ERSCHLIESSEN: StringName = &"region_erschliessen"
const NUTZ_REGION: String = "region"
## Aufrufnamen für den Beobachter.
const AUFRUF_KAUF_VORPRUEFEN: StringName = &"kauf_vorpruefen"
const AUFRUF_KOMMANDO_PRUEFEN: StringName = &"kommando_pruefen"
## Höchstzahl von `kauf_vorpruefen` je Zug (GDD Regel 5).
const VORPRUEFEN_MAX: int = 4
## Fehlaufruf: Schiffsklasse der eigenen Flotte unlesbar oder nicht in den Weltdaten.
const FEHLER_KLASSE: StringName = &"ki_schiffsklasse_ungueltig"
## `reserve` meldet [constant RESERVE_UNGUELTIG], wenn eine Klasse der Flotte nicht lesbar ist.
const RESERVE_UNGUELTIG: int = -1

## Test-Seam, kein Zustand: hört jeden Aufruf `(name, argumente)`.
var beobachter: Callable = Callable()
## Fehlaufruf `(art, schluessel)`, etwa [method Fachsystem.fehler_melden]; ungültig: keine Meldung.
var fehler: Callable = Callable()
## Der erste Kauf des Zugs, dessen Bedingung bis auf Kasse plus Reserve wahr war (für S8, story-009); sonst null.
var erster_kassenmangel: Kommando = null

var _welt: WeltLeser
var _regeldaten: KiRegeldaten
var _register: LesesichtRegister
var _port: KommandoPort
var _vorpruefungen: int = 0


func _init(welt: WeltLeser, regeldaten: KiRegeldaten, register: LesesichtRegister, port: KommandoPort) -> void:
	_welt = welt
	_regeldaten = regeldaten
	_register = register
	_port = port


## Geht die Stufen durch und liefert das angenommene Kommando; null heißt Ruhe. [param zeit] ist der Zeitstempel.
func laufen(lage: KiLage, zeit: int) -> Kommando:
	erster_kassenmangel = null
	_vorpruefungen = 0
	if _welt == null or _regeldaten == null:
		return null
	# S1 bis S6: leer (story-007, -008, -010).
	var k: Kommando = _s7_region(lage, zeit)
	if k != null:
		return k
	# S8: leer (story-009).
	return null


## `ki_reserve` der Flotte vor dem Kauf; [constant RESERVE_UNGUELTIG], wenn eine Klasse unlesbar ist (Meldung über [member fehler]).
func reserve(lage: KiLage) -> int:
	var flotte: Dictionary = {}
	var kosten: Dictionary = {}
	for s: KiLage.SchiffLage in lage.schiffe:
		var name: String = String(s.klasse)
		var klasse: int = name.to_int()
		if not name.is_valid_int() or not _welt.hat_kennung(WeltLeser.ART_KLASSE, klasse):
			if fehler.is_valid():
				fehler.call(FEHLER_KLASSE, s.quelle)
			return RESERVE_UNGUELTIG
		flotte[klasse] = (flotte.get(klasse, 0) as int) + 1
		kosten[klasse] = _welt.betriebskosten_tag(klasse)
	return KiFormeln.ki_reserve(_regeldaten.reserve_tage(), flotte, kosten)


## Hub nach Regel 6: Hafen mit den meisten eigenen Linien, bei Gleichstand der Heimathafen, dann die kleinere Kennung.
## Ohne Linien der Heimathafen.
func hub(lage: KiLage) -> int:
	var heimat: int = _heimathafen(lage)
	var zahl: Dictionary = {}
	for l: KiLage.LinieLage in lage.linien:
		var einmal: Dictionary = {}
		for h: int in l.haefen:
			if einmal.has(h):
				continue
			einmal[h] = true
			zahl[h] = (zahl.get(h, 0) as int) + 1
	var bester: int = heimat
	var beste_zahl: int = zahl.get(heimat, 0)
	for h: int in zahl:
		var n: int = zahl[h]
		if n > beste_zahl or (n == beste_zahl and bester != heimat and (h == heimat or h < bester)):
			bester = h
			beste_zahl = n
	return bester


## Region für S7: kürzester Abstand ihres nächsten Hafens zum Hub, die Heimatregion des Spielers zuletzt, dann die
## kleinere Kennung; 0, wenn keine Region mehr zu erschließen ist.
func s7_region(lage: KiLage) -> int:
	var hub_hafen: int = hub(lage)
	var beste: int = 0
	var beste_abstand: int = 0
	var beste_spieler: bool = false
	for region: int in _welt.regionen():
		if lage.regionen.has(region):
			continue
		var abstand: int = -1
		for h: int in _welt.haefen():
			if _welt.feld(WeltLeser.ART_HAFEN, h, &"region_id") != region:
				continue
			if h != hub_hafen and not _welt.hat_distanz(hub_hafen, h):
				continue
			var d: int = 0 if h == hub_hafen else _welt.distanz(hub_hafen, h)
			if abstand < 0 or d < abstand:
				abstand = d
		if abstand < 0:
			continue
		var spieler: bool = region == lage.heimatregion_spieler
		var besser: bool = beste == 0
		if not besser:
			if spieler != beste_spieler:
				besser = beste_spieler
			elif abstand != beste_abstand:
				besser = abstand < beste_abstand
			else:
				besser = region < beste
		if besser:
			beste = region
			beste_abstand = abstand
			beste_spieler = spieler
	return beste


func _s7_region(lage: KiLage, zeit: int) -> Kommando:
	if lage.preis_naechste_region == InvestitionenLesesicht.KEIN_PREIS:
		return null
	var region: int = s7_region(lage)
	if region == 0:
		return null
	var k: Kommando = Kommando.new()
	k.zeitstempel = zeit
	k.besitzer = lage.besitzer
	k.art = ART_REGION_ERSCHLIESSEN
	k.nutzdaten = {NUTZ_REGION: region}
	k.eingriff_id = 0
	var reserve_wert: int = reserve(lage)
	if reserve_wert == RESERVE_UNGUELTIG:
		return null
	if not lage.hat_konto or lage.kasse < lage.preis_naechste_region + reserve_wert:
		if erster_kassenmangel == null:
			erster_kassenmangel = k
		return null
	return k if _angenommen(k) else null


# Käufe: `kauf_vorpruefen`, dann `kommando_pruefen`; beides muss bestehen.
func _angenommen(k: Kommando) -> bool:
	# Ohne Investitionen-Sicht gibt es keine Vorprüfung: Der Zug bleibt in Ruhe (nie ein Kauf ohne `kauf_vorpruefen`).
	var sicht: InvestitionenLesesicht = null
	if _register != null:
		sicht = _register.sicht(&"investitionen") as InvestitionenLesesicht
	if sicht == null or _vorpruefungen >= VORPRUEFEN_MAX:
		return false
	_vorpruefungen += 1
	_melden(AUFRUF_KAUF_VORPRUEFEN, [k.art])
	if sicht.kauf_vorpruefen(k.besitzer, k) != InvestitionenLesesicht.GRUND_OK:
		return false
	if _port == null:
		return false
	_melden(AUFRUF_KOMMANDO_PRUEFEN, [k.art])
	var e: PruefErgebnis = _port.kommando_pruefen(k)
	return e != null and e.angenommen


func _melden(name: StringName, argumente: Array) -> void:
	if beobachter.is_valid():
		beobachter.call(name, argumente)


# Heimathafen des Besitzers (Regeldaten); liegt er in der Heimatregion des Spielers, der Ersatzhafen.
func _heimathafen(lage: KiLage) -> int:
	var h: int = _regeldaten.heimathaefen().get(lage.besitzer, 0)
	if h >= 1 and lage.heimatregion_spieler != 0 and _regeldaten.heimathafen_ersatz() >= 1 \
			and _welt.feld(WeltLeser.ART_HAFEN, h, &"region_id") == lage.heimatregion_spieler:
		return _regeldaten.heimathafen_ersatz()
	return h
