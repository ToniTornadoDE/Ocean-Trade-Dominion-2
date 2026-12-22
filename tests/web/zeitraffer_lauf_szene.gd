## Belegszene des Logstreifens (Zeitraffer-Story 011; ZR AC-16 Teil Streifen, AC-12 Teil Darstellung). Zeigt die
## Beispieldaten nach AC-16 in 390 × 844 und speichert einen Screenshot. Aufruf mit Nutzer-Argumenten nach `--`:
## `--satz=lauf|warten|aufholen` und `--bild=<absoluter Pfad.png>`. Rechts steht nur eine neutrale Fläche als
## Platzhalter der Karte (Darstellung Lauf baut das Epic Karte). Nur Testgerüst, kein Spielcode.
extends Control

const B: GDScript = preload("res://tests/fixtures/zeitraffer/logstreifen_beispiel.gd")
## Wartezeit nach dem Setzen, damit die 150-ms-Blenden fertig sind.
const BLENDE_S: float = 0.4


func _ready() -> void:
	var argumente: Dictionary = {}
	for arg: String in OS.get_cmdline_user_args():
		var teile: PackedStringArray = arg.trim_prefix("--").split("=", true, 1)
		if teile.size() == 2:
			argumente[teile[0]] = teile[1]
	var satz: String = argumente.get("satz", "lauf")
	# Web-Testbau: `?szene=zr_lauf&satz=<satz>` (Testgerüst, Zeitraffer-Belege über Playwright).
	var web_satz: String = _web_satz("zr_lauf")
	if web_satz != "":
		satz = web_satz
	var bild: String = argumente.get("bild", "")
	var werte: ZeitrafferBildWerte = ZeitrafferBildWerte.laden()
	var karte: ColorRect = ColorRect.new()
	karte.color = werte.petrol_tief
	karte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(karte)
	if satz == "aufholen":
		# Aufholen ohne Streifen: Attrappe in Petrol-Grund mit zwei neutralen Landflächen ohne Namen, damit die Decke
		# (Petrol-Tief 55 %) im Bild sichtbar wird.
		karte.color = werte.petrol
		for land: Rect2 in [Rect2(95, 82, 110, 340), Rect2(220, 162, 170, 120), Rect2(150, 422, 140, 160)]:
			var flaeche: ColorRect = ColorRect.new()
			flaeche.color = Color(werte.knochenweiss, 0.12)
			flaeche.position = land.position
			flaeche.size = land.size
			add_child(flaeche)
	var streifen: Logstreifen = (load("res://src/anzeige/zeitraffer/logstreifen.tscn") as PackedScene).instantiate()
	add_child(streifen)
	streifen.einrichten(werte, B.punkt_abstand_dp())
	streifen.lauf_setzen(B.T0, B.ABW_S, B.ankuenfte(), B.beginne(), B.enden(), B.stichtage())
	match satz:
		"warten":
			streifen.stand_setzen(B.T_WARTEN, true, true)
		"aufholen":
			streifen.aufholen_setzen(B.GERECHNET_S, B.ZIEL_S)
		_:
			streifen.stand_setzen(B.T_HALB, false, false)
	await get_tree().create_timer(BLENDE_S).timeout
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	if not bild.is_empty():
		var fehler: Error = get_viewport().get_texture().get_image().save_png(bild)
		print("ZEITRAFFER_BILD ", bild, " ", error_string(fehler))
	# Im Web-Testbau bleibt die Szene für den Screenshot offen.
	if not OS.has_feature("web"):
		get_tree().quit()


# Satz aus dem Startparameter der Seite, wenn das Testgerüst diese Szene über `?szene=<schluessel>` gewählt hat; sonst leer.
static func _web_satz(schluessel: String) -> String:
	var g: GDScript = load("res://tests/web/testgeruest_web.gd") as GDScript
	var suche: String = str(g.get("startsuche"))
	if g.call("parameter", suche, "szene") != schluessel:
		return ""
	return str(g.call("parameter", suche, "satz"))
