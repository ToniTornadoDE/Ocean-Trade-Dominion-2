# PROTOTYPE - NOT FOR PRODUCTION
# Kuenstliche Last fuer Spike 2. Kein Kern: Warteschlange, Zufall, Festkomma,
# Kopie und Kontrollverlauf. Die Ballast-Tabellen stehen fuer Ladungen und
# Hauptbuch, deren Groesse eine Annahme ist.
extends RefCounted

const F := preload("res://formeln.gd")
const START := 1794096000
const AB := 1
const AN := 2
const ABR := 3
const KI := 4
const CMD := 5
const BEREICH1 := 1 << 22
const LADUNGEN := 3000
const BUCHUNGEN := 5000

var seed_w := 1
var zeit := START
var heap: Array = []
var schiffe := {}
var kasse := {1: 1000000, 2: 1000000}
var nummern := {}
var stamm := {1: 0, 2: 0}
var letzter := {}
var kommandos: Array = []
var ladungen: Array = []
var buch: Array = []
var ereignisse := 0
var fehler := 0
var je_seite := 20
var kk1 := -1
var kk2 := -1
var eingriffe_t: Array = []


static func vor(a: Array, b: Array) -> bool:
	return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1])


func kopie() -> RefCounted:
	var k: RefCounted = get_script().new()
	k.seed_w = seed_w
	k.zeit = zeit
	k.heap = heap.duplicate(true)
	k.schiffe = schiffe.duplicate(true)
	k.kasse = kasse.duplicate(true)
	k.nummern = nummern.duplicate(true)
	k.stamm = stamm.duplicate(true)
	k.letzter = letzter.duplicate(true)
	k.kommandos = kommandos.duplicate(true)
	k.ladungen = ladungen.duplicate(true)
	k.buch = buch.duplicate(true)
	k.ereignisse = ereignisse
	k.fehler = fehler
	k.je_seite = je_seite
	k.kk1 = kk1
	k.kk2 = kk2
	k.eingriffe_t = eingriffe_t
	return k


func zustand() -> Dictionary:
	return {"z": zeit, "h": heap, "s": schiffe, "k": kasse, "n": nummern, "st": stamm, "l": letzter, "c": kommandos, "la": ladungen, "b": buch}


func flach() -> PackedInt64Array:
	var p := PackedInt64Array()
	p.resize(LADUNGEN * 6 + BUCHUNGEN * 4)
	return p


func _push(x: Array) -> void:
	heap.append(x)
	var i := heap.size() - 1
	while i > 0:
		var p := (i - 1) >> 1
		if not vor(heap[i], heap[p]):
			break
		var t: Array = heap[i]
		heap[i] = heap[p]
		heap[p] = t
		i = p


func _pop() -> Array:
	var oben: Array = heap[0]
	var letztes: Array = heap.pop_back()
	if heap.is_empty():
		return oben
	heap[0] = letztes
	var i := 0
	var n := heap.size()
	while true:
		var l := 2 * i + 1
		var r := l + 1
		var m := i
		if l < n and vor(heap[l], heap[m]):
			m = l
		if r < n and vor(heap[r], heap[m]):
			m = r
		if m == i:
			break
		var t: Array = heap[i]
		heap[i] = heap[m]
		heap[m] = t
		i = m
	return oben


func _plane(t: int, phase: int, q: int, art: int, a := 0) -> void:
	var nr: int = nummern.get(q, 0)
	nummern[q] = nr + 1
	var k1 := t * 256 + phase
	var k2 := q * (1 << 32) + nr
	if k1 < kk1 or (k1 == kk1 and k2 <= kk2):
		fehler += 1
		return
	_push([k1, k2, art, q, a])


func _ziehe(q: int, art: int, idx: int) -> int:
	var key := q * 65536 + art
	if idx <= letzter.get(key, -1):
		fehler += 1
	else:
		letzter[key] = idx
	return F.zufall_wert(seed_w, q, art, idx)


func _neues_schiff(b: int, t: int) -> int:
	var nr: int = stamm[b]
	stamm[b] = nr + 1
	var q: int = b * (1 << 23) + BEREICH1 + nr
	schiffe[q] = [b, 0, 0, 800 + F.zufall_bereich(_ziehe(q, 9, 0), 1200)]
	_plane(t + F.zufall_bereich(_ziehe(q, 8, 0), 3600), 40, q, AB)
	return q


func aufbau(anzahl: int, welt_seed := 1) -> void:
	seed_w = welt_seed
	je_seite = anzahl / 2
	for b in [1, 2]:
		for i in je_seite:
			_neues_schiff(b, START + 1)
	_plane(START + 3600, 200, 0, ABR)
	_plane(START + 1800, 100, 2 * (1 << 23) + BEREICH1, KI)
	for i in LADUNGEN:
		ladungen.append([i, 1, i * 3, i * 5, 7, 0])
	for i in BUCHUNGEN:
		buch.append([i, 2, i * 11, -i])


func eingriffe(t0: int, ohne: int) -> void:
	# ohne: -1 alle Eingriffe, 0..2 laesst einen weg, -2 keiner
	for i in 3:
		if ohne == -2 or ohne == i:
			continue
		_push([(t0 + [600, 3600, 7200][i]) * 256 + 255, i, CMD, 0, i])


func _schritt() -> void:
	var x := _pop()
	kk1 = x[0]
	kk2 = x[1]
	zeit = x[0] >> 8
	ereignisse += 1
	match x[2]:
		AB: _abfahrt(x[3])
		AN: _ankunft(x[3])
		ABR: _abrechnung(x[3])
		KI: _ki(x[3])
		CMD: _kommando(x[4])


func rechne_bis(ziel: int) -> void:
	while not heap.is_empty() and heap[0][0] >> 8 <= ziel:
		_schritt()
	zeit = ziel


# Eine Scheibe endet nur zwischen zwei Ereignissen und rechnet mindestens eines.
func rechne_scheibe(ziel: int, budget_us: int) -> bool:
	var t0 := Time.get_ticks_usec()
	var eines := false
	while not heap.is_empty() and heap[0][0] >> 8 <= ziel:
		if eines and Time.get_ticks_usec() - t0 >= budget_us:
			return false
		_schritt()
		eines = true
	zeit = ziel
	return true


func _abfahrt(q: int) -> void:
	var c: Array = schiffe[q]
	c[2] = 10 + F.zufall_bereich(_ziehe(q, 1, c[1]), 300)
	_plane(zeit + 1200 + F.zufall_bereich(_ziehe(q, 2, c[1]), 1801), 50, q, AN)


func _ankunft(q: int) -> void:
	var c: Array = schiffe[q]
	kasse[c[0]] += F.fest_mul(c[2] * 1000, c[3], 1000) + F.rund_div(c[2] * c[3] * -7, 13)
	var r: int = c[1]
	c[1] = r + 1
	_plane(zeit + 300 + F.zufall_bereich(_ziehe(q, 3, r), 601), 40, q, AB)


func _abrechnung(q: int) -> void:
	for b: int in [1, 2]:
		kasse[b] += F.rund_div(kasse[b] * 3, -1000)
	_plane(zeit + 3600, 200, q, ABR)


func _ki(q: int) -> void:
	var idx: int = kommandos.size()
	var w := _ziehe(q, 4, idx)
	if F.zufall_bereich(w, 10) == 0:
		kommandos.append([zeit, 2, 1, _neues_schiff(2, zeit + 1)])
	else:
		var opfer: int = 2 * (1 << 23) + BEREICH1 + F.zufall_bereich(w, je_seite)
		schiffe[opfer][3] = 800 + F.zufall_bereich(_ziehe(opfer, 7, idx), 1200)
		kommandos.append([zeit, 2, 2, opfer])
	_plane(zeit + 1800, 100, q, KI)


func _kommando(i: int) -> void:
	for n in je_seite:
		var q: int = 1 * (1 << 23) + BEREICH1 + n
		schiffe[q][3] += 100 * (i + 1)
	kommandos.append([zeit, 1, 3, i])
