## Wortlaute eines Brennpunkts für Liste und Sheet (GDD Brennpunkte und Maßnahmen, „Anzeige aus der Lesesicht“). Der Host
## füllt sie aus den Lesesichten.
class_name EoBrennpunktText
extends RefCounted

## Eintrag ohne besonderen Zustand: Zeile 2 trägt den Beleg.
const OFFEN: StringName = &"offen"
## Im laufenden Besuch bearbeitet (Regel 11): „Maßnahme gesetzt“.
const BEARBEITET: StringName = &"bearbeitet"
## Kein Kandidat annehmbar: „Hier hilft gerade keine Maßnahme.“.
const OHNE_MASSNAHME: StringName = &"ohne_massnahme"

## Titel des Sheets („Rotterdam · Engpass · Kai“, „Hamburg · Frachtberg · Linie Nord“).
var titel: String = ""
## Zeile 1 des Listeneintrags; ohne die Linie eines Frachtbergs, die dort der Beleg nennt.
var eintrag: String = ""
## Beleg-Zeile; leer, wenn die Lesesicht fehlt.
var beleg: String = ""
