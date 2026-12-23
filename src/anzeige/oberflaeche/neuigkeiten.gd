## Versionen des Spiels mit ihren Neuigkeiten (einstieg/022; GDD Einstieg Regel 14, ADR-0012 §1).
##
## `assets/data/darstellung/neuigkeiten.json` ist die einzige Quelle der Version: Der oberste Eintrag ist die aktuelle.
## Schema: `{"v": 1, "versionen": [{"version": "0.1.0", "datum": "2026-12-23", "neu": [{"titel", "text"}],
## "behoben": [Text]}]}`, neueste Version oben, je Version mindestens ein Punkt. Dieselben Regeln prüft vor dem Export
## `tools/build/version_pruefen.py`.
class_name Neuigkeiten
extends RefCounted

## Pfad der Datei.
const DATEI: String = "res://assets/data/darstellung/neuigkeiten.json"
## Version des Schemas.
const SCHEMA: int = 1


## Eine Version des Spiels.
class Version extends RefCounted:
	## Nummer, etwa `0.1.0`.
	var nummer: String = ""
	## Tag der Veröffentlichung.
	var jahr: int = 0
	## Monat 1 bis 12.
	var monat: int = 0
	## Tag im Monat.
	var tag: int = 0
	## Neue Dinge, je `[titel, text]`.
	var neu: Array[PackedStringArray] = []
	## Behobene Fehler, je ein Satz.
	var behoben: PackedStringArray = PackedStringArray()


## Alle Versionen, neueste zuerst; nie leer.
var versionen: Array[Version] = []


## Liest [param roh]; `null` bei ungültigem Inhalt.
static func aus_text(roh: String) -> Neuigkeiten:
	var json := JSON.new()
	if json.parse(roh) != OK or not json.data is Dictionary:
		return null
	var d: Dictionary = json.data
	if d.get("v") != float(SCHEMA) or not d.get("versionen") is Array or (d["versionen"] as Array).is_empty():
		return null
	var n := Neuigkeiten.new()
	for eintrag: Variant in d["versionen"]:
		var v: Version = _version(eintrag)
		if v == null or (not n.versionen.is_empty() and vergleichen(n.versionen.back().nummer, v.nummer) <= 0):
			return null
		n.versionen.append(v)
	return n


## Nummer der aktuellen Version.
func aktuelle() -> String:
	return versionen[0].nummer


## Die Versionen nach [param gesehen], neueste zuerst; ohne gültigen Wert nur die aktuelle.
func seit(gesehen: String) -> Array[Version]:
	if not ist_nummer(gesehen):
		return [versionen[0]]
	return versionen.filter(func(v: Version) -> bool: return vergleichen(v.nummer, gesehen) > 0)


## `true`, wenn [param nummer] drei Zahlen ohne führende Null trägt (`0.1.0`).
static func ist_nummer(nummer: String) -> bool:
	return not _zahlen(nummer).is_empty()


## 1, wenn [param a] neuer ist als [param b], -1, wenn älter, sonst 0. Verglichen wird als Zahl; eine ungültige Nummer
## liegt unter jeder gültigen.
static func vergleichen(a: String, b: String) -> int:
	var za: PackedInt64Array = _zahlen(a)
	var zb: PackedInt64Array = _zahlen(b)
	if za.is_empty() or zb.is_empty():
		return signi(za.size() - zb.size())
	for i: int in za.size():
		if za[i] != zb[i]:
			return 1 if za[i] > zb[i] else -1
	return 0


static func _zahlen(nummer: String) -> PackedInt64Array:
	var teile: PackedStringArray = nummer.split(".")
	var zahlen := PackedInt64Array()
	if teile.size() != 3:
		return zahlen
	for t: String in teile:
		if not t.is_valid_int() or str(t.to_int()) != t or t.to_int() < 0:
			return PackedInt64Array()
		zahlen.append(t.to_int())
	return zahlen


static func _version(roh: Variant) -> Version:
	if not roh is Dictionary:
		return null
	var d: Dictionary = roh
	if not d.get("version") is String or not ist_nummer(d["version"]) or not d.get("datum") is String \
			or not d.get("neu") is Array or not d.get("behoben") is Array:
		return null
	var v := Version.new()
	v.nummer = d["version"]
	var datum: PackedStringArray = (d["datum"] as String).split("-")
	if datum.size() != 3 or not (d["datum"] as String).length() == 10:
		return null
	v.jahr = datum[0].to_int()
	v.monat = datum[1].to_int()
	v.tag = datum[2].to_int()
	if "%04d-%02d-%02d" % [v.jahr, v.monat, v.tag] != d["datum"] or v.monat < 1 or v.monat > 12 or v.tag < 1 or v.tag > 31:
		return null
	for punkt: Variant in d["neu"]:
		if not punkt is Dictionary or not _ist_text(punkt.get("titel")) or not _ist_text(punkt.get("text")):
			return null
		v.neu.append(PackedStringArray([punkt["titel"], punkt["text"]]))
	for satz: Variant in d["behoben"]:
		if not _ist_text(satz):
			return null
		v.behoben.append(satz)
	return v if not v.neu.is_empty() or not v.behoben.is_empty() else null


static func _ist_text(wert: Variant) -> bool:
	return wert is String and not (wert as String).strip_edges().is_empty()
