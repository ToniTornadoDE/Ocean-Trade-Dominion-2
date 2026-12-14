## Test-Adapter: legt die Doubles EG, LT, SR, FN und die Welt BM-1 hinter [BrennpunkteQuellen].
## Die Kapazität je Schiff in Fahrt ist die der Bezugsklasse der Linie (BM-1: alle Schiffe sind K).
class_name BmQuellenDouble
extends BrennpunkteQuellen

var eg: BmEgDouble = BmNetz.eg_double()
var lt: BmLtDouble = BmNetz.lt_double()
var sr: BmSrDouble = BmNetz.sr_double()
var fn: BmFnDouble = BmFnDouble.new()
var welt: WeltLeser = BmNetz.welt_leser()


func engpaesse(besitzer: int) -> Array[Dictionary]:
	var ergebnis: Array[Dictionary] = []
	for e: Dictionary in eg.engpaesse():
		if e[&"besitzer"] == besitzer:
			ergebnis.append(e)
	return ergebnis


func linien_von(besitzer: int) -> Array[int]:
	return lt.quellen_von(besitzer)


func haefen_der_linie(linie: int) -> Array[int]:
	return lt.haefen(linie)


func lage(linie: int) -> StringName:
	return lt.lage(linie)


func bezugskapazitaet(linie: int) -> int:
	return welt.feld(&"klasse", lt.bezugsklasse(linie), &"kapazitaet")


func ziele() -> Array[int]:
	var ergebnis: Array[int] = []
	for h: int in welt.haefen():
		ergebnis.append(h)
	return ergebnis


func wartend(hafen: int, ziel: int) -> int:
	return fn.wartend(hafen, ziel)


func erste_linie(besitzer: int, hafen: int, ziel: int) -> int:
	return fn.erste_linie(besitzer, hafen, ziel)


func kai_wartende(linie: int, hafen: int) -> int:
	return eg.kai_wartende(linie, hafen)


func fahrt_ladung(linie: int) -> Array[int]:
	var ergebnis: Array[int] = []
	for s: Dictionary in sr.schiffe():
		if _in_fahrt(s, linie):
			ergebnis.append(s[&"ladung_teu"])
	return ergebnis


func fahrt_kapazitaet(linie: int) -> Array[int]:
	var ergebnis: Array[int] = []
	for s: Dictionary in sr.schiffe():
		if _in_fahrt(s, linie):
			ergebnis.append(bezugskapazitaet(linie))
	return ergebnis


func _in_fahrt(s: Dictionary, linie: int) -> bool:
	return s[&"linie"] == linie and s[&"zustand"] == SchiffZustand.Wert.FAEHRT \
			and not s[&"ausscheidend"]


## Teile der Schwere „Linie aus dem Takt“, vom Test einstellbar.
var teile: Dictionary[int, Array] = {}


func takt_teile(linie: int) -> Array[int]:
	var ergebnis: Array[int] = []
	ergebnis.assign(teile.get(linie, []))
	return ergebnis
