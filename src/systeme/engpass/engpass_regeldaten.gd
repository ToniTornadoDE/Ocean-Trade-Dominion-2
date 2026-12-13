## Regeldaten des Abschnitts `engpass` und ihre Prüfung (Engpass Story 001, ADR-0004 Abschnitt 5,
## TR-engpass-009). Das Objekt hält `stau_dauer_s`, `umstieg_grenze_teu` und `kurz_teu` als
## Ganzzahlen und ist nach dem Bau unveränderlich (kein Setter). `pruefen` und `aus_abschnitt`
## sind reine Funktionen: Ein Wert außerhalb seines Bereichs ist ein Fehler und liefert keine
## Regeldaten, einen Rückfall auf alte Regeldaten gibt es nicht. Eine Warnung lehnt nicht ab.
## Bezugsgrößen aus anderen Abschnitten (Schiffe und Reisen, Weltdaten) kommen als Parameter.
class_name EngpassRegeldaten
extends RefCounted

## Schlüssel des Abschnitts in den Regeldaten.
const ABSCHNITT: StringName = &"engpass"
## Höchstzahl gleichzeitiger Engpässe (Art Bible Abschnitt 2); kein Regeldatenwert.
const ENGPASS_MAX: int = 3

## Bereich von `stau_dauer_s` in Sekunden (GDD Formulas).
const STAU_DAUER_MIN: int = 7200
const STAU_DAUER_MAX: int = 86400
## Bereich von `umstieg_grenze_teu` in TEU.
const UMSTIEG_GRENZE_MIN: int = 240
const UMSTIEG_GRENZE_MAX: int = 6000
## Faktor der Ladeprüfung `umstieg_grenze_teu >= 2 * kapazitaet_max`.
const UMSTIEG_KAPAZITAET_FAKTOR: int = 2
## Bereich von `kurz_teu` in TEU.
const KURZ_TEU_MIN: int = 1
const KURZ_TEU_MAX: int = 300
## Zwei Schiffe liegen nacheinander am Kai; Faktor der Warnung für `stau_dauer_s`.
const STAU_SCHIFFE: int = 2

## Dauer eines ununterbrochenen Staus in Sekunden, ab der er Kai-Engpass ist.
var stau_dauer_s: int:
	get:
		return _stau_dauer_s
## Wartende Ladung in TEU, ab der die Umsteige-Bremse greift.
var umstieg_grenze_teu: int:
	get:
		return _umstieg_grenze_teu
## Höchstlademenge in TEU bei `kurz_laden`.
var kurz_teu: int:
	get:
		return _kurz_teu

var _stau_dauer_s: int = 0
var _umstieg_grenze_teu: int = 0
var _kurz_teu: int = 0


## Ergebnis einer Prüfung: `fehler` lehnen ab, `warnungen` nicht. Beide Listen nennen den Namen
## des Werts, in der Reihenfolge `stau_dauer_s`, `umstieg_grenze_teu`, `kurz_teu`. `regeldaten`
## ist `null`, sobald es einen Fehler gibt.
class Pruefung extends RefCounted:
	var fehler: Array[StringName] = []
	var warnungen: Array[StringName] = []
	var regeldaten: EngpassRegeldaten = null

	## Wahr, wenn kein Fehler vorliegt.
	func ok() -> bool:
		return fehler.is_empty()


## Prüft drei Ganzzahlen. `grund_s` und `je_teu_s` stammen aus Schiffe und Reisen,
## `kapazitaet_max` und `kapazitaet_min` aus den Weltdaten.
static func pruefen(stau_dauer: int, umstieg_grenze: int, kurz: int,
		grund_s: int, je_teu_s: int, kapazitaet_max: int, kapazitaet_min: int) -> Pruefung:
	var p: Pruefung = Pruefung.new()
	if stau_dauer < STAU_DAUER_MIN or stau_dauer > STAU_DAUER_MAX:
		p.fehler.append(&"stau_dauer_s")
	elif stau_dauer < STAU_SCHIFFE * (grund_s + je_teu_s * STAU_SCHIFFE * kapazitaet_max):
		p.warnungen.append(&"stau_dauer_s")
	if umstieg_grenze < UMSTIEG_GRENZE_MIN or umstieg_grenze > UMSTIEG_GRENZE_MAX \
			or umstieg_grenze < UMSTIEG_KAPAZITAET_FAKTOR * kapazitaet_max:
		p.fehler.append(&"umstieg_grenze_teu")
	if kurz < KURZ_TEU_MIN or kurz > KURZ_TEU_MAX:
		p.fehler.append(&"kurz_teu")
	elif kurz >= kapazitaet_min:
		p.warnungen.append(&"kurz_teu")
	if p.fehler.is_empty():
		var r: EngpassRegeldaten = EngpassRegeldaten.new()
		r._stau_dauer_s = stau_dauer
		r._umstieg_grenze_teu = umstieg_grenze
		r._kurz_teu = kurz
		p.regeldaten = r
	return p


## Liest den Abschnitt `engpass` (Zahlen als Strings, ADR-0004 Abschnitt 2) und prüft ihn.
## Ein fehlender oder nicht ganzzahliger Wert ist ein Fehler mit dem Namen des Werts; die
## übrigen Werte werden weiter geprüft, damit alle Verstöße gemeldet werden.
static func aus_abschnitt(abschnitt: Dictionary, grund_s: int, je_teu_s: int,
		kapazitaet_max: int, kapazitaet_min: int) -> Pruefung:
	var namen: Array[StringName] = [&"stau_dauer_s", &"umstieg_grenze_teu", &"kurz_teu"]
	var werte: Array[int] = []
	var lesefehler: Array[StringName] = []
	for name: StringName in namen:
		var g: GanzzahlErgebnis = Ganzzahl.lesen(abschnitt.get(String(name)))
		if g.ok:
			werte.append(g.wert)
		else:
			werte.append(0)
			lesefehler.append(name)
	var p: Pruefung = pruefen(werte[0], werte[1], werte[2], grund_s, je_teu_s, kapazitaet_max, kapazitaet_min)
	if lesefehler.is_empty():
		return p
	# Nicht gelesene Werte ersetzen ihren Bereichsfehler und ihre Warnung durch den Lesefehler.
	var fehler: Array[StringName] = []
	var warnungen: Array[StringName] = []
	for name: StringName in namen:
		if lesefehler.has(name) or p.fehler.has(name):
			fehler.append(name)
		elif p.warnungen.has(name):
			warnungen.append(name)
	p.fehler = fehler
	p.warnungen = warnungen
	p.regeldaten = null
	return p
