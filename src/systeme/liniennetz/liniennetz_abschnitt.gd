## Zustandsabschnitt des Liniennetzes: schreiben und lesen (Liniennetz Story 004, ADR-0002,
## ADR-0005 §2, TR-liniennetz-002, GDD „Vertrag mit dem Simulationskern“).
##
## Der Abschnitt liegt unter dem Schlüssel `liniennetz`, Version 1. Die Klasse hält den
## Zustand ([LiniennetzZustand]) und liefert die vier Teile, die Story 005 in die Modulhülle
## ([Fachsystem]) hängt: `schluessel`, `version`, `abschnitt_schreiben`, `abschnitt_lesen`.
## Sie kodiert keine Kommandoart und nichts Abgeleitetes (Caches, Lage).
## Gespeichert wird der Stufen-Index, nie die Sekunden; wartende Abfahrten bleiben bei geänderten
## `takt_stufen_s` unangetastet.
class_name LiniennetzAbschnitt
extends RefCounted

## Zustandsschlüssel des Abschnitts.
const SCHLUESSEL: StringName = &"liniennetz"
## Aktuelle Version des Abschnitts.
const VERSION: int = 1
## Art der Häfen in [method WeltLeser.hat_kennung].
const ART_HAFEN: StringName = WeltLeser.ART_HAFEN
## Kleinste Zahl Häfen einer Linie (Regel 2).
const HAEFEN_MIN: int = 2

var _zustand: LiniennetzZustand = LiniennetzZustand.new()
var _regeldaten: LiniennetzRegeldaten
var _welt: WeltLeser


## [param regeldaten] liefern Stufenzahl und Fensterlänge, [param welt] die Prüfung der Häfen.
## Beide sind unveränderliche Lesesichten und werden nur gelesen.
func _init(regeldaten: LiniennetzRegeldaten, welt: WeltLeser) -> void:
	_regeldaten = regeldaten
	_welt = welt


## Zustandsschlüssel des Abschnitts: `liniennetz`.
func schluessel() -> StringName:
	return SCHLUESSEL


## Version des Abschnitts: 1.
func version() -> int:
	return VERSION


## Der Zustand, den dieser Abschnitt schreibt und liest.
func zustand() -> LiniennetzZustand:
	return _zustand


## Schreibt den Abschnitt in fester Feldreihenfolge, die Linien aufsteigend nach `quelle`
## (nie nach Einfügereihenfolge). Reihenfolge (GDD Core Rule 1):
## 1. Ganzzahl: Zahl der Linien.
## 2. Je Linie: `quelle`, `besitzer`, `haefen` (Liste), `takt_stufe`, `takt_seit`, `status`,
##    Richtung `HIN`, dann `ZURUECK`, je Richtung `letzte_abfahrt`, `letzte_gefahren`,
##    `abstaende` (Liste), zuletzt `zaehler_abfahrt`.
func abschnitt_schreiben(schreiber: AbschnittSchreiber) -> void:
	var linien: Array[Linie] = _zustand.linien()
	schreiber.ganzzahl(linien.size())
	for linie: Linie in linien:
		schreiber.ganzzahl(linie.quelle)
		schreiber.ganzzahl(linie.besitzer)
		schreiber.liste(linie.haefen)
		schreiber.ganzzahl(linie.takt_stufe)
		schreiber.ganzzahl(linie.takt_seit)
		schreiber.ganzzahl(linie.status)
		_richtung_schreiben(schreiber, linie.hin)
		_richtung_schreiben(schreiber, linie.zurueck)
		schreiber.ganzzahl(linie.zaehler_abfahrt)


## Liest den Abschnitt auf einer Kopie; der eigene Zustand ändert sich nur bei Erfolg.
## Scheitert (false): Version unbekannt, Form falsch, Stufen-Index außerhalb von `takt_stufen_s`,
## der Zähler `abfahrt` liegt außerhalb 0 bis 2^32, ein Hafen fehlt in den Weltdaten
## (`hat_kennung`), `quelle` nicht aufsteigend. Ein längeres
## Fenster `abstaende` als `abstaende_fenster` verliert die ältesten Werte.
func abschnitt_lesen(leser: AbschnittLeser, version_: int) -> bool:
	if version_ != VERSION:
		return false
	var neu: LiniennetzZustand = LiniennetzZustand.new()
	var anzahl: int = leser.ganzzahl()
	if anzahl < 0:
		return false
	var vorige: int = -1
	for i: int in anzahl:
		var linie: Linie = _linie_lesen(leser)
		if linie == null or (i > 0 and linie.quelle <= vorige):
			return false
		vorige = linie.quelle
		neu.setzen(linie)
	if not leser.ok() or not leser.am_ende():
		return false
	_zustand = neu
	return true


func _richtung_schreiben(schreiber: AbschnittSchreiber, r: RichtungZustand) -> void:
	schreiber.ganzzahl(r.letzte_abfahrt)
	schreiber.ganzzahl(r.letzte_gefahren)
	schreiber.liste(r.abstaende)


# Liest eine Linie und prüft sie gegen Regeldaten und Weltdaten; null bei Scheitern.
func _linie_lesen(leser: AbschnittLeser) -> Linie:
	var quelle: int = leser.ganzzahl()
	var besitzer: int = leser.ganzzahl()
	var roh_haefen: Array = leser.liste()
	var stufe: int = leser.ganzzahl()
	var takt_seit: int = leser.ganzzahl()
	var status: int = leser.ganzzahl()
	var hin: RichtungZustand = _richtung_lesen(leser)
	var zurueck: RichtungZustand = _richtung_lesen(leser)
	var zaehler: int = leser.ganzzahl()
	if not leser.ok() or hin == null or zurueck == null:
		return null
	if zaehler < 0 or zaehler > AbfahrtKennung.ZAEHLER_ERSCHOEPFT:
		return null
	if stufe < 0 or stufe >= _regeldaten.takt_stufen_s().size():
		return null
	if status != Linie.Status.AKTIV and status != Linie.Status.AUFGELOEST:
		return null
	if roh_haefen.size() < HAEFEN_MIN:
		return null
	var haefen: Array[int] = []
	for wert: Variant in roh_haefen:
		if typeof(wert) != TYPE_INT or not _welt.hat_kennung(ART_HAFEN, wert as int):
			return null
		haefen.append(wert as int)
	var linie: Linie = Linie.new(quelle, besitzer, haefen, stufe)
	linie.takt_seit = takt_seit
	linie.status = status as Linie.Status
	linie.hin = hin
	linie.zurueck = zurueck
	linie.zaehler_abfahrt = zaehler
	return linie


func _richtung_lesen(leser: AbschnittLeser) -> RichtungZustand:
	var r: RichtungZustand = RichtungZustand.new()
	r.letzte_abfahrt = leser.ganzzahl()
	r.letzte_gefahren = leser.ganzzahl()
	var roh: Array = leser.liste()
	var abstaende: Array[int] = []
	for wert: Variant in roh:
		if typeof(wert) != TYPE_INT:
			return null
		abstaende.append(wert as int)
	var ueberhang: int = abstaende.size() - _regeldaten.abstaende_fenster()
	if ueberhang > 0:
		abstaende = abstaende.slice(ueberhang)
	r.abstaende = abstaende
	return r
