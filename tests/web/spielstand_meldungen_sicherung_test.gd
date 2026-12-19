## Beleg der Meldungen zur Sicherung (Spielstand-Story 038, GDD AC-40 Teil 1, AC-35 und AC-34 Anzeige). Erreichbar im
## Preset `Testbau` über `?szene=spielstand_meldungen_sicherung&meldung=<Kennung>`; Kennungen: `nicht_gesichert`,
## `speicher_voll`, `speichern_nicht_moeglich`, `sichern_haengt`, `ohne_speicher_menue`. Ohne `meldung` gilt
## `nicht_gesichert`. Mit `&menue=1` steht das Menü Spielstand schon offen, als hätte ein Tipp auf das Band es geöffnet.
##
## Sheet, Band, Sperre und Menü zeichnet das Presentation-Epic; diese Szene zeichnet Platzhalter (Adapter: [FakeAdapter], auch im Web-Build, kein IndexedDB-Beleg) nach UX-Spec
## `spielstand.md` und `hauptbildschirm.md`, der Beleg gilt der [SpielstandLesesicht] und wird mit dem echten Band
## wiederholt. Die Szene treibt einen echten [Spielstand] gegen den [FakeAdapter] in den gewünschten Zustand und liest
## danach nur die Lesesicht. Texte und Maße kommen aus `hinweisband.json` und `spielstand_meldungen.json`.
##
## Konsolenzeilen (Vorsatz `SPIELSTAND_MELDUNG:`): `MELDUNG <Kennung>`, `BAND steht <Kennung> <Text>` oder `BAND fehlt`,
## `SPERRE steht <Kennung>` oder `SPERRE fehlt`, `SHEET steht` oder `SHEET fehlt`, `MENUE offen grund=<Kennung>
## stand_zeile=<ja|nein>`, `REIHENFOLGE <Namen>`, `EINTRAG <Name> gesperrt=<ja|nein> oeffnet=<ja|nein> grund=<Kennung>`, nach einem Tipp `TIPP <n>` (ein Fehler dabei gibt `FEHLER <Grund>` aus),
## `VERSTANDEN`, `AKTION <Name>`, am Ende `ENDE BESTANDEN` oder `ENDE FEHLER <Grund>`.
extends Control

const BAENDER_PFAD: String = "res://assets/data/darstellung/hinweisband.json"
const MELDUNGEN_PFAD: String = "res://assets/data/darstellung/spielstand_meldungen.json"
const MELDUNGEN: Array[StringName] = [&"nicht_gesichert", &"speicher_voll", &"speichern_nicht_moeglich",
		&"sichern_haengt", &"ohne_speicher_menue"]
const FRIST_MS: int = 5000
const VOR: String = "SPIELSTAND_MELDUNG: "


## Uhr der Szene: ein fester Wert genügt, die Szene schreibt nur einmal.
class SzenenUhr extends UhrPort:
	func jetzt_s() -> int:
		return 1000


var _baender: HinweisbandWerte = null
var _w: SpielstandMeldungenWerte = null
var _sicht: SpielstandLesesicht = null
var _meldung: StringName = &"nicht_gesichert"
var _tipps: int = 0
var _band: Button = null
var _sheet: Control = null
var _menue: Control = null
var _wurzel: Control = null


func _ready() -> void:
	_baender = HinweisbandWerte.aus_text(FileAccess.get_file_as_string(BAENDER_PFAD))
	_w = SpielstandMeldungenWerte.aus_text(FileAccess.get_file_as_string(MELDUNGEN_PFAD))
	if _baender == null or _w == null:
		push_error("Ungültige oder fehlende Werte-Datei")
		print(VOR + "ENDE FEHLER Werte-Datei ungültig")
		return
	var suche: String = ""
	if OS.has_feature("web"):
		suche = str(JavaScriptBridge.eval("location.search", true))
	else:
		suche = "?" + "&".join(OS.get_cmdline_user_args())
	var menue_offen: bool = false
	for teil: String in suche.trim_prefix("?").split("&", false):
		if teil.begins_with("meldung="):
			_meldung = StringName(teil.trim_prefix("meldung="))
		elif teil == "menue=1":
			menue_offen = true
	var fehler: PackedStringArray = []
	if not MELDUNGEN.has(_meldung):
		print(VOR + "ENDE FEHLER Unbekannte Meldung %s" % _meldung)
		return
	_zustand_herstellen()
	_aufbauen()
	print(VOR + "MELDUNG %s" % _meldung)
	fehler.append_array(_zeigen())
	if menue_offen or _meldung == &"ohne_speicher_menue":
		fehler.append_array(_menue_oeffnen(true))
	if fehler.is_empty():
		print(VOR + "ENDE BESTANDEN")
	else:
		print(VOR + "ENDE FEHLER %s" % "; ".join(fehler))


## Treibt Spielstand und Kernstatus in den Zustand der Meldung und baut die Lesesicht.
func _zustand_herstellen() -> void:
	var ohne: bool = _meldung == &"speichern_nicht_moeglich" or _meldung == &"ohne_speicher_menue"
	var adapter: FakeAdapter = FakeAdapter.ohne_datenbank() if ohne else FakeAdapter.new()
	var spielstand: Spielstand = Spielstand.new()
	var kern: KernStatus = KernStatus.new()
	var umgebung: SpeicherUmgebung = SpeicherUmgebung.new(adapter, spielstand.auftraege())
	var pipeline: LadePipeline = spielstand.lade_pipeline_bauen(adapter, RegeldatenPruefer.new())
	pipeline.starten()
	var e: LadePipeline.Ergebnis = pipeline.ergebnis()
	spielstand.laden_auswerten(e)
	var schreiber: PlatzSchreiber = spielstand.platz_schreiber_bauen(adapter, SzenenUhr.new(), FRIST_MS,
			e.generation, SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG)
	var modus: int = -1
	if _meldung == &"nicht_gesichert":
		modus = FakeAdapter.Modus.ONABORT
	elif _meldung == &"speicher_voll":
		modus = FakeAdapter.Modus.SPEICHER_VOLL
	if modus >= 0:
		adapter.plan_setzen(schreiber.naechste_auftrag_id(), FakeAdapter.Fehlerplan.neu(modus))
		schreiber.schreiben({"x": PlatzFormat.Abschnitt.new(1, {"a": 1})}, PlatzKopf.new())
	if _meldung == &"sichern_haengt":
		kern.grund = SpielstandLesesicht.SPERRE_SICHERN_HAENGT
	umgebung.pruefen()
	_sicht = SpielstandLesesicht.new(umgebung, spielstand, kern)


func _aufbauen() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_wurzel = Control.new()
	_wurzel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_wurzel)
	var karte: ColorRect = ColorRect.new()
	karte.color = _w.hintergrund
	karte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	karte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wurzel.add_child(karte)
	var kopf: Label = _label("Karte (Platzhalter)", _w.text_groesse)
	kopf.position = Vector2(_w.rand, _baender.oben + _baender.treffer_hoehe + _w.rand)
	_wurzel.add_child(kopf)
	_band = Button.new()
	_band.flat = true
	_band.focus_mode = Control.FOCUS_NONE
	_band.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_band.offset_left = _baender.rand
	_band.offset_right = -_baender.rand
	_band.offset_top = _baender.oben
	_band.offset_bottom = _baender.oben + _baender.treffer_hoehe
	_band.pressed.connect(_on_band_getippt)
	_wurzel.add_child(_band)
	var pille: PanelContainer = PanelContainer.new()
	pille.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pille.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	pille.offset_bottom = _baender.pille_hoehe
	pille.add_theme_stylebox_override(&"panel", _kasten(_baender.grund, _baender.kante, _baender.kante_px,
			_baender.radius))
	_band.add_child(pille)
	var reihe: HBoxContainer = HBoxContainer.new()
	reihe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pille.add_child(reihe)
	var text: Label = _label("", _baender.schrift_groesse)
	text.name = "BandText"
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	reihe.add_child(text)
	var pfeil: Label = _label(_baender.pfeil, _baender.schrift_groesse)
	pfeil.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	reihe.add_child(pfeil)


func _zeigen() -> PackedStringArray:
	var fehler: PackedStringArray = []
	var erwartet_band: StringName = _meldung
	var kennung: StringName = _sicht.band()
	var text: String = _baender.text_fuer(kennung)
	_band.visible = kennung != SpielstandLesesicht.BAND_KEINS
	(_band.find_child("BandText", true, false) as Label).text = text
	var sperre: StringName = _sicht.sperre()
	if _meldung == &"sichern_haengt":
		erwartet_band = SpielstandLesesicht.BAND_KEINS
		if sperre != SpielstandLesesicht.SPERRE_SICHERN_HAENGT:
			fehler.append("Sperre fehlt")
	elif sperre != SpielstandLesesicht.SPERRE_KEINE:
		fehler.append("Unerwartete Sperre")
	if _meldung == &"ohne_speicher_menue":
		erwartet_band = SpielstandLesesicht.BAND_SPEICHERN_NICHT_MOEGLICH
	if kennung != erwartet_band:
		fehler.append("Band %s statt %s" % [kennung, erwartet_band])
	if kennung != SpielstandLesesicht.BAND_KEINS and text == "":
		fehler.append("Bandtext fehlt")
	print(VOR + ("BAND steht %s %s" % [kennung, text] if _band.visible else "BAND fehlt"))
	if sperre != SpielstandLesesicht.SPERRE_KEINE:
		_sperre_zeichnen(sperre)
		print(VOR + "SPERRE steht %s" % sperre)
	else:
		print(VOR + "SPERRE fehlt")
	if _meldung == &"speichern_nicht_moeglich":
		_sheet_zeichnen()
		print(VOR + "SHEET steht")
	else:
		print(VOR + "SHEET fehlt")
	return fehler


func _sperre_zeichnen(sperre: StringName) -> void:
	var feld: ColorRect = ColorRect.new()
	feld.color = _w.scrim
	feld.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_wurzel.add_child(feld)
	var spalte: VBoxContainer = VBoxContainer.new()
	spalte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	spalte.offset_left = _w.rand
	spalte.offset_right = -_w.rand
	spalte.offset_bottom = -_w.rand
	spalte.alignment = BoxContainer.ALIGNMENT_END
	spalte.add_theme_constant_override(&"separation", 12)
	feld.add_child(spalte)
	spalte.add_child(_label(_w.sperre_titel(sperre), _w.titel_groesse))
	var satz: Label = _label(_w.sperre_text(sperre), _w.text_groesse)
	satz.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	spalte.add_child(satz)
	for aktion: StringName in _sicht.sperre_aktionen():
		var k: Button = _knopf(_w.aktion_text(aktion))
		k.pressed.connect(func() -> void: print(VOR + "AKTION %s" % aktion))
		spalte.add_child(k)


func _sheet_zeichnen() -> void:
	_sheet = PanelContainer.new()
	_sheet.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_sheet.grow_vertical = Control.GROW_DIRECTION_BEGIN
	(_sheet as PanelContainer).add_theme_stylebox_override(&"panel", _kasten(_w.grund, _w.kante, 1, _w.radius))
	_wurzel.add_child(_sheet)
	var spalte: VBoxContainer = VBoxContainer.new()
	spalte.add_theme_constant_override(&"separation", 12)
	_sheet.add_child(spalte)
	spalte.add_child(_label(_w.sheet_titel, _w.titel_groesse))
	var satz: Label = _label(_w.sheet_text, _w.text_groesse)
	satz.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	spalte.add_child(satz)
	var k: Button = _knopf(_w.sheet_knopf)
	k.pressed.connect(_on_verstanden)
	spalte.add_child(k)


func _menue_oeffnen(aus_band: bool) -> PackedStringArray:
	var fehler: PackedStringArray = []
	if _menue != null:
		_menue.queue_free()
	var grund: StringName = _sicht.menue_grund(aus_band)
	if aus_band and _sicht.band() != SpielstandLesesicht.BAND_KEINS and grund == SpielstandLesesicht.BAND_KEINS:
		fehler.append("Grund fehlt")
	_menue = PanelContainer.new()
	_menue.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_menue.grow_vertical = Control.GROW_DIRECTION_BEGIN
	(_menue as PanelContainer).add_theme_stylebox_override(&"panel", _kasten(_w.grund, _w.kante, 1, _w.radius))
	_wurzel.add_child(_menue)
	var spalte: VBoxContainer = VBoxContainer.new()
	spalte.add_theme_constant_override(&"separation", 8)
	_menue.add_child(spalte)
	spalte.add_child(_label("Spielstand", _w.titel_groesse))
	var grund_text: String = _w.grund_text(grund)
	if grund_text != "":
		var z: Label = _label(grund_text, _w.text_groesse)
		z.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		spalte.add_child(z)
	else:
		fehler.append("Grund-Zeile fehlt")
	if _sicht.stand_zeile_da():
		spalte.add_child(_label("Stand: Platzhalter", _w.text_groesse))
	var reihenfolge: Array[StringName] = _sicht.eintraege_reihenfolge()
	print(VOR + "REIHENFOLGE %s" % ",".join(PackedStringArray(reihenfolge)))
	if reihenfolge.is_empty() or reihenfolge[0] != SpielstandLesesicht.EINTRAG_EXPORTIEREN:
		fehler.append("Exportieren steht nicht oben")
	for eintrag: StringName in reihenfolge:
		var k: Button = _knopf(_w.eintrag_text(eintrag))
		var eintrag_grund: StringName = _sicht.eintrag_grund(eintrag)
		if _sicht.eintrag_gesperrt(eintrag):
			k.modulate.a = _w.gesperrt_deckkraft
		k.pressed.connect(_on_eintrag_getippt.bind(eintrag))
		spalte.add_child(k)
		if eintrag_grund != &"":
			var begruendung: String = _w.grund_text(eintrag_grund)
			if begruendung == "":
				fehler.append("Grund im Eintrag %s fehlt" % eintrag)
			spalte.add_child(_label(begruendung, _w.text_groesse))
		print(VOR + "EINTRAG %s gesperrt=%s oeffnet=%s grund=%s" % [eintrag, _ja(_sicht.eintrag_gesperrt(eintrag)),
				_ja(_sicht.eintrag_oeffnet(eintrag)), eintrag_grund])
	var link: StringName = SpielstandLesesicht.EINTRAG_IMPORT_LINK
	var link_knopf: Button = _knopf(_w.eintrag_text(link))
	link_knopf.flat = true
	if _sicht.eintrag_gesperrt(link):
		link_knopf.modulate.a = _w.gesperrt_deckkraft
	link_knopf.pressed.connect(_on_eintrag_getippt.bind(link))
	spalte.add_child(link_knopf)
	print(VOR + "EINTRAG %s gesperrt=%s oeffnet=%s grund=%s" % [link, _ja(_sicht.eintrag_gesperrt(link)),
			_ja(_sicht.eintrag_oeffnet(link)), _sicht.eintrag_grund(link)])
	print(VOR + "MENUE offen grund=%s stand_zeile=%s" % [grund, _ja(_sicht.stand_zeile_da())])
	return fehler


func _on_band_getippt() -> void:
	# Das Testgerüst gibt eine geladene Welt vor.
	if not _sicht.tipp_wirkt(true):
		return
	_tipps += 1
	print(VOR + "TIPP %d" % _tipps)
	var fehler: PackedStringArray = _menue_oeffnen(true)
	if not fehler.is_empty():
		print(VOR + "FEHLER %s" % "; ".join(fehler))


func _on_verstanden() -> void:
	if _sheet != null:
		_sheet.queue_free()
		_sheet = null
	print(VOR + "VERSTANDEN")
	print(VOR + "BAND %s" % ("steht" if _band.visible else "fehlt"))


func _on_eintrag_getippt(eintrag: StringName) -> void:
	if not _sicht.eintrag_oeffnet(eintrag):
		print(VOR + "EINTRAG %s oeffnet nichts" % eintrag)
		return
	print(VOR + "EINTRAG %s geoeffnet" % eintrag)


static func _ja(wert: bool) -> String:
	return "ja" if wert else "nein"


func _kasten(grund: Color, kante: Color, kante_px: int, radius: int) -> StyleBoxFlat:
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.bg_color = grund
	s.border_color = kante
	s.set_border_width_all(kante_px)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(_w.rand)
	return s


func _knopf(text: String) -> Button:
	var k: Button = Button.new()
	k.text = text
	k.custom_minimum_size = Vector2(0, _w.knopf_hoehe)
	k.add_theme_font_size_override(&"font_size", _w.text_groesse)
	return k


func _label(text: String, groesse: int) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override(&"font_size", groesse)
	l.add_theme_color_override(&"font_color", _w.schrift)
	return l
