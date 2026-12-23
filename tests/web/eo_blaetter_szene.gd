## Belegszene der Blätter und Panels der Entscheidungs-Oberfläche in Sonderlagen, die im Spiel kaum oder nie eintreten
## (EO Stories 013, 014, 015, 017, 018, 020). Erweitert die Belegszene der echten [Oberflaeche] um weitere Fälle, über
## `--fall=<fall>` oder im Web `?szene=eo_blaetter&fall=<fall>`:
## - `kredit_<grund>`: Ablehnung am Kredit- oder Tilgen-Sheet (Wirtschaft AC-53); `kredit_sichert`: die Antwort des Journals
##   bleibt aus, „Wird gesichert“ (AC-54).
## - `grundsatz_<grund>`, `grundsatz_sichert`: dasselbe am Grundsätze-Blatt (Engpass AC-42, AC-40); `grundsatz_flaechen`:
##   Reiter „Bei Stau“ mit Rahmen um jede Tippfläche (AC-43).
## - `kai_<grund>`: Ablehnung am Streifen „Kai kaufen“ für einen Hafen mit zwei Kais (Engpass AC-42), etwa
##   `kai_kais_unveraendert`: „Der Hafen hat schon 2 Kais.“
## - `schiffszahl_<grund>`: Ablehnung am Linien-Panel (Schiffe und Reisen AC-56).
## - `vorschau_dazu`, `vorschau_weg`: Vorschau-Satz zu +2 und −2 Schiffen (AC-57).
## - `linie_flaechen`, `schiff_flaechen`: Rahmen um jede Tippfläche (AC-55); `linie_wartend`: wartende TEU je Richtung
##   (Fracht AC-67).
## - `schiff_<lage>` mit `hin`, `zurueck_kurz`, `frei`, `ausscheidend`, `ueberfuehrung`: Schiffs-Panel (AC-57).
## - `dispo_kontor`, `dispo_bogen`: Kasse unter null (Wirtschaft AC-51).
## - `text_<stufe>_<blatt>` mit Stufe 100 oder 200 und Blatt `brennpunkt`, `kontor`, `darstellung`, `hafen`, `linie`:
##   Textgröße (EO AC-48).
## - `hafen_zustaende`: Hafen-Panel mit Schiffen in drei Zuständen und freien in zwei Klassen (Schiffe und Reisen AC-57);
##   die Lesezeilen stehen am Ende.
## Ablehnung und Verzug kommen vom Kern-Double als Antwort auf das gesendete Kommando. Je Fall die Konsolenzeile der
## Grundszene und `EO_BLAETTER …` mit der kleinsten Tippfläche. Nur Testgerüst, kein Spielcode.
extends "res://tests/web/eo_oberflaeche_szene.gd"

const EIGENER_SCHLUESSEL: String = "eo_blaetter"
const BESITZER: int = 1
const REGELN: Dictionary = {"zins_bp": 100, "zinsdeckel_pm": 150, "tilgung_pm": 300, "kurz_teu": KURZ_TEU, "kais_max": 4}
## Kasse, Schuld und Rahmen in Hundertsteln.
const KASSE: int = 10_000_000
const KASSE_UNTER_NULL: int = -101_000
const SCHULD: int = 1_000_000
const RAHMEN: int = 3_600_000
## Geltende Grundsätze der Reederei (Engpass AC-43: „gilt jetzt“).
const GELTENDE: Dictionary = {"am_kai": "zuerst_da", "beim_laden": "aelteste", "bei_stau": "voll_laden"}
## Neue Zahl der Kais und Preis des Kaikaufs in den Fällen `kai_<grund>`.
const KAI_ZAHL: int = 2
## Verzug, der länger dauert als das Bild.
const VERZUG_MS: int = 3_600_000
const RAHMEN_FARBE: Color = Color(1.0, 0.0, 1.0, 0.9)
## Gründe, die nur beim Tilgen vorkommen.
const GRUENDE_TILGEN: Array[String] = ["kasse_reicht_nicht", "keine_schuld", "schuld_kleiner"]

## Änderung der Schiffszahl je Vorschau-Fall.
const VORSCHAU: Dictionary = {"vorschau_dazu": 2, "vorschau_weg": -2}

var _wls: WirtschaftLesesicht


func _parameter_lesen() -> void:
	super()
	var g: GDScript = load("res://tests/web/testgeruest_web.gd") as GDScript
	var suche: String = str(g.get("startsuche"))
	if g.call("parameter", suche, "szene") == EIGENER_SCHLUESSEL:
		_fall = str(g.call("parameter", suche, "fall"))


func _einrichten() -> void:
	super()
	_wls = WirtschaftLesesicht.new()
	_wls.besitzer = BESITZER
	_wls.kasse = KASSE_UNTER_NULL if _fall.begins_with("dispo") else KASSE
	_wls.kassen = {BESITZER: _wls.kasse}
	_wls.zustand = Konto.Zustand.IM_DISPO if _fall.begins_with("dispo") else Konto.Zustand.GEDECKT
	_wls.zustand_je_besitzer = {BESITZER: _wls.zustand}
	_wls.schuld = 0 if _fall == "kredit_keine_schuld" else SCHULD
	_wls.rahmen = RAHMEN
	_wls.schuld_je_besitzer = {BESITZER: SCHULD}
	_wls.rahmen_je_besitzer = {BESITZER: RAHMEN}
	_o.zeit_quelle_setzen(func() -> int: return T0_MS + _bilder * MS_JE_BILD)
	_o.kontor_quellen_setzen(func(_s: Snapshot) -> WirtschaftLesesicht: return _wls, BESITZER, func() -> String: return "",
			Callable(), REGELN)
	_o.grundsaetze_quelle_setzen(func(_s: Snapshot) -> Dictionary: return GELTENDE)
	_o.karte_zweig_quellen_setzen(_liste, _linie_daten, _schiff_daten, _hafen_daten, Callable())
	_o.grund_quelle_voranstellen(HostOberflaeche.schiffs_gruende_quelle(_schiffs_texte()))
	var stufen: PackedInt32Array = DarstellungSheet.Werte.aus_text(
			FileAccess.get_file_as_string(HostOberflaeche.PFAD_DARSTELLUNG)).textgroesse_stufen
	var geraete := GeraeteEinstellungen.new(FestePlattform.new(), stufen)
	if _fall.begins_with("text_"):
		geraete.textgroesse_waehlen(int(_fall.get_slice("_", 1)))
	_o.geraete_setzen(geraete)


func _sheet_oeffnen() -> void:
	var rest: String = _fall.substr(_fall.find("_") + 1)
	if rest == "sichert":
		_kern.verzug_ms = VERZUG_MS
	match _fall.get_slice("_", 0):
		"kredit":
			_grund_setzen(rest)
			_kontor(Kontor.EINTRAG_TILGEN if rest in GRUENDE_TILGEN else Kontor.EINTRAG_KREDIT)
			var k: KreditSheet = _o.inhalt_knoten() as KreditSheet
			k.stufe_tippen(1)
			k.primaer_tippen()
		"grundsatz":
			_grund_setzen(rest)
			_kontor(Kontor.EINTRAG_GRUNDSAETZE)
			if rest == "flaechen" or rest == "blatt":
				_druecken("Reiter2")
				_druecken("Feld1")
				return
			_druecken("Feld1")
			_druecken("Setzen")
		"kai":
			_grund_setzen(rest)
			_kontor(&"")
			_o.investieren_blatt().oeffnen()
			_o.investieren_blatt().kauf_oeffnen(_kommando(Investitionen.ART_KAI_KAUFEN,
					Investitionen.kai_nutzdaten(HAFEN_R, KAI_ZAHL, PREIS_KAI)))
			(_o.inhalt_knoten() as EoInvestierenBlattKnoten).knopf(EoInvestierenBlattKnoten.T_KAUFEN).pressed.emit()
		"hafen":
			_karte.melden(Oberflaeche.TREFFER_HAFEN, HAFEN_R)
		"schiffszahl":
			_grund_setzen(rest)
			_karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, LINIE_SUED)
			_druecken("Plus")
			_druecken("Setzen")
		"vorschau":
			_karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, LINIE_SUED)
			for i: int in absi(VORSCHAU[_fall]):
				_druecken("Plus" if VORSCHAU[_fall] > 0 else "Minus")
		"linie":
			_karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, LINIE_SUED)
			if rest == "flaechen":
				_druecken("Plus")
		"schiff":
			_karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, LINIE_SUED)
			(_o.inhalt_knoten() as LinienPanel).schiff_gewaehlt.emit(1)
		"dispo":
			_kontor(Kontor.EINTRAG_ABRECHNUNG if rest == "bogen" else &"")
		"text":
			match _fall.get_slice("_", 2):
				"brennpunkt":
					_o.brennpunkt_sheet_oeffnen(HAFEN_R)
					_o.brennpunkt_sheet().tippen(FELD_GEWAEHLT)
					_sicht_liefern()
				"kontor":
					_kontor(&"")
				"darstellung":
					_kontor(Kontor.EINTRAG_DARSTELLUNG)
				"hafen":
					_karte.melden(Oberflaeche.TREFFER_HAFEN, HAFEN_R)
				"linie":
					_karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, LINIE_SUED)


func _melden() -> void:
	super()
	if _fall == "hafen_zustaende":
		var rolle: ScrollContainer = _o.inhalt_knoten().get_node("Rolle") as ScrollContainer
		rolle.scroll_vertical = int(rolle.get_v_scroll_bar().max_value)
	var kleinste := Vector2(INF, INF)
	var knoepfe: int = 0
	for b: Button in _o.sheet().find_children("*", "Button", true, false):
		if b.is_visible_in_tree():
			knoepfe += 1
			kleinste = kleinste.min(b.size)
			if _fall.ends_with("_flaechen"):
				_rahmen(b.get_global_rect())
	print("EO_BLAETTER fall=%s knoepfe=%d kleinste=%.0fx%.0f gesendet=%d" % [_fall, knoepfe, kleinste.x, kleinste.y,
			_kern.gesendet.size()])


func _grund_setzen(grund: String) -> void:
	if grund != "sichert" and grund != "flaechen" and grund != "blatt":
		_kern.journal_grund = StringName(grund)


func _kontor(eintrag: StringName) -> void:
	_o.leiste().kontor_getippt.emit()
	if eintrag != &"":
		(_o.inhalt_knoten() as Kontor).tippen(eintrag)


func _druecken(knoten: String) -> void:
	(_o.inhalt_knoten().find_child(knoten, true, false) as Button).pressed.emit()


func _rahmen(r: Rect2) -> void:
	var rahmen := ReferenceRect.new()
	rahmen.editor_only = false
	rahmen.border_color = RAHMEN_FARBE
	rahmen.position = r.position
	rahmen.size = r.size
	rahmen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rahmen.z_index = RenderingServer.CANVAS_ITEM_Z_MAX
	add_child(rahmen)


func _schiffs_texte() -> SchiffsPanel.Texte:
	return SchiffsPanel.Texte.aus_text(FileAccess.get_file_as_string(HostOberflaeche.PFAD_SCHIFFS_PANEL))


func _linie_daten(s: Snapshot, linie: int) -> LinienPanel.Daten:
	var d: LinienPanel.Daten = _linie(s, linie)
	d.lage = "hinkt"
	d.frei = 2
	d.bedarf = 6
	d.flotte_max = 200
	d.text_zu_wenig = SchiffsPanel.ablehnung_text(_schiffs_texte(), SchiffsPanel.GRUND_ZU_WENIG, d.frei)
	if _fall.begins_with("vorschau"):
		var aenderung: int = VORSCHAU[_fall]
		d.vorschau_zu = func(_soll: int) -> String:
			return SchiffsPanel.vorschau_text(_schiffs_texte(), aenderung, 21_600)
	for w: Array in [["hin", "Hamburg", 70], ["zurück", "Rotterdam", 20]]:
		var r := LinienPanel.Richtung.new()
		r.richtung = w[0]
		r.hafen = w[1]
		r.teu = w[2]
		d.wartend.append(r)
	for i: int in 4:
		var e := LinienPanel.SchiffEintrag.new()
		e.id = i + 1
		e.text = "Küstenfrachter · hin, %d TEU ›" % (60 * i)
		d.schiffe.append(e)
	return d


func _schiff_daten(_s: Snapshot, schiff: int) -> SchiffsPanel.Daten:
	var d := SchiffsPanel.Daten.new()
	d.schiff_id = schiff
	d.klasse = "Küstenfrachter"
	d.linie_id = LINIE_SUED
	d.linie = "Hamburg – Rotterdam"
	d.richtung = SchiffsPanel.RICHTUNG_HIN
	d.ziel_hafen = "Rotterdam"
	d.t_ankunft_s = 21_600
	d.ladung_teu = 180
	d.kapazitaet_teu = 300
	match _fall.trim_prefix("schiff_"):
		"zurueck_kurz":
			d.richtung = SchiffsPanel.RICHTUNG_ZURUECK
			d.ziel_hafen = "Hamburg"
			d.t_ankunft_s = 3_599
		"frei":
			d.zustand = SchiffsPanel.Zustand.UNZUGETEILT
			d.linie_id = SchiffsPanel.LINIE_KEINE
			d.reede_hafen = "Hamburg"
			d.ziel_hafen = ""
		"ausscheidend":
			d.zustand = SchiffsPanel.Zustand.AUSSCHEIDEND
			d.reede_hafen = "Rotterdam"
		"ueberfuehrung":
			d.ueberfuehrung = true
	return d


func _hafen_daten(_s: Snapshot, _kennung: int) -> HafenPanel.Daten:
	var d := HafenPanel.Daten.new()
	d.hafen = "Rotterdam"
	d.gruende = [HafenPanel.Grund.KAI]
	d.kais = 1
	d.belegt = 1
	d.eigene_linie = true
	d.kai_last_pm = 1_070
	d.kais_noetig = 2
	d.wartend_gesamt = 410
	d.wartend_eigen = 120
	d.wartend_welt = 240
	d.wartend_fremd = 50
	var l := HafenPanel.LinienEintrag.new()
	l.id = LINIE_SUED
	l.linie = "Hamburg – Rotterdam"
	l.lage = "hinkt"
	d.linien.append(l)
	for lage: HafenPanel.SchiffLage in [HafenPanel.SchiffLage.AM_KAI, HafenPanel.SchiffLage.WARTET_AUF_KAI]:
		var s := HafenPanel.SchiffEintrag.new()
		s.id = 1 + lage
		s.klasse = "Küstenfrachter"
		s.lage = lage
		s.ladung_teu = 180
		s.kapazitaet_teu = 300
		d.schiffe.append(s)
	if _fall == "hafen_zustaende":
		for klasse: String in ["Küstenfrachter", "Küstenfrachter", "Hochseefrachter"]:
			var s := HafenPanel.SchiffEintrag.new()
			s.id = 10 + d.schiffe.size()
			s.klasse = klasse
			s.lage = HafenPanel.SchiffLage.FREI
			d.schiffe.append(s)
	return d
