## Web-Testszene der Tippflächen (web-plattform/010, ADR-0009 §13). Route im Preset `Testbau`: `?szene=tippflaechen`.
## Legt je Art eine Fläche über ein sichtbares Rechteck, mit der echten [WebPlattform] und der Dateigrenze aus den Daten.
## Taste E entfernt alle Flächen, Taste S setzt sie neu, Taste T zählt einen Tastendruck (Fokus am Canvas).
## Konsolenzeilen mit [constant PRAEFIX]: `GESETZT <kennung> <bool>`, `DRUCK <kennung> <bool>`,
## `ERGEBNIS <kennung> <ergebnis> <bytes> <sha256>`, `TASTE`, `FEHLER plattform`.
extends Control

const PRAEFIX: String = "TIPPFLAECHEN: "
const ARTEN: Array[StringName] = [PlattformPort.TIPP_DATEI_SICHERN, PlattformPort.TIPP_TEXT_KOPIEREN,
		PlattformPort.TIPP_DATEI_WAEHLEN]
const DATEINAME: String = "otd-2026-12-22.otd"
## Zeichen des Texts, etwa so lang wie ein echter Export (ADR-0009 P12).
const TEXT_ZEICHEN: int = 12500
const HOEHE: float = 80.0

var _plattform: WebPlattform = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bruecke: WebBruecke = WebBruecke.new()
	if not bruecke.verfuegbar():
		print(PRAEFIX + "FEHLER plattform")
		return
	_plattform = WebPlattform.new(bruecke, func() -> float: return get_viewport_rect().size.x)
	_plattform.datei_max_bytes = HostWerte.laden().datei_max_bytes
	_plattform.tippflaeche_gedrueckt.connect(func(k: int, g: bool) -> void: print(PRAEFIX, "DRUCK ", k, " ", g))
	_plattform.tippflaeche_ergebnis.connect(func(k: int, e: StringName, d: PackedByteArray) -> void:
			print(PRAEFIX, "ERGEBNIS ", k, " ", e, " ", d.size(), " ", _sha(d)))
	for i: int in ARTEN.size():
		var flaeche: ColorRect = ColorRect.new()
		flaeche.color = Color.from_hsv(i / 3.0, 0.5, 0.6)
		flaeche.position = _rechteck(i).position
		flaeche.size = _rechteck(i).size
		add_child(flaeche)
	_setzen()


func _unhandled_key_input(event: InputEvent) -> void:
	var taste: InputEventKey = event as InputEventKey
	if taste == null or not taste.pressed or _plattform == null:
		return
	match taste.keycode:
		KEY_E:
			for i: int in ARTEN.size():
				_plattform.tippflaeche_entfernen(i + 1)
		KEY_S:
			_setzen()
		KEY_T:
			print(PRAEFIX, "TASTE")


func _setzen() -> void:
	for i: int in ARTEN.size():
		var inhalt: PackedByteArray = PackedByteArray([0, 255, 10, 13, 128])
		if ARTEN[i] == PlattformPort.TIPP_TEXT_KOPIEREN:
			inhalt = "Aa0+".repeat(TEXT_ZEICHEN / 4).to_utf8_buffer()
		print(PRAEFIX, "GESETZT ", i + 1, " ", _plattform.tippflaeche_setzen(i + 1, ARTEN[i], _rechteck(i), DATEINAME, inhalt))


func _rechteck(i: int) -> Rect2:
	return Rect2(20.0, 40.0 + i * (HOEHE + 20.0), get_viewport_rect().size.x - 40.0, HOEHE)


func _sha(daten: PackedByteArray) -> String:
	var h: HashingContext = HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	if not daten.is_empty():
		h.update(daten)
	return h.finish().hex_encode()
