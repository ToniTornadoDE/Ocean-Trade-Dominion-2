## Belegszene der Ergebniskarte (Entscheidungs-Oberfläche Stories 029 und 030; Nachweis AC-63, AC-63b, AC-64, AC-67, AC-68).
## Zeigt die Karten aus der Factory auf Petrol-Grund in 390 × 844 und speichert Screenshots. Aufruf mit Nutzer-Argumenten nach
## `--`: `--satz=<name>` und `--bild=<absoluter Pfad.png>`. Sätze: `inhalt` (AC-63, AC-63b), `rest` (AC-64), `zusaetze`
## (AC-67), `ruhe` (AC-68: speichert `<bild>` nach 0 ms und `<bild ohne -0ms>-1000ms.png` nach 1 000 ms). Danach beendet sich
## die Szene. Nur Testgerüst, kein Spielcode.
extends Control

const Eintraege: GDScript = preload("res://tests/unit/entscheidungs_oberflaeche/fixtures/nachweis_eintraege.gd")
## Abstand zwischen den Karten und zum Rand in dp.
const RAND: int = 16
## Sichtbare Zeit bis zum zweiten Screenshot in AC-68.
const RUHE_S: float = 1.0


## Testgerüst des Web-Builds; liefert dort die Startparameter (`?satz=…`).
const _WEB: GDScript = preload("res://tests/web/testgeruest_web.gd")


func _ready() -> void:
	var argumente: Dictionary = {}
	for arg: String in OS.get_cmdline_user_args():
		var teile: PackedStringArray = arg.trim_prefix("--").split("=", true, 1)
		if teile.size() == 2:
			argumente[teile[0]] = teile[1]
	if OS.has_feature("web"):
		argumente["satz"] = _WEB.parameter(_WEB.startsuche, "satz")
	var satz: String = argumente.get("satz", "inhalt")
	var bild: String = argumente.get("bild", "")
	var werte: ErgebniskarteWerte = Eintraege.werte()
	var grund: ColorRect = ColorRect.new()
	grund.color = werte.schrift_auf_pille
	grund.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(grund)
	var rand: MarginContainer = MarginContainer.new()
	rand.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for seite: String in ["left", "top", "right", "bottom"]:
		rand.add_theme_constant_override("margin_" + seite, RAND)
	add_child(rand)
	var liste: VBoxContainer = VBoxContainer.new()
	liste.add_theme_constant_override(&"separation", RAND)
	rand.add_child(liste)
	_fuellen(liste, werte, "inhalt" if satz == "liste" else satz)
	await _gezeichnet()
	if bild.is_empty():
		return
	if satz == "liste":
		var links: Image = get_viewport().get_texture().get_image()
		for kind: Node in liste.get_children():
			kind.free()
		_fuellen(liste, werte, "rest")
		await _gezeichnet()
		var rechts: Image = get_viewport().get_texture().get_image()
		var beide: Image = Image.create_empty(links.get_width() * 2, links.get_height(), false, links.get_format())
		beide.blit_rect(links, Rect2i(Vector2i.ZERO, links.get_size()), Vector2i.ZERO)
		beide.blit_rect(rechts, Rect2i(Vector2i.ZERO, rechts.get_size()), Vector2i(links.get_width(), 0))
		print("ERGEBNISKARTEN_BILD ", bild, " ", error_string(beide.save_png(bild)))
		get_tree().quit()
		return
	_speichern(bild)
	if satz == "ruhe":
		await get_tree().create_timer(RUHE_S).timeout
		await _gezeichnet()
		_speichern(bild.replace("-0ms.png", "-1000ms.png"))
	get_tree().quit()


func _fuellen(liste: VBoxContainer, werte: ErgebniskarteWerte, satz: String) -> void:
	for eintrag: Variant in _eintraege(satz):
		if eintrag is String:
			var kopf: Label = Label.new()
			kopf.text = eintrag
			kopf.add_theme_color_override(&"font_color", werte.schrift_leise)
			kopf.add_theme_font_size_override(&"font_size", werte.groesse_klein)
			liste.add_child(kopf)
		else:
			liste.add_child(Ergebniskarte.new(werte, eintrag as Ergebniskarte.Daten))


func _eintraege(satz: String) -> Array:
	match satz:
		"rest":
			return ["AC-64 · Fenster aus AC-39"] + Eintraege.fenster_ac39() + ["AC-64 · weiteres Fenster"] + [Eintraege.e4_grenze()]
		"zusaetze":
			return ["AC-67 · Spielstand AC-47", Eintraege.aufgeloest_ac47(), "AC-67 · Spielstand AC-55",
					Eintraege.fenster_48h_ac55()]
		"ruhe":
			return ["AC-68 · Nachweis Bereit", Eintraege.e1_ac6()]
	return ["AC-63 · E1 aus AC-6", Eintraege.e1_ac6(), "AC-63b · Stufe −2 und Stufe 0", Eintraege.minus_mittel(),
			Eintraege.kaum_wirkung()]


func _gezeichnet() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw


func _speichern(pfad: String) -> void:
	var fehler: Error = get_viewport().get_texture().get_image().save_png(pfad)
	print("ERGEBNISKARTEN_BILD ", pfad, " ", error_string(fehler))
