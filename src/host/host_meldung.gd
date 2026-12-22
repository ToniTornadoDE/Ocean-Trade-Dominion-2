## Verbindet den [Meldebildschirm] (L4 bis L7) mit Einstieg, Export und Neuladen (einstieg/011; GDD Einstieg Regel 2, GDD
## Spielstand Regel 15; UX-Spec `einstieg.md`, EI-UX-AC-23, -24, -27).
##
## Er liegt über Karte und Oberfläche und unter dem Gründungsblatt und steht nur, solange der Einstieg die Meldung zeigt.
## „Neue Welt“ geht an den Einstieg: Gründungsblatt und Streifen laufen wie sonst, „Abbrechen“ führt hierher zurück.
##
## Den Export zeigt er in einem eigenen Sheet-Stapel mit denselben Klassen wie die Oberfläche, weil es sie bei beschädigten
## Regeldaten (L7) nicht gibt. Er liest und schreibt dabei nichts; nur bei L7 liest er die Plätze einmal selbst, denn das Laden
## endet dort vor dem ersten Lesen (Regel 11, Schritt 1). Eine Generation beansprucht er nie.
class_name HostMeldung
extends Control

## Erste Auftrags-ID für das Lesen der Plätze bei L7; getrennt von Laden, Sichern und [SpeicherUmgebung].
const ERSTE_AUFTRAG_ID: int = 2_000_000
const _OK: StringName = &"ok"


## Geprüfte Werte aller Teile.
class Werte extends RefCounted:
	var meldung: MeldebildschirmWerte = null
	var laden: LadebildschirmWerte = null
	var masse: OberflaecheMasse = null
	var band: HinweisbandWerte = null
	var spielstand: SpielstandMeldungenWerte = null
	var sheets: SpielstandSheetsWerte = null
	## Pfad der ersten ungültigen Datei; leer, wenn alle gelten.
	var fehler_pfad: String = ""


	## Liest die Texte der Dateien; [param oberflaeche_roh] ist das Ergebnis von [method HostOberflaeche.dateien_lesen].
	static func aus_roh(meldung_roh: String, lade_roh: String, oberflaeche_roh: Dictionary) -> Werte:
		var w: Werte = Werte.new()
		w.meldung = MeldebildschirmWerte.aus_text(meldung_roh)
		w.laden = LadebildschirmWerte.aus_text(lade_roh)
		w.masse = OberflaecheMasse.aus_text(String(oberflaeche_roh.get(HostOberflaeche.PFAD_MASSE, "")))
		w.band = HinweisbandWerte.aus_text(String(oberflaeche_roh.get(HostOberflaeche.PFAD_HINWEISBAND, "")))
		w.spielstand = SpielstandMeldungenWerte.aus_text(String(oberflaeche_roh.get(HostOberflaeche.PFAD_MELDUNGEN, "")))
		w.sheets = SpielstandSheetsWerte.aus_text(FileAccess.get_file_as_string(SpielstandSheetsWerte.DATEI))
		for teil: Array in [[w.meldung, MeldebildschirmWerte.DATEI], [w.laden, "ladebildschirm.json"],
				[w.masse, HostOberflaeche.PFAD_MASSE], [w.band, HostOberflaeche.PFAD_HINWEISBAND],
				[w.spielstand, HostOberflaeche.PFAD_MELDUNGEN], [w.sheets, SpielstandSheetsWerte.DATEI]]:
			if teil[0] == null:
				w.fehler_pfad = teil[1]
				break
		return w


var _werte: Werte
var _plattform: PlattformPort
var _ablauf: HostSpielstandAblauf
var _merker: HostMerkAdapter
var _neu_laden: Callable
var _einstieg: Einstieg = null
var _schirm: Meldebildschirm
var _band: Hinweisband
var _wahl: Verteilung.Wahl = null
# Export: Stapel und Zustand der Sheet-Klassen, dazu die Fläche mit dem Inhalt; leer, solange die Meldung steht.
var _stapel: SheetStapel
var _sheets: EoSpielstandSheets
var _flaeche: PanelContainer
var _inhalt: EoSpielstandSheetKnoten = null
var _lese_id: int = -1
var _lese_stores: Array[StringName] = []


## [param werte] sind gültig ([member Werte.fehler_pfad] leer), [param merker] hält die gelesenen Bytes, [param uhr] datiert
## den Dateinamen, [param neu_laden] lädt die Seite neu (ungültig: ohne Wirkung), [param band_sicht] sagt, welches Band steht.
func _init(werte: Werte, plattform: PlattformPort, merker: HostMerkAdapter, uhr: UhrPort, neu_laden: Callable,
		band_sicht: SpielstandLesesicht) -> void:
	name = "Meldung"
	_werte = werte
	_plattform = plattform
	_merker = merker
	_neu_laden = neu_laden
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	var eingaenge: HostEingaenge = HostEingaenge.new()
	_ablauf = HostSpielstandAblauf.new(null, merker, uhr, func() -> int: return eingaenge.zeitzone_versatz_s())
	_schirm = Meldebildschirm.new()
	_schirm.name = "Meldebildschirm"
	_schirm.einrichten(werte.meldung, werte.laden)
	_schirm.knopf_getippt.connect(_auf_knopf)
	add_child(_schirm)
	_flaeche_bauen()
	_sheets_bauen()
	_band = Hinweisband.new()
	_band.name = "Hinweisband"
	add_child(_band)
	if band_sicht != null:
		_band.einrichten(band_sicht, werte.band)
	_plattform.lage_geaendert.connect(_auf_lage)
	_plattform.tippflaeche_ergebnis.connect(_auf_tippflaeche)
	_plattform.zurueck_geste.connect(_export_schliessen)
	resized.connect(func() -> void: _auf_lage(_plattform.lage()))


## Folgt [param einstieg]: Die Meldung steht genau dann, wenn er [constant Verteilung.Bildschirm.MELDUNG] zeigt.
func einstieg_verbinden(einstieg: Einstieg) -> void:
	_einstieg = einstieg
	einstieg.bildschirm_gewaehlt.connect(func(wahl: Verteilung.Wahl) -> void: _auf_bildschirm(wahl.bildschirm))
	einstieg.bildschirm_gewechselt.connect(_auf_bildschirm)


## Zeigt die Meldung zu [param wahl]. Der Host ruft das bei beschädigten Regeldaten selbst, weil es dort keinen Einstieg gibt.
func zeigen(wahl: Verteilung.Wahl) -> void:
	_wahl = wahl
	visible = true
	_auf_lage(_plattform.lage())
	_schirm.zeigen(wahl.code, _knoepfe(), not _plattform.lage().reduzierte_bewegung_system)
	if wahl.code == &"L7" and _merker.leer():
		_plaetze_lesen()


## Der Meldebildschirm (Diagnose und Tests).
func schirm() -> Meldebildschirm:
	return _schirm


## Das Hinweisband über der Meldung (Diagnose und Tests).
func band() -> Hinweisband:
	return _band


## Der offene Inhalt des Exports; `null`, solange die Meldung steht.
func export_inhalt() -> EoSpielstandSheetKnoten:
	return _inhalt


func _process(_delta: float) -> void:
	# Ohne Welt bewirkt ein Tipp auf das Band nichts (EI-UX-AC-27).
	if visible:
		_band.aktualisieren(false)


func _unhandled_input(event: InputEvent) -> void:
	if visible and _inhalt != null and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_export_schliessen()


func _auf_bildschirm(bildschirm: Verteilung.Bildschirm) -> void:
	if bildschirm == Verteilung.Bildschirm.MELDUNG:
		zeigen(_einstieg.wahl())
	else:
		_export_schliessen()
		visible = false


# Bei L7 steht der Export erst, wenn die Plätze gelesen sind und es welche gibt (GDD Spielstand, Meldungen: „Export überall,
# wo Plätze vorhanden sind“). Bei L4 bis L6 hat das Laden sie schon gelesen.
func _knoepfe() -> Array[StringName]:
	var liste: Array[StringName] = _wahl.knoepfe.duplicate()
	if _wahl.code == &"L7" and _merker.leer():
		liste.erase(&"export")
	return liste


func _auf_knopf(knopf: StringName) -> void:
	match knopf:
		&"export", &"rohexport":
			_ablauf.export_anbieten()
		&"neue_welt":
			if _einstieg != null:
				_einstieg.neue_welt_waehlen()
		&"neu_laden":
			if _neu_laden.is_valid():
				_neu_laden.call()


func _auf_lage(lage: PlattformLage) -> void:
	_schirm.safe_area_setzen(lage.safe_o, lage.safe_u)
	_flaeche.custom_minimum_size.y = _werte.masse.sheet_min + lage.safe_u
	var bild: Dictionary = {"b": size.x, "h": size.y, "safe_o": lage.safe_o, "safe_u": lage.safe_u}
	_stapel.bild_setzen(bild, lage.safe_o)
	_band.bild_setzen(bild)
	if _inhalt != null:
		_inhalt.aktualisieren(null)


func _plaetze_lesen() -> void:
	if _lese_id >= 0:
		return
	_lese_id = ERSTE_AUFTRAG_ID
	_lese_stores = [AdapterFormat.STORE_PLAETZE, AdapterFormat.STORE_JOURNAL]
	_merker.fertig.connect(_auf_gelesen)
	_merker.oeffnen(_lese_id)


func _auf_gelesen(auftrag_id: int, ergebnis: StringName, _daten: PackedByteArray) -> void:
	if auftrag_id != _lese_id:
		return
	if ergebnis == _OK and not _lese_stores.is_empty():
		_lese_id += 1
		_merker.lesen_alle(_lese_id, _lese_stores.pop_front())
		return
	_merker.fertig.disconnect(_auf_gelesen)
	if _wahl != null and visible:
		_schirm.knoepfe_setzen(_knoepfe())


func _flaeche_bauen() -> void:
	_flaeche = PanelContainer.new()
	_flaeche.name = "Export"
	_flaeche.visible = false
	_flaeche.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_flaeche.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.bg_color = _werte.masse.sheet_grund
	stil.corner_radius_top_left = int(_werte.masse.sheet_radius)
	stil.corner_radius_top_right = int(_werte.masse.sheet_radius)
	stil.content_margin_left = _werte.masse.rand_ui
	stil.content_margin_right = _werte.masse.rand_ui
	# Unten hält der Inhalt seinen Rand samt Safe Area selbst.
	_flaeche.add_theme_stylebox_override(&"panel", stil)
	add_child(_flaeche)


func _sheets_bauen() -> void:
	_stapel = SheetStapel.new(_werte.masse, {"b": 0.0, "h": 0.0, "safe_o": 0.0, "safe_u": 0.0}, 0.0)
	var w: EoSpielstandSheets.Wurzel = EoSpielstandSheets.Wurzel.new()
	w.eintrag_h = _werte.masse.eintrag_h
	w.stapel = func() -> SheetStapel: return _stapel
	w.auflegen = func(sheet: Sheet) -> void:
		_stapel.aufsetzen(sheet)
		_zeichnen()
	w.ersetzen = func(sheet: Sheet) -> void:
		_stapel.ersetzen(sheet)
		_zeichnen()
	w.zurueck = _export_schliessen
	w.schliessen = _export_schliessen
	w.neu_zeichnen = _zeichnen
	_sheets = EoSpielstandSheets.new(w)
	_ablauf.export_zeigen.connect(_sheets.export_zeigen)
	# Kommt der Tipp in Godot an, fehlt die Fläche des Browsers: Der Export hat nicht geklappt.
	var gescheitert: Callable = func() -> void: _sheets.export_melden(EoSpielstandSheets.ERGEBNIS_GESCHEITERT)
	_sheets.export_datei_getippt.connect(gescheitert)
	_sheets.export_text_getippt.connect(gescheitert)


# Baut den Inhalt zum obersten Sheet neu; ohne Sheet steht wieder die Meldung.
func _zeichnen() -> void:
	if _inhalt != null:
		_flaeche.remove_child(_inhalt)
		_inhalt.queue_free()
		_inhalt = null
	_flaeche.visible = not _stapel.leer()
	_schirm.sheet().visible = _stapel.leer()
	var stand: EoSpielstandSheets.Stand = _sheets.stand(_stapel.oben()) if not _stapel.leer() else null
	if stand == null:
		return
	_inhalt = EoSpielstandSheetKnoten.new(_sheets, stand, _werte.spielstand, _werte.sheets, _werte.masse, _plattform,
			int(Time.get_time_zone_from_system()["bias"]), _export_schliessen, Callable(), "")
	_inhalt.tippflaechen_einrichten(_ablauf.tippflaeche_inhalt, func() -> bool: return visible)
	_flaeche.add_child(_inhalt)


func _export_schliessen() -> void:
	if _stapel.leer():
		return
	_stapel.schliessen()
	_zeichnen()
	_sheets.stapel_geaendert()


func _auf_tippflaeche(kennung: int, ergebnis: StringName, _daten: PackedByteArray) -> void:
	if _inhalt == null or ergebnis == PlattformPort.TIPP_ABGEBROCHEN:
		return
	var ok: bool = ergebnis == PlattformPort.TIPP_OK
	match kennung:
		PlattformPort.TIPPFLAECHE_EXPORT_DATEI:
			_sheets.export_melden(EoSpielstandSheets.ERGEBNIS_DATEI if ok else EoSpielstandSheets.ERGEBNIS_GESCHEITERT)
		PlattformPort.TIPPFLAECHE_EXPORT_TEXT:
			_sheets.export_melden(EoSpielstandSheets.ERGEBNIS_TEXT if ok else EoSpielstandSheets.ERGEBNIS_GESCHEITERT)
