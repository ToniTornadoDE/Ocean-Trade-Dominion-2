## Belegszene der Zeitraffer-Story 017 (ZR AC-27, AC-36). Setzt Rückkehr-Halbblatt (Satz `ac54`) und Logbuch (Satz
## „alle“, alle Eintragsarten) aus den Belegszenen der Stories 014 und 016 nebeneinander, je 390 × 844. Aufruf mit
## `--write-movie` und nach `--` den Nutzer-Argumenten `--satz=nicht_gesichert|graustufen` und `--ziel=<Pfad.png>`:
## `nicht_gesichert` legt das unveränderte [Hinweisband] von 17 mit „Nicht gesichert“ über beide Blätter,
## `graustufen` speichert das Bild ohne Band in Graustufen (Luminanz nach Rec. 709) und zeigt das Logbuch ein drittes Mal
## an den Anfang gescrollt, damit auch die Hinweis-Glyphe im Bild steht. Nur Testgerüst, kein Spielcode.
extends Control

const SZENEN: Array[String] = ["res://tests/web/zeitraffer_rueckkehr_szene.gd", "res://tests/web/zeitraffer_logbuch_szene.gd"]
const PFAD_BAND: String = "res://assets/data/darstellung/hinweisband.json"
## Belegmaß je Blatt in dp (Referenz 390 × 844).
const BILD: Vector2i = Vector2i(390, 844)
## Bild mit Safe Area oben wie im Safari-Tab.
const RAHMEN: Dictionary = {"b": 390.0, "h": 844.0, "safe_o": 47.0, "safe_u": 34.0}
## Bilder bis zum Speichern (die eingebetteten Szenen warten selbst bis zu 8).
const WARTE_BILDER: int = 16
## Bilder nach dem Scrollen des dritten Logbuchs.
const NACH_SCROLL_BILDER: int = 4
## Luminanz-Gewichte nach Rec. 709.
const LUMA: Vector3 = Vector3(0.2126, 0.7152, 0.0722)


## Lesesicht des Spielstands, die „Nicht gesichert“ meldet.
class BandSicht extends SpielstandLesesicht:
	func _init() -> void:
		super(null, null, null)

	func band() -> StringName:
		return SpielstandLesesicht.BAND_NICHT_GESICHERT


func _ready() -> void:
	var argumente: Dictionary = {}
	for arg: String in OS.get_cmdline_user_args():
		var teile: PackedStringArray = arg.trim_prefix("--").split("=", true, 1)
		if teile.size() == 2:
			argumente[teile[0]] = teile[1]
	var satz: String = argumente.get("satz", "nicht_gesichert")
	# Web-Testbau: `?szene=zr_beleg_017&satz=<satz>` (Testgerüst, Zeitraffer-Belege über Playwright).
	var web_satz: String = _web_satz("zr_beleg_017")
	if web_satz != "":
		satz = web_satz
	var ziel: String = argumente.get("ziel", "")
	var szenen: Array[String] = SZENEN.duplicate()
	if satz == "graustufen":
		szenen.append(SZENEN[1])
	var sichten: Array[SubViewport] = []
	for i: int in szenen.size():
		var rahmen: SubViewportContainer = SubViewportContainer.new()
		rahmen.position = Vector2(i * BILD.x, 0)
		add_child(rahmen)
		var sicht: SubViewport = SubViewport.new()
		sicht.size = BILD
		sicht.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		rahmen.add_child(sicht)
		rahmen.size = Vector2(BILD)
		var szene: Control = Control.new()
		szene.size = Vector2(BILD)
		szene.set_script(load(szenen[i]))
		sicht.add_child(szene)
		if satz == "nicht_gesichert":
			# Das Band liegt als letztes Kind über dem Blatt (Z-Ordnung wie in der EO, Regel 21).
			var band: Hinweisband = Hinweisband.new()
			sicht.add_child(band)
			band.einrichten(BandSicht.new(), HinweisbandWerte.aus_text(FileAccess.get_file_as_string(PFAD_BAND)))
			band.bild_setzen(RAHMEN)
			band.aktualisieren(true)
		sichten.append(sicht)
	for i: int in WARTE_BILDER:
		await get_tree().process_frame
	if szenen.size() > SZENEN.size():
		# Drittes Logbuch an den Anfang: Hinweis „Ältere Einträge nicht gehalten“ mit drei Punkten (AC-36).
		var liste: ScrollContainer = sichten[2].find_child("Liste", true, false) as ScrollContainer
		if liste != null:
			liste.scroll_vertical = 0
		for i: int in NACH_SCROLL_BILDER:
			await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var bild: Image = Image.create(BILD.x * szenen.size(), BILD.y, false, Image.FORMAT_RGBA8)
	for i: int in sichten.size():
		var teil: Image = sichten[i].get_texture().get_image()
		teil.convert(Image.FORMAT_RGBA8)
		bild.blit_rect(teil, Rect2i(Vector2i.ZERO, BILD), Vector2i(i * BILD.x, 0))
	if satz == "graustufen":
		for y: int in bild.get_height():
			for x: int in bild.get_width():
				var c: Color = bild.get_pixel(x, y)
				var l: float = c.r * LUMA.x + c.g * LUMA.y + c.b * LUMA.z
				bild.set_pixel(x, y, Color(l, l, l, c.a))
	if not ziel.is_empty():
		var fehler: Error = bild.save_png(ziel)
		print("ZEITRAFFER_BILD ", ziel, " ", error_string(fehler))


# Satz aus dem Startparameter der Seite, wenn das Testgerüst diese Szene über `?szene=<schluessel>` gewählt hat; sonst leer.
static func _web_satz(schluessel: String) -> String:
	var g: GDScript = load("res://tests/web/testgeruest_web.gd") as GDScript
	var suche: String = str(g.get("startsuche"))
	if g.call("parameter", suche, "szene") != schluessel:
		return ""
	return str(g.call("parameter", suche, "satz"))
