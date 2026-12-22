## Regeldaten des Zeitraffers (Klasse B) mit Ladeprüfung, Laufdauer F1 und `zeitraffer_us` F6
## (GDD `zeitraffer-rueckkehr-logbuch.md`, Formulas F1, F4, F6, F7, F8; Zeitraffer-Story 001).
##
## Liest `assets/data/darstellung/zeitraffer_regeln.json` (dazu `strom_max_n`, Zeitraffer-Story 005; GDD F6 seit 2026-12-22).
## Jeder Wert muss ganzzahlig und im Bereich der GDD
## liegen, dazu `lauf_min_ms` ≤ `lauf_max_ms`, `lauf_voll_s` > 0 und `lauf_min_s` > `besuch_pause_s`.
## `besuch_pause_s` gehört dem Kern und wird beim Laden übergeben; die Darstellung liest fremde
## Regeldateien nie selbst. Alle Rechnungen sind ganzzahlig über [method Festkomma.rund_div].
class_name ZeitrafferRegeln
extends RefCounted

## Breite des Logstreifens in dp (F3/F8, Konstante, nicht Regeldaten).
const STREIFEN_B: int = 56
## Ausblenddauer des Streifens in ms (F8, Konstante).
const STREIFEN_AUS_MS: int = 150
## Höchstzahl der Zeitstriche (F3, Konstante).
const STRICHE_MAX: int = 28

## Zulässiger Bereich je Regeldatenwert laut GDD Tuning Knobs: Name zu [min, max].
const BEREICHE: Dictionary = {
	"lauf_min_s": [900, 7200],
	"lauf_min_ms": [1000, 3000],
	"lauf_max_ms": [3000, 5000],
	"lauf_voll_s": [3600, 172800],
	"punkt_abstand_dp": [3, 8],
	"logbuch_alter_s": [86400, 2592000],
	"logbuch_zeilen_max": [32, 512],
	"blatt_hoehe_max": [35, 60],
	"warte_hinweis_ms": [0, 2000],
	"strom_max_n": [64, 4096],
}

## Mindestabwesenheit in s, ab der ein Lauf stattfindet (F1).
var lauf_min_s: int = 0
## Kürzeste Laufdauer in ms (F1).
var lauf_min_ms: int = 0
## Längste Laufdauer in ms (F1).
var lauf_max_ms: int = 0
## Abwesenheit in s, ab der die Laufdauer `lauf_max_ms` erreicht (F1).
var lauf_voll_s: int = 0
## Mindestabstand zweier Punkte auf dem Streifen in dp (F4).
var punkt_abstand_dp: int = 0
## Höchstalter einer Logbuch-Zeile in s (F7).
var logbuch_alter_s: int = 0
## Höchstzahl der Logbuch-Zeilen (F7).
var logbuch_zeilen_max: int = 0
## Höchste Höhe des Rückkehr-Halbblatts in Prozent der Bildhöhe (F8).
var blatt_hoehe_max: int = 0
## Wartezeit in ms bis zum Hinweis „Netz holt auf …“ (F2).
var warte_hinweis_ms: int = 0
## GDD F6 (`strom_max_n`, vom Nutzer freigegeben am 2026-12-22; Zeitraffer-Story 005): Höchstzahl der Einträge, die der Abnehmer je Bild
## mit [method EreignisstromPort.entnehmen] holt. Startwert 512: Bei rund 2,6 Tagen Abwesenheit (F5, ab da bremst
## der Kern selbst) und `ereignisse_pro_tag` 26 000 (Simulationskern, Platzhalter) fallen 224 640 · 26 000 / 86 400
## ≈ 67 600 Einträge auf `lauf_ms` = 5 000 ms, also ≈ 446 je Bild bei 33 ms (30 fps) und ≈ 225 bei 16,7 ms.
## Bereich 64 bis 4 096 wie GDD F6 (4 096 · 48 B = 192 KiB Kopie je Bild).
var strom_max_n: int = 0


## Liest [param roh] und prüft es gegen [param besuch_pause_s] (Klasse-B-Wert des Kerns, Sekunden).
## `null` bei ungültigem JSON, fehlendem, nicht ganzzahligem oder außerhalb des Bereichs liegendem Wert,
## `lauf_min_ms` > `lauf_max_ms`, `lauf_voll_s` ≤ 0 oder `lauf_min_s` ≤ `besuch_pause_s`. Kein Ersatzwert.
static func aus_text(roh: String, besuch_pause_s: int) -> ZeitrafferRegeln:
	var daten: Variant = JSON.parse_string(roh)
	if not (daten is Dictionary):
		return null
	var d: Dictionary = daten
	var werte: Dictionary = {}
	for name: String in BEREICHE:
		var wert: Variant = d.get(name)
		if not (wert is float or wert is int):
			return null
		if wert is float and not is_equal_approx(wert, roundf(wert)):
			return null
		var ganz: int = int(wert)
		var bereich: Array = BEREICHE[name]
		if ganz < int(bereich[0]) or ganz > int(bereich[1]):
			return null
		werte[name] = ganz
	if werte["lauf_min_ms"] > werte["lauf_max_ms"] or werte["lauf_voll_s"] <= 0:
		return null
	if werte["lauf_min_s"] <= besuch_pause_s:
		return null
	var r: ZeitrafferRegeln = ZeitrafferRegeln.new()
	for name: String in werte:
		r.set(name, werte[name])
	return r


## Gibt an, ob eine Abwesenheit von [param abw_s] Sekunden einen Lauf auslöst (F1: `abw_s` ≥ `lauf_min_s`).
func hat_lauf(abw_s: int) -> bool:
	return abw_s >= lauf_min_s


## Laufdauer in ms nach F1 für [param abw_s] Sekunden Abwesenheit; 0, wenn es keinen Lauf gibt.
## `lauf_ms = lauf_min_ms + rund_div((lauf_max_ms − lauf_min_ms) · min(abw_s, lauf_voll_s), lauf_voll_s)`.
func lauf_ms(abw_s: int, fehler: Fehlerzaehler) -> int:
	if not hat_lauf(abw_s):
		return 0
	var anteil_s: int = mini(abw_s, lauf_voll_s)
	return lauf_min_ms + Festkomma.rund_div((lauf_max_ms - lauf_min_ms) * anteil_s, lauf_voll_s, fehler)


## Abspieldauer an den Kern nach F6: `lauf_ms · 1000` in µs; 0 bedeutet Überspringen ([param getippt]
## oder kein Lauf).
func zeitraffer_us(abw_s: int, getippt: bool, fehler: Fehlerzaehler) -> int:
	if getippt:
		return 0
	return lauf_ms(abw_s, fehler) * 1000
