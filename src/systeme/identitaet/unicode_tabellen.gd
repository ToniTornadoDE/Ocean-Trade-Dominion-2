## Unveränderliche Tabellen des Namensvergleichs (ADR-0011 §4), gelesen aus `assets/data/text/unicode_namen.json`, das
## `tools/unicode/tabellen_erzeugen.py` erzeugt. Alle Zahlen sind Codepunkte als Ganzzahlen, in der Datei als Zahl-Text ("97"), gelesen mit [method Ganzzahl.lesen] wie die Weltdaten (ADR-0004 §2, kein Fließkomma). [method aus_text] prüft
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


# Der Codepunkt aus dem Zahl-Text [param wert] (0 bis CODEPUNKT_MAX); -1, wenn [param wert] keine Ganzzahl nach der
# Grammatik der Weltdaten ist oder außerhalb liegt.
static func _codepunkt(wert: Variant) -> int:
	var g: GanzzahlErgebnis = Ganzzahl.lesen(wert)
	if not g.ok or g.wert < 0 or g.wert > CODEPUNKT_MAX:
		return -1
	return g.wert


static func _bereiche_lesen(roh: Variant, t: UnicodeTabellen) -> bool:
	if not roh is Array or (roh as Array).is_empty():
		return false
	var letzte: int = -1
	for eintrag: Variant in roh as Array:
		if not eintrag is Array or (eintrag as Array).size() != 2:
			return false
		var e: Array = eintrag as Array
		var von: int = _codepunkt(e[0])
		var bis: int = _codepunkt(e[1])
		if von < 0 or bis < 0 or von > bis or von <= letzte:
			return false
		t.erlaubt_von.append(von)
		t.erlaubt_bis.append(bis)
		letzte = bis
	return true


# Liest [[cp, [cp, ...]], ...] in [param ziel]; die Folge ist nicht leer, doppelte Schlüssel sind ein Fehler.
static func _liste_lesen(roh: Variant, ziel: Dictionary[int, PackedInt32Array]) -> bool:
	if not roh is Array:
		return false
	for eintrag: Variant in roh as Array:
		if not eintrag is Array or (eintrag as Array).size() != 2:
			return false
		var schluessel: int = _codepunkt((eintrag as Array)[0])
		var folge: Variant = (eintrag as Array)[1]
		if schluessel < 0 or not folge is Array or (folge as Array).is_empty() or ziel.has(schluessel):
			return false
		var cps: PackedInt32Array = PackedInt32Array()
		for cp: Variant in folge as Array:
			var wert: int = _codepunkt(cp)
			if wert < 0:
				return false
			cps.append(wert)
		ziel[schluessel] = cps
	return true


static func _ccc_lesen(roh: Variant, t: UnicodeTabellen) -> bool:
	if not roh is Array:
		return false
	for eintrag: Variant in roh as Array:
		if not eintrag is Array or (eintrag as Array).size() != 2:
			return false
		var e: Array = eintrag as Array
		var cp: int = _codepunkt(e[0])
		var klasse: int = _codepunkt(e[1])
		if cp < 0 or klasse < 1 or klasse > 254 or t.ccc.has(cp):
			return false
		t.ccc[cp] = klasse
	return true


static func _paare_lesen(roh: Variant, t: UnicodeTabellen) -> bool:
	if not roh is Array:
		return false
	for eintrag: Variant in roh as Array:
		if not eintrag is Array or (eintrag as Array).size() != 3:
			return false
		var e: Array = eintrag as Array
		var erstes: int = _codepunkt(e[0])
		var zweites: int = _codepunkt(e[1])
		var ergebnis: int = _codepunkt(e[2])
		if erstes < 0 or zweites < 0 or ergebnis < 0:
			return false
		var schluessel: int = (erstes << PAAR_SHIFT) | zweites
		if t.zusammensetzung.has(schluessel):
			return false
		t.zusammensetzung[schluessel] = ergebnis
	return true
