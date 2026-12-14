## Geprüfte Regeldaten von Ereignisse (klein) (Ereignisse Story 001, TR-ereignisse-005, ADR-0004 Abschnitte 1 und 5).
## Schreibgeschütztes Objekt: Es gibt keinen Setter, der `RegeldatenLader` baut es einmal aus geprüften Werten.
## Alle Werte stammen aus dem Abschnitt `ereignisse`, nie aus Literalen im Code.
class_name EreignisRegeln
extends RefCounted

## Abstand zwischen Ankündigung und Beginn in Sekunden.
var vorlauf_s: int:
	get:
		return _vorlauf_s
## Zeit, die ein beendetes Ereignis in der Lesesicht bleibt, in Sekunden.
var nachlauf_s: int:
	get:
		return _nachlauf_s
## Mittlerer Abstand zwischen zwei Planungen in Sekunden.
var ereignis_takt_s: int:
	get:
		return _ereignis_takt_s
## Streuung des Abstands in Promille.
var streu_pm: int:
	get:
		return _streu_pm

var _vorlauf_s: int = 0
var _nachlauf_s: int = 0
var _ereignis_takt_s: int = 0
var _streu_pm: int = 0
var _anlaesse: Array[Dictionary] = []
var _art_ids: Dictionary = {}


## Baut das Objekt aus dem Ergebnis von `EreignisRegelnPruefung.lesen` (geprüfte Ganzzahlen). Die Anlässe werden in
## Schlüsselreihenfolge (UTF-8-Bytes) gehalten, Grundlage für `kum` (Story 005).
func _init(gelesen: Dictionary = {}) -> void:
	if gelesen.is_empty():
		return
	var kopf: Dictionary = gelesen["kopf"] as Dictionary
	_vorlauf_s = kopf[&"vorlauf_s"]
	_nachlauf_s = kopf[&"nachlauf_s"]
	_ereignis_takt_s = kopf[&"ereignis_takt_s"]
	_streu_pm = kopf[&"streu_pm"]
	for a: Variant in gelesen["anlaesse"] as Array:
		_anlaesse.append((a as Dictionary).duplicate())
	_anlaesse.sort_custom(_schluessel_kleiner)
	_art_ids = (gelesen.get("arten", {}) as Dictionary).duplicate()


## Ereignisart-ID (Zufall und Strom) der Art [param art]; -1, wenn die Regeldatei sie nicht führt.
func art_id(art: StringName) -> int:
	return _art_ids.get(art, -1) as int


## Anzahl der Anlässe.
func anlass_zahl() -> int:
	return _anlaesse.size()


## Anlass an Stelle `i` in Schlüsselreihenfolge als frische Kopie. Felder: `schluessel`, `name_key`, `richtung`,
## `f_min`, `f_max`, `f_schritt`, `d_min`, `d_max`, `d_schritt`, `gewicht` (Texte und Ganzzahlen). Leer bei `i` außerhalb.
func anlass(i: int) -> Dictionary:
	if i < 0 or i >= _anlaesse.size():
		return {}
	return _anlaesse[i].duplicate()


## Summe der Gewichte G.
func gewicht_summe() -> int:
	var summe: int = 0
	for a: Dictionary in _anlaesse:
		summe += a["gewicht"] as int
	return summe


static func _schluessel_kleiner(a: Dictionary, b: Dictionary) -> bool:
	return WertbaumKodierer.bytes_kleiner((a["schluessel"] as String).to_utf8_buffer(), (b["schluessel"] as String).to_utf8_buffer())
