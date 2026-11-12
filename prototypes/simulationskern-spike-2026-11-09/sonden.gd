# PROTOTYPE - NOT FOR PRODUCTION
# Klasse-A-Formeln aus design/gdd/simulationskern.md und die Sonden von Spike 1.
extends RefCounted

const MASK32 := 0xFFFFFFFF
const MAXI := 9223372036854775807
const R := preload("res://referenz_daten.gd")
const Lauf := preload("res://lauf.gd")

var e := 0 # Fehlerzaehler


static func mul32(a: int, b: int) -> int:
	return (a * (b & 0xFFFF) + (((a * (b >> 16)) & 0xFFFF) << 16)) & MASK32


static func rotl32(x: int, r: int) -> int:
	return ((x << r) | (x >> (32 - r))) & MASK32


static func mix(h: int, k: int) -> int:
	k = mul32(rotl32(mul32(k, 0xCC9E2D51), 15), 0x1B873593)
	h = rotl32(h ^ k, 13)
	return (mul32(h, 5) + 0xE6546B64) & MASK32


static func fmix32(h: int) -> int:
	h = h ^ (h >> 16)
	h = mul32(h, 0x85EBCA6B)
	h = h ^ (h >> 13)
	h = mul32(h, 0xC2B2AE35)
	return h ^ (h >> 16)


static func zufall_wert(welt_seed: int, quelle: int, art: int, index: int) -> int:
	return fmix32(mix(mix(mix(welt_seed, quelle), art), index) ^ 12)


func zufall_bereich(wert: int, n: int) -> int:
	if n == 0:
		e += 1
		return 0
	return (wert * n) >> 32


static func vz(x: int) -> int:
	return 1 if x > 0 else (-1 if x < 0 else 0)


func rund_div(p: int, d: int) -> int:
	if d == 0:
		e += 1
		return 0
	@warning_ignore("integer_division")
	var t: int = p / d
	var rest: int = absi(p - t * d)
	return t + vz(p) * vz(d) * (1 if 2 * rest >= absi(d) else 0)


func fest_mul(a: int, b: int, skala: int) -> int:
	if a == 0 or b == 0:
		return 0
	@warning_ignore("integer_division")
	if absi(a) > MAXI / absi(b):
		e += 1
		return MAXI * vz(a) * vz(b)
	return rund_div(a * b, skala)


static func pruefsumme(worte: Array) -> Array:
	var h1 := 1
	var h2 := 1
	for w: int in worte:
		h1 = (h1 * 1000003 + w) % 2147483647
		h2 = (h2 * 1000033 + w) % 2147483629
	return [h1, h2, h1 * (1 << 31) + h2]


func _zeile(id: String, label: String, art: String, wert: String, abw := 0) -> Dictionary:
	return {"id": id, "label": label, "art": art, "wert": wert, "abw": abw}


# Werte kommen zur Laufzeit aus einem Array, damit der Compiler nichts vorfaltet.
func sonde_int() -> Dictionary:
	var v: Array = [1 << 62, -7, 2, -1, -9, 3037000499, 4611686018427387904]
	var a: int = v[0]
	var pa := PackedInt64Array([v[6], -v[6]])
	@warning_ignore("integer_division")
	var faelle := [
		[a + (a - 1), 9223372036854775807],
		[typeof(a + (a - 1)), TYPE_INT],
		[v[1] / v[2], -3],
		[v[3] >> 1, -1],
		[v[4] >> 2, -3],
		[v[5] * v[5], 9223372030926249001],
		[pa[0] + (pa[0] - 1), 9223372036854775807],
		[pa[1], -4611686018427387904],
		[(v[1] >> 32) & MASK32, MASK32],
	]
	var abw := 0
	var teile: PackedStringArray = []
	for f: Array in faelle:
		teile.append(str(f[0]))
		if f[0] != f[1]:
			abw += 1
	return _zeile("int", "64-Bit-int: 2^62 + (2^62 - 1)", "ref", ",".join(teile), abw)


func sonde_murmur() -> Dictionary:
	var abw := 0
	if mul32(7, 0xCC9E2D51) != 2555591991:
		abw += 1
	for f: Array in R.MUL32:
		if mul32(f[0], f[1]) != f[2]:
			abw += 1
	var teile := 0
	for f: Array in R.MURMUR:
		var w := zufall_wert(f[0], f[1], f[2], f[3])
		teile = (teile * 31 + w) & MASK32
		if w != f[4]:
			abw += 1
	return _zeile("murmur", "mul32 und MurmurHash3", "ref", "%d Faelle, Summe %d" % [R.MUL32.size() + R.MURMUR.size() + 1, teile], abw)


func sonde_bereich() -> Dictionary:
	var abw := 0
	for f: Array in R.BEREICH:
		if zufall_bereich(f[0], f[1]) != f[2]:
			abw += 1
	var e0 := e
	if zufall_bereich(12345, 0) != 0 or e != e0 + 1:
		abw += 1
	return _zeile("bereich", "zufall_bereich, Grenzen", "ref", "%d Faelle" % (R.BEREICH.size() + 1), abw)


func sonde_rund() -> Dictionary:
	var abw := 0
	var e0 := e
	for f: Array in R.RUND:
		if rund_div(f[0], f[1]) != f[2]:
			abw += 1
	if e != e0:
		abw += 1
	var faelle := [
		[rund_div(5, 0), 0], [fest_mul(MAXI, 2, 1), MAXI], [fest_mul(-MAXI, 2, 1), -MAXI],
		[fest_mul(7, 0, 1000), 0], [fest_mul(0, 7, 1000), 0], [fest_mul(12345, 335, 1000), 4136],
		[e, e0 + 3],
	]
	for f: Array in faelle:
		if f[0] != f[1]:
			abw += 1
	return _zeile("rund", "rund_div, Grenzfaelle", "ref", "%d Faelle" % (R.RUND.size() + faelle.size()), abw)


func sonde_pruef() -> Dictionary:
	var abw := 0
	for f: Array in R.PRUEF:
		if pruefsumme(f[0]) != [f[1], f[2], f[3]]:
			abw += 1
	return _zeile("pruef", "Pruefsumme, Testfolgen", "ref", "%d Folgen" % R.PRUEF.size(), abw)


func sonde_sha() -> Dictionary:
	var c := HashingContext.new()
	var abw := 1
	var wert := "start fehlgeschlagen"
	if c.start(HashingContext.HASH_SHA256) == OK:
		c.update("Linienwerk".to_utf8_buffer())
		wert = c.finish().hex_encode()
		abw = 0 if wert == R.SHA256_LINIENWERK else 1
	return _zeile("sha", "HashingContext SHA-256", "ref", wert, abw)


func sonde_json() -> Array:
	var quelle := {"a": 9007199254740993, "b": 4611686018427387903, "c": 1794096000}
	var text := JSON.stringify(quelle, "", true)
	var p: Dictionary = JSON.parse_string(text)
	var teile: PackedStringArray = [text]
	var verlustfrei := true
	for k: String in ["a", "b", "c"]:
		teile.append("%s:%s:%s" % [k, type_string(typeof(p[k])), str(p[k])])
		if typeof(p[k]) != TYPE_INT or p[k] != quelle[k]:
			verlustfrei = false
	return [
		_zeile("json", "JSON gleich wie headless", "base", " | ".join(teile)),
		_zeile("json_info", "JSON verlustfrei fuer int", "info", "JA" if verlustfrei else "NEIN"),
	]


func sonde_dict() -> Dictionary:
	var d := {}
	for k in [907, 3, "z", 512, "a", 1 << 40, 77, "m", -5]:
		d[k] = true
	d.erase(512)
	d[512] = true
	var teile: PackedStringArray = []
	for k in d:
		teile.append(str(k))
	return _zeile("dict", "Dictionary-Reihenfolge", "base", ",".join(teile))


func sonde_timer() -> Dictionary:
	var kleinste := 0
	var letzte := Time.get_ticks_usec()
	for i in 300000:
		var jetzt := Time.get_ticks_usec()
		if jetzt != letzte:
			if kleinste == 0 or jetzt - letzte < kleinste:
				kleinste = jetzt - letzte
			letzte = jetzt
	return _zeile("timer", "Timer-Aufloesung", "info", ("%d us" % kleinste) if kleinste > 0 else "NICHT GEMESSEN")


func sonde_threads() -> Dictionary:
	return _zeile("threads", "Web-Threads im Build", "info", "JA" if OS.has_feature("threads") else "NEIN")


func sonde_laeufe() -> Array:
	var seeds := [1, 20261109, 4294967295]
	var pruefs: PackedStringArray = []
	var fehler := 0
	var ereignisse := 0
	var t0 := Time.get_ticks_msec()
	for s: int in seeds:
		var l := Lauf.new()
		l.rechne(s)
		pruefs.append(str(l.pruefung()))
		fehler += l.s.e
		ereignisse += l.ereignisse
	var dauer := Time.get_ticks_msec() - t0
	var z := _zeile("lauf", "3 Seeds, Pruefsumme", "base", ",".join(pruefs), fehler)
	z["seeds"] = pruefs
	return [
		z,
		_zeile("lauf_info", "Ereignisse gesamt", "info", str(ereignisse)),
		_zeile("lauf_ms", "Laufzeit, nicht bewertet", "info", "%d ms" % dauer),
	]
