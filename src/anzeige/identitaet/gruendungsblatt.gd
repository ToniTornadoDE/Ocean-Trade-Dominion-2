## Szene des Gründungsblatts (Reederei-Identität Story 009; GDD Visual/Audio, Game Feel, UI Requirements, AC-15, AC-18;
## UX-Spec `einstieg.md`, Layout Zones „Gründungsblatt“). Sie bildet nur den Zustand aus [GruendungsblattZustand] ab und
## trägt keine eigene Regel: Eingaben gehen an den Zustand, danach liest die Szene alles zurück. Texte kommen aus
## [GruendungsblattTexte], Hex-Werte der Tupfen aus dem Zustand. Die Szene baut weder Daten noch Tabellen und ruft weder
## Kern noch Browser-Brücke; die Gründung verlässt sie nur als [signal gruenden_getippt] mit den Parametern des Zustands.
## Die Bildschirmtastatur kommt über den [PlattformPort] (Story 014, ADR-0009 §9): Mit einem Port öffnet ein Tipp aufs
## Namensfeld das HTML-Feld des Plattform-Skripts, jede Änderung geht durch `name_live` des Zustands und das Ergebnis
## zurück ins Feld; bei offener Tastatur rückt das Blatt um `PlattformLage.tastatur_hoehe` nach oben. Ohne Port (Desktop)
## läuft die Eingabe über das Feld der Szene.
##
## Werte und Maße (dp = Pixel der Zeichenfläche) stehen als Konstanten hier, mit Quelle:
## UX-Spec `einstieg.md`, Layout Zones und Component Inventory; GDD `reederei-identitaet.md`, Visual/Audio Requirements.
class_name Gruendungsblatt
extends Control

## Der Spieler tippte „Reederei gründen“; [param parameter] sind die Gründungsparameter des Zustands (genau einmal).
signal gruenden_getippt(parameter: GruendungsblattZustand.Parameter)
## Der Spieler tippte „Abbrechen“; der Zustand hat Name, Hinweisstand und Wahl verworfen.
signal abbrechen_getippt
## Der Spieler tippte den Link „Spielstand importieren“ ([method import_link_setzen]); die Eingaben bleiben stehen.
signal import_getippt
## Ein Tupfen wurde gewählt (nur wenn der Zustand die Wahl annahm).
signal tupfen_gewaehlt(schluessel: StringName)
## Das Blatt ist nach [method oeffnen] ganz eingeglitten.
signal eingeglitten
## Das Blatt ist nach [method abgleiten] ganz abgeglitten, die Abdeckung ist aus.
signal abgeglitten

## Petrol `#0C3440` (Art Bible, UI-Palette).
const PETROL: Color = Color("#0C3440")
## Knochenweiß `#ECE4D4` (Art Bible).
const KNOCHENWEISS: Color = Color("#ECE4D4")
## Küstenlinie `#648084`: Strich am Hinweis und Platzhalter (GDD Visual/Audio „Hinweise unter dem Feld“).
const KUESTENLINIE: Color = Color("#648084")
## Seiten- und Innenrand in dp (UX: `rand_ui` 16).
const RAND: int = 16
## Radius der oberen Blattecken in dp (UX: 12).
const RADIUS: int = 12
## Höhe von Titelzeile, Namensfeld, Hinweis- und Lesezeilen, Knopf und Link-Zeile in dp (UX, Layout Zones).
const H_TITEL: int = 44
const H_FELD: int = 48
const H_ZEILE: int = 24
const H_KNOPF: int = 48
const H_LINK: int = 44
const H_SATZ: int = 39
## Abstände in dp: nach dem Feld 8, vor dem Knopf 12, Knopf zur Link-Zeile 8, Abbrechen-Fall unten `rand_unten` 16.
const ABSTAND_FELD: int = 8
const ABSTAND_KNOPF: int = 12
const ABSTAND_LINK: int = 8
const RAND_UNTEN: int = 16
## Tupfen: Durchmesser 40 dp mit Petrol-Rand 2 dp, Trefferfläche 48 × 48 dp; gewählt: Knochenweiß-Ring 3 dp, Petrol-Ring 2 dp.
const TUPFEN_DURCHMESSER: int = 40
const TUPFEN_RAND: int = 2
const TUPFEN_TREFFER: int = 48
const TUPFEN_RING_KNOCHEN: int = 3
const TUPFEN_RING_PETROL: int = 2
const TUPFEN_ANZAHL_SPALTEN_BREIT: int = 7
const TUPFEN_ANZAHL_SPALTEN_SCHMAL: int = 4
## Schriftgrößen in dp (UX: Titel 17, Feld 15, Nebentext 13).
const SCHRIFT_TITEL: int = 17
const SCHRIFT_FELD: int = 15
const SCHRIFT_NEBEN: int = 13
## Dauer des Hereingleitens (200 ms, ease-out) und des Abgleitens samt Ausblenden der Abdeckung (250 ms), in Sekunden
## (GDD Game Feel; UX-Spec, Transitions & Animations).
const DAUER_HEREIN: float = 0.2
const DAUER_AB: float = 0.25
## Breitenverhältnis in der Knopfzeile mit „Abbrechen“: „Reederei gründen“ ist der längere Text und bekommt doppelt so viel
## wie „Abbrechen“ (auf 320 dp: 93 und 187 statt 140 und 140, sonst wird der Text abgeschnitten).
const STRECKUNG_ABBRECHEN: float = 1.0
const STRECKUNG_GRUENDEN: float = 2.0
## Deckkraft des Knopfs, solange er gesperrt ist (UX: gesperrt 40 %).
const KNOPF_GESPERRT_ALPHA: float = 0.4

## Wahr: Blatt und Abdeckung wechseln sofort, ohne Bewegung (reduzierte Bewegung, UX-Spec Transitions).
var bewegung_reduziert: bool = false

var _zustand: GruendungsblattZustand = null
var _texte: GruendungsblattTexte = null
var _blatt: PanelContainer = null
var _feld: LineEdit = null
var _zaehler: Label = null
var _strich: ColorRect = null
var _hinweis: Label = null
var _hausfarbe: Label = null
var _raster: GridContainer = null
var _tupfen: Array[Tupfen] = []
var _hafen: Label = null
var _knopf: Button = null
var _abbrechen: Button = null
var _gegruendet: bool = false
var _tween: Tween = null
var _messung: Dictionary = {}
var _plattform: PlattformPort = null
var _scroll: ScrollContainer = null
var _spalte: VBoxContainer = null
# Platz unter der Knopfzeile und seine Höhe ohne Safe Area.
var _platz_unten: Control = null
var _import_link: GruendungsblattImportLink = null
var _rand_unten: int = 0
# Aktuelle Hebung des Blatts durch die Tastatur in Bildeinheiten.
var _hub: float = 0.0
# Rechteck des Namensfelds beim letzten `texteingabe_oeffnen`, und ob eine Nachführung für das nächste Bild ansteht.
var _offenes_rechteck: Rect2 = Rect2()
var _nachfuehren_geplant: bool = false
# Wahr, solange das HTML-Feld offen ist; genau ein `texteingabe_schliessen` je Öffnen.
var _eingabe_offen: bool = false


## Ein Tupfen als Kreis mit Petrol-Rand, bei Wahl mit Ringen und Häkchen. Zeichnet nur, was ihm gesagt wird; die Wahl
## liegt im Zustand.
class Tupfen extends Control:
	## Der Tupfen wurde angetippt oder per Tastatur bestätigt.
	signal getippt(schluessel: StringName)

	## Schlüssel der Hausfarbe, die der Tupfen trägt.
	var schluessel: StringName = &""
	## Füllfarbe des Tupfens.
	var farbe: Color = Color.WHITE
	## Wahr, wenn der Zustand diesen Tupfen als gewählt führt.
	var gewaehlt: bool = false

	func _init(schluessel_: StringName, farbe_: Color) -> void:
		schluessel = schluessel_
		farbe = farbe_
		custom_minimum_size = Vector2(TUPFEN_TREFFER, TUPFEN_TREFFER)
		focus_mode = Control.FOCUS_ALL
		mouse_filter = Control.MOUSE_FILTER_STOP

	func _draw() -> void:
		var mitte: Vector2 = size / 2.0
		var r: float = TUPFEN_DURCHMESSER / 2.0
		if gewaehlt:
			draw_circle(mitte, r + TUPFEN_RING_KNOCHEN + TUPFEN_RING_PETROL, PETROL)
			draw_circle(mitte, r + TUPFEN_RING_KNOCHEN, KNOCHENWEISS)
		draw_circle(mitte, r, PETROL)
		draw_circle(mitte, r - TUPFEN_RAND, farbe)
		if gewaehlt:
			var haken: PackedVector2Array = PackedVector2Array([
				mitte + Vector2(-7, 0), mitte + Vector2(-2, 6), mitte + Vector2(8, -6)])
			draw_polyline(haken, PETROL, 3.0)

	func _gui_input(event: InputEvent) -> void:
		# Controls erhalten Berührungen über die nachgebildete Maus (ADR-0007 §7); eine Quelle, kein Doppelzählen.
		# Nur Maus und nachgebildete Maus zählen (`event.device`, nie ein Vergleich mit 0); Godot bildet die Maus aus dem
		# ersten aufsetzenden Finger nach, weitere Finger erzeugen keine Mausereignisse.
		var maus: InputEventMouseButton = event as InputEventMouseButton
		if maus != null and maus.pressed and maus.button_index == MOUSE_BUTTON_LEFT \
				and (maus.device == InputEvent.DEVICE_ID_MOUSE or maus.device == InputEvent.DEVICE_ID_EMULATION):
			getippt.emit(schluessel)
			accept_event()
		elif event.is_action_pressed(&"ui_accept"):
			getippt.emit(schluessel)
			accept_event()

	func setze_gewaehlt(wert: bool) -> void:
		if gewaehlt != wert:
			gewaehlt = wert
			queue_redraw()


## Baut das Blatt aus [param zustand] und [param texte]. Einmal rufen; danach [method oeffnen]. Mit [param plattform]
## läuft das Namensfeld über das HTML-Feld und die Tastaturhöhe der Plattform (Story 014); `null` heißt Desktop.
func einrichten(zustand: GruendungsblattZustand, texte: GruendungsblattTexte, plattform: PlattformPort = null) -> void:
	if _blatt != null:
		push_error("Gruendungsblatt.einrichten: das Blatt ist schon eingerichtet")
		return
	_zustand = zustand
	_texte = texte
	_plattform = plattform
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_blatt = PanelContainer.new()
	_blatt.name = "Blatt"
	_blatt.accessibility_name = texte.text(GruendungsblattTexte.TITEL)
	_blatt.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_blatt.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_blatt.mouse_filter = Control.MOUSE_FILTER_STOP
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.bg_color = KNOCHENWEISS
	stil.corner_radius_top_left = RADIUS
	stil.corner_radius_top_right = RADIUS
	stil.content_margin_left = RAND
	stil.content_margin_right = RAND
	_blatt.add_theme_stylebox_override(&"panel", stil)
	_blatt.modulate.a = 0.0
	add_child(_blatt)
	# Das Blatt scrollt, wenn es mit Tastatur nicht in den freien Platz passt (AC-2); sonst gleicht es der Spalte.
	_scroll = ScrollContainer.new()
	_scroll.name = "Scroll"
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_blatt.add_child(_scroll)
	var spalte: VBoxContainer = VBoxContainer.new()
	spalte.add_theme_constant_override(&"separation", 0)
	spalte.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(spalte)
	_spalte = spalte
	var titel: Label = _label(texte.text(GruendungsblattTexte.TITEL), SCHRIFT_TITEL, "Titel")
	titel.custom_minimum_size.y = H_TITEL
	titel.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	spalte.add_child(titel)
	spalte.add_child(_feldzeile())
	spalte.add_child(_abstand(ABSTAND_FELD))
	spalte.add_child(_hinweiszeile())
	_hausfarbe = _label("", SCHRIFT_FELD, "Hausfarbe")
	_hausfarbe.custom_minimum_size.y = H_ZEILE
	spalte.add_child(_hausfarbe)
	spalte.add_child(_tupfenraster())
	_hafen = _label("", SCHRIFT_FELD, "Heimathafen")
	_hafen.custom_minimum_size.y = H_ZEILE
	spalte.add_child(_hafen)
	var satz: Label = _label(texte.text(GruendungsblattTexte.ENDGUELTIG), SCHRIFT_NEBEN, "Endgueltig")
	satz.custom_minimum_size.y = H_SATZ
	satz.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	spalte.add_child(satz)
	spalte.add_child(_abstand(ABSTAND_KNOPF))
	spalte.add_child(_knopfzeile())
	# Unter dem Knopf: Platz der Link-Zeile „Spielstand importieren“ ([method import_link_setzen]); mit „Abbrechen“
	# entfällt sie, dann gilt `rand_unten` (UX, Layout Zones).
	var unten: int = RAND_UNTEN if _zustand.abbrechen_sichtbar() else ABSTAND_LINK + H_LINK
	_rand_unten = unten
	_platz_unten = _abstand(unten)
	_platz_unten.name = "LinkPlatz"
	spalte.add_child(_platz_unten)
	resized.connect(_spalten_waehlen)
	resized.connect(_scroll_anpassen)
	_blatt.resized.connect(_spalten_waehlen)
	spalte.minimum_size_changed.connect(_scroll_anpassen)
	if _plattform != null:
		_feld_fuer_html_feld()
		_plattform.texteingabe_geaendert.connect(_auf_plattform_text)
		_plattform.texteingabe_beendet.connect(_auf_plattform_beendet)
		_plattform.lage_geaendert.connect(_auf_plattform_lage)
		_safe_area_anwenden(_plattform.lage())
		_blatt_heben(_plattform.lage().tastatur_hoehe)
		_scroll_anpassen()
	_aktualisieren()


# Mit Port nimmt das HTML-Feld die Eingabe; das LineEdit bekommt nie den Godot-Fokus. Sonst aktiviert Godot im Web sein
# eigenes IME-Element (stiehlt den Fokus) und holt ihn später mit `canvas.focus()` zurück, und das HTML-Feld verlöre ihn
# sofort. Ein durchsichtiges Tipp-Feld über dem LineEdit öffnet das HTML-Feld.
func _feld_fuer_html_feld() -> void:
	_feld.virtual_keyboard_enabled = false
	_feld.focus_mode = Control.FOCUS_NONE
	_feld.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tipp: Control = Control.new()
	tipp.name = "Tipp"
	tipp.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tipp.mouse_filter = Control.MOUSE_FILTER_STOP
	tipp.gui_input.connect(_auf_feld_tipp)
	_feld.add_child(tipp)


# Berührungen kommen als nachgebildete Maus (ADR-0007 §7); nur Maus und nachgebildete Maus zählen.
func _auf_feld_tipp(event: InputEvent) -> void:
	var maus: InputEventMouseButton = event as InputEventMouseButton
	if maus != null and maus.pressed and maus.button_index == MOUSE_BUTTON_LEFT \
			and (maus.device == InputEvent.DEVICE_ID_MOUSE or maus.device == InputEvent.DEVICE_ID_EMULATION):
		feld_tippen()


## Ein Tipp aufs Namensfeld: Mit Port öffnet er das HTML-Feld; ohne Port fokussiert er das Feld der Szene.
func feld_tippen() -> void:
	if _plattform == null:
		_feld.grab_focus()
		return
	_zustand.feld_angetippt()
	_eingabe_oeffnen()


func _exit_tree() -> void:
	if _plattform == null:
		return
	_eingabe_schliessen()
	_plattform.texteingabe_geaendert.disconnect(_auf_plattform_text)
	_plattform.texteingabe_beendet.disconnect(_auf_plattform_beendet)
	_plattform.lage_geaendert.disconnect(_auf_plattform_lage)


## Lässt das Blatt in 200 ms von unten hereingleiten (ease-out); bei [member bewegung_reduziert] sofort.
func oeffnen() -> void:
	await get_tree().process_frame
	if not is_instance_valid(self):
		return
	var ziel: float = _blatt.position.y
	_blatt.modulate.a = 1.0
	if bewegung_reduziert:
		eingeglitten.emit()
		return
	_blatt.position.y = size.y
	_tween = create_tween()
	_tween.tween_property(_blatt, "position:y", ziel, DAUER_HEREIN).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_messen(&"herein", DAUER_HEREIN)
	_tween.finished.connect(func() -> void:
		_ruhelage()
		eingeglitten.emit())


## Gleitet das Blatt in 250 ms ab; [param abdeckung] blendet im selben Zug aus (ohne Konfetti, ohne Pulsieren). Bei
## [member bewegung_reduziert] sofort.
func abgleiten(abdeckung: CanvasItem = null) -> void:
	if bewegung_reduziert:
		_blatt.visible = false
		if abdeckung != null:
			abdeckung.modulate.a = 0.0
		abgeglitten.emit()
		return
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(_blatt, "position:y", size.y, DAUER_AB).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	if abdeckung != null:
		_tween.tween_property(abdeckung, "modulate:a", 0.0, DAUER_AB)
	_messen(&"ab", DAUER_AB)
	_tween.finished.connect(func() -> void: abgeglitten.emit())


## Messung des letzten Gleitens: `art` (`herein`/`ab`), `ms` und `frames` vom Start des Tweens bis `finished`, `soll_ms` und
## `wenige_bilder` (wahr bei höchstens 3 gezeichneten Bildern: dann sagt `ms` über die Dauer nichts, etwa im Headless-Lauf).
## Leer vor dem ersten Gleiten und bei reduzierter Bewegung.
func gleit_messung() -> Dictionary:
	return _messung.duplicate()


## Ein Tipp auf den Tupfen [param schluessel]: wählt ihn über den Zustand und zeichnet sofort neu.
func tupfen_tippen(schluessel: StringName) -> void:
	if _zustand.tupfen_waehlen(schluessel):
		_aktualisieren()
		tupfen_gewaehlt.emit(schluessel)


## Ein Tipp auf „Reederei gründen“. Der Zustand liefert die Parameter genau einmal; danach steht der Knopf auf
## „Wird gegründet …“ und ist gesperrt.
func gruenden_tippen() -> void:
	var p: GruendungsblattZustand.Parameter = _zustand.gruenden()
	if p == null:
		return
	_eingabe_schliessen()
	_gegruendet = true
	_aktualisieren()
	gruenden_getippt.emit(p)


## Gibt das Blatt nach „Abbrechen“ im Streifen „Neue Welt“ wieder frei, mit den Eingaben (GDD AC-13).
func gruenden_zuruecknehmen() -> void:
	_zustand.gruenden_zuruecknehmen()
	_gegruendet = false
	_aktualisieren()


## Setzt den Link „Spielstand importieren“ in die Zeile unter „Reederei gründen“; nach [method einrichten]. Mit
## [param grund] (ohne Speicher, UR15) steht er gesperrt mit diesem Satz. Mit „Abbrechen“ gibt es ihn nicht (GDD Regel 2:
## nur bei leerem Speicher), der Aufruf bleibt dann ohne Wirkung.
func import_link_setzen(text: String, grund: String = "") -> void:
	if _platz_unten == null or _import_link != null or _zustand.abbrechen_sichtbar():
		return
	_import_link = GruendungsblattImportLink.new(text, grund, PETROL, SCHRIFT_FELD, SCHRIFT_NEBEN, KNOPF_GESPERRT_ALPHA)
	_import_link.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_import_link.offset_top = ABSTAND_LINK
	_import_link.offset_bottom = ABSTAND_LINK + H_LINK
	_import_link.pressed.connect(import_tippen)
	_platz_unten.add_child(_import_link)


## Der Link „Spielstand importieren“; `null`, wenn es ihn nicht gibt.
func import_link() -> GruendungsblattImportLink:
	return _import_link


## Ein Tipp auf den Link: schließt die Tastatur und meldet [signal import_getippt]. Gesperrt und nach „Reederei gründen“
## ohne Wirkung.
func import_tippen() -> void:
	if _import_link == null or _import_link.disabled or _gegruendet:
		return
	_eingabe_schliessen()
	import_getippt.emit()


## Ein Tipp auf „Abbrechen“.
func abbrechen_tippen() -> void:
	_eingabe_schliessen()
	if _zustand.abbrechen():
		_aktualisieren()
		abbrechen_getippt.emit()


## Lage der Teile im Koordinatensystem des Blatts (für Tests und Belege): `blatt`, `knopf`, `feld`, `zaehler` als [Rect2],
## `tupfen` als [Array] von [Rect2] (Trefferflächen) und `spalten` (Spalten des Rasters).
func lage() -> Dictionary:
	var ursprung: Vector2 = global_position
	var treffer: Array[Rect2] = []
	for t: Tupfen in _tupfen:
		treffer.append(Rect2(t.global_position - ursprung, t.size))
	return {
		"blatt": Rect2(_blatt.global_position - ursprung, _blatt.size),
		"knopf": Rect2(_knopf.global_position - ursprung, _knopf.size),
		"feld": Rect2(_feld.global_position - ursprung, _feld.size),
		"zaehler": Rect2(_zaehler.global_position - ursprung, _zaehler.size),
		"tupfen": treffer,
		"spalten": _raster.columns,
	}


## Das Namensfeld (Tests).
func namensfeld() -> LineEdit:
	return _feld


## Der Knopf „Reederei gründen“ (Tests).
func gruenden_knopf() -> Button:
	return _knopf


## Der Knopf „Abbrechen“; `null`, wenn es ihn nicht gibt.
func abbrechen_knopf() -> Button:
	return _abbrechen


## Die Tupfen in der Reihenfolge des Zustands (Tests).
func tupfen() -> Array[Tupfen]:
	return _tupfen.duplicate()


## Text der Zeilen: `hausfarbe`, `heimathafen`, `hinweis`, `zaehler`, `knopf`, `titel`, `satz`, `platzhalter`.
func zeilen() -> Dictionary:
	return {
		"titel": (_blatt.find_child("Titel", true, false) as Label).text,
		"satz": (_blatt.find_child("Endgueltig", true, false) as Label).text,
		"platzhalter": _feld.placeholder_text,
		"hausfarbe": _hausfarbe.text,
		"heimathafen": _hafen.text,
		"hinweis": _hinweis.text,
		"zaehler": _zaehler.text,
		"knopf": _knopf.text,
	}


# Namensfeld mit Zähler.
func _feldzeile() -> Control:
	var zeile: HBoxContainer = HBoxContainer.new()
	zeile.add_theme_constant_override(&"separation", ABSTAND_FELD)
	_feld = LineEdit.new()
	_feld.name = "Namensfeld"
	_feld.placeholder_text = _texte.text(GruendungsblattTexte.PLATZHALTER)
	_feld.accessibility_name = _feld.placeholder_text
	_feld.custom_minimum_size.y = H_FELD
	_feld.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_feld.add_theme_font_size_override(&"font_size", SCHRIFT_FELD)
	_feld.add_theme_color_override(&"font_color", PETROL)
	_feld.add_theme_color_override(&"font_placeholder_color", KUESTENLINIE)
	_feld.add_theme_color_override(&"caret_color", PETROL)
	var rahmen: StyleBoxFlat = StyleBoxFlat.new()
	rahmen.bg_color = Color(0, 0, 0, 0)
	rahmen.set_border_width_all(2)
	rahmen.border_color = PETROL
	rahmen.set_corner_radius_all(8)
	rahmen.content_margin_left = 12
	rahmen.content_margin_right = 12
	_feld.add_theme_stylebox_override(&"normal", rahmen)
	_feld.add_theme_stylebox_override(&"focus", rahmen)
	_feld.add_theme_stylebox_override(&"read_only", rahmen)
	_feld.text_changed.connect(_auf_feld_geaendert)
	_feld.focus_entered.connect(func() -> void: _zustand.feld_angetippt())
	_feld.focus_exited.connect(func() -> void:
		_zustand.feld_verlassen()
		_aktualisieren())
	zeile.add_child(_feld)
	_zaehler = _label("", SCHRIFT_NEBEN, "Zaehler")
	_zaehler.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_zaehler.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_zaehler.custom_minimum_size.x = 56
	zeile.add_child(_zaehler)
	return zeile


# Hinweiszeile: 24 dp Platz auch ohne Hinweis; Strich in Küstenlinie nur bei einem Hinweis.
func _hinweiszeile() -> Control:
	var zeile: HBoxContainer = HBoxContainer.new()
	zeile.custom_minimum_size.y = H_ZEILE
	zeile.add_theme_constant_override(&"separation", 8)
	_strich = ColorRect.new()
	_strich.color = KUESTENLINIE
	_strich.custom_minimum_size = Vector2(3, 16)
	_strich.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_strich.mouse_filter = Control.MOUSE_FILTER_IGNORE
	zeile.add_child(_strich)
	_hinweis = _label("", SCHRIFT_NEBEN, "Hinweis")
	_hinweis.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hinweis.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hinweis.clip_text = true
	zeile.add_child(_hinweis)
	return zeile


func _tupfenraster() -> Control:
	_raster = GridContainer.new()
	_raster.name = "Tupfen"
	_raster.columns = TUPFEN_ANZAHL_SPALTEN_BREIT
	_raster.add_theme_constant_override(&"h_separation", 0)
	_raster.add_theme_constant_override(&"v_separation", 0)
	for k: StringName in _zustand.tupfen_schluessel():
		var t: Tupfen = Tupfen.new(k, Color.html(_zustand.tupfen_hex(k)))
		t.name = "Tupfen_" + String(k)
		t.getippt.connect(tupfen_tippen)
		_raster.add_child(t)
		_tupfen.append(t)
	return _raster


func _knopfzeile() -> Control:
	var zeile: HBoxContainer = HBoxContainer.new()
	zeile.add_theme_constant_override(&"separation", 8)
	if _zustand.abbrechen_sichtbar():
		_abbrechen = _knopf_neu(_zustand.abbrechen_text(), true)
		_abbrechen.name = "Abbrechen"
		_abbrechen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_abbrechen.size_flags_stretch_ratio = STRECKUNG_ABBRECHEN
		_abbrechen.pressed.connect(abbrechen_tippen)
		zeile.add_child(_abbrechen)
	_knopf = _knopf_neu(_zustand.knopf_text(), false)
	_knopf.name = "Gruenden"
	_knopf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_knopf.size_flags_stretch_ratio = STRECKUNG_GRUENDEN
	_knopf.pressed.connect(gruenden_tippen)
	zeile.add_child(_knopf)
	return zeile


func _knopf_neu(text: String, umriss: bool) -> Button:
	var k: Button = Button.new()
	k.text = text
	k.accessibility_name = text
	k.custom_minimum_size.y = H_KNOPF
	k.focus_mode = Control.FOCUS_NONE
	k.add_theme_font_size_override(&"font_size", SCHRIFT_FELD)
	var vorder: Color = PETROL if umriss else KNOCHENWEISS
	for farbe: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_disabled_color"]:
		k.add_theme_color_override(farbe, vorder)
	for zustand: StringName in [&"normal", &"hover", &"pressed", &"disabled"]:
		var s: StyleBoxFlat = StyleBoxFlat.new()
		s.bg_color = Color(0, 0, 0, 0) if umriss else PETROL
		s.set_border_width_all(2)
		s.border_color = PETROL
		s.set_corner_radius_all(8)
		k.add_theme_stylebox_override(zustand, s)
	return k


func _label(text: String, groesse: int, knotenname: String) -> Label:
	var l: Label = Label.new()
	l.name = knotenname
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override(&"font_size", groesse)
	l.add_theme_color_override(&"font_color", PETROL)
	return l


func _abstand(hoehe: int) -> Control:
	var c: Control = Control.new()
	c.custom_minimum_size.y = hoehe
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


# 7 Tupfen in einer Reihe, wenn sie in die Innenbreite passen, sonst 4 + 3 (UX, Layout Zones).
func _spalten_waehlen() -> void:
	if _raster == null:
		return
	# Die Breite des Blatts kommt aus der Fläche, nicht aus `_blatt`: Dessen Mindestbreite folgt aus der Spalte, und mit
	# sieben Spalten wäre sie 368 dp; das Blatt bliebe dann breiter als das Fenster.
	var innen: float = size.x - 2.0 * RAND
	var n: int = _tupfen.size()
	var breit: int = TUPFEN_ANZAHL_SPALTEN_BREIT
	_raster.columns = breit if n * TUPFEN_TREFFER <= innen else TUPFEN_ANZAHL_SPALTEN_SCHMAL


# Öffnet das HTML-Feld über dem Namensfeld (nur mit Port, nur einmal je Fokus, nicht nach der Gründung).
func _eingabe_oeffnen() -> void:
	if _plattform == null or _eingabe_offen or _gegruendet:
		return
	_eingabe_offen = true
	_offenes_rechteck = _feld.get_global_rect()
	_plattform.texteingabe_oeffnen(&"name", _zustand.feld_text(), _offenes_rechteck)


# Schließt das HTML-Feld genau einmal, nimmt dem Namensfeld und allen Knöpfen den Godot-Fokus (sonst löst `Space` den
# zuletzt fokussierten Knopf erneut aus, Spike 013) und lässt den zuletzt gefilterten Namen im Zustand stehen.
func _eingabe_schliessen() -> void:
	if _plattform == null or not _eingabe_offen:
		return
	_eingabe_offen = false
	_plattform.texteingabe_schliessen()
	_fokus_loesen()
	# Ohne Godot-Fokus meldet das LineEdit das Verlassen nicht; der Zustand zeigt den Hinweis erst danach.
	_zustand.feld_verlassen()
	_aktualisieren()


func _fokus_loesen() -> void:
	if _feld != null and _feld.has_focus():
		_feld.release_focus()
	for k: Button in [_knopf, _abbrechen]:
		if k != null and k.has_focus():
			k.release_focus()


# Text des HTML-Felds -> `name_live` des Zustands; weicht das Ergebnis ab, geht es ins HTML-Feld zurück.
func _auf_plattform_text(text: String) -> void:
	if not _eingabe_offen:
		return
	_auf_feld_geaendert(text)
	var gefiltert: String = _zustand.feld_text()
	if gefiltert != text:
		_plattform.texteingabe_setzen(gefiltert)


# Return und Fokusverlust des HTML-Felds schließen es; Gründen löst `bestaetigt` nicht aus (Story 014, Notes).
func _auf_plattform_beendet(_grund: StringName) -> void:
	_eingabe_schliessen()


# Die Tastatur ändert die Höhe: Blatt sofort heben, das offene HTML-Feld nach dem Layout nachführen.
func _auf_plattform_lage(lage: PlattformLage) -> void:
	_safe_area_anwenden(lage)
	_blatt_heben(lage.tastatur_hoehe)
	_scroll_anpassen()
	if _eingabe_offen and is_inside_tree():
		_feld_nachfuehren()


# Die Knopfzeile endet über der unteren Safe Area (UX-Spec `einstieg.md`, Layout Zones: H − `safe_u`); die Fläche des
# Blatts reicht bis zum Bildrand. Die Tastatur deckt die Safe Area ab, deshalb zählt nur, was unter ihr hervorsteht.
func _safe_area_anwenden(lage: PlattformLage) -> void:
	_platz_unten.custom_minimum_size.y = _rand_unten + maxf(lage.safe_u - maxf(lage.tastatur_hoehe, 0.0), 0.0)


# Der Port kennt keine Verschiebung, nur `texteingabe_oeffnen` (ein offenes Feld wird ersetzt; ADR-0009 bleibt unverändert).
# Deshalb höchstens einmal je Bild und nur bei geändertem Rechteck. Risiko: Auf iOS kann das Ersetzen die Tastatur
# kurz schließen; das prüft der Gerätelauf.
func _feld_nachfuehren() -> void:
	if _nachfuehren_geplant:
		return
	_nachfuehren_geplant = true
	# Das Layout rechnet erst im nächsten Bild; vorher stünde das Rechteck noch an der alten Stelle.
	await get_tree().process_frame
	if not is_instance_valid(self):
		return
	_nachfuehren_geplant = false
	_scroll_zeigen()
	await get_tree().process_frame
	if not is_instance_valid(self) or not _eingabe_offen:
		return
	var rect: Rect2 = _feld.get_global_rect()
	if rect != _offenes_rechteck:
		_offenes_rechteck = rect
		_plattform.texteingabe_oeffnen(&"name", _zustand.feld_text(), rect)


# Hebt die Unterkante des Blatts auf [param hoehe]: beide Offsets um denselben Betrag, die Höhe bleibt. Ein laufender
# Einflug wird beendet, weil sein Ziel nicht mehr stimmt; das Blatt steht dann an seiner Ruhelage.
func _blatt_heben(hoehe: float) -> void:
	if _blatt == null:
		return
	var h: float = maxf(hoehe, 0.0)
	if _tween != null and _tween.is_valid() and _tween.is_running() and not _gegruendet:
		_tween.kill()
		_blatt.offset_top = -h
		_blatt.offset_bottom = -h
		_blatt.modulate.a = 1.0
		eingeglitten.emit()
	else:
		_blatt.offset_bottom += _hub - h
		_blatt.offset_top = _blatt.offset_bottom
	_hub = h


# `position:y` des Einflug-Tweens schreibt beide Offsets mit der damaligen Höhe (Top = Bottom minus Höhe) und friert so die
# Höhe ein; das Blatt könnte danach nie mehr schrumpfen. Die Ruhelage hat gleiche Offsets: die Höhe folgt dem Inhalt.
func _ruhelage() -> void:
	if _blatt != null and not _gegruendet:
		_blatt.offset_top = _blatt.offset_bottom


# Höhe des Scrollbereichs: Inhalt der Spalte, höchstens der freie Platz über der Tastatur (unter dem oberen Rand).
func _scroll_anpassen() -> void:
	if _scroll == null:
		return
	var inhalt: float = _spalte.get_combined_minimum_size().y
	var hoehe: float = inhalt
	if size.y > 0.0:
		var oben: float = _plattform.lage().safe_o if _plattform != null else 0.0
		hoehe = minf(inhalt, maxf(size.y - _hub - oben, float(H_KNOPF)))
	if not is_equal_approx(_scroll.custom_minimum_size.y, hoehe):
		_scroll.custom_minimum_size.y = hoehe
	if _hub > 0.0:
		_scroll_zeigen.call_deferred()


# Scrollt so, dass „Reederei gründen“ ganz sichtbar ist, das Namensfeld aber nie hinausragt (es hat Vorrang).
func _scroll_zeigen() -> void:
	if _scroll == null or _spalte == null or _hub <= 0.0:
		return
	var sicht: float = _scroll.size.y
	var feld_oben: float = _feld.global_position.y - _spalte.global_position.y
	var knopf_unten: float = _knopf.global_position.y + _knopf.size.y - _spalte.global_position.y
	var ziel: float = maxf(knopf_unten - sicht, 0.0)
	_scroll.scroll_vertical = int(ceilf(minf(ziel, feld_oben)))


# Namensfeld -> Zustand: Anhängen und Löschen am Ende laufen einzeln, alles andere (Einfügen, Ersetzen) über Leeren
# und Neueingabe. So gilt immer `name_live` des Zustands; die Szene hat keine eigene Regel.
func _auf_feld_geaendert(neu: String) -> void:
	var alt: String = _zustand.feld_text()
	if neu == alt:
		return
	if neu.begins_with(alt):
		_zustand.text_eingeben(neu.substr(alt.length()))
	elif alt.begins_with(neu):
		for i: int in alt.length() - neu.length():
			_zustand.letztes_zeichen_loeschen()
	else:
		while not _zustand.feld_text().is_empty():
			_zustand.letztes_zeichen_loeschen()
		_zustand.text_eingeben(neu)
	_aktualisieren()


# Liest alles aus dem Zustand zurück; zeichnet Tupfen nur bei Änderung neu.
func _aktualisieren() -> void:
	var text: String = _zustand.feld_text()
	if _feld.text != text:
		_feld.text = text
		_feld.caret_column = text.length()
	_feld.editable = not _gegruendet
	_zaehler.text = _zustand.zaehler_text()
	_hinweis.text = _zustand.hinweis()
	_strich.visible = not _hinweis.text.is_empty()
	_hausfarbe.text = _zustand.hausfarbe_zeile()
	_hafen.text = _texte.text(GruendungsblattTexte.HEIMATHAFEN_ZEILE).format({"hafen": _zustand.heimathafen_text()})
	var gewaehlt: StringName = _zustand.gewaehlter_tupfen()
	for t: Tupfen in _tupfen:
		t.setze_gewaehlt(t.schluessel == gewaehlt)
	_knopf.text = _zustand.knopf_text()
	_knopf.disabled = not _zustand.gruenden_frei()
	_knopf.modulate.a = KNOPF_GESPERRT_ALPHA if (_knopf.disabled and not _gegruendet) else 1.0
	if _abbrechen != null:
		_abbrechen.visible = _zustand.abbrechen_sichtbar()


# Misst das Gleiten am Tween: Start bei Tween-Start, Ende bei `finished` (ADR-0007: Frame-Protokoll).
func _messen(art: StringName, soll: float) -> void:
	var t0: int = Time.get_ticks_msec()
	var f0: int = Engine.get_process_frames()
	_tween.finished.connect(_messung_festhalten.bind(art, soll, t0, f0))


func _messung_festhalten(art: StringName, soll: float, t0: int, f0: int) -> void:
	var frames: int = Engine.get_process_frames() - f0
	_messung = {"art": art, "ms": Time.get_ticks_msec() - t0, "frames": frames,
			"soll_ms": roundi(soll * 1000.0), "wenige_bilder": frames <= 3}
