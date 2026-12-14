## Container aller Linien (Liniennetz Story 003, ADR-0005 §2).
##
## Hält `quelle -> Linie`. Lesen und Schreiben liefern immer die Reihenfolge aufsteigend nach
## `quelle`, unabhängig von der Einfügereihenfolge. `kopieren()` ist die tiefe Kopie für den Fork.
class_name LiniennetzZustand
extends RefCounted

## Zugriffsarten, die der [ZugriffsZaehler] unterscheidet.
const ZUGRIFF_HAT: StringName = &"hat"
const ZUGRIFF_LINIE: StringName = &"linie"
const ZUGRIFF_SETZEN: StringName = &"setzen"
const ZUGRIFF_DURCHLAUF: StringName = &"durchlauf"

var _linien: Dictionary[int, Linie] = {}
var _zaehler: ZugriffsZaehler = ZugriffsZaehler.new()


## Test-Seam (Liniennetz Story 023, ADR-0008): zählt Zugriffe auf den Container.
## Die Basisklasse ist das Null-Objekt des Spiels: ein leerer Rumpf, der nichts hält und weder
## Bitgleichheit noch Prüfsumme berührt. Er hängt nicht an Kopie, Schreiben oder Lesen des Stands.
class ZugriffsZaehler:
	extends RefCounted

	## Meldet einen Zugriff der Art [param art] auf [param n] Linien.
	func zaehlen(_art: StringName, _n: int = 1) -> void:
		pass


## Zählender [ZugriffsZaehler] für Tests: summiert Zugriffe je Art.
class ZaehlenderZugriff:
	extends ZugriffsZaehler

	## Zugriffe je Art.
	var je_art: Dictionary[StringName, int] = {}


	func zaehlen(art: StringName, n: int = 1) -> void:
		je_art[art] = je_art.get(art, 0) + n


	## Summe aller gezählten Zugriffe.
	func summe() -> int:
		var s: int = 0
		for wert: int in je_art.values():
			s += wert
		return s


## Hängt [param zaehler] ein; `null` setzt das Null-Objekt zurück.
func zaehler_setzen(zaehler: ZugriffsZaehler) -> void:
	_zaehler = zaehler if zaehler != null else ZugriffsZaehler.new()


## Nimmt `linie` auf; eine Linie gleicher `quelle` wird ersetzt.
func setzen(linie: Linie) -> void:
	_zaehler.zaehlen(ZUGRIFF_SETZEN)
	_linien[linie.quelle] = linie


## Die Linie zu `quelle`, sonst `null`.
func linie(quelle: int) -> Linie:
	_zaehler.zaehlen(ZUGRIFF_LINIE)
	return _linien.get(quelle) as Linie


## Ob eine Linie zu `quelle` besteht.
func hat(quelle: int) -> bool:
	_zaehler.zaehlen(ZUGRIFF_HAT)
	return _linien.has(quelle)


## Zahl der Linien.
func anzahl() -> int:
	return _linien.size()


## Alle `quelle`-Werte, aufsteigend.
func quellen() -> Array[int]:
	_zaehler.zaehlen(ZUGRIFF_DURCHLAUF, _linien.size())
	var ergebnis: Array[int] = _linien.keys()
	ergebnis.sort()
	return ergebnis


## Alle Linien, aufsteigend nach `quelle`.
func linien() -> Array[Linie]:
	var ergebnis: Array[Linie] = []
	for q: int in quellen():
		ergebnis.append(_linien[q])
	return ergebnis


## Tiefe, unabhängige Kopie aller Linien.
func kopieren() -> LiniennetzZustand:
	var kopie: LiniennetzZustand = LiniennetzZustand.new()
	for l: Linie in linien():
		kopie.setzen(l.kopieren())
	return kopie
