## Verbindet den [Meldebildschirm] mit Einstieg, Kern, Export und Neuladen (einstieg/011; GDD Einstieg Regel 2, GDD
## Spielstand Regel 15 und Meldungen; UX-Spec `einstieg.md`, EI-UX-AC-23 bis -27; UX-Spec `spielstand.md`, SP4, SP-17).
##
## Er liegt über Karte und Oberfläche und unter dem Gründungsblatt. Was steht, folgt je Bild aus dem Bildschirm des
## Einstiegs, der Uhrprüfung des Kerns und dem Ladeergebnis ([enum Art]); die Uhr-Rückfrage deckt so auch mitten im Besuch
## Karte und Sheets.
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
## Grund im [KernStatus] bei ungültiger Geräteuhr ([method Kern.zeit_pruefen]).
const GRUND_UHR_UNGUELTIG: StringName = &"ungueltige_geraeteuhr"
const _VERSTANDEN: StringName = &"verstanden"

## Was gerade steht.
enum Art {
	KEINE,
	## L4 bis L7.
	MELDUNG,
	## L8: „Stimmt das Datum?“.
	UHR,
	## L8 nach „Nein“.
	UHR_NEIN,
	## L9.
	UHR_UNGUELTIG,
	## L10 oder das Schreiben der neuen Welt scheiterte: „Speichern nicht möglich“.
	OHNE_SPEICHER,
	## Nach gescheiterter Gründung und „Verstanden“: Ladebildschirm mit Band, bis zum Neuladen.
	NUR_GRUND,
	## Nach dem Neuladen eines unvollständigen Imports, über der Karte.
	EINTRAEGE_FEHLEN,
}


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


## Lesesicht für das Band über der Meldung. Nach gescheiterter Gründung steht „Speichern nicht möglich“ (UX-Spec
## `spielstand.md`, SP-17), auch wenn der Spielstand selbst noch einen Speicher meldet.
class BandSicht extends SpielstandLesesicht:
	## Die Gründung ist gescheitert, bis zum Neuladen sichert nichts mehr.
	var gruendung_gescheitert: bool = false


	func band() -> StringName:
		return BAND_SPEICHERN_NICHT_MOEGLICH if gruendung_gescheitert else super.band()


var _werte: Werte
var _band_sicht: BandSicht
var _plattform: PlattformPort
var _ablauf: HostSpielstandAblauf
var _merker: HostMerkAdapter
var _neu_laden: Callable
var _einstieg: Einstieg = null
var _schirm: Meldebildschirm
var _band: Hinweisband
var _wahl: Verteilung.Wahl = null
var _kern: Kern = null
var _sperren: Callable = Callable()
var _art: Art = Art.KEINE
var _uhr_verneint: bool = false
var _eintraege_fehlen: bool = false
var _versatz_s: Callable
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
		band_sicht: BandSicht) -> void:
	name = "Meldung"
	_werte = werte
	_plattform = plattform
	_merker = merker
	_neu_laden = neu_laden
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	var eingaenge: HostEingaenge = HostEingaenge.new()
	_versatz_s = func() -> int: return eingaenge.zeitzone_versatz_s()
	_ablauf = HostSpielstandAblauf.new(null, merker, uhr, _versatz_s)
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
	# Ohne Welt bewirkt ein Tipp nichts und zeigt keinen Druck (EI-UX-AC-27).
	_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_band_sicht = band_sicht
	if band_sicht != null:
		_band.einrichten(band_sicht, werte.band)
	_plattform.lage_geaendert.connect(_auf_lage)
	_plattform.tippflaeche_ergebnis.connect(_auf_tippflaeche)
	_plattform.zurueck_geste.connect(_export_schliessen)
	resized.connect(func() -> void: _auf_lage(_plattform.lage()))


## Folgt [param einstieg] und der Uhrprüfung von [param kern]. [param sperren] ist `func(an: bool)`: Solange etwas steht, nimmt
## die Oberfläche darunter keine Eingabe an, und ihre Tippflächen im Browser fallen weg; sie lägen sonst über den Knöpfen.
func verbinden(einstieg: Einstieg, kern: Kern, sperren: Callable) -> void:
	_sperren = sperren
	_einstieg = einstieg
	_kern = kern
	einstieg.bildschirm_gewaehlt.connect(func(_w: Verteilung.Wahl) -> void: _bestimmen())
	einstieg.bildschirm_gewechselt.connect(func(_b: Verteilung.Bildschirm) -> void: _bestimmen())


## Merkt [param ergebnis] des Ladens: Fehlen Einträge des Imports, steht das Sheet dazu über der Karte.
func ladeergebnis_melden(ergebnis: LadeErgebnis) -> void:
	_eintraege_fehlen = ergebnis != null and ergebnis.eintraege_fehlen


## Zeigt die Meldung zu [param wahl]. Der Host ruft das bei beschädigten Regeldaten selbst, weil es dort keinen Einstieg gibt.
func zeigen(wahl: Verteilung.Wahl) -> void:
	_wahl = wahl
	_art = Art.MELDUNG
	visible = true
	_auf_lage(_plattform.lage())
	_schirm.zeigen(wahl.code, _knoepfe(), not _plattform.lage().reduzierte_bewegung_system)
	if wahl.code == &"L7" and _merker.leer():
		_plaetze_lesen()


## Die geprüften Werte des Hinweisbands.
func band_werte() -> HinweisbandWerte:
	return _werte.band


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
	if _einstieg != null:
		_bestimmen()
	# Ohne Welt bewirkt ein Tipp auf das Band nichts (EI-UX-AC-27).
	if visible:
		_band.aktualisieren(false)


func _unhandled_input(event: InputEvent) -> void:
	if visible and _inhalt != null and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_export_schliessen()


# Was jetzt stehen muss. Der Einstieg geht vor; die Uhr zählt erst, wenn eine Welt geladen ist.
func _art_jetzt() -> Art:
	match _einstieg.bildschirm():
		Verteilung.Bildschirm.MELDUNG:
			return Art.MELDUNG
		Verteilung.Bildschirm.SHEET_SPEICHERN_NICHT_MOEGLICH:
			return Art.OHNE_SPEICHER
		Verteilung.Bildschirm.LADEBILDSCHIRM:
			return Art.NUR_GRUND
		Verteilung.Bildschirm.KARTE:
			match _kern.kern_status().grund:
				UhrPruefung.GRUND:
					return Art.UHR_NEIN if _uhr_verneint else Art.UHR
				GRUND_UHR_UNGUELTIG:
					return Art.UHR_UNGUELTIG
			return Art.EINTRAEGE_FEHLEN if _eintraege_fehlen else Art.KEINE
	return Art.KEINE


func _bestimmen() -> void:
	var neu: Art = _art_jetzt()
	if neu != Art.UHR and neu != Art.UHR_NEIN:
		_uhr_verneint = false
	if neu == _art:
		if neu == Art.UHR:
			_schirm.datum_setzen(_datum_text())
		return
	var alt: Art = _art
	_art = neu
	_sperren.call(neu != Art.KEINE)
	if alt == Art.KEINE:
		_plattform.texteingabe_schliessen()
	_export_schliessen()
	var bewegt: bool = not _plattform.lage().reduzierte_bewegung_system
	if neu == Art.KEINE:
		if alt == Art.UHR and bewegt:
			_schirm.ausfahren(func() -> void: visible = _art != Art.KEINE)
		else:
			visible = false
		return
	if neu == Art.MELDUNG:
		zeigen(_einstieg.wahl())
		return
	visible = true
	_auf_lage(_plattform.lage())
	if neu == Art.NUR_GRUND:
		if _band_sicht != null:
			_band_sicht.gruendung_gescheitert = true
		_schirm.nur_grund_zeigen()
	else:
		# Nach „Nein“ tauscht das Sheet nur den Inhalt.
		_schirm.inhalt_zeigen(_inhalt_zu(neu), bewegt and neu != Art.UHR_NEIN)


func _inhalt_zu(art: Art) -> Meldebildschirm.Inhalt:
	var i: Meldebildschirm.Inhalt
	match art:
		Art.UHR:
			i = _schirm.inhalt_zu(&"L8")
			i.datum = _datum_text()
			i.knoepfe = [&"nein", &"ja"]
			return i
		Art.UHR_NEIN:
			return _schirm.inhalt_zu(&"L8_nein")
		Art.UHR_UNGUELTIG:
			return _schirm.inhalt_zu(&"L9")
	i = Meldebildschirm.Inhalt.new()
	i.knoepfe = [_VERSTANDEN]
	var t: SpielstandMeldungenWerte = _werte.spielstand
	if art == Art.OHNE_SPEICHER:
		i.titel = t.sheet_titel
		i.satz = t.sheet_text
		i.knopf_texte = {_VERSTANDEN: t.sheet_knopf}
	else:
		i.titel = t.eintraege_fehlen_titel
		i.satz = t.eintraege_fehlen_text
		i.knopf_texte = {_VERSTANDEN: t.eintraege_fehlen_knopf}
		i.scrim = t.scrim
	return i


# Liegt die Uhr nach der Spielzeit, ist die Zielzeit des Kerns die gelesene Uhr.
func _datum_text() -> String:
	return _werte.meldung.datum_text(_kern.zielzeit_s() + int(_versatz_s.call()))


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
		&"ja", &"nein":
			if _kern.uhr_rueckfrage_beantworten(knopf == &"ja"):
				_uhr_verneint = knopf == &"nein"
			_bestimmen()
		_VERSTANDEN:
			_eintraege_fehlen = false
			_einstieg.sheet_schliessen()
			_bestimmen()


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
	if _wahl != null and _art == Art.MELDUNG:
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
