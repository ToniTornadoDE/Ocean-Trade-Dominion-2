## Belegszene des Hafen-Panels (Entscheidungs-Oberfläche Story 016; Engpass AC-41, Fracht AC-65, AC-66). Zeigt das Panel
## mit den Lagen aus der Fixture auf Petrol-Grund in 390 × 844 und speichert einen Screenshot. Aufruf mit Nutzer-Argumenten
## nach `--`: `--satz=eg|fn|fuss_vor|fuss_nach` und `--bild=<absoluter Pfad.png>`. Danach beendet sich die Szene. Nur
## Testgerüst, kein Spielcode.
extends Control

const Lagen: GDScript = preload("res://tests/unit/entscheidungs_oberflaeche/fixtures/hafen_panel_lagen.gd")
## Wortlaute aus der Wertedatei des Panels.
const TEXTE_PFAD: String = "res://assets/data/darstellung/hafen_panel.json"
## Abstand zum Rand in dp.
const RAND: int = 16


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
	var satz: String = argumente.get("satz", "eg")
	var bild: String = argumente.get("bild", "")
	var werte: ErgebniskarteWerte = Lagen.werte()
	var texte: HafenPanel.Texte = HafenPanel.Texte.aus_text(FileAccess.get_file_as_string(TEXTE_PFAD))
	var grund: ColorRect = ColorRect.new()
	grund.color = werte.grund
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
	for eintrag: Array in _eintraege(satz):
		var kopf: Label = Label.new()
		kopf.text = eintrag[0]
		kopf.add_theme_color_override(&"font_color", werte.schrift_leise)
		kopf.add_theme_font_size_override(&"font_size", werte.groesse_klein)
		liste.add_child(kopf)
		var panel: HafenPanel = HafenPanel.new(werte, texte)
		liste.add_child(panel)
		panel.zeigen(eintrag[1])
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	if not bild.is_empty():
		var fehler: Error = get_viewport().get_texture().get_image().save_png(bild)
		print("HAFEN_PANEL_BILD ", bild, " ", error_string(fehler))
	if not OS.has_feature("web"):
		get_tree().quit()


func _eintraege(satz: String) -> Array:
	match satz:
		"fn":
			return [["Fracht AC-65 · Hafen 2", Lagen.ac65()]]
		"fuss_vor":
			return [["Fracht AC-66 · 23:59:30 Weltzeit", Lagen.ac66(false)]]
		"fuss_nach":
			return [["Fracht AC-66 · 00:01:30 Weltzeit", Lagen.ac66(true)]]
	var hoch: HafenPanel.Daten = Lagen.ac25()
	hoch.kai_last_pm = 1067
	hoch.kais_noetig = 2
	hoch.jetzt = hoch.stau_seit + 3599
	var zwei: HafenPanel.Daten = Lagen.ac25()
	zwei.jetzt = zwei.stau_seit + 5400
	return [["Engpass AC-41 · Lage AC-25", Lagen.ac25()], ["Varianten: 1067 ‰, Stau 3599 s", hoch],
			["Variante: Stau 5400 s", zwei]]
