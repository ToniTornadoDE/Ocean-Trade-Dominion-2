## Belegszene der Spielstand-Sheets (EO Story 032; UX-Spec `spielstand.md`, SP-12): zeigt jedes Sheet in der echten Szene
## `oberflaeche.tscn` und speichert Bilder nach `--ordner=<absoluter Pfad>`. Nur Testgerüst, kein Spielcode; Kern und Karte sind
## Fakes, der Hintergrund ist ein Belegwert.
extends Control

const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
const DATEN: String = "res://assets/data/darstellung/"
const WASSER: Color = Color("0e2a31")
const TASTATUR_H: float = 300.0
const SAFE_U: float = 34.0
const DATEI: String = "otd-2026-12-22.otd"
const SICHERUNG: int = 1_797_930_000

var _ordner: String = ""
var _o: Oberflaeche


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--ordner="):
			_ordner = arg.trim_prefix("--ordner=")
	var grund := ColorRect.new()
	grund.color = WASSER
	grund.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(grund)
	var karte: EoFakeKarte = EoFakeKarte.new()
	add_child(karte)
	_o = load(SZENE).instantiate() as Oberflaeche
	add_child(_o)
	_o.set_process(false)
	_o.einrichten(EoFakeLs.new(), EoFakeKern.new(), EoFakePrognose.new(), karte, func(k: StringName) -> String: return String(k),
			EoFakeLs.brennpunkte_lesen, OberflaecheMasse.aus_text(_lesen("oberflaeche.json")), null, null,
			SpielstandMeldungenWerte.aus_text(_lesen("spielstand_meldungen.json")))
	var p: FestePlattform = FestePlattform.new()
	_o.plattform_verbinden(p, func(k: StringName) -> String: return String(k))
	p.lage_setzen(PlattformLage.new({&"safe_u": SAFE_U}))
	await _alle(p)
	if not OS.has_feature("web"):
		get_tree().quit()


func _alle(p: FestePlattform) -> void:
	_o.spielstand_export_zeigen(DATEI, false, 1336, SICHERUNG, 3 * 86400 + 4 * 3600)
	await _bild("sp-export.png")
	_o.spielstand_export_melden(&"text")
	await _bild("sp-exportiert.png")
	_o.spielstand_export_zeigen("otd-roh-2026-12-22.otd", true, 0, 0, 0)
	await _bild("sp-rohexport.png")
	_o.spielstand_sheet_schliessen()
	_o.spielstand_import_zeigen(&"datei_beschaedigt")
	await _bild("sp-fehler.png")
	(_o.find_child("Text", true, false) as Button).pressed.emit()
	var knoten: EoSpielstandSheetKnoten = _o.find_children("*", "EoSpielstandSheetKnoten", true, false)[0]
	knoten.feld_tippen()
	p.eingabe_einspeisen("TFdFWAEAAAAAAAAA".repeat(83))
	p.lage_setzen(PlattformLage.new({&"tastatur_hoehe": TASTATUR_H}))
	await _bild("sp-text.png")
	p.lage_setzen(PlattformLage.new({&"safe_u": SAFE_U}))
	var pr: ImportPruefung = ImportPruefung.new()
	pr.grund = ImportPruefung.Grund.OK
	pr.lokal_vorhanden = true
	pr.lokal_spielzeit = SICHERUNG
	pr.lokal_gruendungszeit = SICHERUNG - 9 * 86400
	pr.lokal_sicherungszeit = SICHERUNG
	pr.import_spielzeit = SICHERUNG - 5 * 86400
	pr.import_gruendungszeit = SICHERUNG - 8 * 86400
	pr.import_sicherungszeit = SICHERUNG - 5 * 86400
	pr.import_aelter = true
	_o.spielstand_vergleich_zeigen(pr)
	await _bild("sp-vergleich.png")
	(_o.find_child("Ausfuehren", true, false) as Button).pressed.emit()
	await _bild("sp-ersetzen.png")
	_o.spielstand_sheet_schliessen()
	_o.spielstand_neue_welt_streifen_zeigen("Nordlicht", "Petrol", "Hamburg")
	await _bild("sp-neue-welt.png")


func _lesen(datei: String) -> String:
	return FileAccess.get_file_as_string(DATEN + datei)


func _bild(datei: String) -> void:
	_o._process(0.0)
	for i: int in 4:
		await get_tree().process_frame
	# Ohne sichtbares Fenster zeichnet Godot nicht von selbst; `frame_post_draw` käme dann nie.
	RenderingServer.force_draw()
	if not _ordner.is_empty():
		get_viewport().get_texture().get_image().save_png(_ordner.path_join(datei))
