## Lesesicht von Fracht und Nachfrage, Teil Mengen und Ablieferungen (Fracht Story 022, GDD Regel 14, AC-41,
## TR-fracht-009, ADR-0005 §3 und §7).
##
## Zeigt je Hafen die wartenden TEU: gesamt, als Welt-Ladung (Besitzer 0), je Besitzer und je Ziel. Dazu die
## abgelieferten TEU gesamt je Besitzer und die heute abgelieferten je Besitzer und Zielhafen. Fahrende Ladung
## (`hafen` 0) zählt nicht als wartend. Die Wegplan-Teile folgen mit Story 023.
##
## Die Sicht besteht nur aus Ganzzahlen und hält keine Referenz auf Zustandsobjekte: der Bau zählt aus dem Zustand
## in eigene Wörterbücher, jeder Zugriff liefert Kopien. Der Bau liest nur: kein Schreiben, kein Fehlerzähler, kein
## Zufallsindex. Eine Sicht aus dem [LesesichtRegister] trägt `snapshot_id` −1 und gilt nur bis zum Ende des Aufrufs;
## der Aufrufer legt sie nicht ab. Die Anmeldung beim Register steht aus (ADR-0005 §3, §8).
class_name FrachtLesesicht
extends Lesesicht

# Hafen -> TEU wartend gesamt.
var _gesamt: Dictionary[int, int] = {}
# Hafen -> TEU Welt-Ladung.
var _welt: Dictionary[int, int] = {}
# Hafen -> (Besitzer -> TEU); Welt-Ladung steht unter Besitzer 0.
var _je_besitzer: Dictionary[int, Dictionary] = {}
# Hafen -> (Ziel -> TEU), alle Besitzer zusammen.
var _je_ziel: Dictionary[int, Dictionary] = {}
# Besitzer -> TEU gesamt abgeliefert.
var _abgeliefert: Dictionary[int, int] = {}
# Besitzer -> (Zielhafen -> TEU heute).
var _heute: Dictionary[int, Dictionary] = {}


## Baut die Sicht zur Zeit [param jetzt] aus [param zustand]. Der Zustand wird nur gelesen.
static func aufbauen(zustand: FrachtZustand, jetzt: int) -> FrachtLesesicht:
	var sicht: FrachtLesesicht = FrachtLesesicht.new()
	sicht.gueltig_ab_s = jetzt
	for l: Ladung in zustand.wartende():
		sicht._gesamt[l.hafen] = sicht._gesamt.get(l.hafen, 0) + l.menge
		if l.besitzer == 0:
			sicht._welt[l.hafen] = sicht._welt.get(l.hafen, 0) + l.menge
		_addieren(sicht._je_besitzer, l.hafen, l.besitzer, l.menge)
		_addieren(sicht._je_ziel, l.hafen, l.ziel, l.menge)
	for b: int in zustand.abgeliefert_besitzer():
		sicht._abgeliefert[b] = zustand.abgeliefert_gesamt(b)
	for b: int in zustand.abgeliefert_heute_besitzer():
		for z: int in zustand.abgeliefert_heute_ziele(b):
			_addieren(sicht._heute, b, z, zustand.abgeliefert_heute(b, z))
	return sicht


## Häfen mit wartender Ladung, aufsteigend.
func haefen() -> Array[int]:
	var r: Array[int] = []
	for h: int in _gesamt.keys():
		r.append(h)
	r.sort()
	return r


## Wartende TEU am Hafen, alle Besitzer und die Welt zusammen; 0, wenn keine wartet.
func wartend_gesamt(hafen: int) -> int:
	return _gesamt.get(hafen, 0)


## Wartende Welt-Ladung am Hafen in TEU.
func wartend_welt(hafen: int) -> int:
	return _welt.get(hafen, 0)


## Wartende TEU des Besitzers am Hafen; für Besitzer 0 die Welt-Ladung.
func wartend_besitzer(hafen: int, besitzer: int) -> int:
	return _wert(_je_besitzer, hafen, besitzer)


## Wartende TEU am Hafen je Besitzer (Welt-Ladung unter 0), als Kopie.
func wartend_je_besitzer(hafen: int) -> Dictionary[int, int]:
	return _kopie(_je_besitzer, hafen)


## Wartende TEU am Hafen je Zielhafen, als Kopie.
func wartend_je_ziel(hafen: int) -> Dictionary[int, int]:
	return _kopie(_je_ziel, hafen)


## Abgelieferte TEU des Besitzers gesamt; 0, wenn keine.
func abgeliefert_gesamt(besitzer: int) -> int:
	return _abgeliefert.get(besitzer, 0)


## Heute abgelieferte TEU des Besitzers am Zielhafen; 0, wenn keine.
func abgeliefert_heute(besitzer: int, ziel: int) -> int:
	return _wert(_heute, besitzer, ziel)


## Heute abgelieferte TEU des Besitzers je Zielhafen, als Kopie.
func abgeliefert_heute_je_ziel(besitzer: int) -> Dictionary[int, int]:
	return _kopie(_heute, besitzer)


static func _addieren(ziel: Dictionary[int, Dictionary], aussen: int, innen: int, menge: int) -> void:
	if not ziel.has(aussen):
		ziel[aussen] = {} as Dictionary[int, int]
	var d: Dictionary[int, int] = ziel[aussen]
	d[innen] = d.get(innen, 0) + menge


static func _wert(quelle: Dictionary[int, Dictionary], aussen: int, innen: int) -> int:
	if not quelle.has(aussen):
		return 0
	var d: Dictionary[int, int] = quelle[aussen]
	return d.get(innen, 0)


static func _kopie(quelle: Dictionary[int, Dictionary], aussen: int) -> Dictionary[int, int]:
	var r: Dictionary[int, int] = {}
	if quelle.has(aussen):
		var d: Dictionary[int, int] = quelle[aussen]
		var schluessel: Array[int] = []
		schluessel.assign(d.keys())
		schluessel.sort()
		for k: int in schluessel:
			r[k] = d[k]
	return r
