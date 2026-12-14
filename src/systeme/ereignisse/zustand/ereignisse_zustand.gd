## Zustandsbehälter von Ereignisse (klein) (Ereignisse Story 006, GDD Regel 12, ADR-0005 §2).
##
## Hält `quelle` des Weltplans, k, die Zeit der nächsten Planung und die Ereignisliste. Der Fehlerzähler F
## liegt in [Ereignisse]. Die Liste ist immer nach Kennung aufsteigend geordnet, egal in welcher Reihenfolge
## die Einträge kommen. Keine Regeln: Planen, Beginn und Ende folgen in den Stories 007 und 008.
class_name EreignisseZustand
extends RefCounted

## `quelle` des Weltplans (W).
var quelle: int = 0
## Planungszähler k.
var k: int = 0
## Zeit der nächsten Planung in Sekunden.
var naechste_planung: int = 0

var _eintraege: Array[EreignisEintrag] = []


## Legt [param eintrag] an oder ersetzt den Eintrag gleicher Kennung; die Liste bleibt nach Kennung geordnet.
func eintrag_setzen(eintrag: EreignisEintrag) -> void:
	for i: int in _eintraege.size():
		if _eintraege[i].kennung == eintrag.kennung:
			_eintraege[i] = eintrag
			return
		if _eintraege[i].kennung > eintrag.kennung:
			_eintraege.insert(i, eintrag)
			return
	_eintraege.append(eintrag)


## Die Einträge nach Kennung aufsteigend. Die Liste gehört dem Zustand: nicht ändern.
func eintraege() -> Array[EreignisEintrag]:
	return _eintraege


## Eintrag mit [param kennung] oder `null`.
func eintrag(kennung: int) -> EreignisEintrag:
	for e: EreignisEintrag in _eintraege:
		if e.kennung == kennung:
			return e
	return null


## Ersetzt die Liste; [param neue] muss nach Kennung aufsteigend sein.
func eintraege_ersetzen(neue: Array[EreignisEintrag]) -> void:
	_eintraege = neue


## Tiefe Kopie für den Fork.
func kopieren() -> EreignisseZustand:
	var z: EreignisseZustand = EreignisseZustand.new()
	z.quelle = quelle
	z.k = k
	z.naechste_planung = naechste_planung
	for e: EreignisEintrag in _eintraege:
		z._eintraege.append(e.kopieren())
	return z


## Baut den Zustand aus den Vorgaben der Test-Seams ([method EreignisseSeams.ereignisse_setzen]) und der
## Weltplan-[param quelle_w]. Je Eintrag lesen die Schlüssel `kennung`, `hafen`, `anlass`, `faktor`, `beginn`,
## `dauer` und `zustand`; fehlende Schlüssel bleiben beim Vorgabewert.
static func aus_seams(seams: EreignisseSeams, quelle_w: int) -> EreignisseZustand:
	var z: EreignisseZustand = EreignisseZustand.new()
	z.quelle = quelle_w
	z.k = seams.k()
	z.naechste_planung = seams.naechste_planung()
	for d: Dictionary in seams.liste():
		var e: EreignisEintrag = EreignisEintrag.new()
		e.kennung = d.get("kennung", 0) as int
		e.hafen = d.get("hafen", 0) as int
		e.anlass = StringName(d.get("anlass", "") as String)
		e.faktor = d.get("faktor", 0) as int
		e.beginn = d.get("beginn", 0) as int
		e.dauer = d.get("dauer", 0) as int
		e.zustand = d.get("zustand", EreignisEintrag.ANGEKUENDIGT) as int
		z.eintrag_setzen(e)
	return z
