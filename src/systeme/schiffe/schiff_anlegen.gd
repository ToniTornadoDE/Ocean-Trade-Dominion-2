## Teilprüfung und Teilwirkung `schiff_anlegen` (Schiffe und Reisen Story 010, GDD Regeln 2 und 3,
## ADR-0005 §4, §6 und §8, TR-schiffe-001 und 004).
##
## Neue Schiffe entstehen nur hier, unzugeteilt an einem Hafen. Die Prüfung ist wirkungsfrei und
## liefert den ersten Grund in der Reihenfolge `hafen_unbekannt`, `klasse_unbekannt`, `flotte_max`.
## Die Wirkung legt das Schiff unter der vorgemerkten `quelle` an; sie ruft weder Engpass noch den
## Kommando-Eingang des Kerns. Die Klasse ist die Weltdaten-Kennung; im Schiff steht sie als Text
## dieser Kennung (`&"1"`).
class_name SchiffAnlegen
extends RefCounted

## Ablehnungsgrund: der Hafen steht nicht in den Weltdaten.
const GRUND_HAFEN_UNBEKANNT: StringName = &"hafen_unbekannt"
## Ablehnungsgrund: die Klasse steht nicht in den Weltdaten.
const GRUND_KLASSE_UNBEKANNT: StringName = &"klasse_unbekannt"
## Ablehnungsgrund: der Besitzer hat schon `flotte_max` Schiffe.
const GRUND_FLOTTE_MAX: StringName = &"flotte_max"


## Zahl der Schiffe von [param besitzer]: zugeteilte, unzugeteilte und ausscheidende.
static func bestand(abschnitt: SchiffeAbschnitt, besitzer: int) -> int:
	var n: int = 0
	for s: Schiff in abschnitt.schiffe():
		if s.besitzer == besitzer:
			n += 1
	return n


## Teilprüfung: ohne Wirkung auf Abschnitt, Zähler und Ereignisse. Bei Annahme ist
## [member PruefErgebnis.angenommen] wahr und der Grund leer.
static func pruefen(abschnitt: SchiffeAbschnitt, welt: WeltLeser, regeldaten: SchiffeRegeldaten,
		besitzer: int, hafen: int, klasse: int) -> PruefErgebnis:
	var ergebnis: PruefErgebnis = PruefErgebnis.new()
	if not welt.hat_kennung(WeltLeser.ART_HAFEN, hafen):
		ergebnis.grund = GRUND_HAFEN_UNBEKANNT
	elif not welt.hat_kennung(WeltLeser.ART_KLASSE, klasse):
		ergebnis.grund = GRUND_KLASSE_UNBEKANNT
	elif bestand(abschnitt, besitzer) >= regeldaten.flotte_max:
		ergebnis.grund = GRUND_FLOTTE_MAX
	else:
		ergebnis.angenommen = true
	return ergebnis


## Teilwirkung: legt ein unzugeteiltes Schiff mit der vorgemerkten [param quelle] an. Ein Fehlaufruf
## (unbekannter Hafen oder Klasse, `quelle` gehört nicht zu [param besitzer] oder ist belegt) legt
## nichts an und liefert false; der Aufrufer meldet ihn über [method Fachsystem.fehler_melden].
## `flotte_max` prüft die Wirkung nicht: das ist Sache der Prüfung (Bestand darf darüber liegen,
## wenn `flotte_max` sinkt).
static func anlegen(abschnitt: SchiffeAbschnitt, welt: WeltLeser, quelle: int, besitzer: int,
		hafen: int, klasse: int) -> bool:
	if not welt.hat_kennung(WeltLeser.ART_HAFEN, hafen) \
			or not welt.hat_kennung(WeltLeser.ART_KLASSE, klasse):
		return false
	if Kennungen.besitzer_von(quelle) != besitzer or abschnitt.schiff(quelle) != null:
		return false
	abschnitt.schiff_setzen(Schiff.new(quelle, besitzer, StringName(str(klasse)), hafen))
	return true
