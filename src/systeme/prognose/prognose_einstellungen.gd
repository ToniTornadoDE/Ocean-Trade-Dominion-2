## Stellschrauben der Klasse B der Prognose (Story 002; GDD Tuning Knobs, ADR-0004 Abschnitt 1): Horizont, Messpunkte mit
## Sprachschlüsseln, die drei Stufenschwellen, die Größe der Ablage und die Zahl gleichzeitiger Abschlüsse. Der Lader prüft
## sie beim Laden (Stufen 4 und 5) und baut das Objekt aus den geltenden Werten. Unveränderlich per Konvention (Backing-Felder
## privat, nur [method aus_werten] schreibt): Die Listen kommen als Kopie heraus. Nur Rechenzeit, Speicher und Anzeige hängen daran, nie Zustand oder Prüfsumme.
class_name PrognoseEinstellungen
extends RefCounted

## Horizont eines Laufs in Sekunden (gleich `fenster_max_s`).
var horizont_s: int:
	get:
		return _horizont_s
## Messpunkte in Sekunden, streng steigend, der letzte gleich [member horizont_s] (Kopie).
var messpunkte_s: Array[int]:
	get:
		return _messpunkte_s.duplicate()
## Sprachschlüssel der Wortform „lohnt …“ je Messpunkt, gleiche Reihenfolge wie [member messpunkte_s] (Kopie).
var messpunkte_lohnt: Array[StringName]:
	get:
		return _messpunkte_lohnt.duplicate()
## Schwelle „klein“ in Promille von `|delta| / basis_m`.
var stufe_klein_pm: int:
	get:
		return _stufe_klein_pm
## Schwelle „mittel“ in Promille.
var stufe_mittel_pm: int:
	get:
		return _stufe_mittel_pm
## Schwelle „groß“ in Promille.
var stufe_gross_pm: int:
	get:
		return _stufe_gross_pm
## Höchstzahl der Einträge der Ablage.
var ablage_max: int:
	get:
		return _ablage_max
## Höchstzahl gleichzeitig laufender Abschlüsse.
var abschluesse_max: int:
	get:
		return _abschluesse_max

var _horizont_s: int = 0
var _messpunkte_s: Array[int] = []
var _messpunkte_lohnt: Array[StringName] = []
var _stufe_klein_pm: int = 0
var _stufe_mittel_pm: int = 0
var _stufe_gross_pm: int = 0
var _ablage_max: int = 0
var _abschluesse_max: int = 0


## Baut die Einstellungen aus geprüften Werten ([param werte]: Name zu Ganzzahl, dazu `messpunkte_s` und `messpunkte_lohnt`).
## Der Lader ruft das nur nach bestandener Prüfung.
static func aus_werten(werte: Dictionary) -> PrognoseEinstellungen:
	var p: PrognoseEinstellungen = PrognoseEinstellungen.new()
	p._horizont_s = werte[&"horizont_s"]
	p._messpunkte_s.assign(werte[&"messpunkte_s"] as Array)
	p._messpunkte_lohnt.assign(werte[&"messpunkte_lohnt"] as Array)
	p._stufe_klein_pm = werte[&"stufe_klein_pm"]
	p._stufe_mittel_pm = werte[&"stufe_mittel_pm"]
	p._stufe_gross_pm = werte[&"stufe_gross_pm"]
	p._ablage_max = werte[&"ablage_max"]
	p._abschluesse_max = werte[&"abschluesse_max"]
	return p
