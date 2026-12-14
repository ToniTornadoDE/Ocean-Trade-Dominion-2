## Ein Ereignis im Zustand von Ereignisse (klein) (Ereignisse Story 006, GDD Regel 12, ADR-0005 §2).
##
## Hält nur Werte, keine Regeln. Die Kennung ist (Weltplan, k): der Weltplan steht einmal im Abschnitt
## (`quelle`), der Eintrag trägt die Planungsnummer k. Der Anlass liegt als Schlüssel vor, nie als Listenindex
## (GDD Edge Case „Anlass fehlt“). Nur ganze Zahlen.
class_name EreignisEintrag
extends RefCounted

## Zustand: gezogen, ohne Wirkung.
const ANGEKUENDIGT: int = 0
## Zustand: der Faktor gilt bei Fracht und Nachfrage.
const AKTIV: int = 1
## Zustand: ohne Wirkung, noch in der Lesesicht.
const BEENDET: int = 2

## Planungsnummer k, mit dem Weltplan die Kennung des Ereignisses.
var kennung: int = 0
## Hafenkennung.
var hafen: int = 0
## Schlüssel des Anlasses.
var anlass: StringName = &""
## Faktor in Promille.
var faktor: int = 0
## Beginn in Sekunden.
var beginn: int = 0
## Dauer in Sekunden.
var dauer: int = 0
## [constant ANGEKUENDIGT], [constant AKTIV] oder [constant BEENDET].
var zustand: int = ANGEKUENDIGT


## Ob [param wert] ein bekannter Zustand ist.
static func zustand_gueltig(wert: int) -> bool:
	return wert >= ANGEKUENDIGT and wert <= BEENDET


## Tiefe Kopie.
func kopieren() -> EreignisEintrag:
	var e: EreignisEintrag = EreignisEintrag.new()
	e.kennung = kennung
	e.hafen = hafen
	e.anlass = anlass
	e.faktor = faktor
	e.beginn = beginn
	e.dauer = dauer
	e.zustand = zustand
	return e
