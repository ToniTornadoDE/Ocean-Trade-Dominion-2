## Regeldaten des Abschnitts `wirtschaft` und ihre Prüfung (Wirtschaft und Abrechnung Story 001,
## ADR-0004, TR-wirtschaft-002). Das Objekt hält neun Ganzzahlen und ist nach dem Bau
## unveränderlich (kein Setter). `pruefen` und `aus_abschnitt` sind reine Funktionen: Ein Wert
## außerhalb seines Bereichs ist ein Fehler und liefert keine Regeldaten. Die Bereiche sind
## Prüfgrenzen, keine Spielwerte; die Spielwerte stehen in der Regeldatei.
## `kaufpreis` und `betriebskosten_tag` prüft der Lader der Weltdaten, nicht diese Klasse.
class_name WirtschaftRegeldaten
extends RefCounted

## Schlüssel des Abschnitts in den Regeldaten.
const ABSCHNITT: StringName = &"wirtschaft"

## Feste Skala der Geldwerte (Rohzahl je Geldeinheit); `skala_geld` muss genau so lauten.
const SKALA_GELD_FEST: int = 100
## Bereich von `erloes_grund` (Rohzahl).
const ERLOES_GRUND_MIN: int = 0
const ERLOES_GRUND_MAX: int = 100_000_000
## Bereich von `erloes_je_sm` (Rohzahl).
const ERLOES_JE_SM_MIN: int = 0
const ERLOES_JE_SM_MAX: int = 1_000_000
## Bereich von `startkapital` (Rohzahl).
const STARTKAPITAL_MIN: int = 0
const STARTKAPITAL_MAX: int = 1_000_000_000_000
## Bereich von `zins_bp` (Basispunkte).
const ZINS_BP_MIN: int = 0
const ZINS_BP_MAX: int = 2000
## Bereich von `zinsdeckel_pm` (Promille).
const ZINSDECKEL_PM_MIN: int = 0
const ZINSDECKEL_PM_MAX: int = 1000
## Bereich von `tilgung_pm` (Promille).
const TILGUNG_PM_MIN: int = 0
const TILGUNG_PM_MAX: int = 1000
## Bereich von `rahmen_pm` (Promille); höchstens 800 verhindert die Kreditschleife.
const RAHMEN_PM_MIN: int = 0
const RAHMEN_PM_MAX: int = 800
## Bereich von `perioden_max`; begrenzt den Zustand auf 600 Zeilen je Konto.
const PERIODEN_MAX_MIN: int = 2
const PERIODEN_MAX_MAX: int = 100
## Obergrenze der Summe `erloes_grund + erloes_je_sm * ERLOES_SM_FAKTOR`.
const ERLOES_SUMME_MAX: int = 1_000_000_000
## Größte Strecke in sm, mit der die Summengrenze gerechnet wird.
const ERLOES_SM_FAKTOR: int = 1000

## Namen der Werte in Prüfreihenfolge.
const NAMEN: Array[StringName] = [&"skala_geld", &"erloes_grund", &"erloes_je_sm",
		&"startkapital", &"zins_bp", &"zinsdeckel_pm", &"tilgung_pm", &"rahmen_pm",
		&"perioden_max"]
const _MIN: Array[int] = [SKALA_GELD_FEST, ERLOES_GRUND_MIN, ERLOES_JE_SM_MIN, STARTKAPITAL_MIN,
		ZINS_BP_MIN, ZINSDECKEL_PM_MIN, TILGUNG_PM_MIN, RAHMEN_PM_MIN, PERIODEN_MAX_MIN]
const _MAX: Array[int] = [SKALA_GELD_FEST, ERLOES_GRUND_MAX, ERLOES_JE_SM_MAX, STARTKAPITAL_MAX,
		ZINS_BP_MAX, ZINSDECKEL_PM_MAX, TILGUNG_PM_MAX, RAHMEN_PM_MAX, PERIODEN_MAX_MAX]

## Skala der Geldwerte; immer `SKALA_GELD_FEST`.
var skala_geld: int:
	get:
		return _werte[0]
## Erlös je TEU ohne Strecke (Rohzahl).
var erloes_grund: int:
	get:
		return _werte[1]
## Erlös je TEU und sm (Rohzahl).
var erloes_je_sm: int:
	get:
		return _werte[2]
## Geld zu Beginn (Rohzahl).
var startkapital: int:
	get:
		return _werte[3]
## Zins je Periode in Basispunkten.
var zins_bp: int:
	get:
		return _werte[4]
## Deckel der Zinsen in Promille des Periodenerlöses.
var zinsdeckel_pm: int:
	get:
		return _werte[5]
## Tilgung in Promille des positiven Saldos.
var tilgung_pm: int:
	get:
		return _werte[6]
## Kreditrahmen in Promille des Flottenwerts.
var rahmen_pm: int:
	get:
		return _werte[7]
## Anzahl der Perioden, die das Hauptbuch hält.
var perioden_max: int:
	get:
		return _werte[8]

var _werte: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0, 0]


## Ergebnis einer Prüfung: `fehler` nennt die Namen verletzter Werte in der Reihenfolge von
## `NAMEN`. `regeldaten` ist `null`, sobald es einen Fehler gibt.
class Pruefung extends RefCounted:
	## Namen der verletzten Werte; leer heißt gültig.
	var fehler: Array[StringName] = []
	## Die geprüften Regeldaten; `null` bei einem Fehler.
	var regeldaten: WirtschaftRegeldaten = null

	## Wahr, wenn kein Fehler vorliegt.
	func ok() -> bool:
		return fehler.is_empty()


## Prüft neun Ganzzahlen gegen ihre Bereiche und die Summe der Erlösgrenze. Verletzt die Summe
## die Grenze, obwohl beide Werte einzeln im Bereich liegen, nennt der Fehler beide Namen.
static func pruefen(skala: int, grund: int, je_sm: int, start: int, zins: int,
		deckel: int, tilgung: int, rahmen: int, perioden: int) -> Pruefung:
	var werte: Array[int] = [skala, grund, je_sm, start, zins, deckel, tilgung, rahmen, perioden]
	var p: Pruefung = Pruefung.new()
	var verletzt: Array[bool] = []
	for i: int in NAMEN.size():
		verletzt.append(werte[i] < _MIN[i] or werte[i] > _MAX[i])
	if not verletzt[1] and not verletzt[2] \
			and grund + je_sm * ERLOES_SM_FAKTOR > ERLOES_SUMME_MAX:
		verletzt[1] = true
		verletzt[2] = true
	for i: int in NAMEN.size():
		if verletzt[i]:
			p.fehler.append(NAMEN[i])
	if p.fehler.is_empty():
		var r: WirtschaftRegeldaten = WirtschaftRegeldaten.new()
		r._werte = werte
		p.regeldaten = r
	return p


## Liest den Abschnitt `wirtschaft` (Zahlen als Strings, ADR-0004 Abschnitt 2) und prüft ihn.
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
	var p: Pruefung = pruefen(werte[0], werte[1], werte[2], werte[3], werte[4], werte[5],
			werte[6], werte[7], werte[8])
	if lesefehler.is_empty():
		return p
	var fehler: Array[StringName] = []
	for name: StringName in NAMEN:
		if lesefehler.has(name) or p.fehler.has(name):
			fehler.append(name)
	p.fehler = fehler
	p.regeldaten = null
	return p
