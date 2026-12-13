## Regeldaten des Abschnitts `schiffe` und ihre Prüfung (Schiffe und Reisen Story 001, ADR-0004,
## TR-schiffe-011). Das Objekt hält sechs Ganzzahlen und ist nach dem Bau unveränderlich (kein
## Setter). `pruefen` und `aus_abschnitt` sind reine Funktionen: Ein Wert außerhalb seines
## Bereichs ist ein Fehler und liefert keine Regeldaten. Die Bereiche sind Prüfgrenzen, keine
## Spielwerte; die Spielwerte stehen in der Regeldatei.
class_name SchiffeRegeldaten
extends RefCounted

## Schlüssel des Abschnitts in den Regeldaten.
const ABSCHNITT: StringName = &"schiffe"

## Bereich von `zeit_faktor_pm` (Promille).
const ZEIT_FAKTOR_MIN: int = 200
const ZEIT_FAKTOR_MAX: int = 1000
## Bereich von `grund_s` in Sekunden.
const GRUND_MIN: int = 600
const GRUND_MAX: int = 3600
## Bereich von `je_teu_s` in Sekunden je TEU.
const JE_TEU_MIN: int = 2
const JE_TEU_MAX: int = 20
## Bereich von `fuell_plan_pm` (Promille).
const FUELL_PLAN_MIN: int = 300
const FUELL_PLAN_MAX: int = 1000
## Bereich von `flotte_max` (Schiffe je Besitzer).
const FLOTTE_MAX_MIN: int = 1
const FLOTTE_MAX_MAX: int = 267
## Bereich von `anteil_schiffe_pm` (Promille).
const ANTEIL_MIN: int = 500
const ANTEIL_MAX: int = 900

## Namen der Werte in Prüfreihenfolge.
const NAMEN: Array[StringName] = [&"zeit_faktor_pm", &"grund_s", &"je_teu_s",
		&"fuell_plan_pm", &"flotte_max", &"anteil_schiffe_pm"]
const _MIN: Array[int] = [ZEIT_FAKTOR_MIN, GRUND_MIN, JE_TEU_MIN, FUELL_PLAN_MIN, FLOTTE_MAX_MIN, ANTEIL_MIN]
const _MAX: Array[int] = [ZEIT_FAKTOR_MAX, GRUND_MAX, JE_TEU_MAX, FUELL_PLAN_MAX, FLOTTE_MAX_MAX, ANTEIL_MAX]

## Faktor der Reisedauer in Promille.
var zeit_faktor_pm: int:
	get:
		return _werte[0]
## Liegezeit ohne Ladung in Sekunden.
var grund_s: int:
	get:
		return _werte[1]
## Zusatz der Liegezeit je TEU in Sekunden.
var je_teu_s: int:
	get:
		return _werte[2]
## Angenommene Füllung für die Planung in Promille.
var fuell_plan_pm: int:
	get:
		return _werte[3]
## Höchstzahl Schiffe je Besitzer.
var flotte_max: int:
	get:
		return _werte[4]
## Anteil der Schiffe am Ereignisbudget in Promille.
var anteil_schiffe_pm: int:
	get:
		return _werte[5]

var _werte: Array[int] = [0, 0, 0, 0, 0, 0]


## Ergebnis einer Prüfung: `fehler` nennt die Namen verletzter Werte in der Reihenfolge von
## `NAMEN`. `regeldaten` ist `null`, sobald es einen Fehler gibt.
class Pruefung extends RefCounted:
	## Namen der verletzten Werte; leer heißt gültig.
	var fehler: Array[StringName] = []
	## Die geprüften Regeldaten; `null` bei einem Fehler.
	var regeldaten: SchiffeRegeldaten = null

	## Wahr, wenn kein Fehler vorliegt.
	func ok() -> bool:
		return fehler.is_empty()


## Prüft sechs Ganzzahlen gegen ihre Bereiche.
static func pruefen(zeit_faktor: int, grund: int, je_teu: int, fuell_plan: int,
		flotte: int, anteil: int) -> Pruefung:
	var werte: Array[int] = [zeit_faktor, grund, je_teu, fuell_plan, flotte, anteil]
	var p: Pruefung = Pruefung.new()
	for i: int in NAMEN.size():
		if werte[i] < _MIN[i] or werte[i] > _MAX[i]:
			p.fehler.append(NAMEN[i])
	if p.fehler.is_empty():
		var r: SchiffeRegeldaten = SchiffeRegeldaten.new()
		r._werte = werte
		p.regeldaten = r
	return p


## Liest den Abschnitt `schiffe` (Zahlen als Strings, ADR-0004 Abschnitt 2) und prüft ihn.
## Ein fehlender oder nicht ganzzahliger Wert ist ein Fehler mit dem Namen des Werts; die
## übrigen Werte werden weiter geprüft, damit alle Verstöße gemeldet werden.
static func aus_abschnitt(abschnitt: Dictionary) -> Pruefung:
	var werte: Array[int] = []
	var lesefehler: Array[StringName] = []
	for name: StringName in NAMEN:
		var g: GanzzahlErgebnis = Ganzzahl.lesen(abschnitt.get(String(name)))
		if g.ok:
			werte.append(g.wert)
		else:
			werte.append(_MIN[werte.size()])
			lesefehler.append(name)
	var p: Pruefung = pruefen(werte[0], werte[1], werte[2], werte[3], werte[4], werte[5])
	if lesefehler.is_empty():
		return p
	var fehler: Array[StringName] = []
	for name: StringName in NAMEN:
		if lesefehler.has(name) or p.fehler.has(name):
			fehler.append(name)
	p.fehler = fehler
	p.regeldaten = null
	return p
