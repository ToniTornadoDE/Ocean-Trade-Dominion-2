## Eine Ladung von Fracht und Nachfrage (Fracht Story 001, GDD Regel 2, ADR-0005 §10).
##
## Bewegungsobjekt mit Kennung (`kennung_quelle` des Ursprungshafens, `kennung_zaehler`).
## Nur ganze Zahlen, keine Tag-Liste. `hafen` ist 0, solange die Ladung fährt;
## `lade_hafen` ist 0, solange sie noch auf kein Schiff ging.
class_name Ladung
extends RefCounted

## `quelle` des Ursprungshafens; erster Teil der Kennung.
var kennung_quelle: int = 0
## Zähler je Ursprungshafen; zweiter Teil der Kennung.
var kennung_zaehler: int = 0
## Hafen, ab dem der Erlös zählt (`quelle`).
var herkunft: int = 0
## Zielhafen (`quelle`).
var ziel: int = 0
## Menge in TEU.
var menge: int = 0
## Besitzer; 0 ist Welt-Ladung.
var besitzer: int = 0
## Hafen, an dem die Ladung wartet, sonst 0.
var hafen: int = 0
## Weltzeit-Sekunde, seit der sie wartet.
var warten_seit: int = 0
## Hafen, an dem sie zuletzt auf ein Schiff ging, sonst 0.
var lade_hafen: int = 0


## Baut eine Ladung mit Kennung (`quelle`, `zaehler`); `lade_hafen` bleibt 0.
static func neu(quelle: int, zaehler: int, herkunft_: int, ziel_: int, menge_: int,
		besitzer_: int, hafen_: int, warten_seit_: int) -> Ladung:
	var l: Ladung = Ladung.new()
	l.kennung_quelle = quelle
	l.kennung_zaehler = zaehler
	l.herkunft = herkunft_
	l.ziel = ziel_
	l.menge = menge_
	l.besitzer = besitzer_
	l.hafen = hafen_
	l.warten_seit = warten_seit_
	return l


## Ordnung nach Kennung: erst `kennung_quelle`, dann `kennung_zaehler`. Gibt -1, 0 oder 1.
static func kennung_vergleichen(a: Ladung, b: Ladung) -> int:
	if a.kennung_quelle != b.kennung_quelle:
		return -1 if a.kennung_quelle < b.kennung_quelle else 1
	if a.kennung_zaehler != b.kennung_zaehler:
		return -1 if a.kennung_zaehler < b.kennung_zaehler else 1
	return 0


## Sortierfunktion für `Array.sort_custom`: wahr, wenn `a` vor `b` steht.
static func kennung_kleiner(a: Ladung, b: Ladung) -> bool:
	return kennung_vergleichen(a, b) < 0


## Tiefe, unabhängige Kopie.
func kopieren() -> Ladung:
	var k: Ladung = Ladung.neu(kennung_quelle, kennung_zaehler, herkunft, ziel, menge,
			besitzer, hafen, warten_seit)
	k.lade_hafen = lade_hafen
	return k
