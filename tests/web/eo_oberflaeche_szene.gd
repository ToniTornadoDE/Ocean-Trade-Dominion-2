## Belegszene der echten [Oberflaeche] für EO Story 023 (AC-35, AC-36, AC-39 zweites Bild, AC-44). Baut
## `oberflaeche.tscn` in voller Fenstergröße mit den Fakes der EO-Tests und den echten Wertedateien
## ([method HostOberflaeche.dateien_lesen]). Fälle über `--fall=<fall>` (Nutzer-Argument) oder im Web über
## `?szene=eo_oberflaeche&fall=<fall>`:
## - `ruhe`: drei offene Brennpunkte, Leiste in Ruhe (AC-35).
## - `brennpunkt`: Brennpunkt-Sheet von `BM_R` offen, eine Maßnahme gewählt, Prognose geliefert; dünne Linie bei
##   `daumen_oben` als Beleg-Overlay (AC-36).
## - `klein`: wie `brennpunkt`; die kleine Fenstergröße (320 × 568) setzt der Browser (AC-39, AC-44).
## - `geteilt`: wie `klein`, dazu der Verweis „Schiff kaufen ›“ in der Knopfzeile (AC-44).
## Fälle der Story 025 (Brennpunkte AC-31 bis AC-34, Prognose AC-42):
## - `liste`, `liste_bearbeitet`, `liste_aktualisiert`: Brennpunktliste mit fünf Brennpunkten, davon drei gezeigt; mit
##   einem bearbeiteten Eintrag; nach der Maßnahme am ersten Eintrag neu gelesen.
## - `sheet`, `sheet_rechnet`: Frachtberg mit gesperrtem Schiffs-Feld, gewähltem Takt und „Ohne eigenen Nachweis“; mit
##   Prognose und vor dem ersten Messpunkt.
## - `nichts_mehr`, `keine_massnahme`, `netz_holt_auf`: die drei Sonderlagen.
## - `prognose`: Plus, Minus und „kaum Wirkung“ zugleich; `folge`: Grundsatz gewählt, Satz zur Folge und N18-Warnung.
## Fälle der Story 024 (Investitionen AC-36): `kauf_nachholen`, `kauf_pausiert`: Streifen „Kai kaufen“, während der Kern
## nachholt beziehungsweise pausiert ist. `gesendet` zählt die Kommandos am Kern.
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
const FALL_GETEILT: String = "geteilt"
const FALL_LISTE: String = "liste"
const FALL_LISTE_BEARBEITET: String = "liste_bearbeitet"
const FALL_LISTE_AKTUALISIERT: String = "liste_aktualisiert"
const FALL_SHEET: String = "sheet"
const FALL_SHEET_RECHNET: String = "sheet_rechnet"
const FALL_NICHTS_MEHR: String = "nichts_mehr"
const FALL_KEINE_MASSNAHME: String = "keine_massnahme"
const FALL_NETZ_HOLT_AUF: String = "netz_holt_auf"
const FALL_PROGNOSE: String = "prognose"
const FALL_FOLGE: String = "folge"
const FALL_KAUF_NACHHOLEN: String = "kauf_nachholen"
const FALL_KAUF_PAUSIERT: String = "kauf_pausiert"
const FALL_KASSE_KNAPP: String = "kasse_knapp"
## Kasse und Preise des Falls `kasse_knapp` (Investitionen AC-37), in Hundertsteln.
const KASSE_KNAPP: int = 2_999_999
const PREIS_LINIE: int = 2_000_000
const PREIS_KAI: int = 3_000_000
const PREIS_REGION: int = 6_000_000
const PREISE_SCHIFF: Dictionary[int, int] = {1: 7_200_000, 2: 24_000_000}
## Fälle, die nur die Liste zeigen.
const FAELLE_LISTE: Array[String] = [FALL_LISTE, FALL_LISTE_BEARBEITET, FALL_LISTE_AKTUALISIERT]
## Fälle mit dem Frachtberg `FB(1, A)` statt des Engpasses.
const FAELLE_FRACHTBERG: Array[String] = [FALL_SHEET, FALL_SHEET_RECHNET, FALL_NICHTS_MEHR, FALL_KEINE_MASSNAHME]
## Fälle mit der Beleg-Linie bei `daumen_oben`.
const FAELLE_LINIE: Array[String] = [FALL_BRENNPUNKT, FALL_KLEIN]
## Fester Zeitpunkt der injizierten Zeitquelle (ms); die Szene ist deterministisch.
const T0_MS: int = 10000
## N18-Hinweis im Fall `folge` (Wortlaut von `NachweisSatz.hinweis_verdraengt`).
const WARNUNG: String = "Damit bleibt der Nachweis ab 14:20 ohne Ergebnis."
## Regelwert im Satz zur Folge von „Kurz laden“ (wie `regeldaten.json`).
const KURZ_TEU: int = 60
## Zeit je Bild im Fall `sheet_rechnet` (ms).
const MS_JE_BILD: int = 50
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
## Stufen der Prognose je Maßnahme (Index in die Stufen-Wörter) und Messpunkt mit Sprachschlüssel „lohnt ab morgen“.
const STUFEN: Array = [[3], [-2], [0]]
const MESSPUNKT_S: int = 86400
const LOHNT: StringName = &"prognose.lohnt.morgen"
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
	if OS.has_feature("web"):
		# Wie im Produkt: 1 dp sind `devicePixelRatio` Bildpunkte.
		get_window().content_scale_factor = float(JavaScriptBridge.eval("window.devicePixelRatio", true))
	_host = HostOberflaeche.aus_roh(HostOberflaeche.dateien_lesen())
	if _host.fehler_pfad != "":
		print(ZEILE, " fall=", _fall, " fehler=wertedatei ", _host.fehler_pfad)
		return
	_texte = _host.texte()
	_eintraege = [_bm_r(), _bm_s(), _bm_t()]
	if _fall in FAELLE_LISTE:
		_eintraege = [_bm_r(), _bm_s(), _bm_leer()]
		if _fall == FALL_LISTE_AKTUALISIERT:
			_eintraege.remove_at(0)
			_eintraege.append(_bm_t())
	_einrichten()
	if _fall in FAELLE_LISTE:
		_o.leiste().brennpunkte_getippt.emit()
	elif _fall in [FALL_KAUF_NACHHOLEN, FALL_KAUF_PAUSIERT]:
		_kern.zustand = KernZustand.NACHHOLEN if _fall == FALL_KAUF_NACHHOLEN else KernZustand.PAUSIERT
		_kern.live = false
		_o.leiste().kontor_getippt.emit()
		_o.investieren_blatt().oeffnen()
		_o.investieren_blatt().kauf_oeffnen(_kommando(Investitionen.ART_KAI_KAUFEN, {Investitionen.NUTZ_HAFEN: HAFEN_R}))
	elif _fall == FALL_KASSE_KNAPP:
		_o.leiste().kontor_getippt.emit()
		_o.investieren_blatt().oeffnen()
	elif _fall != FALL_RUHE:
		_sheet_oeffnen()


# Öffnet das Sheet des Falls, wählt eine Maßnahme und stellt die Sonderlage her.
func _sheet_oeffnen() -> void:
	if _fall in [FALL_SHEET, FALL_SHEET_RECHNET]:
		_kern.pruef_gruende[SchiffeApi.ART_SCHIFFSZAHL_SETZEN] = BrennpunktKatalog.GRUND_ZU_WENIG_SCHIFFE
	if _fall == FALL_NETZ_HOLT_AUF:
		_kern.live = false
	_o.brennpunkt_sheet_oeffnen(HAFEN_S if _fall in FAELLE_FRACHTBERG else HAFEN_R)
	var bp_sheet: BrennpunktSheet = _o.brennpunkt_sheet()
	if bp_sheet == null:
		return
	var wahl: int = FELD_GEWAEHLT
	if _fall == FALL_FOLGE:
		wahl = 2
	elif _fall in [FALL_SHEET, FALL_SHEET_RECHNET]:
		wahl = 1
	if not _fall in [FALL_KEINE_MASSNAHME, FALL_PROGNOSE]:
		bp_sheet.tippen(wahl)
	if _fall != FALL_SHEET_RECHNET:
		_sicht_liefern()
	if _fall == FALL_NICHTS_MEHR:
		_eintraege.remove_at(1)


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
	_ls.kern = _kern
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
	# Der Fall `sheet_rechnet` braucht laufende Zeit bis „wird gerechnet“.
	_o.zeit_quelle_setzen(func() -> int: return T0_MS + (_bilder * MS_JE_BILD if _fall == FALL_SHEET_RECHNET else 0))
	var darstellung: DarstellungSheet.Werte = DarstellungSheet.Werte.aus_text(String(roh[HostOberflaeche.PFAD_DARSTELLUNG]))
	_o.kontor_werte_setzen(Abrechnungsbogen.Werte.aus_text(String(roh[HostOberflaeche.PFAD_BOGEN])),
			GrundsaetzeBlatt.Werte.aus_text(String(roh[HostOberflaeche.PFAD_GRUNDSAETZE])),
			KreditSheet.Werte.aus_text(String(roh[HostOberflaeche.PFAD_KREDIT])),
			KreditSheet.Gruende.aus_text(String(roh[HostOberflaeche.PFAD_GRUENDE])), darstellung, darstellung.feld_h)
	var schiffs_roh: String = String(roh[HostOberflaeche.PFAD_SCHIFFS_PANEL])
	_o.karte_zweig_werte_setzen(ErgebniskarteWerte.aus_text(String(roh[HostOberflaeche.PFAD_ERGEBNISKARTE])),
			LinienPanel.Texte.aus_text(String(roh[HostOberflaeche.PFAD_LINIEN_PANEL])),
			SchiffsPanel.Texte.aus_text(schiffs_roh),
			HafenPanel.Texte.aus_text(String(roh[HostOberflaeche.PFAD_HAFEN_PANEL])),
			InfokarteFremdeLinie.Texte.aus_text(schiffs_roh),
			PrognoseZeile.Werte.aus_text(String(roh[HostOberflaeche.PFAD_PROGNOSE_ZEILE])))
	_o.kontor_quellen_setzen(func(_s: Snapshot) -> WirtschaftLesesicht: return null, 1, func() -> String: return "",
			Callable(), {"kurz_teu": KURZ_TEU})
	_o.karte_zweig_quellen_setzen(_liste, _linie, Callable(), Callable(), Callable())
	_o.brennpunkt_quellen_setzen(func(_bp: Brennpunkt) -> Array[Kommando]: return _massnahmen(), 3)
	_o.brennpunkt_texte_quellen_setzen(_bp_text, _zustaende, func() -> String:
			return WARNUNG if _fall == FALL_FOLGE else "")
	_o.ohne_nachweis_quelle_setzen(func() -> int: return 3 if _fall in [FALL_SHEET, FALL_SHEET_RECHNET, FALL_FOLGE] else 0)
	var verweise: Array[StringName] = []
	if _fall in [FALL_SHEET, FALL_SHEET_RECHNET, FALL_GETEILT, FALL_NICHTS_MEHR, FALL_KEINE_MASSNAHME]:
		verweise.append(BrennpunktKatalog.VERWEIS_SCHIFF_KAUFEN)
	var kauf := InvestierenBlatt.Quellen.new()
	kauf.vorpruefen = func(_k: Kommando) -> StringName: return InvestierenBlatt.VORPRUEFUNG_OK
	kauf.eintraege = func() -> Dictionary: return {"region": 2} if _fall == FALL_KASSE_KNAPP else {}
	if _fall == FALL_KASSE_KNAPP:
		var sicht: InvestitionenLesesicht.BesitzerSicht = _kasse_knapp()
		var bogen: Abrechnungsbogen.Werte = Abrechnungsbogen.Werte.aus_text(
				FileAccess.get_file_as_string(HostOberflaeche.PFAD_BOGEN))
		kauf.kaufarten = func() -> Dictionary: return HostOberflaeche._kaufarten(sicht, bogen)
		kauf.schiffe = func() -> Array[Dictionary]:
			var klassen: Array[Dictionary] = HostOberflaeche._schiffsklassen(sicht, null, Callable(), bogen)
			klassen[0]["name"] = "Küstenfrachter"
			klassen[1]["name"] = "Hochseefrachter"
			return klassen
	kauf.grund_text = func(g: StringName) -> String: return _text(g)
	kauf.streifen_zu = func(k: Kommando) -> Bestaetigungsstreifen:
		var st := Bestaetigungsstreifen.new()
		st.art = k.art
		st.kommando = k
		st.zeilen = PackedStringArray(["Kai in Rotterdam kaufen?", "Preis 30 000"])
		st.ausfuehren_text = "Kaufen"
		return st
	_o.investieren_quellen_setzen(kauf, _text, func(_b: int) -> int: return Hafenwahl.KEIN_HAFEN)
	_o.brennpunkt_verweise_setzen(func(_bp: Brennpunkt) -> Array[StringName]: return verweise,
			KarteWerte.aus_text(FileAccess.get_file_as_string("res://assets/data/darstellung/karte.json")))


# Linie Süd wie in der Lesesicht: Name, Soll-Takt und Stufen.
func _linie(_s: Snapshot, linie: int) -> LinienPanel.Daten:
	var d := LinienPanel.Daten.new()
	d.linie_id = linie
	d.linie = "Hamburg – Rotterdam"
	d.takt_soll_h = 12
	d.takt_stufen = [{"h": 12, "bedarf": 2}, {"h": 6, "bedarf": 4}]
	d.takt_stufe = 0
	d.aktuell = 4
	return d


# Wortlaute wie [HostBrennpunktTexte] sie aus den Lesesichten baut.
func _bp_text(bp: Brennpunkt, _s: Snapshot) -> EoBrennpunktText:
	var t := EoBrennpunktText.new()
	match bp.art:
		Brennpunkt.Art.ENGPASS:
			t.titel = "Rotterdam · Engpass · Kai" if bp.hafen == HAFEN_R else "Antwerpen · Engpass · Umstieg"
			t.eintrag = t.titel
			t.beleg = "Stau seit 9 h · 4 Schiffe warten am Kai" if bp.hafen == HAFEN_R else \
					"Eigene Umsteiger hier: 420 TEU, Grenze 400"
		Brennpunkt.Art.FRACHTBERG:
			t.titel = "Hamburg · Frachtberg · Linie Hamburg – Rotterdam"
			t.eintrag = "Hamburg · Frachtberg"
			t.beleg = "Für Linie Hamburg – Rotterdam warten 210 TEU"
		_:
			t.titel = "Linie Hamburg – London · Fährt fast leer"
			t.eintrag = t.titel
			t.beleg = "Schiffe in Fahrt zu 10 % gefüllt"
	return t


func _zustaende(brennpunkte: Array[Brennpunkt]) -> Array[StringName]:
	var aus: Array[StringName] = []
	for bp: Brennpunkt in brennpunkte:
		aus.append(EoBrennpunktText.BEARBEITET if _fall == FALL_LISTE_BEARBEITET and bp.art == Brennpunkt.Art.FRACHTBERG
				else EoBrennpunktText.OFFEN)
	return aus


func _text(schluessel: StringName) -> String:
	return String(_texte.get(String(schluessel), String(schluessel)))


func _liste(_s: Snapshot) -> BrennpunktListe:
	var l: BrennpunktListe = BrennpunktListe.new()
	l.eintraege.assign(_eintraege)
	l.gesamt = _eintraege.size() + (0 if not _fall in FAELLE_LISTE else 1 if _fall == FALL_LISTE_AKTUALISIERT else 2)
	return l


func _bm_r() -> Brennpunkt:
	return Brennpunkt.neu(Brennpunkt.Art.ENGPASS, HAFEN_R, 0, SCHWERE, [] as Array[StringName])


func _bm_s() -> Brennpunkt:
	return Brennpunkt.neu(Brennpunkt.Art.FRACHTBERG, HAFEN_S, LINIE_SUED, SCHWERE, [] as Array[StringName])


func _bm_t() -> Brennpunkt:
	return Brennpunkt.neu(Brennpunkt.Art.ENGPASS, HAFEN_T, 0, SCHWERE, [] as Array[StringName])


func _bm_leer() -> Brennpunkt:
	return Brennpunkt.neu(Brennpunkt.Art.LEER, 0, LINIE_SUED + 1, SCHWERE, [] as Array[StringName])


func _kommando(art: StringName, nutzdaten: Dictionary) -> Kommando:
	var k: Kommando = Kommando.new()
	k.besitzer = 1
	k.art = art
	k.nutzdaten = nutzdaten
	return k


# Die drei Maßnahmen von `BM_R` (Fixture wie `brennpunktliste_sheet_test.gd`).
func _massnahmen() -> Array[Kommando]:
	if _fall == FALL_KEINE_MASSNAHME:
		return []
	if _fall in FAELLE_FRACHTBERG:
		return [
			_kommando(SchiffeApi.ART_SCHIFFSZAHL_SETZEN, {SchiffeApi.NUTZ_LINIE: LINIE_SUED, SchiffeApi.NUTZ_SOLL: 5}),
			_kommando(LiniennetzApi.ART_TAKT_SETZEN, {LiniennetzApi.NUTZ_LINIE: LINIE_SUED, LiniennetzApi.NUTZ_STUFE: 1}),
		]
	return [
		_kommando(LiniennetzApi.ART_TAKT_SETZEN, {LiniennetzApi.NUTZ_LINIE: LINIE_SUED, LiniennetzApi.NUTZ_STUFE: 1}),
		_kommando(SchiffeApi.ART_SCHIFFSZAHL_SETZEN, {SchiffeApi.NUTZ_LINIE: LINIE_SUED, SchiffeApi.NUTZ_SOLL: 5}),
		_kommando(EngpassApi.ART_GRUNDSATZ_SETZEN, {EngpassApi.NUTZ_FACH: &"bei_stau", EngpassApi.NUTZ_WAHL: &"kurz_laden"}),
	]


# Liefert dem zuletzt angeforderten Lauf eine fertige Sicht mit einer Stufe je Maßnahme.
func _sicht_liefern() -> void:
	var stufen: Array[Array] = []
	# Eine Stufe je freier Maßnahme: Gesperrte Felder rechnet die Prognose nicht.
	for i: int in (1 if _fall == FALL_SHEET else STUFEN.size()):
		stufen.append(STUFEN[i])
	var messpunkte: Array[int] = [MESSPUNKT_S]
	var schluessel: Array[StringName] = [LOHNT]
	_ls.prognose_sicht = PrognoseLesesicht.aus_lauf(_prognose.anforderungen.size(), stufen, messpunkte, schluessel)


func _melden() -> void:
	if _fall in [FALL_KAUF_NACHHOLEN, FALL_KAUF_PAUSIERT, FALL_KASSE_KNAPP]:
		_kauf_melden()
		return
	var groesse: Vector2 = get_viewport_rect().size
	var daumen: float = -1.0
	var quelle: String = "keine"
	var oben: Sheet = _o.stapel().oben() if _o.stapel() != null else null
	if oben != null and oben.n_felder > 0:
		daumen = oben.daumen_oben(_masse(), {"b": groesse.x, "h": groesse.y, "safe_o": 0.0, "safe_u": 0.0})
		quelle = "sheet"
	elif _fall in FAELLE_LINIE:
		daumen = _daumen_formel(groesse)
		quelle = "formel"
	if _fall in FAELLE_LINIE and daumen >= 0.0:
		_linie_zeichnen(daumen, groesse.x)
	var knopf: Button = _knopf()
	var knopf_text: String = knopf.text if knopf != null else ""
	var zeilen: int = _zeilen(knopf) if knopf != null else 0
	var schrift: int = knopf.get_theme_font_size(&"font_size") if knopf != null else 0
	var knopf_h: float = knopf.size.y if knopf != null else 0.0
	var leiste: Leiste = _o.leiste()
	var feld: EoMassnahmenFeld = _o.find_child("Feld%d" % FELD_GEWAEHLT, true, false) as EoMassnahmenFeld
	var feld_text: String = feld.inhalt_text() if feld != null else ""
	print("%s fall=%s fenster=%dx%d daumen_oben=%s daumen_quelle=%s knopf_text=\"%s\" knopf_zeilen=%d schrift=%d knopf_h=%s sheet_offen=%s leiste_sichtbar=%s feld=\"%s\"" % [
			ZEILE, _fall, int(groesse.x), int(groesse.y), str(daumen), quelle, knopf_text.replace("\n", "\\n"), zeilen,
			schrift, str(knopf_h), str(_o.brennpunkt_sheet() != null),
			str(leiste.is_visible_in_tree() if leiste != null else false), feld_text.replace("\n", "\\n")])


func _kasse_knapp() -> InvestitionenLesesicht.BesitzerSicht:
	var b := InvestitionenLesesicht.BesitzerSicht.new()
	b.kasse_bekannt = true
	b.kasse = KASSE_KNAPP
	b.preis_schiff = PREISE_SCHIFF
	b.preis_linie = PREIS_LINIE
	b.gedeckt_linie = true
	b.preis_kai = PREIS_KAI
	b.preis_naechste_region = PREIS_REGION
	return b


# Meldet die Knöpfe des Blatts mit Sperre und die Kommandos am Kern.
func _kauf_melden() -> void:
	var knoepfe := PackedStringArray()
	for b: Button in _o.inhalt_knoten().find_children("*", "Button", true, false):
		if b.is_visible_in_tree():
			knoepfe.append("%s:%s" % [b.text, "gesperrt" if b.disabled else "frei"])
	print("%s fall=%s knoepfe=%s gesendet=%d" % [ZEILE, _fall, ",".join(knoepfe), _kern.gesendet.size()])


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
