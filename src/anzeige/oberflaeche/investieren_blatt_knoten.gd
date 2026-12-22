## Zeichenknoten des Investieren-Blatts (EO Story 023 Teil F; Story 011; UX-Spec `design/ux/investieren.md`
## Wireframe „Investieren-Blatt“ und „Bestätigungsstreifen (Kauf)“). Einfacher Knoten nach dem Muster von
## [EoBrennpunktSheetKnoten]: zeichnet die Liste (je Schiffsklasse ein Eintrag, „Neue Linie“, „Kai kaufen“, „Nächste Region“), in der Hafenwahl
## „Abbrechen“ und „Weiter“, bei „Neue Linie“ dazu Kopf und Takt-Schritt, und bei offenem Streifen dessen Zeilen mit „Abbrechen“ und „Kaufen“.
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
const T_WEITER_TAKT: StringName = &"eo_inv_weiter_takt"
const T_HAEFEN: StringName = &"eo_inv_zu_haefen"
const T_HAEFEN_TITEL: StringName = &"eo_inv_haefen_titel"
const T_HAEFEN_AUFFORDERN: StringName = &"eo_inv_haefen_auffordern"
const T_TAKT_TITEL: StringName = &"eo_inv_takt_titel"
const T_TAKT_STUFE: StringName = &"eo_inv_takt_stufe"
const T_TAKT_SCHIFFE: StringName = &"eo_inv_takt_schiffe"
const T_TAKT_SCHIFFE_EINS: StringName = &"eo_inv_takt_schiffe_eins"
const T_TAKT_FREI: StringName = &"eo_inv_takt_frei"
const T_TAKT_FREI_EINS: StringName = &"eo_inv_takt_frei_eins"
const T_TAKT_FEHLT: StringName = &"eo_inv_takt_fehlt"
const T_PREIS_FEST: StringName = &"eo_inv_preis_fest"

const T_SCHIFF_PREIS: StringName = &"eo_inv_schiff_preis"
const T_FEHLEN: StringName = &"eo_inv_fehlen"
const T_VERWEIS_KAI: StringName = &"eo_inv_verweis_kai"
const T_VERWEIS_LINIE: StringName = &"eo_inv_verweis_linie"
const T_VERWEIS_PREIS: StringName = &"eo_inv_verweis_preis"

## Der Knoten hat seine Ansicht neu aufgebaut; die Wurzel gibt dem scrollenden Teil dann wieder seine Höhe.
signal gezeichnet

var _blatt: InvestierenBlatt
var _zeit_ms: Callable
var _texte: Callable
var _masse: OberflaecheMasse
## Knöpfe der zuletzt gezeichneten Ansicht nach Textschlüssel (für Tests und Bedienung).
var _knoepfe: Dictionary[StringName, Button] = {}
var _stufen: Array[Button] = []
## Einträge der Liste je Schiffsklasse.
var _schiffe: Dictionary[int, EoZweiZeilenEintrag] = {}
## Verweis-Einträge über der Liste je Kennung.
var _verweise: Dictionary[StringName, EoZweiZeilenEintrag] = {}
var _marke: KarteWerte
var _hafen_eintrag: Button = null
var _werte: ErgebniskarteWerte
# Streifen, dessen Änderungen der Knoten hört, und die Zeile für den Grund einer Ablehnung.
var _streifen: Bestaetigungsstreifen = null
var _grund_zeile: Label = null


## [param zeit_ms] `func() -> int` für [method Bestaetigungsstreifen.ausfuehren]; [param texte] löst Schlüssel auf.
## [param masse] gibt Listeneinträgen `eintrag_h` und Knöpfen der Knopfzeile `knopf_h` als Mindesthöhe; ohne Maße
## (`null`) bleibt die Höhe beim Inhalt. [param werte] gibt Unterzeilen Größe und Farbe (optional), [param marke] den
## Verweis-Einträgen die zitierte Engpass-Raute (optional).
func _init(blatt: InvestierenBlatt, zeit_ms: Callable, texte: Callable, masse: OberflaecheMasse = null,
		werte: ErgebniskarteWerte = null, marke: KarteWerte = null) -> void:
	_werte = werte
	_marke = marke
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
	_neu_zeichnen()
	gezeichnet.emit()


func _neu_zeichnen() -> void:
	for kind: Node in get_children():
		remove_child(kind)
		kind.queue_free()
	_knoepfe.clear()
	_stufen.clear()
	_schiffe.clear()
	_verweise.clear()
	_hafen_eintrag = null
	_grund_zeile = null
	var st: Bestaetigungsstreifen = _blatt.streifen()
	_streifen_hoeren(st)
	if st != null:
		if st.hat_eintrag():
			_hafen_eintrag = Button.new()
			_hafen_eintrag.text = st.eintrag_text
			_hafen_eintrag.custom_minimum_size.y = _eintrag_h()
			_hafen_eintrag.pressed.connect(_blatt.hafen_aendern)
			add_child(_hafen_eintrag)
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
	if _blatt.takt_aktiv():
		_takt_zeichnen()
		return
	if _blatt.nimmt_treffer():
		if _blatt.hafenwahl().form() == Hafenwahl.FORM_WAEHLEN:
			_haefen_zeichnen()
			return
		# Form „ein Hafen“: Der gewählte Hafen steht als Text im Kopf (`interaction-patterns.md` E8).
		if _blatt.hafenwahl().gewaehlt() != Hafenwahl.KEIN_HAFEN:
			_label(_blatt.hafen_name(_blatt.hafenwahl().gewaehlt()))
		var reihe := HBoxContainer.new()
		add_child(reihe)
		_knopf(T_ABBRECHEN, "", _blatt.abbrechen, reihe, _knopf_h())
		if _blatt.hafenwahl().form() == Hafenwahl.FORM_EIN_HAFEN:
			var w: Button = _knopf(T_WEITER, "", _blatt.weiter, reihe, _knopf_h())
			w.disabled = not _blatt.hafenwahl().weiter_frei()
		return
	if _blatt.satz() != "":
		_label(_blatt.satz())
	# Reihenfolge Schiffe, Linien, Kais, Regionen (Investitionen und Netzstile, UI-1); was nicht passt, scrollt.
	var rolle := RollBereich.new()
	add_child(rolle)
	for v: Dictionary in _blatt.verweise():
		var b := EoZweiZeilenEintrag.new(_eintrag_h(), _werte)
		b.marke_setzen(_marke)
		b.pressed.connect(_blatt.verweis_tippen.bind(v["art"]))
		rolle.inhalt().add_child(b)
		_verweise[v["art"]] = b
	for s: Dictionary in _blatt.schiffe():
		var b := EoZweiZeilenEintrag.new(_eintrag_h(), _werte)
		b.pressed.connect(_blatt.schiff_tippen.bind(int(s["klasse"])))
		rolle.inhalt().add_child(b)
		_schiffe[int(s["klasse"])] = b
	_schiffe_abgleichen()
	_knopf(T_NEUE_LINIE, "", _blatt.neue_linie_tippen, rolle.inhalt(), _eintrag_h())
	_knopf(T_KAI_KAUFEN, "", _blatt.kai_eintrag_tippen, rolle.inhalt(), _eintrag_h())
	var r: Button = _knopf(T_NAECHSTE_REGION, "", _blatt.region_eintrag_tippen, rolle.inhalt(), _eintrag_h())
	var e: Dictionary = _blatt.eintraege()
	r.disabled = e.is_empty() or int(e.get("region", 0)) == 0


## Je Bild: gleicht den Kaufknopf mit der Eingabesperre und die Schiffseinträge mit der Kasse ab, die sich ohne Signal
## des Blatts ändern.
func aktualisieren(_snapshot: Snapshot) -> void:
	_streifen_zustand()
	_schiffe_abgleichen()


# Name, Preis und „fehlen N“ der stehenden Schiffseinträge (IV5).
func _schiffe_abgleichen() -> void:
	if _schiffe.is_empty() and _verweise.is_empty():
		return
	for v: Dictionary in _blatt.verweise():
		if _verweise.has(v["art"]):
			_eintrag_setzen(_verweise[v["art"]], _verweis_name(v), T_VERWEIS_PREIS, v)
	for s: Dictionary in _blatt.schiffe():
		var b: EoZweiZeilenEintrag = _schiffe.get(int(s["klasse"]))
		if b == null:
			continue
		_eintrag_setzen(b, String(s["name"]), T_SCHIFF_PREIS, s)


func _eintrag_setzen(b: EoZweiZeilenEintrag, titel: String, preis_schluessel: StringName, e: Dictionary) -> void:
	var fehlt: String = String(e["fehlt"])
	var unter: String = _text(preis_schluessel).format({"preis": e["preis"]})
	b.setzen(titel, unter if fehlt.is_empty() else unter + _text(T_FEHLEN).format({"n": fehlt}), not fehlt.is_empty())


func _verweis_name(v: Dictionary) -> String:
	match v["art"]:
		BrennpunktKatalog.VERWEIS_KAI_BAUEN:
			return _text(T_VERWEIS_KAI).format({"hafen": _blatt.hafen_name(_blatt.verweis_hafen())})
		BrennpunktKatalog.VERWEIS_DIREKTE_LINIE:
			return _text(T_VERWEIS_LINIE)
	return String(v["name"])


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
	if _blatt.streifen_fuehrt_zu_haefen():
		_knoepfe[T_ABBRECHEN].text = _text(T_HAEFEN)


# Linie anlegen, Schritt „Häfen“: Aufforderung oder Folge mit „Nochmal tippen entfernt.“, Satz des letzten Treffers.
func _haefen_zeichnen() -> void:
	var hw: Hafenwahl = _blatt.hafenwahl()
	_label(_text(T_HAEFEN_TITEL))
	if hw.folge().is_empty():
		var e: Dictionary = _blatt.eintraege()
		_label(_text(T_HAEFEN_AUFFORDERN).format({"min": e.get("haefen_min", 0), "max": e.get("haefen_max", 0)}))
	else:
		_label(_folge_text())
		_label(hw.kopf_hinweis())
	if hw.satz() != "":
		_label(hw.satz())
	var reihe: HBoxContainer = _reihe()
	_knopf(T_ABBRECHEN, "", _blatt.abbrechen, reihe, _knopf_h())
	_knopf(T_WEITER_TAKT, "", _blatt.weiter, reihe, _knopf_h()).disabled = not _blatt.weiter_frei()


# Linie anlegen, Schritt „Takt“: Folge und Preis, je Stufe ein Knopf mit Schiffsbedarf, Zeile „Frei: … · fehlt …“.
func _takt_zeichnen() -> void:
	_label(_text(T_TAKT_TITEL))
	_label(_folge_text())
	_label(_text(T_PREIS_FEST).format({"preis": _blatt.linie_preis()}))
	if _blatt.satz() != "":
		_label(_blatt.satz())
	var chips: HBoxContainer = _reihe()
	var stufen: Array[Dictionary] = _blatt.takt_stufen()
	for i: int in stufen.size():
		var n: int = int(stufen[i]["bedarf"])
		var b := Button.new()
		b.toggle_mode = true
		b.text = _text(T_TAKT_STUFE).format({"h": stufen[i]["h"]})
		if n >= 0:
			b.text += "\n" + _text(T_TAKT_SCHIFFE_EINS if n == 1 else T_TAKT_SCHIFFE).format({"n": n})
		b.custom_minimum_size.y = _eintrag_h()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.set_pressed_no_signal(i == _blatt.stufe())
		b.pressed.connect(_blatt.stufe_tippen.bind(i))
		chips.add_child(b)
		_stufen.append(b)
	var frei: int = _blatt.freie_schiffe()
	var zeile: String = _text(T_TAKT_FREI_EINS if frei == 1 else T_TAKT_FREI).format({"n": frei})
	if _blatt.stufe() >= 0 and _blatt.stufe() < stufen.size() and int(stufen[_blatt.stufe()]["bedarf"]) > frei:
		zeile += _text(T_TAKT_FEHLT).format({"n": int(stufen[_blatt.stufe()]["bedarf"]) - frei})
	_label(zeile)
	var reihe: HBoxContainer = _reihe()
	_knopf(T_HAEFEN, "", _blatt.zu_haefen, reihe, _knopf_h())
	_knopf(T_WEITER, "", _blatt.weiter, reihe, _knopf_h()).disabled = not _blatt.weiter_frei()


# Gewählte Häfen in Reihenfolge, etwa „1 Rotterdam · 2 Dakar“.
func _folge_text() -> String:
	var teile: PackedStringArray = PackedStringArray()
	for h: int in _blatt.hafenwahl().folge():
		teile.append("%d %s" % [teile.size() + 1, _blatt.hafen_name(h)])
	return " · ".join(teile)


func _reihe() -> HBoxContainer:
	var reihe := HBoxContainer.new()
	add_child(reihe)
	return reihe


## Knopf der Taktstufe [param index] im Schritt „Takt“; `null`, wenn er dort nicht steht.
func stufen_knopf(index: int) -> Button:
	return _stufen[index] if index >= 0 and index < _stufen.size() else null


## Listeneintrag der Schiffsklasse [param klasse]; `null`, wenn die Liste nicht steht.
func schiff_eintrag(klasse: int) -> EoZweiZeilenEintrag:
	return _schiffe.get(klasse)


## Verweis-Eintrag [param art] über der Liste; `null`, wenn er nicht steht.
func verweis_eintrag(art: StringName) -> EoZweiZeilenEintrag:
	return _verweise.get(art)


## Eintrag „Hafen: … · ändern ›“ über dem Streifen; `null` ohne.
func hafen_eintrag() -> Button:
	return _hafen_eintrag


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
