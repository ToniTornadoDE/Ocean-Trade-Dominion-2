## Belegszene von [Zielkarte] und [Zielzeile] (einstieg/026; EI-UX-AC-21, -36 bis -38) über der echten [Oberflaeche] mit Leiste.
## Fälle über `--fall=<fall>` oder im Web `?szene=ziele&fall=<fall>`:
## - `takt`, `brennpunkt`, `fern`, `fern_ohne_deckung`: Zielkarte zu Z1, Z2 und Z3; `ohne_speicher`: ohne Segmente.
## - `zeile`: Zielzeile zu Z1; `zeile_fern`: Zielzeile mit Prozentzahl.
## Anhang `_130` oder `_200` setzt die Textgröße. Die Werte sind die Beispielwerte der Startwelt, nicht aus Lesesichten: Im
## Spiel erscheint die Zielkarte erst mit einstieg/034. Unter der Anzeige liegt eine einfarbige Fläche statt der Karte. Je Fall
## eine Konsolenzeile `EO_BELEG_ZIELE …`. Nur Testgerüst, kein Spielcode.
extends "res://tests/web/eo_oberflaeche_szene.gd"

const EIGENER_SCHLUESSEL: String = "ziele"
const EIGENE_ZEILE: String = "EO_BELEG_ZIELE"
const MEER: Color = Color("#0C3440")
const FAELLE: Dictionary = {
	"takt": EinstiegZiele.TEXT_TAKT_ABFAHRT,
	"brennpunkt": EinstiegZiele.TEXT_BRENNPUNKT_RUHIG,
	"fern": EinstiegZiele.TEXT_FERN_REGION,
	"fern_ohne_deckung": EinstiegZiele.TEXT_FERN_SPAREN,
	"ohne_speicher": EinstiegZiele.TEXT_OHNE_SPEICHER,
	"zeile": EinstiegZiele.TEXT_TAKT_ABFAHRT,
	"zeile_fern": EinstiegZiele.TEXT_FERN_REGION,
}

var _ziel: Zielkarte


func _parameter_lesen() -> void:
	super()
	var g: GDScript = load("res://tests/web/testgeruest_web.gd") as GDScript
	var suche: String = str(g.get("startsuche"))
	if g.call("parameter", suche, "szene") == EIGENER_SCHLUESSEL:
		_fall = str(g.call("parameter", suche, "fall"))


func _sheet_oeffnen() -> void:
	pass


func _einrichten() -> void:
	var meer: ColorRect = ColorRect.new()
	meer.color = MEER
	meer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(meer)
	meer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	super()
	var fall: String = _fall
	var schrift_pm: int = 1000
	for stufe: String in ["130", "200"]:
		if fall.ends_with("_" + stufe):
			fall = fall.trim_suffix("_" + stufe)
			schrift_pm = int(stufe) * 10
	var werte: ZielkarteWerte = ZielkarteWerte.aus_text(FileAccess.get_file_as_string(EinstiegTexte.DATEI))
	var textkarte: TextkarteWerte = TextkarteWerte.aus_text(FileAccess.get_file_as_string(TextkarteWerte.DATEI))
	_ziel = Zielkarte.new()
	_ziel.bewegung_reduziert = true
	_ziel.ziel_einrichten(textkarte, werte)
	add_child(_ziel)
	_ziel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ziel.schrift_setzen(schrift_pm)
	_ziel.ziel_zeigen(werte.inhalt(_wahl(FAELLE[fall]), _namen()), fall.begins_with("zeile"))
	_ziel.unterkante_setzen(_o.leiste().get_global_rect().position.y - textkarte.abstand_leiste)
	resized.connect(func() -> void:
		_ziel.unterkante_setzen(_o.leiste().get_global_rect().position.y - textkarte.abstand_leiste))


func _melden() -> void:
	_ziel.unterkante_setzen(_o.leiste().get_global_rect().position.y - 8.0)
	print(EIGENE_ZEILE, " fall=", _fall, " flaeche=", _ziel.flaeche().get_global_rect(), " leiste_oben=",
			_o.leiste().get_global_rect().position.y, " zeilen=", (_ziel.find_child("Text", true, false) as Label).get_line_count())


static func _namen() -> ZielkarteWerte.Namen:
	var n: ZielkarteWerte.Namen = ZielkarteWerte.Namen.new()
	n.hafen = func(h: int) -> String: return "Hamburg" if h == 1 else "New York"
	n.region = func(_r: int) -> String: return "Nordamerika"
	n.zeit = func(_t: int) -> String: return "Do 22:37"
	n.betrag = func(roh: int) -> String: return StufenChips.betrag_text(roh, 100, " ")
	return n


static func _wahl(text: StringName) -> EinstiegZiele.Wahl:
	var w: EinstiegZiele.Wahl = EinstiegZiele.Wahl.new()
	w.text = text
	var fern: bool = text in [EinstiegZiele.TEXT_FERN_REGION, EinstiegZiele.TEXT_FERN_SPAREN]
	if text != EinstiegZiele.TEXT_OHNE_SPEICHER:
		w.segmente = [true, fern or text == EinstiegZiele.TEXT_BRENNPUNKT_RUHIG, fern, false]
	w.kauf_gedeckt = text == EinstiegZiele.TEXT_FERN_REGION
	w.hafen = 1
	w.fernhafen = 3
	w.abfahrt_s = 1000
	w.takt_alt_h = 24
	w.takt_neu_h = 12
	w.teu_je_punkt = 120
	w.preis_region = PREIS_REGION
	w.summe = PREIS_REGION + PREIS_LINIE + PREISE_SCHIFF[1]
	if fern:
		w.gespart = 10_630_000 if w.kauf_gedeckt else 4_200_000
		w.offen = 630_000
		w.fortschritt_pm = 1000 * w.gespart / w.summe
	return w
