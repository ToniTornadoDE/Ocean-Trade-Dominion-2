## Infokarte einer fremden Linie (Entscheidungs-Oberfläche Story 018; GDD Regel 8, Zeile „Fremde Linie“; KI-Reederei,
## UI Requirements „Fremde Linie antippen“ und AC-47; TR-oberflaeche-001). Ebene 1 auf den Treffer „fremde Linie“:
## Name der Reederei (`ki_name`), Hafenfolge, Takt, Schiffszahl und der feste Satz der KI-Reederei. Keine Knöpfe, keine
## Kommandos, keine Prognose (Control Manifest: Forbidden); die Karte zählt mit Playwright 0 Elemente der Rolle
## `button`, darum trägt die Karte nur [Label]-Knoten (AccessKit-Rolle statischer Text) und nimmt keinen Fokus.
##
## Liest über einen injizierten Leser `Callable(snapshot: Snapshot) -> InfokarteFremdeLinie.Daten` aus der Lesesicht
## der KI-Reederei und des Liniennetzes. Wortlaute aus [Texte] (Abschnitt `infokarte` in
## `assets/data/darstellung/schiffs_panel.json`). Keine Animation, kein `_process`, kein Ton.
##
## Knotennamen: `Titel`, `Haefen`, `Takt`, `Schiffe`, `Satz`.
class_name InfokarteFremdeLinie
extends VBoxContainer


## Werte eines Bildes.
class Daten extends RefCounted:
	## Linien-ID der fremden Linie.
	var linie_id: int = 0
	## Name der Reederei (`ki_name`).
	var ki_name: String = ""
	## Hafennamen in Reihenfolge der Linie.
	var haefen: PackedStringArray = PackedStringArray()
	## Takt in Stunden.
	var takt_h: int = 0
	## Schiffszahl der Linie.
	var schiffe: int = 0


## Wortlaute aus dem Abschnitt `infokarte` der Wertedatei.
class Texte extends RefCounted:
	## Pfad der Wertedatei.
	const DATEI: String = "res://assets/data/darstellung/schiffs_panel.json"
	## Pflichtschlüssel unter `infokarte`.
	const SCHLUESSEL: Array[String] = ["titel", "trenner", "takt", "schiffe", "schiffe_eins", "satz"]
	## Texte je Schlüssel.
	var t: Dictionary[String, String] = {}

	## Liest die Werte aus JSON; `null` bei fehlendem Schlüssel oder ungültigem Inhalt.
	static func aus_text(roh: String) -> Texte:
		var daten: Variant = JSON.parse_string(roh)
		if not daten is Dictionary:
			return null
		return aus_dict(daten as Dictionary)

	## Liest die Werte aus einem Dictionary mit dem Abschnitt `infokarte`; `null` bei Fehlern.
	static func aus_dict(d: Dictionary) -> Texte:
		if not d.get("infokarte") is Dictionary:
			return null
		var w: Texte = Texte.new()
		for s: String in SCHLUESSEL:
			if not d["infokarte"].get(s) is String:
				return null
			w.t[s] = d["infokarte"][s]
		return w

	## Setzt [param werte] in den Text des Schlüssels [param s] ein.
	func f(s: String, werte: Dictionary = {}) -> String:
		return t[s].format(werte)


var _werte: ErgebniskarteWerte
var _texte: Texte
var _leser: Callable
var _snapshot_id: int = -1


## [param werte]: Farben und Größen; [param texte]: Wortlaute; [param leser]: `Callable(Snapshot) -> Daten` (optional).
func _init(werte: ErgebniskarteWerte, texte: Texte, leser: Callable = Callable()) -> void:
	_werte = werte
	_texte = texte
	_leser = leser
	name = "InfokarteFremdeLinie"
	focus_mode = Control.FOCUS_NONE
	add_theme_constant_override(&"separation", werte.spalt)


## Liest das Bild [param snapshot] über den Leser und zeigt es; bei unveränderter Snapshot-ID nichts.
func aktualisieren(snapshot: Snapshot) -> void:
	if snapshot == null or snapshot.snapshot_id == _snapshot_id or not _leser.is_valid():
		return
	_snapshot_id = snapshot.snapshot_id
	zeigen(_leser.call(snapshot) as Daten)


## Baut die Lesezeilen aus [param d] neu auf; nur Labels, keine Knöpfe.
func zeigen(d: Daten) -> void:
	for kind: Node in get_children():
		remove_child(kind)
		kind.queue_free()
	_label("Titel", _texte.f("titel", {"name": d.ki_name}), _werte.groesse_satz, _werte.schrift)
	_label("Haefen", _texte.t["trenner"].join(d.haefen), _werte.groesse_satz, _werte.schrift)
	_label("Takt", _texte.f("takt", {"h": d.takt_h}), _werte.groesse_satz, _werte.schrift)
	_label("Schiffe", _texte.f("schiffe_eins" if d.schiffe == 1 else "schiffe", {"n": d.schiffe}), _werte.groesse_satz, _werte.schrift)
	_label("Satz", _texte.f("satz"), _werte.groesse_klein, _werte.schrift_leise)


func _label(knoten: String, text: String, groesse: int, farbe: Color) -> void:
	var l: Label = Label.new()
	l.name = knoten
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.focus_mode = Control.FOCUS_NONE
	l.add_theme_font_size_override(&"font_size", groesse)
	l.add_theme_color_override(&"font_color", farbe)
	add_child(l)
