## Messung an Screenshots des Karte-Belegs (Story 016): Graustufen-Fassung und Farbe und Breite der Linien an ihren
## Messpunkten. Aufruf headless: `godot --headless --path . -s res://tests/web/karte/karte_bild_messung.gd -- --bild=<png>
## [--grau=<png>] [--punkte=<json>]`. `--punkte` ist die Datei mit der JSON-Liste aus der Konsolenzeile `KARTE_MESSPUNKTE`.
## Je Linie meldet das Skript die Farbe des Mittelpixels und die Breite in Pixeln senkrecht zur Linie (Pixel, die sich
## deutlich vom Petrol-Grund abheben). Graustufen nach Rec. 709. Nur Werkzeug des Testgerüsts, kein Spielcode.
extends SceneTree

const GRUND: Color = Color("#0C3440")
const SCHWELLE: float = 0.12


func _init() -> void:
	var argumente: Dictionary = {}
	for arg: String in OS.get_cmdline_user_args():
		var teile: PackedStringArray = arg.trim_prefix("--").split("=", true, 1)
		if teile.size() == 2:
			argumente[teile[0]] = teile[1]
	var bild: Image = Image.load_from_file(str(argumente.get("bild", "")))
	if bild == null or bild.is_empty():
		print("MESSUNG fehler=kein_bild")
		quit(1)
		return
	if argumente.has("grau"):
		var grau: Image = bild.duplicate() as Image
		for y: int in grau.get_height():
			for x: int in grau.get_width():
				var c: Color = grau.get_pixel(x, y)
				var l: float = 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
				grau.set_pixel(x, y, Color(l, l, l, 1.0))
		print("MESSUNG grau=%s %s" % [argumente["grau"], error_string(grau.save_png(str(argumente["grau"])))])
	if argumente.has("punkte"):
		var liste: Variant = JSON.parse_string(FileAccess.get_file_as_string(str(argumente["punkte"])))
		if liste is Array:
			for p: Variant in liste:
				_messen(bild, p as Dictionary)
	quit(0)


func _messen(bild: Image, p: Dictionary) -> void:
	var m: Vector2 = Vector2(float(p["x"]), float(p["y"]))
	var mitte: Color = _pixel(bild, m)
	# Breite senkrecht zur Linie in Viertelpixel-Schritten (Pixelraster: ±1 px).
	var breite: float = 0.0
	if p.has("nx"):
		var n: Vector2 = Vector2(float(p["nx"]), float(p["ny"]))
		for k: int in range(-32, 33):
			var c: Color = _pixel(bild, m + n * float(k) * 0.25)
			if _abstand(c, GRUND) > SCHWELLE:
				breite += 0.25
	print("MESSUNG ebene=%d quelle=%d mitte=%s soll=%s breite_px=%.2f strich=%.1f" % [int(p["ebene"]), int(p["quelle"]),
			mitte.to_html(false), str(p["farbe"]), breite, float(p["strich"])])


func _pixel(bild: Image, p: Vector2) -> Color:
	var x: int = clampi(int(roundf(p.x - 0.5)), 0, bild.get_width() - 1)
	var y: int = clampi(int(roundf(p.y - 0.5)), 0, bild.get_height() - 1)
	return bild.get_pixel(x, y)


func _abstand(a: Color, b: Color) -> float:
	return Vector3(a.r - b.r, a.g - b.g, a.b - b.b).length()
