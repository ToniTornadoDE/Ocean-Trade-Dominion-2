# PROTOTYPE - NOT FOR PRODUCTION
# Kuenstlicher Ereignislauf fuer AC-50. Kein Kern: nur Warteschlange, Zufall,
# Festkomma, Kommando-Log und kanonische Pruefsumme. 48 Spielstunden, 40 Schiffe.
extends RefCounted

const Sonden := preload("res://sonden.gd")
const START := 1794096000
const DAUER := 172800
const AB := 1
const AN := 2
const ABR := 3
const KI := 4
const CMD := 5
const BEREICH1 := 1 << 22
# Zeitversatz, Tarif, Schiff-Index, fest wie ein Kommando-Log
const SPIELER_LOG := [[3600, 1500, 0], [3600, 900, 1], [40000, 700, 2], [90000, 2200, 0], [171000, 1100, 3]]

var s: Variant
var seed_w := 0
var zeit := START
var heap: Array = []
var ids: Array = []
var schiffe := {}
var kasse := {1: 1000000, 2: 1000000}
var nummern := {}
var stamm := {1: 0, 2: 0}
var letzter := {}
var kommandos: Array = []
var ereignisse := 0
var kk1 := -1
var kk2 := -1


static func vor(a: Array, b: Array) -> bool:
	return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1])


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
		s.e += 1
		return
	_push([k1, k2, art, q, a])


func _ziehe(q: int, art: int, idx: int) -> int:
	var key := q * 65536 + art
	if idx <= letzter.get(key, -1):
		s.e += 1
	else:
		letzter[key] = idx
	return Sonden.zufall_wert(seed_w, q, art, idx)


func _neues_schiff(b: int, t: int) -> int:
	var nr: int = stamm[b]
	stamm[b] = nr + 1
	var q: int = b * (1 << 23) + BEREICH1 + nr
	var tarif: int = 800 + s.zufall_bereich(_ziehe(q, 9, 0), 1200)
	schiffe[q] = [b, 0, 0, tarif]
	ids.append(q)
	_plane(t + s.zufall_bereich(_ziehe(q, 8, 0), 3600), 40, q, AB)
	return q


func rechne(welt_seed: int) -> void:
	s = Sonden.new()
	seed_w = welt_seed
	for b in [1, 2]:
		for i in 20:
			_neues_schiff(b, START + 1)
	_plane(START + 3600, 200, 0, ABR)
	_plane(START + 1800, 100, 2 * (1 << 23) + BEREICH1, KI)
	for i in SPIELER_LOG.size():
		var f: Array = SPIELER_LOG[i]
		_push([(START + f[0]) * 256 + 255, i, CMD, 0, i])
	var ende := START + DAUER
	while not heap.is_empty() and heap[0][0] >> 8 <= ende:
		var x := _pop()
		kk1 = x[0]
		kk2 = x[1]
		zeit = x[0] >> 8
		ereignisse += 1
		match x[2]:
			AB: _abfahrt(x[3])
			AN: _ankunft(x[3])
			ABR: _abrechnung(x[3])
			KI: _ki(x[3], ereignisse)
			CMD: _kommando(x[4])
	zeit = ende


func _abfahrt(q: int) -> void:
	var c: Array = schiffe[q]
	c[2] = 10 + s.zufall_bereich(_ziehe(q, 1, c[1]), 300)
	_plane(zeit + 1200 + s.zufall_bereich(_ziehe(q, 2, c[1]), 1801), 50, q, AN)


func _ankunft(q: int) -> void:
	var c: Array = schiffe[q]
	var erloes: int = s.fest_mul(c[2] * 1000, c[3], 1000)
	var kosten: int = s.rund_div(c[2] * c[3] * -7, 13)
	kasse[c[0]] += erloes + kosten
	var r: int = c[1]
	c[1] = r + 1
	_plane(zeit + 300 + s.zufall_bereich(_ziehe(q, 3, r), 601), 40, q, AB)


func _abrechnung(q: int) -> void:
	var bs := kasse.keys()
	bs.sort()
	for b: int in bs:
		kasse[b] += s.rund_div(kasse[b] * 3, -1000)
	_plane(zeit + 3600, 200, q, ABR)


func _ki(q: int, _n: int) -> void:
	var idx: int = kommandos.size()
	var w := _ziehe(q, 4, idx)
	if s.zufall_bereich(w, 10) == 0:
		var neu := _neues_schiff(2, zeit + 1)
		kommandos.append([zeit, 2, 1, neu])
	else:
		var opfer: int = 2 * (1 << 23) + BEREICH1 + s.zufall_bereich(w, 20)
		schiffe[opfer][3] = 800 + s.zufall_bereich(_ziehe(opfer, 7, idx), 1200)
		kommandos.append([zeit, 2, 2, opfer])
	_plane(zeit + 1800, 100, q, KI)


func _kommando(i: int) -> void:
	var f: Array = SPIELER_LOG[i]
	var q: int = 1 * (1 << 23) + BEREICH1 + f[2]
	schiffe[q][3] = f[1]
	kommandos.append([zeit, 1, 3, q])


func _wort(ws: Array, v: int) -> void:
	ws.append(v & 0xFFFFFFFF)
	ws.append((v >> 32) & 0xFFFFFFFF)


func _dict_worte(ws: Array, d: Dictionary) -> void:
	var ks := d.keys()
	ks.sort()
	_wort(ws, ks.size())
	for k: int in ks:
		_wort(ws, k)
		_wort(ws, d[k])


func pruefung() -> int:
	var ws: Array = []
	_wort(ws, zeit)
	_wort(ws, seed_w)
	_wort(ws, s.e)
	_dict_worte(ws, kasse)
	_dict_worte(ws, nummern)
	_dict_worte(ws, stamm)
	_dict_worte(ws, letzter)
	var sortiert := ids.duplicate()
	sortiert.sort()
	_wort(ws, sortiert.size())
	for q: int in sortiert:
		_wort(ws, q)
		for v: int in schiffe[q]:
			_wort(ws, v)
	var offen := heap.duplicate()
	offen.sort_custom(vor)
	_wort(ws, offen.size())
	for x: Array in offen:
		for v: int in x:
			_wort(ws, v)
	_wort(ws, kommandos.size())
	for k: Array in kommandos:
		for v: int in k:
			_wort(ws, v)
	return Sonden.pruefsumme(ws)[2]
