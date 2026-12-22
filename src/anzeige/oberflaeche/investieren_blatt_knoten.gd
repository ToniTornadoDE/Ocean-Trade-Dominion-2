## Zeichenknoten des Investieren-Blatts (EO Story 023 Teil F; Story 011; UX-Spec `design/ux/investieren.md`
## Wireframe „Investieren-Blatt“ und „Bestätigungsstreifen (Kauf)“). Einfacher Knoten nach dem Muster von
## [EoBrennpunktSheetKnoten]: zeichnet die Liste („Neue Linie“, „Kai kaufen“, „Nächste Region“), in der Hafenwahl
## „Abbrechen“ und bei „ein Hafen“ „Weiter“, und bei offenem Streifen dessen Zeilen mit „Abbrechen“ und „Kaufen“.
## Der Knoten hält keinen Spielzustand; jede Wahl geht an das [InvestierenBlatt], gesendet wird nur über den Streifen.
class_name EoInvestierenBlattKnoten
extends VBoxContainer

## Textschlüssel in `oberflaeche_texte.json`.
const T_NEUE_LINIE: StringName = &"eo_inv_neue_linie"
const T_KAI_KAUFEN: StringName = &"eo_inv_kai_kaufen"
const T_NAECHSTE_REGION: StringName = &"eo_inv_naechste_region"
const T_WEITER: StringName = &"eo_inv_weiter"
const T_ABBRECHEN: StringName = &"eo_inv_abbrechen"
const T_KAUFEN: StringName = &"eo_inv_kaufen"

var _blatt: InvestierenBlatt
var _zeit_ms: Callable
var _texte: Callable
var _masse: OberflaecheMasse
## Knöpfe der zuletzt gezeichneten Ansicht nach Textschlüssel (für Tests und Bedienung).
var _knoepfe: Dictionary[StringName, Button] = {}
# Streifen, dessen Änderungen der Knoten hört, und die Zeile für den Grund einer Ablehnung.
var _streifen: Bestaetigungsstreifen = null
var _grund_zeile: Label = null


## [param zeit_ms] `func() -> int` für [method Bestaetigungsstreifen.ausfuehren]; [param texte] löst Schlüssel auf.
## [param masse] gibt Listeneinträgen `eintrag_h` und Knöpfen der Knopfzeile `knopf_h` als Mindesthöhe; ohne Maße
## (`null`) bleibt die Höhe beim Inhalt.
func _init(blatt: InvestierenBlatt, zeit_ms: Callable, texte: Callable, masse: OberflaecheMasse = null) -> void:
	_blatt = blatt
	_masse = masse
	_zeit_ms = zeit_ms
	_texte = texte
	name = "InvestierenBlatt"
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_blatt.geaendert.connect(zeichnen)
	zeichnen()


## Zeichnet den aktuellen Zustand des Blatts neu.
func zeichnen() -> void:
	for kind: Node in get_children():
		remove_child(kind)
		kind.queue_free()
	_knoepfe.clear()
	_grund_zeile = null
	var st: Bestaetigungsstreifen = _blatt.streifen()
	_streifen_hoeren(st)
	if st != null:
		_grund_zeile = _label("")
		for zeile: String in st.text_zeilen():
			_label(zeile)
		var reihe := HBoxContainer.new()
		add_child(reihe)
		_knopf(T_ABBRECHEN, st.abbrechen_text, func() -> void: st.abbrechen(), reihe, _knopf_h())
		_knopf(T_KAUFEN, st.ausfuehren_text, func() -> void:
			st.ausfuehren(int(_zeit_ms.call()) if _zeit_ms.is_valid() else 0), reihe, _knopf_h())
		_streifen_zustand()
		return
	if _blatt.nimmt_treffer():
		var reihe := HBoxContainer.new()
		add_child(reihe)
		_knopf(T_ABBRECHEN, "", _blatt.abbrechen, reihe, _knopf_h())
		if _blatt.hafenwahl().form() == Hafenwahl.FORM_EIN_HAFEN:
			var w: Button = _knopf(T_WEITER, "", _blatt.weiter, reihe, _knopf_h())
			w.disabled = not _blatt.hafenwahl().weiter_frei()
		return
	if _blatt.satz() != "":
		_label(_blatt.satz())
	_knopf(T_NEUE_LINIE, "", _blatt.neue_linie_tippen, self, _eintrag_h())
	_knopf(T_KAI_KAUFEN, "", _blatt.kai_eintrag_tippen, self, _eintrag_h())
	var r: Button = _knopf(T_NAECHSTE_REGION, "", _blatt.region_eintrag_tippen, self, _eintrag_h())
	var e: Dictionary = _blatt.eintraege()
	r.disabled = e.is_empty() or int(e.get("region", 0)) == 0


## Je Bild: gleicht den Kaufknopf mit der Eingabesperre ab, die sich ohne Signal des Streifens ändert.
func aktualisieren(_snapshot: Snapshot) -> void:
	_streifen_zustand()


# Hört auf [param st] statt auf den bisherigen Streifen.
func _streifen_hoeren(st: Bestaetigungsstreifen) -> void:
	if _streifen == st:
		return
	if _streifen != null:
		_streifen.geaendert.disconnect(_streifen_zustand)
	_streifen = st
	if _streifen != null:
		_streifen.geaendert.connect(_streifen_zustand)


# Überträgt Grund, Text und Sperre des Streifens auf die stehenden Knöpfe, ohne sie neu anzulegen.
func _streifen_zustand() -> void:
	if _streifen == null or not _knoepfe.has(T_KAUFEN):
		return
	_grund_zeile.text = _streifen.grund()
	_grund_zeile.visible = not _streifen.grund().is_empty()
	var kaufen: Button = _knoepfe[T_KAUFEN]
	kaufen.disabled = _streifen.knopf() != KommandoWeg.Knopf.FREI
	var text: String = _streifen.knopf_text()
	kaufen.text = text if not text.is_empty() else _text(T_KAUFEN)


## Knopf zum Textschlüssel [param schluessel] der zuletzt gezeichneten Ansicht; `null`, wenn er dort nicht steht.
func knopf(schluessel: StringName) -> Button:
	return _knoepfe.get(schluessel)


func _text(schluessel: StringName) -> String:
	return String(_texte.call(schluessel)) if _texte.is_valid() else String(schluessel)


func _label(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(l)
	return l


func _knopf_h() -> float:
	return _masse.knopf_h if _masse != null else 0.0


func _eintrag_h() -> float:
	return _masse.eintrag_h if _masse != null else 0.0


func _knopf(schluessel: StringName, text: String, ruf: Callable, eltern: Node, min_h: float) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(0.0, min_h)
	b.text = text if text != "" else _text(schluessel)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(func() -> void: ruf.call())
	eltern.add_child(b)
	_knoepfe[schluessel] = b
	return b
