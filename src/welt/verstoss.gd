## Ein Verstoß gegen die Regeldaten, wie der Lader ihn meldet (ADR-0004 Abschnitt 5).
## Nennt Stufe, Art, Abschnitt, Feld und Kennung des ersten Verstoßes.
class_name Verstoss
extends RefCounted

## Art: Der Abdruck des Abschnitts fehlt oder stimmt nicht (Stufe 1).
const ART_ABDRUCK: StringName = &"abdruck"
## Art: Die Datei ist kein lesbares Bündel (Stufe 1).
const ART_FORMAT: StringName = &"format"
## Art: Eine Tabelle ist leer oder fehlt (Stufe 2).
const ART_TABELLE_LEER: StringName = &"tabelle_leer"
## Art: Ein Pflichtfeld fehlt (Stufe 2).
const ART_FELD_FEHLT: StringName = &"feld_fehlt"
## Art: Ein Zahlenfeld ist keine Ganzzahl nach der Grammatik (Stufe 2).
const ART_NICHT_GANZZAHLIG: StringName = &"nicht_ganzzahlig"
## Art: Ein Zahlenwert liegt außerhalb des Bereichs aus dem Schema (Stufe 2).
const ART_BEREICH: StringName = &"bereich"
## Art: Eine Kennung ist 0, negativ oder doppelt (Stufe 2).
const ART_KENNUNG: StringName = &"kennung"
## Art: Ein Verweis trifft keinen Eintrag (Stufe 2).
const ART_VERWEIS: StringName = &"verweis"
## Art: Eine Region hat keinen Hafen (Stufe 2).
const ART_REGION_OHNE_HAFEN: StringName = &"region_ohne_hafen"
## Art: Die Distanztabelle ist nicht lückenlos, hat ein Paar doppelt oder `hafen_a` >= `hafen_b` (Stufe 2).
const ART_DISTANZ_TABELLE: StringName = &"distanz_tabelle"
## Art: Eine Querbedingung zwischen Werten ist verletzt (Stufen 3 bis 5); `feld` nennt die Bedingung, `kennung` die Werte.
const ART_INVARIANTE: StringName = &"invariante"

## Stufe der Prüfreihenfolge (1 bis 6).
var stufe: int = 0
## Art des Verstoßes (eine der ART_-Konstanten).
var art: StringName = &""
## Abschnitt des Bündels, etwa `&"welt"`; `&""` für das Bündel selbst.
var abschnitt: StringName = &""
## Feldname; `&""`, wenn der Verstoß kein einzelnes Feld betrifft.
var feld: StringName = &""
## Kennung des Eintrags als Text; bei einer Distanz `"hafen_a:hafen_b"`; `""` ohne Eintrag.
var kennung: String = ""


## Baut einen Verstoß.
static func neu(p_stufe: int, p_art: StringName, p_abschnitt: StringName = &"",
		p_feld: StringName = &"", p_kennung: String = "") -> Verstoss:
	var v: Verstoss = Verstoss.new()
	v.stufe = p_stufe
	v.art = p_art
	v.abschnitt = p_abschnitt
	v.feld = p_feld
	v.kennung = p_kennung
	return v
