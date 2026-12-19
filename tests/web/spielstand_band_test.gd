## Beleg des Bands „Probe im Browser“ und von `persist()` im Tab und in der App (Spielstand-Story 037, GDD AC-39,
## Regel 18). Erreichbar im Preset `Testbau` über `?szene=spielstand_band`. Ohne Presentation-Epic baut die Szene das
## Band selbst nach UX-Spec `hauptbildschirm.md` (R4 Hinweisband: Pille 32 dp, Treffer 44 dp, Petrol-Hoch, Kante
## Küstenlinie, Knochenweiß 13 dp, Pfeil „›“); die Werte stammen aus `assets/data/darstellung/hinweisband.json`.
## Das Umriss-Icon „Hinweis“ fehlt (Presentation-Epic).
##
## Ausnahme zur Manifest-Regel (Darstellung nutzt weder Adapter noch `JavaScriptBridge`): Als Testszene nutzt sie den
## [IdbAdapter] und `OS.has_feature` direkt; die Anzeige selbst liest nur [SpielstandLesesicht].
##
## Ablauf: [IdbAdapter] öffnen (das lädt die Brücke), [SpeicherUmgebung.pruefen], dann zeigt das Band, was
## [SpielstandLesesicht.band] meldet. Die Szene liest nie die Brücke selbst. Konsolenzeilen:
## `SPIELSTAND_BAND: ANZEIGEART app|tab|unbekannt`, `SPIELSTAND_BAND: PERSIST angefragt=<ja|nein> gewaehrt=<ja|nein>`,
## `SPIELSTAND_BAND: BAND steht|fehlt`, `SPIELSTAND_BAND: TIPP ...`, am Ende `SPIELSTAND_BAND: ENDE BESTANDEN` oder `ENDE FEHLER <Grund>`.
## Außerhalb des Web-Builds läuft die Szene gegen den [FakeAdapter] (Tab).
## Die Emulation von `display-mode: standalone` setzt der Prüfer vor dem Laden (siehe Evidence-Datei).
extends Control

## Pfad der Werte-Datei.
const WERTE_PFAD: String = "res://assets/data/darstellung/hinweisband.json"
## Wartegrenze je Schritt in Sekunden.
const WARTE_SEKUNDEN: float = 10.0
## Schriftgröße der Prüfzeilen unter dem Band.
const ZEILEN_GROESSE: int = 14


var _umgebung: SpeicherUmgebung = null
var _sicht: SpielstandLesesicht = null
var _adapter: SpeicherAdapter = null
var _werte: HinweisbandWerte = null
var _band: Button = null
var _band_text: Label = null
var _pille: PanelContainer = null
var _zeilen: VBoxContainer = null
var _tipps: int = 0
var _offen: Dictionary = {}


func _ready() -> void:
	_werte = HinweisbandWerte.aus_text(FileAccess.get_file_as_string(WERTE_PFAD))
	if _werte == null:
		push_error("Ungültige oder fehlende Datei: %s" % WERTE_PFAD)
		print("SPIELSTAND_BAND: FEHLER Werte-Datei ungültig")
		return
	_aufbauen()
	await _lauf()


func _aufbauen() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var grund: ColorRect = ColorRect.new()
	grund.color = _werte.hintergrund
	grund.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grund.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(grund)
	_zeilen = VBoxContainer.new()
	_zeilen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_zeilen.offset_left = _werte.rand
	_zeilen.offset_right = -_werte.rand
	_zeilen.offset_top = _werte.oben + _werte.treffer_hoehe + _werte.rand
	_zeilen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_zeilen)
	# Das Band: Trefferfläche 44 dp, darin die sichtbare Pille 32 dp (UX R4).
	_band = Button.new()
	_band.name = "Hinweisband"
	_band.flat = true
	_band.focus_mode = Control.FOCUS_NONE
	_band.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_band.offset_left = _werte.rand
	_band.offset_right = -_werte.rand
	_band.offset_top = _werte.oben
	_band.offset_bottom = _werte.oben + _werte.treffer_hoehe
	_band.visible = false
	_band.button_down.connect(_pille_stil.bind(true))
	_band.button_up.connect(_pille_stil.bind(false))
	_band.pressed.connect(_on_band_getippt)
	add_child(_band)
	_pille = PanelContainer.new()
	_pille.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pille.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_pille.offset_bottom = _werte.pille_hoehe
	_band.add_child(_pille)
	_pille_stil(false)
	var reihe: HBoxContainer = HBoxContainer.new()
	reihe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pille.add_child(reihe)
	_band_text = _label("", _werte.schrift_groesse)
	_band_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_band_text.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_band_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	reihe.add_child(_band_text)
	var pfeil: Label = _label(_werte.pfeil, _werte.schrift_groesse)
	pfeil.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	reihe.add_child(pfeil)


func _lauf() -> void:
	var web: bool = OS.has_feature("web")
	_adapter = IdbAdapter.new() if web else FakeAdapter.new()
	var zaehler: AuftragsZaehler = AuftragsZaehler.new()
	_umgebung = SpeicherUmgebung.new(_adapter, zaehler)
	_sicht = SpielstandLesesicht.new(_umgebung, Spielstand.new(), KernStatus.new())
	var fehler: PackedStringArray = []
	_zeile("Band-Beleg Spielstand (Story 037)")
	if web:
		# Öffnen lädt die Brücke; ohne sie meldet der Adapter immer Tab.
		var id: int = zaehler.naechste()
		_adapter.fertig.connect(func(a: int, _e: StringName, _d: PackedByteArray) -> void: _offen[a] = true)
		(_adapter as IdbAdapter).oeffnen(id)
		await _warte(func() -> bool: return _offen.has(id))
		if not _offen.has(id):
			fehler.append("Öffnen ohne Antwort")
	_umgebung.pruefen()
	await _warte(func() -> bool:
		return _sicht.anzeigeart_bekannt() and (not _sicht.ist_app() or _umgebung.persist_beantwortet))
	fehler.append_array(_zeigen())
	if fehler.is_empty():
		print("SPIELSTAND_BAND: ENDE BESTANDEN")
	else:
		print("SPIELSTAND_BAND: ENDE FEHLER %s" % "; ".join(fehler))


## Zeigt den Stand und liefert die Fehler: eine unbeantwortete Anzeigeart oder ein unbeantwortetes `persist()` in der
## App ist kein Beleg, weder für „tab“ noch für „Band fehlt“.
func _zeigen() -> PackedStringArray:
	var fehler: PackedStringArray = []
	var kennung: StringName = _sicht.band()
	_band.visible = kennung != SpielstandLesesicht.BAND_KEINS
	_band_text.text = _werte.text_fuer(kennung)
	var art: String = "unbekannt"
	var band: String = "unbekannt"
	if _sicht.anzeigeart_bekannt():
		art = "app" if _sicht.ist_app() else "tab"
		band = "steht" if _band.visible else "fehlt"
	else:
		fehler.append("Anzeigeart ohne Antwort")
	var angefragt: String = "ja" if _umgebung.persist_beantwortet else "nein"
	var gewaehrt: String = "ja" if _sicht.persist_gewaehrt() else "nein"
	if _sicht.ist_app() and (not _umgebung.persist_beantwortet or _umgebung.persist_fehler):
		fehler.append("persist() ohne Antwort")
	_zeile("Anzeigeart: %s" % art)
	_zeile("persist() angefragt: %s, gewährt: %s" % [angefragt, gewaehrt])
	_zeile("Band: %s" % band)
	print("SPIELSTAND_BAND: ANZEIGEART %s" % art)
	print("SPIELSTAND_BAND: PERSIST angefragt=%s gewaehrt=%s" % [angefragt, gewaehrt])
	print("SPIELSTAND_BAND: BAND %s" % band)
	return fehler


func _on_band_getippt() -> void:
	# Das Testgerüst gibt eine geladene Welt vor; das Menü Spielstand gehört einer anderen Story.
	if not _sicht.tipp_wirkt(true):
		return
	_tipps += 1
	_zeile("Tipp %d: Menü Spielstand würde sich öffnen" % _tipps)
	print("SPIELSTAND_BAND: TIPP %d" % _tipps)


func _pille_stil(gedrueckt: bool) -> void:
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.bg_color = _werte.druck_grund if gedrueckt else _werte.grund
	stil.border_color = _werte.druck_kante if gedrueckt else _werte.kante
	stil.set_border_width_all(_werte.druck_kante_px if gedrueckt else _werte.kante_px)
	stil.set_corner_radius_all(_werte.radius)
	stil.content_margin_left = _werte.rand
	stil.content_margin_right = _werte.rand
	stil.content_margin_top = 0.0
	stil.content_margin_bottom = 0.0
	_pille.add_theme_stylebox_override(&"panel", stil)


func _label(text: String, groesse: int) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override(&"font_size", groesse)
	l.add_theme_color_override(&"font_color", _werte.schrift)
	return l


func _zeile(text: String) -> void:
	_zeilen.add_child(_label(text, ZEILEN_GROESSE))


func _warte(bedingung: Callable) -> void:
	var ende: int = Time.get_ticks_msec() + int(WARTE_SEKUNDEN * 1000.0)
	while not bool(bedingung.call()) and Time.get_ticks_msec() < ende:
		await get_tree().process_frame
