## Belegszene des Grundsätze-Blatts (EO Story 015; Engpass AC-40, AC-42, AC-43). Zeichnet den Zustand aus
## [GrundsaetzeBlatt] schematisch in 390 × 844 und speichert Screenshots nach `--ordner=<absoluter Pfad>`.
## Nur Testgerüst, kein Spielcode; Farben sind Belegwerte der UI-Palette (Petrol-Hoch, Knochenweiß).
extends Control

const Fx: GDScript = preload("res://tests/unit/entscheidungs_oberflaeche/fixtures/eo_masse_fixture.gd")
const PETROL: Color = Color("1d4650")
const KNOCHENWEISS: Color = Color("efe8da")
const GELTENDE: Dictionary = {"am_kai": "zuerst_da", "beim_laden": "aelteste", "bei_stau": "kurz_laden"}

var _ordner: String = ""


## Haltezeit je Bild im Web-Build, damit der Browser es aufnehmen kann (Sekunden).
const WEB_HALT_S: float = 4.0


## Höhe einer Lesezeile im Kopf (dp), wie `lesezeile_h` in `grundsaetze_blatt.json`.
const LESEZEILE_H: float = 18.0
## Schriftgröße der Lesezeilen (px), wie `groesse_klein` der Darstellungswerte; passt in `LESEZEILE_H`.
const KOPF_GROESSE: int = 13


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--ordner="):
			_ordner = arg.trim_prefix("--ordner=")
	var kern: EoFakeKernGrundsatz = EoFakeKernGrundsatz.new()
	kern.geltende = GELTENDE.duplicate()
	var blatt: GrundsaetzeBlatt = _blatt(kern)
	blatt.oeffnen(1, GELTENDE, GrundsaetzeBlatt.REITER_BEI_STAU)
	blatt.tippen(0)
	await _bild(blatt, "eg-grundsaetze-blatt.png", false)
	await _bild(blatt, "eg-tippflaechen.png", true)
	kern.verzug_ms = 300
	blatt.bestaetigen(0)
	blatt.aktualisieren(150)
	await _bild(blatt, "eg-wird-gesichert.png", false)
	for grund: StringName in [&"wahl_unbekannt", &"wahl_unveraendert", &"fach_unbekannt"]:
		var k2: EoFakeKernGrundsatz = EoFakeKernGrundsatz.new()
		k2.geltende = GELTENDE.duplicate()
		k2.journal_grund = grund
		var b2: GrundsaetzeBlatt = _blatt(k2)
		b2.oeffnen(1, GELTENDE, GrundsaetzeBlatt.REITER_BEI_STAU)
		b2.tippen(0)
		b2.weg().senden(b2.weg().gewaehltes_kommando(), 0)
		await _bild(b2, "eg-ablehnung-%s.png" % grund, false)
	if not OS.has_feature("web"):
		get_tree().quit()


func _blatt(kern: EoFakeKernGrundsatz) -> GrundsaetzeBlatt:
	var w: GrundsaetzeBlatt.Werte = GrundsaetzeBlatt.Werte.aus_text(FileAccess.get_file_as_string(GrundsaetzeBlatt.Werte.DATEI))
	var ww: KommandoWeg.Werte = KommandoWeg.Werte.aus_text(FileAccess.get_file_as_string(KommandoWeg.Werte.DATEI))
	return GrundsaetzeBlatt.new(kern, ww, w, null, null, 60, 4, func(g: StringName) -> String: return String(g), 1)


func _bild(blatt: GrundsaetzeBlatt, name: String, rahmen: bool) -> void:
	for k: Node in get_children():
		k.free()
	var m: OberflaecheMasse = Fx.masse()
	var bild: Dictionary = Fx.REF
	var zeilen: PackedInt32Array = GrundsaetzeBlatt.umbruch_zeilen(blatt.kopf_zeilen(), ThemeDB.fallback_font, KOPF_GROESSE,
			390.0 - 2.0 * m.rand_ui)
	var s: Sheet = blatt.sheet_zu(60.0, zeilen)
	var grund: ColorRect = ColorRect.new()
	grund.color = Color("0e2a31")
	grund.size = Vector2(390, 844)
	add_child(grund)
	var oben: float = s.oberkante(m, bild, Fx.kf_oben(bild))
	var flaeche: ColorRect = ColorRect.new()
	flaeche.color = PETROL
	flaeche.position = Vector2(0, oben)
	flaeche.size = Vector2(390, 844 - oben)
	add_child(flaeche)
	var y: float = oben + m.griff_h
	_text("‹ Zurück   " + blatt.titel(), Vector2(m.rand_ui, y), 18)
	y += m.titel_h
	var kopf: PackedStringArray = blatt.kopf_zeilen()
	for i: int in kopf.size():
		_text(kopf[i], Vector2(m.rand_ui, y), KOPF_GROESSE)
		y += LESEZEILE_H * maxi(zeilen[i] if i < zeilen.size() else 1, 1)
	var elemente: Array[Rect2] = blatt.reiter_flaechen(m, bild, 60.0, zeilen)
	var namen: Array[String] = blatt.reiter_namen()
	for i: int in elemente.size():
		_kasten(elemente[i], namen[i], i == blatt.reiter_aktiv(), rahmen)
	var felder: Array[Dictionary] = s.bedienelemente(m, bild, Fx.kf_oben(bild))
	var fi: int = 0
	for e: Dictionary in felder:
		var r: Rect2 = e["rect"]
		if e["name"] == Sheet.ELEMENT_FELD:
			if fi < blatt.anzahl_wahlen():
				var t: String = blatt.wahl_name(fi) + "\n" + blatt.feld_zeile2(fi, "Plus · klein · lohnt ab morgen")
				if blatt.feld_gesetzt(fi):
					t = "✓ " + t
				_kasten(r.grow(-2), t, blatt.gewaehlt(fi), rahmen)
			elif rahmen:
				_kasten(r.grow(-2), "(frei)", false, true)
			fi += 1
		elif e["name"] == Sheet.ELEMENT_KNOPF:
			var frei: bool = blatt.knopf() != KommandoWeg.Knopf.GESPERRT
			var k: ColorRect = ColorRect.new()
			k.color = KNOCHENWEISS if frei else KNOCHENWEISS.darkened(0.55)
			k.position = r.position
			k.size = r.size
			add_child(k)
			var l: Label = _label(blatt.knopf_text(), r.position, 18, PETROL)
			l.size = r.size
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		elif rahmen:
			_kasten(r, String(e["name"]), false, true)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	if OS.has_feature("web"):
		print("GRUNDSAETZE_BILD ", name)
		await get_tree().create_timer(WEB_HALT_S).timeout
		return
	var pfad: String = _ordner.path_join(name)
	print("GRUNDSAETZE_BILD ", pfad, " ", error_string(get_viewport().get_texture().get_image().save_png(pfad)))


func _kasten(r: Rect2, text: String, betont: bool, rahmen: bool) -> void:
	var p: Panel = Panel.new()
	var st: StyleBoxFlat = StyleBoxFlat.new()
	st.bg_color = Color(0, 0, 0, 0)
	st.border_color = KNOCHENWEISS if (betont or rahmen) else KNOCHENWEISS.darkened(0.6)
	st.set_border_width_all(3 if betont else 1)
	st.set_corner_radius_all(8)
	p.add_theme_stylebox_override(&"panel", st)
	p.position = r.position
	p.size = r.size
	add_child(p)
	var l: Label = _label(text + ("  [%d×%d]" % [int(r.size.x), int(r.size.y)] if rahmen else ""), r.position + Vector2(8, 4), 14, KNOCHENWEISS)
	l.size = r.size - Vector2(16, 8)


func _text(t: String, pos: Vector2, groesse: int) -> float:
	var l: Label = _label(t, pos, groesse, KNOCHENWEISS)
	# Erst umbrechen, dann die Breite festlegen: sonst wächst das Label auf die volle Textbreite.
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(390 - 2 * pos.x, 0)
	l.size = Vector2(390 - 2 * pos.x, 0)
	return l.get_combined_minimum_size().y


func _label(t: String, pos: Vector2, groesse: int, farbe: Color) -> Label:
	var l: Label = Label.new()
	l.text = t
	l.position = pos
	l.add_theme_font_size_override(&"font_size", groesse)
	l.add_theme_color_override(&"font_color", farbe)
	add_child(l)
	return l
