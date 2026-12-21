## Auswertung der Texte „Messung teilen“ (`LWME` Version 1) für die Testleitung (GDD `test-messung.md` Formeln
## `lokaler_tag und testtag`, `rueckkehr_tage`, `treffer und trefferquote_pm`; Edge Case „Tab und App“; ADR-0008).
##
## Werkzeug außerhalb des Spiels (`tools/` ist vom Export ausgeschlossen); das Spiel zeigt nichts davon an (Regel 11).
## Der Leser ist ein eigener JSON-Leser für ganze Zahlen: Fließkomma lehnt er ab, große Ganzzahlen bleiben genau. Alle
## Rechnungen sind Ganzzahl-Arithmetik. Headless aufrufbar über `tools/test-messung/auswerten.gd`.
class_name LwmeAuswertung
extends RefCounted

## Sekunden je Tag.
const TAG_S: int = 86_400
## Status 0 (bewertet) und 3 (bewertet, mit Kauf im Fenster).
const STATUS_BEWERTET: int = 0
const STATUS_MIT_KAUF: int = 3
## Vergleichscode „Gegenrichtung“ (Nebenwert `gegenrichtung_n`).
const VERGLEICH_GEGENRICHTUNG: int = 2
## Größte Ziffernzahl einer Ganzzahl im Text (bleibt sicher unter 2^63).
const ZIFFERN_MAX: int = 18


## Eine gelesene Messung.
class Messung:
	extends RefCounted
	var person: String = ""
	var erzeugt_utc_s: int = 0
	var erzeugt_offset_min: int = 0
	var builds: Array = []
	var test_tage: int = 0
	var start_utc_s: int = 0
	var start_offset_min: int = 0
	var weltwechsel: Array = []
	## Besuchssätze als `[wand_utc_s, offset_min, build, hub_pm, regionen]`.
	var besuche: Array = []
	## Eingriffssätze als `[id, art, status, sp, se, vergleich, abstand, vollstaendig, build]` (`null` bei Status 1, 2).
	var eingriffe: Array = []
	var verworfen: Dictionary = {}


## Trefferquote einer Runde samt Nebenwerten.
class Quote:
	extends RefCounted
	## Sätze mit Status 0.
	var bewertet_n: int = 0
	## Davon mit gleichem Vorzeichen von `sp` und `se`.
	var treffer_n: int = 0
	## `⌊1000 · treffer_n / bewertet_n⌋`; −1 bei „keine Daten“.
	var quote_pm: int = -1
	## Status 0 mit `vergleich` = 2.
	var gegenrichtung_n: int = 0
	## Status 0 mit `abstand` = 0.
	var stufe_genau_n: int = 0
	## Status 0 mit `vollstaendig` = 0.
	var unvollstaendig_n: int = 0
	## Sätze mit Status 3, getrennt ausgewiesen (zählen nicht für die Quote).
	var mit_kauf_n: int = 0
	## Davon mit gleichem Vorzeichen.
	var mit_kauf_treffer_n: int = 0

	## true ohne bewerteten Satz.
	func keine_daten() -> bool:
		return bewertet_n == 0

	## „keine Daten“ oder die Quote mit Promillezeichen.
	func als_text() -> String:
		return "keine Daten" if keine_daten() else "%d ‰" % quote_pm


## Werte einer Runde (eines Builds).
class Runde:
	extends RefCounted
	var rueckkehr_tage: int = 0
	var quote: Quote = null


## Liest einen `LWME`-Text; `null`, wenn er kein gültiger Text der Version 1 ist.
static func lesen(text: String) -> Messung:
	var leser: _Leser = _Leser.new(text)
	var wert: Variant = leser.wert()
	if leser.fehler or not leser.am_ende() or not (wert is Dictionary):
		return null
	var d: Dictionary = wert
	if d.get("fmt") != 1:
		return null
	var m: Messung = Messung.new()
	var erzeugt: Variant = d.get("erzeugt")
	var start: Variant = d.get("start")
	if not (d.get("person") is String and erzeugt is Array and start is Array and d.get("builds") is Array \
			and d.get("test_tage") is int and d.get("besuche") is Array and d.get("eingriffe") is Array):
		return null
	if (erzeugt as Array).size() != 2 or (start as Array).size() != 2:
		return null
	m.person = d["person"]
	m.erzeugt_utc_s = erzeugt[0]
	m.erzeugt_offset_min = erzeugt[1]
	m.builds = d["builds"]
	m.test_tage = d["test_tage"]
	m.start_utc_s = start[0]
	m.start_offset_min = start[1]
	m.weltwechsel = d.get("weltwechsel", [])
	m.besuche = d["besuche"]
	m.eingriffe = d["eingriffe"]
	m.verworfen = d.get("verworfen", {})
	return m


## `tag_lokal = ⌊(wand_utc_s + offset_min · 60) / 86 400⌋` (abrundend, auch für negative Summen).
static func tag_lokal(wand_utc_s: int, offset_min: int) -> int:
	var s: int = wand_utc_s + offset_min * 60
	return -((-s + TAG_S - 1) / TAG_S) if s < 0 else s / TAG_S


## `testtag = tag_lokal − tag_lokal(start) + 1`.
static func testtag(wand_utc_s: int, offset_min: int, start_utc_s: int, start_offset_min: int) -> int:
	return tag_lokal(wand_utc_s, offset_min) - tag_lokal(start_utc_s, start_offset_min) + 1


## Rückkehr-Tage über [param messungen] derselben Person: verschiedene Testtage 2 bis [param n] mit einem Besuch, dessen
## Build in [param runde] liegt (leer: alle Builds), gemessen ab dem frühesten Start (Edge Case „Tab und App“).
static func rueckkehr_tage(messungen: Array, n: int, runde: PackedStringArray = PackedStringArray()) -> int:
	if messungen.is_empty():
		return 0
	var start_tag: int = _start_tag(messungen)
	var tage: Dictionary = {}
	for m: Messung in messungen:
		if m.besuche.is_empty():
			continue
		for b: Array in m.besuche:
			if not _in_runde(m, b[2], runde):
				continue
			var t: int = tag_lokal(b[0], b[1]) - start_tag + 1
			if t >= 2 and t <= n:
				tage[t] = true
	return tage.size()


## Rückkehr-Tage je Person (Schlüssel `person`) über alle [param texte]; ungültige Texte zählen nicht.
static func rueckkehr_je_person(texte: Array[String], n: int) -> Dictionary:
	var gruppen: Dictionary = _je_person(texte)
	var aus: Dictionary = {}
	for person: String in gruppen:
		aus[person] = rueckkehr_tage(gruppen[person], n)
	return aus


## Trefferquote und Nebenwerte über die Eingriffssätze von [param messungen] mit Build in [param runde] (leer: alle).
## Nur Status 0 zählt für die Quote; Status 3 steht getrennt; Status 1 und 2 zählen nicht.
static func quote(messungen: Array, runde: PackedStringArray = PackedStringArray()) -> Quote:
	var q: Quote = Quote.new()
	for m: Messung in messungen:
		for e: Array in m.eingriffe:
			if not _in_runde(m, e[8], runde):
				continue
			var status: int = e[2]
			if status == STATUS_MIT_KAUF:
				q.mit_kauf_n += 1
				q.mit_kauf_treffer_n += 1 if _treffer(e) else 0
			elif status == STATUS_BEWERTET:
				q.bewertet_n += 1
				q.treffer_n += 1 if _treffer(e) else 0
				q.gegenrichtung_n += 1 if e[5] == VERGLEICH_GEGENRICHTUNG else 0
				q.stufe_genau_n += 1 if e[6] == 0 else 0
				q.unvollstaendig_n += 1 if e[7] == 0 else 0
	if q.bewertet_n > 0:
		q.quote_pm = 1000 * q.treffer_n / q.bewertet_n
	return q


## Je Build-Kennung (in der Reihenfolge des ersten Auftretens) eine [Runde] über [param messungen] derselben Person.
static func runden(messungen: Array, n: int) -> Dictionary:
	var aus: Dictionary = {}
	for m: Messung in messungen:
		for k: Variant in m.builds:
			if aus.has(k):
				continue
			var r: Runde = Runde.new()
			var nur: PackedStringArray = PackedStringArray([k as String])
			r.rueckkehr_tage = rueckkehr_tage(messungen, n, nur)
			r.quote = quote(messungen, nur)
			aus[k] = r
	return aus


static func _treffer(e: Array) -> bool:
	return signi(e[3] as int) == signi(e[4] as int)


static func _in_runde(m: Messung, build: Variant, runde: PackedStringArray) -> bool:
	if runde.is_empty():
		return true
	if not (build is int) or build < 0 or build >= m.builds.size():
		return false
	return runde.has(m.builds[build] as String)


static func _start_tag(messungen: Array) -> int:
	var frueh: Messung = messungen[0]
	for m: Messung in messungen:
		if m.start_utc_s < frueh.start_utc_s:
			frueh = m
	return tag_lokal(frueh.start_utc_s, frueh.start_offset_min)


static func _je_person(texte: Array[String]) -> Dictionary:
	var gruppen: Dictionary = {}
	for t: String in texte:
		var m: Messung = lesen(t)
		if m == null:
			continue
		if not gruppen.has(m.person):
			gruppen[m.person] = []
		(gruppen[m.person] as Array).append(m)
	return gruppen


# Kleiner JSON-Leser: Objekt, Liste, Text, ganze Zahl, `null`; kein Fließkomma, keine Wahrheitswerte.
class _Leser:
	extends RefCounted
	var fehler: bool = false
	var _t: String = ""
	var _i: int = 0

	func _init(text: String) -> void:
		_t = text

	func am_ende() -> bool:
		_leer()
		return _i >= _t.length()

	func wert() -> Variant:
		_leer()
		if _i >= _t.length():
			fehler = true
			return null
		var c: String = _t[_i]
		if c == "{":
			return _objekt()
		if c == "[":
			return _liste()
		if c == "\"":
			return _text()
		if c == "n" and _t.substr(_i, 4) == "null":
			_i += 4
			return null
		if c == "-" or c.is_valid_int():
			return _zahl()
		fehler = true
		return null

	func _objekt() -> Dictionary:
		var d: Dictionary = {}
		_i += 1
		_leer()
		if _zeichen("}"):
			return d
		while not fehler:
			_leer()
			if _i >= _t.length() or _t[_i] != "\"":
				fehler = true
				break
			var k: String = _text()
			_leer()
			if not _zeichen(":"):
				fehler = true
				break
			d[k] = wert()
			_leer()
			if _zeichen("}"):
				break
			if not _zeichen(","):
				fehler = true
		return d

	func _liste() -> Array:
		var a: Array = []
		_i += 1
		_leer()
		if _zeichen("]"):
			return a
		while not fehler:
			a.append(wert())
			_leer()
			if _zeichen("]"):
				break
			if not _zeichen(","):
				fehler = true
		return a

	func _text() -> String:
		var aus: String = ""
		_i += 1
		while _i < _t.length():
			var c: String = _t[_i]
			_i += 1
			if c == "\"":
				return aus
			if c == "\\":
				if _i >= _t.length():
					break
				var e: String = _t[_i]
				_i += 1
				if e == "u" and _i + 4 <= _t.length():
					aus += String.chr(_t.substr(_i, 4).hex_to_int())
					_i += 4
				elif e in ["\"", "\\", "/"]:
					aus += e
				elif e == "n":
					aus += "\n"
				elif e == "t":
					aus += "\t"
				else:
					break
			else:
				aus += c
		fehler = true
		return aus

	func _zahl() -> Variant:
		var anfang: int = _i
		if _t[_i] == "-":
			_i += 1
		var ziffern: int = 0
		while _i < _t.length() and _t[_i].is_valid_int():
			_i += 1
			ziffern += 1
		if ziffern == 0 or ziffern > ZIFFERN_MAX or (_i < _t.length() and _t[_i] in [".", "e", "E"]):
			fehler = true
			return null
		return _t.substr(anfang, _i - anfang).to_int()

	func _zeichen(c: String) -> bool:
		if _i < _t.length() and _t[_i] == c:
			_i += 1
			return true
		return false

	func _leer() -> void:
		while _i < _t.length() and _t[_i] in [" ", "\n", "\r", "\t"]:
			_i += 1
