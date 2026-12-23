## Cache der Wegpläne aller Besitzer (Fracht Story 015, GDD Regel 8 und 15, TR-fracht-006, ADR-0005 §2
## und §3, ADR-0008 Test-Seam `wegplan_rechnungen`).
##
## Abgeleiteter Cache: hält Werte, gehört nicht in den Abschnitt `fracht`. Meldungen setzen nur eine
## Schmutzmarke ([method schmutz_setzen], eine ausdrückliche Methode, kein Setter). Beim ersten Lesen
## oder im Hook `abschluss_nach_aufruf` ([method aktualisieren]) vergleicht der Cache je Besitzer die
## Menge seiner aktiven und bedienten Linien mit der Menge der letzten Rechnung und rechnet nur dann
## neu, wenn sie sich unterscheidet. Mehrere Meldungen in einem Kommando und ihre Reihenfolge ändern
## damit nichts: Es zählt der Zustand beim Lesen, und jede Menge rechnet höchstens einmal.
class_name WegplanCache
extends RefCounted

# Besitzer -> Wegplan der letzten Rechnung.
var _plaene: Dictionary[int, Wegplan] = {}
# Besitzer -> aufsteigende `quelle`n der Linien, aus denen der Plan gerechnet wurde.
var _mengen: Dictionary[int, Array] = {}
var _welt: WeltLeser
var _schmutz: bool = true
var _rechnungen: int = 0


## [param welt] liefert die Distanzen; ohne Welt rechnet der Cache mit einer leeren (kein Weg).
func _init(welt: WeltLeser = null) -> void:
	_welt = welt if welt != null else WeltLeser.aus_abschnitt({})


## Die Welt, aus der der Cache die Distanzen liest.
func welt() -> WeltLeser:
	return _welt


## Setzt die Welt (Distanzen); die nächste Rechnung nutzt sie. Setzt die Schmutzmarke.
func welt_setzen(welt: WeltLeser) -> void:
	_welt = welt if welt != null else WeltLeser.aus_abschnitt({})
	_plaene.clear()
	_mengen.clear()
	_schmutz = true


## Merkt, dass sich die Menge der aktiven oder bedienten Linien geändert haben kann.
func schmutz_setzen() -> void:
	_schmutz = true


## Ist die Schmutzmarke gesetzt?
func ist_schmutzig() -> bool:
	return _schmutz


## Zahl der Neuberechnungen je Besitzer seit dem Bau (Test-Seam `wegplan_rechnungen`).
func rechnungen() -> int:
	return _rechnungen


## Rechnet bei gesetzter Marke jeden Besitzer neu, dessen Menge aktiver und bedienter Linien sich
## gegenüber der letzten Rechnung geändert hat. [param sicht] ist die Lesesicht des Liniennetzes,
## [param bediente] die Menge der bedienten Linien aus dem Zustand. Ohne Sicht bleibt die Marke stehen.
## Gibt die Besitzer zurück, deren Plan neu gerechnet wurde (aufsteigend), leer ohne Rechnung.
func aktualisieren(sicht: LiniennetzLesesicht, bediente: Array[int]) -> Array[int]:
	var geaendert: Array[int] = []
	if not _schmutz or sicht == null:
		return geaendert
	_schmutz = false
	var je_besitzer: Dictionary[int, Array] = {}
	for ls: LiniennetzLesesicht.LinienSicht in sicht.linien():
		if ls.status != LiniennetzApi.Status.AKTIV or not bediente.has(ls.quelle):
			continue
		var liste: Array = je_besitzer.get(ls.besitzer, [])
		liste.append(ls)
		je_besitzer[ls.besitzer] = liste
	var besitzer: Array[int] = []
	besitzer.append_array(je_besitzer.keys())
	for b: int in _mengen.keys():
		if not je_besitzer.has(b):
			besitzer.append(b)
	besitzer.sort()
	for b: int in besitzer:
		var linien: Array = je_besitzer.get(b, [])
		var menge: Array = []
		for ls: LiniennetzLesesicht.LinienSicht in linien:
			menge.append(ls.quelle)
		if _mengen.has(b) and _mengen[b] == menge:
			continue
		if not _mengen.has(b) and menge.is_empty():
			continue
		var eingabe: Array[LiniennetzLesesicht.LinienSicht] = []
		eingabe.append_array(linien)
		_plaene[b] = Wegplan.rechnen(eingabe, _welt)
		_rechnungen += 1
		geaendert.append(b)
		if menge.is_empty():
			_mengen.erase(b)
		else:
			_mengen[b] = menge
	return geaendert


## Wegplan von [param besitzer] nach [method aktualisieren]; ein Besitzer ohne aktive, bediente Linie
## erhält einen leeren Plan („kein Weg“).
func lesen(besitzer: int, sicht: LiniennetzLesesicht, bediente: Array[int]) -> Wegplan:
	aktualisieren(sicht, bediente)
	return plan(besitzer)


## Der gerechnete Plan von [param besitzer] ohne neue Rechnung; leer, wenn er keine bediente Linie hat.
func plan(besitzer: int) -> Wegplan:
	if _plaene.has(besitzer) and _mengen.has(besitzer):
		return _plaene[besitzer]
	return Wegplan.new()


## Die Besitzer mit gerechnetem Plan, aufsteigend.
func besitzer() -> Array[int]:
	var liste: Array[int] = _mengen.keys()
	liste.sort()
	return liste


## Die `quelle`n der Linien, aus denen der Plan von [param besitzer_] gerechnet wurde, aufsteigend; leer ohne Plan.
func linien_von(besitzer_: int) -> Array[int]:
	var liste: Array[int] = []
	liste.assign(_mengen.get(besitzer_, []))
	return liste
