## Zeichenknoten des Grundsätze-Blatts (EO Story 015; UX-Spec `design/ux/kontor.md`, Zone „Grundsätze-Blatt“).
##
## Einfacher Knoten über der Logik [GrundsaetzeBlatt]: Titel und Lesezeilen, die Reiter als Zeile eigener Knöpfe, je Wahl
## ein Feld (Name; „gilt jetzt“, Grund oder Prognose-Zeile), Platz bis zum größten Reiter, damit beim Wechsel nichts
## springt, und „Grundsatz setzen“. Der Knoten hält außer Prognose-Text und Zeit der Wahl keinen Zustand; bestehende
## Knöpfe bleiben über neue Snapshots stehen ([KnotenAbgleich]).
##
## Knotennamen: `Titel`, `Rolle` mit `Kopf0` …, `Reiter` mit `Reiter0` …, `Feld0` …, `Platz0` …, `Setzen`.
class_name EoGrundsaetzeBlattKnoten
extends VBoxContainer

var _blatt: GrundsaetzeBlatt
var _zeit_ms: Callable
var _masse: OberflaecheMasse
var _zeile_h: float
var _groesse_lese: int = 0
var _prognose_text: String = ""
var _gewaehlt_ms: int = 0
var _nachweis: EoHinweisZeile = null


## [param blatt]: geöffnete Logik. [param zeit_ms]: `func() -> int`. [param masse] gibt Reitern `pille_h` und dem
## Primärknopf `knopf_h`; [param zeile_h] ist die Feldhöhe samt der Lücke darunter (GDD `bedien_h`).
## [param groesse_lese] ist die Schriftgröße der Lesezeilen im Kopf (Nebentext; 0: die des Themes).
func _init(blatt: GrundsaetzeBlatt, zeit_ms: Callable, masse: OberflaecheMasse, zeile_h: float,
		groesse_lese: int = 0) -> void:
	name = "GrundsaetzeBlatt"
	_blatt = blatt
	_zeit_ms = zeit_ms
	_masse = masse
	_zeile_h = zeile_h
	_groesse_lese = groesse_lese
	alignment = BoxContainer.ALIGNMENT_END
	add_theme_constant_override(&"separation", int(masse.luecke))
	zeichnen()


## Je Bild: zeichnet den Stand der Logik.
func aktualisieren(_snapshot: Snapshot) -> void:
	zeichnen()


## Hängt [param zeile] („Ohne eigenen Nachweis“) als unterste Lesezeile des Kopfs ein (UX `kontor.md`, „Grenze erreicht“).
func nachweis_hinweis_setzen(zeile: EoHinweisZeile) -> void:
	_nachweis = zeile
	zeichnen()


## Die Zeile „Ohne eigenen Nachweis“; `null`, wenn keine eingehängt ist.
func nachweis_hinweis() -> EoHinweisZeile:
	return _nachweis


## Zeit der letzten Wahl in ms, für „wird gerechnet“ der Prognose-Zeile.
func gewaehlt_ms() -> int:
	return _gewaehlt_ms


## Text der Prognose-Zeile am gewählten Feld (von der Wurzel aus [PrognoseZeile] gesetzt).
func prognose_text_setzen(text: String) -> void:
	_prognose_text = text


## Zeichnet Kopf, Reiter, Felder und Knopf aus dem Blatt.
func zeichnen() -> void:
	var ab := KnotenAbgleich.new(self)
	_label(ab, "Titel", _blatt.titel())
	var kopf: PackedStringArray = _blatt.kopf_zeilen()
	# Titel, Reiter, Felder und Knopf stehen fest; wird der Kopf zu hoch, scrollen seine Lesezeilen (GDD `sheet_oben`).
	# Lesezeilen folgen ohne Lücke aufeinander, damit der Hinweis darunter auf der Referenz ohne Rollen lesbar ist.
	var rolle := KnotenAbgleich.new(ab.rolle(0).inhalt())
	for i: int in kopf.size():
		var l: Label = _label(rolle, "Kopf%d" % i, kopf[i])
		if _groesse_lese > 0:
			l.add_theme_font_size_override(&"font_size", _groesse_lese)
	if _nachweis != null:
		rolle.eigener("OhneNachweis", func() -> Node: return _nachweis)
	rolle.fertig()
	var eingabe: bool = _blatt.weg().nimmt_eingabe()
	var reihe := ab.eigener("Reiter", func() -> Node: return EoUmbruchReihe.new()) as EoUmbruchReihe
	reihe.luecke = _masse.luecke
	var r := KnotenAbgleich.new(reihe)
	var namen: Array[String] = _blatt.reiter_namen()
	for i: int in namen.size():
		var b: Button = _schalter(r, "Reiter%d" % i, namen[i], _masse.pille_h, i == _blatt.reiter_aktiv(), not eingabe,
				_reiter_getippt.bind(i))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.fertig()
	for i: int in _blatt.anzahl_wahlen():
		var zeile2: String = _blatt.feld_zeile2(i, _prognose_text)
		var b: Button = _schalter(ab, "Feld%d" % i, _blatt.wahl_name(i) + ("\n" + zeile2 if zeile2 != "" else ""),
				_zeile_h - _masse.luecke, _blatt.gewaehlt(i), not eingabe or _blatt.feld_gilt_jetzt(i) or _blatt.weg().feld_gesperrt(i),
				_feld_getippt.bind(i))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for i: int in _blatt.max_wahlen() - _blatt.anzahl_wahlen():
		ab.kasten("Platz%d" % i, true).custom_minimum_size.y = _zeile_h - _masse.luecke
	var setzen: Button = ab.knopf("Setzen", _setzen_getippt)
	setzen.text = _blatt.knopf_text()
	setzen.custom_minimum_size.y = _masse.knopf_h
	setzen.disabled = _blatt.knopf() != KommandoWeg.Knopf.FREI
	ab.fertig()


func _reiter_getippt(index: int) -> void:
	_blatt.reiter_waehlen(index)
	zeichnen()


func _feld_getippt(index: int) -> void:
	if _blatt.tippen(index):
		_gewaehlt_ms = int(_zeit_ms.call())
		_prognose_text = ""
	zeichnen()


func _setzen_getippt() -> void:
	_blatt.bestaetigen(int(_zeit_ms.call()))
	zeichnen()


# Knopf, dessen gedrückter Stand [param an] die Wahl zeigt.
func _schalter(ab: KnotenAbgleich, knoten: String, text: String, hoehe: float, an: bool, gesperrt: bool,
		ruf: Callable) -> Button:
	var b: Button = ab.knopf(knoten, ruf)
	b.toggle_mode = true
	b.text = text
	b.custom_minimum_size.y = hoehe
	b.disabled = gesperrt
	b.set_pressed_no_signal(an)
	return b


func _label(ab: KnotenAbgleich, knoten: String, text: String) -> Label:
	var l: Label = ab.label(knoten)
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l
