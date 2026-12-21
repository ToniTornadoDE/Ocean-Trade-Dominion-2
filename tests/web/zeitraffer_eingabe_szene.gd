## Belegszene der Eingabe im Lauf (Zeitraffer-Story 012; AC-14 Teil Sperre, AC-15 Teil Streifen). 390 × 844, für
## `--write-movie`. Nutzer-Argument nach `--`: `--satz=sperre|reduziert`.
## - `sperre`: Öffnen nach 14 h, Lauf mit Streifen; die Leiste (Platzhalter mit echter `EingabeSperre`) ist ausgeblendet.
## - `reduziert`: reduzierte Bewegung an, Öffnen nach 14 h: kein Lauf, kein Streifen (Halbblatt baut Story 014).
## Jedes Bild meldet Zustand, Sperre und Sichtbarkeit von Streifen und Leiste auf stdout. Nur Testgerüst, kein Spielcode.
extends Control

const B: GDScript = preload("res://tests/fixtures/zeitraffer/logstreifen_beispiel.gd")
const KernDouble = preload("res://tests/unit/zeitraffer/doubles/zr_zustand_kern_double.gd")
const T_S: int = 1_800_000_000
const ABW_14H_S: int = 50400
const BESUCH_PAUSE_S: int = 300

var _zustand: ZeitrafferZustand
var _sperre: EingabeSperre
var _streifen: Logstreifen
var _leiste: Control
var _bild: int = 0
# Zielpfad des Screenshots (`--bild=<pfad.png>`); leer: kein Speichern.
var _bild_pfad: String = ""
## Bild, nach dem gespeichert und beendet wird (Blenden sind dann fertig).
const BILD_SPEICHERN: int = 25


func _ready() -> void:
	# Die Movie-Bilder unter `--write-movie` behalten die Projektgröße; der Beleg kommt darum über `--bild` (siehe _speichern).
	get_window().size = Vector2i(390, 844)
	var satz: String = "sperre"
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--satz="):
			satz = arg.trim_prefix("--satz=")
		elif arg.begins_with("--bild="):
			_bild_pfad = arg.trim_prefix("--bild=")
	var werte: ZeitrafferBildWerte = ZeitrafferBildWerte.laden()
	var karte: ColorRect = ColorRect.new()
	karte.color = werte.petrol_tief
	karte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(karte)
	_leiste = ColorRect.new()
	(_leiste as ColorRect).color = werte.knochenweiss
	_leiste.position = Vector2(16, 760)
	_leiste.size = Vector2(358, 48)
	add_child(_leiste)
	_streifen = (load("res://src/anzeige/zeitraffer/logstreifen.tscn") as PackedScene).instantiate()
	add_child(_streifen)
	_streifen.einrichten(werte, B.punkt_abstand_dp())
	var region: Label = Label.new()
	add_child(region)
	_sperre = EingabeSperre.new()
	add_child(_sperre)
	_sperre.bereich_anmelden(_leiste)
	var kern: KernDouble = KernDouble.new(&"nachholen")
	kern.spielzeit_s = T_S
	kern.zuletzt_aktiv_s = T_S
	kern.besuch_pause_s = BESUCH_PAUSE_S
	var uhr: FakeUhr = FakeUhr.new(T_S)
	var regeln: ZeitrafferRegeln = ZeitrafferRegeln.aus_text(
			FileAccess.get_file_as_string("res://assets/data/darstellung/zeitraffer_regeln.json"), BESUCH_PAUSE_S)
	_zustand = ZeitrafferZustand.new(kern, uhr, regeln)
	var plattform: FestePlattform = FestePlattform.new(PlattformLage.new({&"ansage_ueber_host": true}))
	var eingabe: LaufEingabe = LaufEingabe.new()
	add_child(eingabe)
	eingabe.einrichten(_zustand, plattform, _sperre, LaufEingabeWerte.laden(), region)
	eingabe.streifen_anbinden(_streifen)
	eingabe.leiste_anbinden(_leiste)
	eingabe.bewegung_reduziert_setzen(satz == "reduziert")
	uhr.setzen(T_S + ABW_14H_S)
	kern.sichtbar_werden(T_S + ABW_14H_S)
	_zustand.bild(kern.snapshot())
	if _zustand.zustand() == ZeitrafferZustand.Zustand.LAUF:
		_streifen.lauf_setzen(B.T0, B.ABW_S, B.ankuenfte(), B.beginne(), B.enden(), B.stichtage())
		_streifen.stand_setzen(B.T_HALB, false, false)
	print("ZR_EINGABE satz=", satz, " ansagen=", eingabe.ansagen(), " aufrufe=", plattform.aufrufe())


func _process(_delta: float) -> void:
	print("ZR_EINGABE_BILD ", _bild, " zustand=", ZeitrafferZustand.Zustand.keys()[_zustand.zustand()],
			" sperre=", EingabeSperre.Grund.keys()[_sperre.wirksam()], " streifen_sichtbar=", _streifen.is_visible_in_tree(),
			" streifen_bild=", LogstreifenZeichen.Bild.keys()[_streifen.bild()], " leiste_sichtbar=", _leiste.visible)
	_bild += 1
	if not _bild_pfad.is_empty() and _bild == BILD_SPEICHERN:
		_speichern.call_deferred()


# Screenshot aus dem Viewport (390 × 844 mit `--resolution 390x844 --write-movie …`, wie Story 011); die Movie-Bilder selbst behalten die Projektgröße.
func _speichern() -> void:
	await RenderingServer.frame_post_draw
	var fehler: Error = get_viewport().get_texture().get_image().save_png(_bild_pfad)
	print("ZEITRAFFER_BILD ", _bild_pfad, " ", error_string(fehler))
	get_tree().quit()
