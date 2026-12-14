## `FN-Double` (Fracht und Nachfrage) für die Integrationstests von Schiffe und Reisen
## (Schiffe Story 006, ADR-0008 §3). Konkrete Unterklasse von [FrachtApi].
##
## Zwei Betriebsarten: Voreinstellung je `(hafen, linie, richtung, frei)` (Standard: keine Posten)
## und der Modus `SR` ([method sr_modus_setzen]): [constant SR_MENGE_TEU] je Anfrage, höchstens
## `frei`, Ausstiegshafen ist der nächste Hafen der Richtung auf der mit [method linie_setzen]
## gesetzten Hafenfolge. Jeder Aufruf kommt mit allen Argumenten ins [member protokoll].
## Keine echte Uhr, keine Zufallsquelle: Kennungen zählen ab 1.
class_name FrachtDouble
extends FrachtApi

## Menge je Anfrage im Modus `SR`.
const SR_MENGE_TEU: int = 20

## Protokoll: je Aufruf ein Eintrag mit `aufruf` und den Argumenten als Schlüssel.
var protokoll: Array[Dictionary] = []

var _voreinstellung: Dictionary[String, Array] = {}
var _sr_modus: bool = false
var _linien: Dictionary[int, Array] = {}
var _naechste_kennung: int = 1


## Stellt die Posten ein, die `ladung_holen(hafen, linie, richtung, frei)` liefert.
func posten_setzen(hafen: int, linie: int, richtung: Linie.Richtung, frei: int, posten: Array[Posten]) -> void:
	_voreinstellung[_schluessel(hafen, linie, richtung, frei)] = posten.duplicate()


## Schaltet den Modus `SR` ein oder aus; er geht der Voreinstellung nur vor, wenn keine zutrifft.
func sr_modus_setzen(an: bool) -> void:
	_sr_modus = an


## Legt die Hafenfolge (Richtung hin) der Linie [param linie] fest, für den Modus `SR`.
func linie_setzen(linie: int, haefen: Array[int]) -> void:
	_linien[linie] = haefen.duplicate()


## Anzahl der Protokolleinträge des Aufrufs [param aufruf].
func anzahl(aufruf: StringName) -> int:
	var n: int = 0
	for e: Dictionary in protokoll:
		if e["aufruf"] == aufruf:
			n += 1
	return n


func ladung_holen(hafen: int, linie: int, richtung: Linie.Richtung, frei: int) -> Array[Posten]:
	protokoll.append({"aufruf": &"ladung_holen", "hafen": hafen, "linie": linie,
			"richtung": richtung, "frei": frei})
	var ergebnis: Array[Posten] = []
	var schluessel: String = _schluessel(hafen, linie, richtung, frei)
	if _voreinstellung.has(schluessel):
		for p: Posten in _voreinstellung[schluessel]:
			ergebnis.append(Posten.neu(p.kennung, p.menge_teu, p.ausstieg_hafen))
	elif _sr_modus and frei > 0:
		var ziel: int = _naechster_hafen(hafen, linie, richtung)
		if ziel != 0:
			ergebnis.append(Posten.neu(_naechste_kennung, mini(SR_MENGE_TEU, frei), ziel))
			_naechste_kennung += 1
	return ergebnis


func ladung_abgeben(hafen: int, posten: Array[Posten]) -> void:
	protokoll.append({"aufruf": &"ladung_abgeben", "hafen": hafen, "posten": _kopie(posten)})


func ladung_zurueck(hafen: int, posten: Array[Posten]) -> void:
	protokoll.append({"aufruf": &"ladung_zurueck", "hafen": hafen, "posten": _kopie(posten)})


func linie_bedient(linie: int, bedient: bool) -> void:
	protokoll.append({"aufruf": &"linie_bedient", "linie": linie, "bedient": bedient})


func linie_angelegt(linie: int) -> void:
	protokoll.append({"aufruf": &"linie_angelegt", "linie": linie})


func linie_aufgeloest(linie: int) -> void:
	protokoll.append({"aufruf": &"linie_aufgeloest", "linie": linie})


func nachfrage_faktor(hafen: int, faktor_pm: int, dauer_s: int) -> bool:
	protokoll.append({"aufruf": &"nachfrage_faktor", "hafen": hafen, "faktor_pm": faktor_pm, "dauer_s": dauer_s})
	return true


func _schluessel(hafen: int, linie: int, richtung: Linie.Richtung, frei: int) -> String:
	return "%d|%d|%d|%d" % [hafen, linie, richtung, frei]


## Nächster Hafen in [param richtung] hinter [param hafen]; 0, wenn es keinen gibt.
func _naechster_hafen(hafen: int, linie: int, richtung: Linie.Richtung) -> int:
	if not _linien.has(linie):
		return 0
	var folge: Array = _linien[linie]
	var i: int = folge.find(hafen)
	if i < 0:
		return 0
	var j: int = i + 1 if richtung == Linie.Richtung.HIN else i - 1
	if j < 0 or j >= folge.size():
		return 0
	return folge[j]


func _kopie(posten: Array[Posten]) -> Array[Posten]:
	var k: Array[Posten] = []
	for p: Posten in posten:
		k.append(Posten.neu(p.kennung, p.menge_teu, p.ausstieg_hafen))
	return k
