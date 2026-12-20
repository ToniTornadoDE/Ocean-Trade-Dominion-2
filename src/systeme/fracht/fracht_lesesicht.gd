## Lesesicht von Fracht und Nachfrage: Mengen, Ablieferungen und Wegplan-Teile (Fracht Story 022 und 023, GDD
## Regel 14, AC-41, TR-fracht-009, ADR-0005 §3 und §7).
##
## Zeigt je Hafen die wartenden TEU: gesamt, als Welt-Ladung (Besitzer 0), je Besitzer, je Ziel und die Welt-Ladung
## je Ziel (Story 032). Dazu die
## abgelieferten TEU gesamt je Besitzer und die heute abgelieferten je Besitzer und Zielhafen. Fahrende Ladung
## (`hafen` 0) zählt nicht als wartend.
##
## Wegplan-Teile (Story 023): je Besitzer, Hafen und Ziel die erste Linie oder „kein Weg“, je Linie und Richtung
## die wartenden TEU am Hafen, deren Wegplan des Linienbesitzers diese Linie nennt (Welt-Ladung und Ladung des
## Linienbesitzers, keine fremde), und je Besitzer und Hafenpaar, ob ein Weg besteht. Die Wegpläne liefert
## [method Fracht.lesesicht] nach der Neurechnung des Caches; ein [Wegplan] ist nach dem Rechnen unveränderlich,
## die Sicht hält ihn darum ohne Kopie und gibt jeden Eintrag als Kopie heraus.
##
## Die Sicht besteht nur aus Ganzzahlen und hält keine Referenz auf Zustandsobjekte: der Bau zählt aus dem Zustand
## in eigene Wörterbücher, jeder Zugriff liefert Kopien. Der Bau liest nur: kein Schreiben, kein Fehlerzähler, kein
## Zufallsindex. Eine Sicht aus dem [LesesichtRegister] trägt `snapshot_id` −1 und gilt nur bis zum Ende des Aufrufs;
## der Aufrufer legt sie nicht ab. Die Anmeldung beim Register steht aus (ADR-0005 §3, §8).
class_name FrachtLesesicht
extends Lesesicht

## Rückgabe von [method erste_linie_kennung], wenn kein Weg besteht.
const KEIN_WEG: int = 0

# Hafen -> TEU wartend gesamt.
var _gesamt: Dictionary[int, int] = {}
# Hafen -> TEU Welt-Ladung.
var _welt: Dictionary[int, int] = {}
# Hafen -> (Besitzer -> TEU); Welt-Ladung steht unter Besitzer 0.
var _je_besitzer: Dictionary[int, Dictionary] = {}
# Hafen -> (Ziel -> TEU), alle Besitzer zusammen.
var _je_ziel: Dictionary[int, Dictionary] = {}
# Hafen -> (Ziel -> TEU), nur Welt-Ladung (Besitzer 0); Story 032.
var _welt_je_ziel: Dictionary[int, Dictionary] = {}
# Besitzer -> TEU gesamt abgeliefert.
var _abgeliefert: Dictionary[int, int] = {}
# Besitzer -> (Zielhafen -> TEU heute).
var _heute: Dictionary[int, Dictionary] = {}
# Besitzer -> Wegplan (unveränderlich nach dem Rechnen).
var _plaene: Dictionary[int, Wegplan] = {}
# (Linie, Richtung, Hafen) -> wartende TEU nach dem Wegplan des Linienbesitzers.
var _linie_teu: Dictionary[Vector3i, int] = {}


## Baut die Sicht zur Zeit [param jetzt] aus [param zustand]. Der Zustand wird nur gelesen.
## [param plaene] liefert den Wegplan je Besitzer, [param linien] die Linien als Vector2i(quelle, besitzer),
## aufsteigend nach `quelle`; beides leer heißt „kein Weg“ für alle.
static func aufbauen(zustand: FrachtZustand, jetzt: int, plaene: Dictionary[int, Wegplan] = {},
		linien: Array[Vector2i] = []) -> FrachtLesesicht:
	var sicht: FrachtLesesicht = FrachtLesesicht.new()
	sicht.gueltig_ab_s = jetzt
	sicht._plaene = _plaene_kopieren(plaene)
	for l: Ladung in zustand.wartende():
		sicht._gesamt[l.hafen] = sicht._gesamt.get(l.hafen, 0) + l.menge
		if l.besitzer == 0:
			sicht._welt[l.hafen] = sicht._welt.get(l.hafen, 0) + l.menge
			_addieren(sicht._welt_je_ziel, l.hafen, l.ziel, l.menge)
		_addieren(sicht._je_besitzer, l.hafen, l.besitzer, l.menge)
		_addieren(sicht._je_ziel, l.hafen, l.ziel, l.menge)
	for b: int in zustand.abgeliefert_besitzer():
		sicht._abgeliefert[b] = zustand.abgeliefert_gesamt(b)
	for b: int in zustand.abgeliefert_heute_besitzer():
		for z: int in zustand.abgeliefert_heute_ziele(b):
			_addieren(sicht._heute, b, z, zustand.abgeliefert_heute(b, z))
	for linie: Vector2i in linien:
		var plan: Wegplan = sicht._plaene.get(linie.y)
		if plan == null:
			continue
		for l: Ladung in zustand.wartende():
			if l.besitzer != 0 and l.besitzer != linie.y:
				continue
			var e: Wegplan.Eintrag = plan.erste_linie(l.hafen, l.ziel)
			if e == null or e.linie != linie.x:
				continue
			var schluessel: Vector3i = Vector3i(linie.x, e.richtung, l.hafen)
			sicht._linie_teu[schluessel] = sicht._linie_teu.get(schluessel, 0) + l.menge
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


## Wartende Welt-Ladung (Besitzer 0) am Hafen je Zielhafen, als Kopie (Story 032). Umzuladende Ladung zählt unter
## ihrem Endziel. Die Werte summieren sich zu [method wartend_welt].
func wartend_welt_je_ziel(hafen: int) -> Dictionary[int, int]:
	return _kopie(_welt_je_ziel, hafen)


## Wartende Welt-Ladung (Besitzer 0) an [param hafen] mit Ziel [param ziel] in TEU; 0, wenn keine (Story 032;
## `welt_wartend(a, b)` der KI-Reederei).
func wartend_welt_nach(hafen: int, ziel: int) -> int:
	return _wert(_welt_je_ziel, hafen, ziel)


## Abgelieferte TEU des Besitzers gesamt; 0, wenn keine.
func abgeliefert_gesamt(besitzer: int) -> int:
	return _abgeliefert.get(besitzer, 0)


## Heute abgelieferte TEU des Besitzers am Zielhafen; 0, wenn keine.
func abgeliefert_heute(besitzer: int, ziel: int) -> int:
	return _wert(_heute, besitzer, ziel)


## Heute abgelieferte TEU des Besitzers je Zielhafen, als Kopie.
func abgeliefert_heute_je_ziel(besitzer: int) -> Dictionary[int, int]:
	return _kopie(_heute, besitzer)


## Erste Linie des Wegs von [param hafen] nach [param ziel] für [param besitzer] als Kopie; `null` heißt „kein Weg“.
func erste_linie(besitzer: int, hafen: int, ziel: int) -> Wegplan.Eintrag:
	var plan: Wegplan = _plaene.get(besitzer)
	if plan == null:
		return null
	return plan.erste_linie(hafen, ziel)


## Kennung der ersten Linie des Wegs für [param besitzer] von [param hafen] nach [param ziel];
## [constant KEIN_WEG], wenn kein Weg besteht.
func erste_linie_kennung(besitzer: int, hafen: int, ziel: int) -> int:
	var e: Wegplan.Eintrag = erste_linie(besitzer, hafen, ziel)
	return KEIN_WEG if e == null else e.linie


## Wartende TEU am [param hafen], deren Wegplan des Linienbesitzers [param linie] in [param richtung] nennt;
## 0, wenn keine.
func linie_wartend(linie: int, richtung: LiniennetzApi.Richtung, hafen: int) -> int:
	return _linie_teu.get(Vector3i(linie, richtung, hafen), 0)


## Besteht für [param besitzer] ein Weg von [param von] nach [param nach]?
func weg_besteht(besitzer: int, von: int, nach: int) -> bool:
	return erste_linie(besitzer, von, nach) != null


# Tiefe Kopie der Wegpläne (ADR-0005 §3): spätere Änderungen an den Plänen erreichen die Sicht nicht.
static func _plaene_kopieren(plaene: Dictionary[int, Wegplan]) -> Dictionary[int, Wegplan]:
	var kopie: Dictionary[int, Wegplan] = {}
	for besitzer: int in plaene:
		var plan: Wegplan = plaene[besitzer]
		kopie[besitzer] = plan.kopieren() if plan != null else null
	return kopie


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
