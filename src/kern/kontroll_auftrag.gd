## Ein Kontrollauftrag eines Fensters (ADR-0001 Entscheidung 3, ADR-0006 §3 "Auftrag").
##
## Vom Nachweis angelegt (Rückgabe von kommando_angenommen), vom Kern in verwaltung
## abgelegt; Versuche und Status führt nur der Kern.
class_name KontrollAuftrag
extends RefCounted

## Fenster: Spielzeit des Zwischenstands.
var t_z: int = 0
## Eingriffs-ID; 0 für den Verlauf ohne alle.
var eingriff_id: int = 0
## Kommandoart als Name.
var kommando_art: StringName = &""
## Linie, Grundsatz oder Investition.
var ziel: int = 0
var alter_wert: int = 0
var neuer_wert: int = 0
## Gezahlter Betrag aus dem Kommando bei Käufen (Nachweis Regel 6); sonst 0.
var betrag: int = 0
## Versuche, bis kontroll_versuche_max.
var versuche: int = 0
## &"offen", &"fertig" oder &"nicht_ermittelt".
var status: StringName = &"offen"
## null, solange t_ende offen ist; danach setzt der Kern die Marke selbst.
var halt: HaltMarke = null
