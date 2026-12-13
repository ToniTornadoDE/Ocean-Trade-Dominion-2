## Regeldaten Klasse A des Liniennetzes und ihre Prüfung (Liniennetz Story 001, GDD Formulas
## „Regeldaten (Klasse A)“, AC-78, ADR-0004 Abschnitt 2 und 5, TR-liniennetz-010).
##
## Das Objekt hält `takt_stufen_s`, `haefen_je_linie_max`, `linien_max`, `abstaende_fenster` und
## `lage_schwelle_pm` als Ganzzahlen. Es ist nach dem Bau unveränderlich (nur lesende Zugriffe).
## `pruefen` und `aus_abschnitt` sind reine Funktionen: Ein Wert außerhalb seines Bereichs ist ein
## Fehler mit dem Namen des Werts und liefert keine Regeldaten, einen stillen Rückfall gibt es
## nicht. Der Index in `takt_stufen_s` ist der gespeicherte Stufen-Index (Story 002 löst ihn auf).
## Die Grenzen unten sind Prüfgrenzen, keine Spielwerte.
class_name LiniennetzRegeldaten
extends RefCounted

## Schlüssel des Abschnitts in den Regeldaten.
const ABSCHNITT: StringName = &"liniennetz"

## Sekunden in 24 h: Jede Taktstufe muss diese Zahl ohne Rest teilen.
const SEKUNDEN_24H: int = 86400
## Bereich von `abstaende_fenster` (N).
const FENSTER_MIN: int = 4
const FENSTER_MAX: int = 8
## Bereich von `haefen_je_linie_max`.
const HAEFEN_MIN: int = 2
const HAEFEN_MAX: int = 5
## Bereich von `linien_max`.
const LINIEN_MIN: int = 6
const LINIEN_MAX: int = 20
## Untergrenze der Schwelle ist `max(SCHWELLE_MIN, ceil(SCHWELLE_ZAEHLER / N))`.
const SCHWELLE_MIN: int = 200
const SCHWELLE_ZAEHLER: int = 1000
## Obergrenze von `lage_schwelle_pm`.
const SCHWELLE_MAX: int = 400

## Namen der skalaren Werte in der Reihenfolge, in der sie gelesen und gemeldet werden.
const SKALARE: Array[StringName] = [
	&"haefen_je_linie_max", &"linien_max", &"abstaende_fenster", &"lage_schwelle_pm",
]
## Name der Liste der Taktstufen.
const STUFEN: StringName = &"takt_stufen_s"

var _takt_stufen_s: Array[int] = []
var _haefen_je_linie_max: int = 0
var _linien_max: int = 0
var _abstaende_fenster: int = 0
var _lage_schwelle_pm: int = 0


## Ergebnis einer Prüfung: `fehler` nennen die Namen der verletzten Werte in fester Reihenfolge
## (`takt_stufen_s`, dann `SKALARE`). `regeldaten` ist `null`, sobald es einen Fehler gibt.
class Pruefung extends RefCounted:
	## Namen der verletzten Werte; leer heißt gültig.
	var fehler: Array[StringName] = []
	## Die geprüften Regeldaten; `null` bei einem Fehler.
	var regeldaten: LiniennetzRegeldaten = null

	## Wahr, wenn kein Fehler vorliegt.
	func ok() -> bool:
		return fehler.is_empty()


## Taktstufen in Sekunden (Kopie). Der Index ist der gespeicherte Stufen-Index.
func takt_stufen_s() -> Array[int]:
	return _takt_stufen_s.duplicate()


## Höchstzahl der Häfen je Linie.
func haefen_je_linie_max() -> int:
	return _haefen_je_linie_max


## Höchstzahl der Linien je Besitzer.
func linien_max() -> int:
	return _linien_max


## Länge N des Abstandsfensters je Richtung.
func abstaende_fenster() -> int:
	return _abstaende_fenster


## Schwelle der Lage in Promille.
func lage_schwelle_pm() -> int:
	return _lage_schwelle_pm


## Untergrenze der Schwelle für das Fenster `n`: `max(200, ceil(1000 / n))`, die Aufrundung als
## `(1000 + n - 1) / n` in Ganzzahlen. Für `n < 1` gilt nur `SCHWELLE_MIN`.
static func schwelle_untergrenze(n: int) -> int:
	if n < 1:
		return SCHWELLE_MIN
	@warning_ignore("integer_division")
	var aufgerundet: int = (SCHWELLE_ZAEHLER + n - 1) / n
	return maxi(SCHWELLE_MIN, aufgerundet)


## Prüft die fünf Werte und liefert die Verstöße. Ist `abstaende_fenster` selbst ungültig, prüft
## die Schwelle nur gegen `SCHWELLE_MIN` und `SCHWELLE_MAX`.
static func pruefen(takt_stufen: Array[int], haefen_max: int, linien: int, fenster: int,
		schwelle_pm: int) -> Pruefung:
	var p: Pruefung = Pruefung.new()
	if takt_stufen.is_empty():
		p.fehler.append(STUFEN)
	for stufe: int in takt_stufen:
		if stufe < 1 or SEKUNDEN_24H % stufe != 0:
			p.fehler.append(STUFEN)
			break
	if haefen_max < HAEFEN_MIN or haefen_max > HAEFEN_MAX:
		p.fehler.append(&"haefen_je_linie_max")
	if linien < LINIEN_MIN or linien > LINIEN_MAX:
		p.fehler.append(&"linien_max")
	var fenster_ok: bool = fenster >= FENSTER_MIN and fenster <= FENSTER_MAX
	if not fenster_ok:
		p.fehler.append(&"abstaende_fenster")
	var untergrenze: int = schwelle_untergrenze(fenster if fenster_ok else 0)
	if schwelle_pm < untergrenze or schwelle_pm > SCHWELLE_MAX:
		p.fehler.append(&"lage_schwelle_pm")
	if p.fehler.is_empty():
		var r: LiniennetzRegeldaten = LiniennetzRegeldaten.new()
		r._takt_stufen_s = takt_stufen.duplicate()
		r._haefen_je_linie_max = haefen_max
		r._linien_max = linien
		r._abstaende_fenster = fenster
		r._lage_schwelle_pm = schwelle_pm
		p.regeldaten = r
	return p


## Liest den Abschnitt `liniennetz` (Zahlen als Text, ADR-0004 Abschnitt 2) und prüft ihn.
## `takt_stufen_s` ist eine Liste von Texten. Ein fehlender oder nicht ganzzahliger Wert ist ein
## Fehler mit dem Namen des Werts; Folgefehler aus fehlenden Werten werden nicht gemeldet.
static func aus_abschnitt(abschnitt: Dictionary) -> Pruefung:
	var lesefehler: Array[StringName] = []
	var stufen: Array[int] = []
	var roh: Variant = abschnitt.get(String(STUFEN))
	if roh is Array:
		var liste: Array = roh
		for eintrag: Variant in liste:
			var g: GanzzahlErgebnis = Ganzzahl.lesen(eintrag)
			if g.ok:
				stufen.append(g.wert)
			elif not lesefehler.has(STUFEN):
				lesefehler.append(STUFEN)
	else:
		lesefehler.append(STUFEN)
	var werte: Dictionary[StringName, int] = {}
	for name: StringName in SKALARE:
		var g: GanzzahlErgebnis = Ganzzahl.lesen(abschnitt.get(String(name)))
		if g.ok:
			werte[name] = g.wert
		else:
			lesefehler.append(name)
	if not lesefehler.is_empty():
		var p: Pruefung = Pruefung.new()
		p.fehler = lesefehler
		return p
	return pruefen(stufen, werte[&"haefen_je_linie_max"], werte[&"linien_max"],
			werte[&"abstaende_fenster"], werte[&"lage_schwelle_pm"])
