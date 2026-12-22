## Belegszene der echten [Oberflaeche] für EO Story 023 (AC-35, AC-36, AC-39 zweites Bild, AC-44). Baut
## `oberflaeche.tscn` in voller Fenstergröße mit den Fakes der EO-Tests und den echten Wertedateien
## ([method HostOberflaeche.dateien_lesen]). Fälle über `--fall=<fall>` (Nutzer-Argument) oder im Web über
## `?szene=eo_oberflaeche&fall=<fall>`:
## - `ruhe`: drei offene Brennpunkte, Leiste in Ruhe (AC-35).
## - `brennpunkt`: Brennpunkt-Sheet von `BM_R` offen, eine Maßnahme gewählt, Prognose geliefert; dünne Linie bei
##   `daumen_oben` als Beleg-Overlay (AC-36).
## - `klein`: wie `brennpunkt`; die kleine Fenstergröße (320 × 568) setzt der Browser (AC-39, AC-44).
## Je Fall eine Konsolenzeile `EO_BELEG_023 …` für Playwright. Headless beendet `--quit-nach=<Bilder>` den Lauf;
## im Web bleibt die Szene für den Screenshot offen. Nur Testgerüst, kein Spielcode.
extends Control

## Präfix der Konsolenzeile, die Playwright liest.
const ZEILE: String = "EO_BELEG_023"
const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
const WEB_SCHLUESSEL: String = "eo_oberflaeche"
const FALL_RUHE: String = "ruhe"
const FALL_BRENNPUNKT: String = "brennpunkt"
const FALL_KLEIN: String = "klein"
## Fester Zeitpunkt der injizierten Zeitquelle (ms); die Szene ist deterministisch.
const T0_MS: int = 10000
## Bilder bis zur Konsolenzeile: Oberfläche hat Snapshot gelesen, Layout ist gesetzt.
const BILDER_BIS_ZEILE: int = 6
## Hafen und Linien der Fixtures wie in `brennpunktliste_sheet_test.gd`; `HAFEN_T` ist der dritte offene Brennpunkt.
const HAFEN_R: int = 7
const HAFEN_S: int = 9
const HAFEN_T: int = 11
const LINIE_SUED: int = 2
const SCHWERE: int = 1000
const HEIMATHAFEN: int = 5
## Gewählte Maßnahme von `BM_R` (Takt der Linie Süd).
const FELD_GEWAEHLT: int = 0
## Stufen der Prognose je Maßnahme (Index in die Stufen-Wörter) und Messpunkt mit Sprachschlüssel „lohnt bald“.
const STUFEN: Array = [[2], [1], [-1]]
const MESSPUNKT_S: int = 60
const LOHNT: StringName = &"prognose.lohnt.bald"
## Farbe und Dicke der Beleg-Linie bei `daumen_oben` (nur Overlay des Belegs, kein UI-Element).
const LINIE_FARBE: Color = Color(1.0, 0.0, 1.0, 0.9)
const LINIE_DICKE: float = 1.0

var _fall: String = FALL_RUHE
var _quit_nach: int = -1
var _bilder: int = 0
var _gemeldet: bool = false
var _ls: EoFakeLs
var _kern: EoFakeKernJournal
var _karte: EoFakeKarte
var _prognose: EoFakePrognose
var _o: Oberflaeche
var _host: HostOberflaeche
var _texte: Dictionary = {}
var _eintraege: Array[Brennpunkt] = []


func _ready() -> void:
	_parameter_lesen()
	_host = HostOberflaeche.aus_roh(HostOberflaeche.dateien_lesen())
	if _host.fehler_pfad != "":
		print(ZEILE, " fall=", _fall, " fehler=wertedatei ", _host.fehler_pfad)
		return
	_texte = _host.texte()
	_eintraege = [_bm_r(), _bm_s(), _bm_t()]
	_einrichten()
	if _fall != FALL_RUHE:
		_o.brennpunkt_sheet_oeffnen(HAFEN_R)
		var bp_sheet: BrennpunktSheet = _o.brennpunkt_sheet()
		if bp_sheet != null:
			bp_sheet.tippen(FELD_GEWAEHLT)
			_sicht_liefern()


func _process(_delta: float) -> void:
	_bilder += 1
	if not _gemeldet and _bilder >= BILDER_BIS_ZEILE:
		_gemeldet = true
		_melden()
	if _quit_nach > 0 and _bilder >= _quit_nach and not OS.has_feature("web"):
		get_tree().quit()


func _parameter_lesen() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--fall="):
			_fall = arg.trim_prefix("--fall=")
		elif arg.begins_with("--quit-nach="):
			_quit_nach = int(arg.trim_prefix("--quit-nach="))
		elif arg.begins_with("--groesse=") and not OS.has_feature("web"):
			# Nur headless/Desktop: Fenstergröße `BxH` (im Web setzt der Browser die Größe).
			var teile: PackedStringArray = arg.trim_prefix("--groesse=").split("x")
			if teile.size() == 2:
				get_window().size = Vector2i(int(teile[0]), int(teile[1]))
	var web_fall: String = _web_fall()
	if web_fall != "":
		_fall = web_fall


# Fall aus dem Startparameter der Seite, wenn das Testgerüst diese Szene über `?szene=eo_oberflaeche` gewählt hat.
static func _web_fall() -> String:
	var g: GDScript = load("res://tests/web/testgeruest_web.gd") as GDScript
	var suche: String = str(g.get("startsuche"))
	if g.call("parameter", suche, "szene") != WEB_SCHLUESSEL:
		return ""
	return str(g.call("parameter", suche, "fall"))


# Einrichten wie `prognose_wahl_panels_test.gd` before_test, aber im echten Fenster statt im SubViewport.
func _einrichten() -> void:
	_kern = EoFakeKernJournal.new()
	_ls = EoFakeLs.new()
	_ls.identitaet = IdentitaetLesesicht.new()
	_ls.identitaet.heimathafen = HEIMATHAFEN
	_ls.brennpunkte_gesetzt = [false, false, false]
	_karte = EoFakeKarte.new()
	add_child(_karte)
	_prognose = EoFakePrognose.new()
	_o = load(SZENE).instantiate() as Oberflaeche
	add_child(_o)
	var roh: Dictionary = HostOberflaeche.dateien_lesen()
	var masse: OberflaecheMasse = OberflaecheMasse.aus_text(String(roh[HostOberflaeche.PFAD_MASSE]))
	var weg: KommandoWeg.Werte = KommandoWeg.Werte.aus_text(String(roh[HostOberflaeche.PFAD_KOMMANDO_WEG]))
	_o.einrichten(_ls, _kern, _prognose, _karte, _text, EoFakeLs.brennpunkte_lesen, masse, null, null, null, weg)
	_o.zeit_quelle_setzen(func() -> int: return T0_MS)
	var schiffs_roh: String = String(roh[HostOberflaeche.PFAD_SCHIFFS_PANEL])
	_o.karte_zweig_werte_setzen(ErgebniskarteWerte.aus_text(String(roh[HostOberflaeche.PFAD_ERGEBNISKARTE])),
			LinienPanel.Texte.aus_text(String(roh[HostOberflaeche.PFAD_LINIEN_PANEL])),
			SchiffsPanel.Texte.aus_text(schiffs_roh),
			HafenPanel.Texte.aus_text(String(roh[HostOberflaeche.PFAD_HAFEN_PANEL])),
			InfokarteFremdeLinie.Texte.aus_text(schiffs_roh),
			PrognoseZeile.Werte.aus_text(String(roh[HostOberflaeche.PFAD_PROGNOSE_ZEILE])))
	_o.karte_zweig_quellen_setzen(_liste, Callable(), Callable(), Callable(), Callable())
	_o.brennpunkt_quellen_setzen(func(_bp: Brennpunkt) -> Array[Kommando]: return _massnahmen(), _massnahmen().size())


func _text(schluessel: StringName) -> String:
	return String(_texte.get(String(schluessel), String(schluessel)))


func _liste(_s: Snapshot) -> BrennpunktListe:
	var l: BrennpunktListe = BrennpunktListe.new()
	l.eintraege.assign(_eintraege)
	l.gesamt = _eintraege.size()
	return l


func _bm_r() -> Brennpunkt:
	return Brennpunkt.neu(Brennpunkt.Art.ENGPASS, HAFEN_R, 0, SCHWERE, [] as Array[StringName])


func _bm_s() -> Brennpunkt:
	return Brennpunkt.neu(Brennpunkt.Art.FRACHTBERG, HAFEN_S, LINIE_SUED, SCHWERE, [] as Array[StringName])


func _bm_t() -> Brennpunkt:
	return Brennpunkt.neu(Brennpunkt.Art.ENGPASS, HAFEN_T, 0, SCHWERE, [] as Array[StringName])


func _kommando(art: StringName, nutzdaten: Dictionary) -> Kommando:
	var k: Kommando = Kommando.new()
	k.besitzer = 1
	k.art = art
	k.nutzdaten = nutzdaten
	return k


# Die drei Maßnahmen von `BM_R` (Fixture wie `brennpunktliste_sheet_test.gd`).
func _massnahmen() -> Array[Kommando]:
	return [
		_kommando(LiniennetzApi.ART_TAKT_SETZEN, {LiniennetzApi.NUTZ_LINIE: LINIE_SUED, LiniennetzApi.NUTZ_STUFE: 1}),
		_kommando(SchiffeApi.ART_SCHIFFSZAHL_SETZEN, {SchiffeApi.NUTZ_LINIE: LINIE_SUED, SchiffeApi.NUTZ_SOLL: 5}),
		_kommando(EngpassApi.ART_GRUNDSATZ_SETZEN, {EngpassApi.NUTZ_FACH: &"bei_stau", EngpassApi.NUTZ_WAHL: &"kurz_laden"}),
	]


# Liefert dem zuletzt angeforderten Lauf eine fertige Sicht mit einer Stufe je Maßnahme.
func _sicht_liefern() -> void:
	var stufen: Array[Array] = []
	for s: Array in STUFEN:
		stufen.append(s)
	var messpunkte: Array[int] = [MESSPUNKT_S]
	var schluessel: Array[StringName] = [LOHNT]
	_ls.prognose_sicht = PrognoseLesesicht.aus_lauf(_prognose.anforderungen.size(), stufen, messpunkte, schluessel)


func _melden() -> void:
	var groesse: Vector2 = get_viewport_rect().size
	var daumen: float = -1.0
	var quelle: String = "keine"
	var oben: Sheet = _o.stapel().oben() if _o.stapel() != null else null
	if oben != null and oben.n_felder > 0:
		daumen = oben.daumen_oben(_masse(), {"b": groesse.x, "h": groesse.y, "safe_o": 0.0, "safe_u": 0.0})
		quelle = "sheet"
	elif _fall != FALL_RUHE:
		daumen = _daumen_formel(groesse)
		quelle = "formel"
	if _fall != FALL_RUHE and daumen >= 0.0:
		_linie_zeichnen(daumen, groesse.x)
	var knopf: Button = _knopf()
	var knopf_text: String = knopf.text if knopf != null else ""
	var zeilen: int = _zeilen(knopf) if knopf != null else 0
	var schrift: int = knopf.get_theme_font_size(&"font_size") if knopf != null else 0
	var knopf_h: float = knopf.size.y if knopf != null else 0.0
	var leiste: Leiste = _o.leiste()
	var feld: Button = _o.find_child("Feld%d" % FELD_GEWAEHLT, true, false) as Button
	var feld_text: String = feld.text if feld != null else ""
	print("%s fall=%s fenster=%dx%d daumen_oben=%s daumen_quelle=%s knopf_text=\"%s\" knopf_zeilen=%d schrift=%d knopf_h=%s sheet_offen=%s leiste_sichtbar=%s feld=\"%s\"" % [
			ZEILE, _fall, int(groesse.x), int(groesse.y), str(daumen), quelle, knopf_text.replace("\n", "\\n"), zeilen,
			schrift, str(knopf_h), str(_o.brennpunkt_sheet() != null),
			str(leiste.is_visible_in_tree() if leiste != null else false), feld_text.replace("\n", "\\n")])


# `daumen_oben` nach GDD-Formel für ein Brennpunkt-Sheet mit 3 Feldern (`zeile_h` der Prognose-Zeile), Knopfzeile und
# „Hafen ansehen“ als Listeneintrag (`eintrag_h`), solange die Oberfläche das Sheet noch ohne Felder anlegt.
func _daumen_formel(groesse: Vector2) -> float:
	var m: OberflaecheMasse = _masse()
	var werte: PrognoseZeile.Werte = PrognoseZeile.Werte.aus_text(
			FileAccess.get_file_as_string(HostOberflaeche.PFAD_PROGNOSE_ZEILE))
	var s: Sheet = Sheet.new(Oberflaeche.BRENNPUNKT, PackedInt64Array([HAFEN_R]))
	s.n_felder = _massnahmen().size()
	s.zeile_h = werte.zeile_h
	s.mit_knopfzeile = true
	s.liste_eintraege = PackedFloat64Array([m.eintrag_h])
	return s.daumen_oben(m, {"b": groesse.x, "h": groesse.y, "safe_o": 0.0, "safe_u": 0.0})


func _masse() -> OberflaecheMasse:
	return OberflaecheMasse.aus_text(FileAccess.get_file_as_string(HostOberflaeche.PFAD_MASSE))


# Der Primärknopf „Maßnahme bestätigen“ des offenen Brennpunkt-Sheets (Knoten `Bestaetigen`); `null` ohne Sheet.
func _knopf() -> Button:
	var gefunden: Node = _o.find_child("Bestaetigen", true, false)
	return gefunden as Button


# Zeilenzahl des Knopftexts bei der tatsächlichen Breite und Schrift (Umbruch nur, wenn der Knopf umbricht).
func _zeilen(knopf: Button) -> int:
	if knopf.text.is_empty():
		return 0
	var absatz: TextParagraph = TextParagraph.new()
	absatz.add_string(knopf.text, knopf.get_theme_font(&"font"), knopf.get_theme_font_size(&"font_size"))
	if knopf.autowrap_mode != TextServer.AUTOWRAP_OFF:
		var stil: StyleBox = knopf.get_theme_stylebox(&"normal")
		var rand: float = stil.get_margin(SIDE_LEFT) + stil.get_margin(SIDE_RIGHT) if stil != null else 0.0
		absatz.width = knopf.size.x - rand
		absatz.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND
	return absatz.get_line_count()


# Beleg-Overlay (AC-36): waagrechte Linie bei `daumen_oben`, über der Oberfläche, ohne Eingabe.
func _linie_zeichnen(y: float, breite: float) -> void:
	var linie: ColorRect = ColorRect.new()
	linie.name = "DaumenObenLinie"
	linie.color = LINIE_FARBE
	linie.position = Vector2(0.0, y)
	linie.size = Vector2(breite, LINIE_DICKE)
	linie.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linie.z_index = RenderingServer.CANVAS_ITEM_Z_MAX
	add_child(linie)
