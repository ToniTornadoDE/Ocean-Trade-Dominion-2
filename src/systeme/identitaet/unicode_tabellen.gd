## Unveränderliche Tabellen des Namensvergleichs (ADR-0011 §4), gelesen aus `assets/data/text/unicode_namen.json`, das
## `tools/unicode/tabellen_erzeugen.py` erzeugt. Alle Zahlen sind Codepunkte als Ganzzahlen. [method aus_text] prüft
## Kopf und Form als Klasse A (ADR-0004); bei einem Fehler gibt es keine Tabellen.
class_name UnicodeTabellen
extends RefCounted

## Größter Codepunkt, den die Prüfung annimmt.
const CODEPUNKT_MAX: int = 0x10FFFF
## Verschiebung des ersten Zeichens im Schlüssel von [member zusammensetzung].
const PAAR_SHIFT: int = 21
const SCHLUESSEL_KOPF: StringName = &"unicode_version"
const SCHLUESSEL_ERLAUBT: StringName = &"erlaubt"
const SCHLUESSEL_ZERLEGUNG: StringName = &"zerlegung"
const SCHLUESSEL_CCC: StringName = &"ccc"
const SCHLUESSEL_ZUSAMMENSETZUNG: StringName = &"zusammensetzung"
const SCHLUESSEL_CASEFOLD: StringName = &"casefold"


## Ergebnis von [method aus_text].
class Pruefung extends RefCounted:
	## Namen der verletzten Schlüssel; leer heißt gültig.
	var fehler: Array[StringName] = []
	## Die Tabellen; `null` bei einem Fehler.
	var tabellen: UnicodeTabellen = null

	## Wahr, wenn kein Fehler vorliegt.
	func ok() -> bool:
		return fehler.is_empty()


## Von Python gemeldete Unicode-Version (Kopf der Datei).
var unicode_version: String = ""
## Erlaubte Bereiche: `erlaubt_von[i]` bis `erlaubt_bis[i]` (beide eingeschlossen), aufsteigend.
var erlaubt_von: PackedInt32Array = PackedInt32Array()
var erlaubt_bis: PackedInt32Array = PackedInt32Array()
## Volle kanonische Zerlegung je Codepunkt; fehlt ein Codepunkt, zerlegt er sich nicht.
var zerlegung: Dictionary[int, PackedInt32Array] = {}
## Klasse `ccc` ungleich 0 je Codepunkt; fehlt ein Codepunkt, ist sie 0.
var ccc: Dictionary[int, int] = {}
## Zusammensetzung: Schlüssel `(erstes << PAAR_SHIFT) | zweites`, Wert der zusammengesetzte Codepunkt.
var zusammensetzung: Dictionary[int, int] = {}
## Volles Casefolding (Status C und F) je Codepunkt; fehlt ein Codepunkt, faltet er sich zu sich selbst.
var casefold: Dictionary[int, PackedInt32Array] = {}


## Liest und prüft die Tabellen aus [param text]. Bei jedem Fehler ist [member Pruefung.tabellen] `null`.
static func aus_text(text: String) -> Pruefung:
	var p: Pruefung = Pruefung.new()
	var daten: Variant = JSON.parse_string(text)
	if not daten is Dictionary:
		p.fehler.append(&"datei")
		return p
	var d: Dictionary = daten as Dictionary
	var t: UnicodeTabellen = UnicodeTabellen.new()
	var version: Variant = d.get(String(SCHLUESSEL_KOPF))
	if not version is String or (version as String).is_empty():
		p.fehler.append(SCHLUESSEL_KOPF)
	else:
		t.unicode_version = version as String
	if not _bereiche_lesen(d.get(String(SCHLUESSEL_ERLAUBT)), t):
		p.fehler.append(SCHLUESSEL_ERLAUBT)
	if not _liste_lesen(d.get(String(SCHLUESSEL_ZERLEGUNG)), t.zerlegung):
		p.fehler.append(SCHLUESSEL_ZERLEGUNG)
	if not _ccc_lesen(d.get(String(SCHLUESSEL_CCC)), t):
		p.fehler.append(SCHLUESSEL_CCC)
	if not _paare_lesen(d.get(String(SCHLUESSEL_ZUSAMMENSETZUNG)), t):
		p.fehler.append(SCHLUESSEL_ZUSAMMENSETZUNG)
	if not _liste_lesen(d.get(String(SCHLUESSEL_CASEFOLD)), t.casefold):
		p.fehler.append(SCHLUESSEL_CASEFOLD)
	if p.fehler.is_empty():
		p.tabellen = t
	return p


# Wahr, wenn [param wert] eine ganze Zahl von 0 bis CODEPUNKT_MAX ist (JSON liefert Zahlen als float).
static func _codepunkt(wert: Variant) -> bool:
	if not (wert is float or wert is int):
		return false
	var z: float = float(wert)
	return z == floorf(z) and z >= 0.0 and z <= float(CODEPUNKT_MAX)


static func _bereiche_lesen(roh: Variant, t: UnicodeTabellen) -> bool:
	if not roh is Array or (roh as Array).is_empty():
		return false
	var letzte: int = -1
	for eintrag: Variant in roh as Array:
		if not eintrag is Array or (eintrag as Array).size() != 2:
			return false
		var e: Array = eintrag as Array
		if not _codepunkt(e[0]) or not _codepunkt(e[1]) or int(e[0]) > int(e[1]) or int(e[0]) <= letzte:
			return false
		t.erlaubt_von.append(int(e[0]))
		t.erlaubt_bis.append(int(e[1]))
		letzte = int(e[1])
	return true


# Liest [[cp, [cp, ...]], ...] in [param ziel]; die Folge ist nicht leer, doppelte Schlüssel sind ein Fehler.
static func _liste_lesen(roh: Variant, ziel: Dictionary[int, PackedInt32Array]) -> bool:
	if not roh is Array:
		return false
	for eintrag: Variant in roh as Array:
		if not eintrag is Array or (eintrag as Array).size() != 2 or not _codepunkt((eintrag as Array)[0]):
			return false
		var folge: Variant = (eintrag as Array)[1]
		if not folge is Array or (folge as Array).is_empty():
			return false
		var cps: PackedInt32Array = PackedInt32Array()
		for cp: Variant in folge as Array:
			if not _codepunkt(cp):
				return false
			cps.append(int(cp))
		var schluessel: int = int((eintrag as Array)[0])
		if ziel.has(schluessel):
			return false
		ziel[schluessel] = cps
	return true


static func _ccc_lesen(roh: Variant, t: UnicodeTabellen) -> bool:
	if not roh is Array:
		return false
	for eintrag: Variant in roh as Array:
		if not eintrag is Array or (eintrag as Array).size() != 2:
			return false
		var e: Array = eintrag as Array
		if not _codepunkt(e[0]) or not _codepunkt(e[1]) or int(e[1]) < 1 or int(e[1]) > 254 or t.ccc.has(int(e[0])):
			return false
		t.ccc[int(e[0])] = int(e[1])
	return true


static func _paare_lesen(roh: Variant, t: UnicodeTabellen) -> bool:
	if not roh is Array:
		return false
	for eintrag: Variant in roh as Array:
		if not eintrag is Array or (eintrag as Array).size() != 3:
			return false
		var e: Array = eintrag as Array
		if not _codepunkt(e[0]) or not _codepunkt(e[1]) or not _codepunkt(e[2]):
			return false
		var schluessel: int = (int(e[0]) << PAAR_SHIFT) | int(e[1])
		if t.zusammensetzung.has(schluessel):
			return false
		t.zusammensetzung[schluessel] = int(e[2])
	return true
