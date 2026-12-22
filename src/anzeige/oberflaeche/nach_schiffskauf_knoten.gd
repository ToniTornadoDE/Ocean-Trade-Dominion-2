## Zeichenknoten des Sheets „Nach dem Schiffskauf“ (UX-Spec `design/ux/investieren.md`, NS A, IZ2 A, IZ3 A; GDD
## Entscheidungs-Oberfläche Regeln 5 und 14, AC-34; Investitionen und Netzstile UI-4).
##
## Kopf mit Klasse und Ort, die eigenen Linien als scrollende Liste, ein Feld „Linie · 4 → 5 Schiffe“ mit Prognose-Zeile
## und die Knopfzeile „Später“, „Schiffszahl setzen“. Nach dem Setzen steht „Maßnahme gesetzt“ im Feld und „Fertig“ statt
## „Später“. Ohne eigene Linie steht nur „Neue Linie ›“ mit „Später“ in voller Breite. Der Knoten hält keinen Spielzustand;
## jeder Tipp geht an das [InvestierenBlatt].
class_name EoNachSchiffskaufKnoten
extends VBoxContainer

## Textschlüssel in `oberflaeche_texte.json`.
const T_TITEL: StringName = &"eo_nsk_titel"
const T_ORT: StringName = &"eo_nsk_ort"
const T_KEINE_LINIE: StringName = &"eo_nsk_keine_linie"
const T_NEUE_LINIE: StringName = &"eo_nsk_neue_linie"
const T_LINIE: StringName = &"eo_nsk_linie"
const T_LINIE_EINS: StringName = &"eo_nsk_linie_eins"
const T_BEDARF: StringName = &"eo_nsk_bedarf"
const T_FELD: StringName = &"eo_nsk_feld"
const T_FELD_EINS: StringName = &"eo_nsk_feld_eins"
const T_SPAETER: StringName = &"eo_nsk_spaeter"
const T_FERTIG: StringName = &"eo_nsk_fertig"
const T_SETZEN: StringName = &"eo_nsk_setzen"
const T_GESETZT: StringName = &"bm_gesetzt"

var _blatt: InvestierenBlatt
var _zeit_ms: Callable
var _texte: Callable
var _knopf_h: float
var _zeile_h: float
var _werte: ErgebniskarteWerte
var _prognose_text: String = ""


## [param zeit_ms] `func() -> int`; [param texte] löst Schlüssel auf; [param knopf_h] und [param zeile_h] in dp;
## [param werte] gibt kleinen Zeilen Größe und Farbe (optional).
func _init(blatt: InvestierenBlatt, zeit_ms: Callable, texte: Callable, knopf_h: float, zeile_h: float,
		werte: ErgebniskarteWerte = null) -> void:
	name = "NachSchiffskauf"
	_blatt = blatt
	_zeit_ms = zeit_ms
	_texte = texte
	_knopf_h = knopf_h
	_zeile_h = zeile_h
	_werte = werte
	_blatt.geaendert.connect(zeichnen)
	zeichnen()


## Je Bild: gleicht Liste, Feld und Knöpfe mit dem Bild ab.
func aktualisieren(_snapshot: Snapshot) -> void:
	zeichnen()


## Text der Prognose-Zeile im Feld (von der Oberfläche aus [PrognoseZeile] gesetzt).
func prognose_text_setzen(text: String) -> void:
	if text != _prognose_text:
		_prognose_text = text
		zeichnen()


## Zeichnet den Zustand des Blatts; bestehende Knöpfe bleiben, damit ein Tipp über mehrere Bilder ankommt.
func zeichnen() -> void:
	if _blatt.nach_schiffskauf() == null:
		return
	var linien: Array[Dictionary] = _blatt.linien()
	var gewaehlt: Dictionary = {}
	for e: Dictionary in linien:
		if int(e["linie"]) == _blatt.linie_gewaehlt():
			gewaehlt = e
	var ab := KnotenAbgleich.new(self)
	_label(ab, "Titel", _text(T_TITEL).format({"klasse": _blatt.gekauft_klasse()}))
	if linien.is_empty():
		_label(ab, "Leer", _text(T_KEINE_LINIE))
		var neu: Button = _knopf(ab, "NeueLinie", _text(T_NEUE_LINIE), _zeile_h, _blatt.neue_linie_nach_kauf)
		neu.disabled = not _blatt.nach_kauf_nimmt_eingabe()
		_knopf(ab, "Spaeter", _text(T_SPAETER), _knopf_h, _blatt.spaeter).disabled = neu.disabled
		ab.fertig()
		return
	var ort: String = _text(T_ORT).format({"hafen": _blatt.hafen_name(_blatt.gekauft_hafen())})
	_label(ab, "Ort", String(gewaehlt.get("name", "")) if _blatt.gesetzt() else ort)
	var rolle := KnotenAbgleich.new(ab.rolle(_spalt()).inhalt())
	for e: Dictionary in linien:
		var linie: int = e["linie"]
		var b: EoZweiZeilenEintrag = rolle.eigener("Linie%d" % linie, _eintrag_bauen.bind(linie)) as EoZweiZeilenEintrag
		b.setzen(String(e["name"]), _linie_text(int(e["schiffe"]), int(e["bedarf"])))
		b.set_pressed_no_signal(linie == _blatt.linie_gewaehlt())
		b.disabled = _blatt.gesetzt() or not _blatt.nach_kauf_nimmt_eingabe()
	rolle.fertig()
	_feld_zeichnen(ab, gewaehlt)
	var reihe: BoxContainer = ab.kasten("Knopfzeile", false)
	var z := KnotenAbgleich.new(reihe)
	_knopf(z, "Spaeter", _text(T_FERTIG if _blatt.gesetzt() else T_SPAETER), _knopf_h, _blatt.spaeter).disabled = \
			not _blatt.nach_kauf_nimmt_eingabe()
	var ersatz: String = _blatt.setzen_text()
	_knopf(z, "Setzen", ersatz if not ersatz.is_empty() else _text(T_SETZEN), _knopf_h, func() -> void:
		_blatt.setzen(_jetzt())).disabled = not _blatt.setzen_frei()
	z.fertig()
	ab.fertig()


# Das eine Feld in fester Höhe: leer ohne Wahl, dann Linie mit alter und neuer Schiffszahl und die Prognose- oder
# Grundzeile; gesetzt nur „Maßnahme gesetzt“.
func _feld_zeichnen(ab: KnotenAbgleich, gewaehlt: Dictionary) -> void:
	var feld: BoxContainer = ab.kasten("Feld", true)
	feld.custom_minimum_size.y = _zeile_h
	feld.alignment = BoxContainer.ALIGNMENT_CENTER
	var f := KnotenAbgleich.new(feld)
	var zeile1: String = ""
	var gelesen: String = ""
	var zeile2: String = ""
	if _blatt.gesetzt():
		zeile1 = _text(T_GESETZT)
	elif not gewaehlt.is_empty():
		var n: int = _blatt.linie_schiffe()
		var text: String = _text(T_FELD_EINS if n + 1 == 1 else T_FELD)
		var werte: Dictionary = {"linie": gewaehlt["name"], "aktuell": n, "ziel": n + 1}
		zeile1 = text.format(werte.merged({"pfeil": LinienPanel.PFEIL_PLATZ}))
		gelesen = text.format(werte.merged({"pfeil": " → "}))
		zeile2 = _blatt.setzen_grund() if not _blatt.setzen_grund().is_empty() else _prognose_text
	var l1: Label = _label(f, "Wahl", zeile1)
	l1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l1.accessibility_name = gelesen
	if l1.draw.get_connections().is_empty():
		l1.draw.connect(_pfeil_zeichnen.bind(l1))
	var l2: Label = _label(f, "Prognose", zeile2)
	l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _werte != null:
		l2.add_theme_font_size_override(&"font_size", _werte.groesse_klein)
	f.fertig()


func _pfeil_zeichnen(l: Label) -> void:
	LinienPanel.pfeil_in(l, l.get_theme_color(&"font_color"))


func _eintrag_bauen(linie: int) -> EoZweiZeilenEintrag:
	var b := EoZweiZeilenEintrag.new(_zeile_h, _werte)
	# Der gedrückte Stand zeigt die Wahl; ohne `toggle_mode` verwirft der Button ihn.
	b.toggle_mode = true
	b.pressed.connect(func() -> void:
		_blatt.linie_tippen(linie, _jetzt())
		zeichnen())
	return b


func _linie_text(schiffe: int, bedarf: int) -> String:
	var text: String = _text(T_LINIE_EINS if schiffe == 1 else T_LINIE).format({"n": schiffe})
	return text + _text(T_BEDARF).format({"n": bedarf}) if bedarf >= 0 else text


func _jetzt() -> int:
	return int(_zeit_ms.call()) if _zeit_ms.is_valid() else 0


func _spalt() -> int:
	return _werte.spalt if _werte != null else -1


func _text(schluessel: StringName) -> String:
	return String(_texte.call(schluessel)) if _texte.is_valid() else String(schluessel)


func _label(ab: KnotenAbgleich, knoten: String, text: String) -> Label:
	var l: Label = ab.label(knoten)
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _knopf(ab: KnotenAbgleich, knoten: String, text: String, min_h: float, ruf: Callable) -> Button:
	var b: Button = ab.knopf(knoten, ruf)
	b.text = text
	b.custom_minimum_size.y = min_h
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return b
