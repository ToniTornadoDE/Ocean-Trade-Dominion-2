## Karte Story 021 an der EO: Linien-Panel (Zielwert der Schiffszahl) und Grundsätze-Blatt (Grundsatz-Wahl) melden die
## gewählte, noch nicht bestätigte Prognose an [method Karte.prognose_wahl], nur bei Änderung; Abwahl, Senden und
## Schließen rufen [constant Karte.WAHL_KEINE].
extends GdUnitTestSuite

const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
const EO_REF_BILD: Vector2i = Vector2i(390, 844)
const T0_MS: int = 10000
const BESITZER: int = 0
const LINIE_ID: int = 7
const AKTUELL: int = 1
const FREI: int = 2
const FLOTTE_MAX: int = 6
const HEIMATHAFEN: int = 5
const STUFE: int = -2
const MESSPUNKT_S: int = 60
const LOHNT: StringName = &"lohnt_morgen"
const REGELN: Dictionary = {"zins_bp": 100, "zinsdeckel_pm": 150, "tilgung_pm": 300, "kurz_teu": 60, "kais_max": 4}

var _ls: EoFakeLs
var _kern: EoFakeKern
var _karte: EoFakeKarte
var _prognose: EoFakePrognose
var _o: Oberflaeche
var _jetzt_ms: int = T0_MS


func before_test() -> void:
	_kern = EoFakeKern.new()
	_ls = EoFakeLs.new()
	_ls.kern = _kern
	_ls.identitaet = IdentitaetLesesicht.new()
	_ls.identitaet.heimathafen = HEIMATHAFEN
	_karte = auto_free(EoFakeKarte.new())
	_prognose = EoFakePrognose.new()
	var bild: SubViewport = auto_free(SubViewport.new())
	bild.size = EO_REF_BILD
	add_child(bild)
	_o = load(SZENE).instantiate() as Oberflaeche
	bild.add_child(_o)
	_o.set_process(false)
	_o.einrichten(_ls, _kern, _prognose, _karte, HostOberflaeche.schluessel_als_text, EoFakeLs.brennpunkte_lesen)
	_jetzt_ms = T0_MS
	_o.zeit_quelle_setzen(func() -> int: return _jetzt_ms)
	var schiffs_roh: String = _lesen(HostOberflaeche.PFAD_SCHIFFS_PANEL)
	_o.karte_zweig_werte_setzen(ErgebniskarteWerte.aus_text(_lesen(HostOberflaeche.PFAD_ERGEBNISKARTE)),
			LinienPanel.Texte.aus_text(_lesen(HostOberflaeche.PFAD_LINIEN_PANEL)), SchiffsPanel.Texte.aus_text(schiffs_roh),
			HafenPanel.Texte.aus_text(_lesen(HostOberflaeche.PFAD_HAFEN_PANEL)),
			InfokarteFremdeLinie.Texte.aus_text(schiffs_roh),
			PrognoseZeile.Werte.aus_text(_lesen(HostOberflaeche.PFAD_PROGNOSE_ZEILE)))
	_o.karte_zweig_quellen_setzen(func(_s: Snapshot) -> BrennpunktListe: return BrennpunktListe.new(), _linie_lesen,
			Callable(), Callable(), Callable())
	var darstellung: DarstellungSheet.Werte = DarstellungSheet.Werte.aus_text(_lesen(HostOberflaeche.PFAD_DARSTELLUNG))
	_o.kontor_werte_setzen(Abrechnungsbogen.Werte.aus_text(_lesen(HostOberflaeche.PFAD_BOGEN)),
			GrundsaetzeBlatt.Werte.aus_text(_lesen(HostOberflaeche.PFAD_GRUNDSAETZE)),
			KreditSheet.Werte.aus_text(_lesen(HostOberflaeche.PFAD_KREDIT)),
			KreditSheet.Gruende.aus_text(_lesen(HostOberflaeche.PFAD_GRUENDE)), darstellung, darstellung.feld_h)
	var wls := WirtschaftLesesicht.new()
	wls.besitzer = BESITZER
	_o.kontor_quellen_setzen(func(_s: Snapshot) -> WirtschaftLesesicht: return wls, BESITZER,
			func() -> String: return "", Callable(), REGELN)


func _lesen(pfad: String) -> String:
	return FileAccess.get_file_as_string(pfad)


func _linie_lesen(_s: Snapshot, kennung: int) -> LinienPanel.Daten:
	var d := LinienPanel.Daten.new()
	d.linie_id = kennung
	d.aktuell = AKTUELL
	d.frei = FREI
	d.flotte_max = FLOTTE_MAX
	return d


# Liefert dem zuletzt angeforderten Lauf eine Sicht mit Stufe [param stufe] für den einzigen Kandidaten.
func _sicht_liefern(stufe: int) -> void:
	var messpunkte: Array[int] = [MESSPUNKT_S]
	var schluessel: Array[StringName] = [LOHNT]
	_ls.prognose_sicht = PrognoseLesesicht.aus_lauf(_prognose.anforderungen.size(), [[stufe]], messpunkte, schluessel)


func _wahl_rufe() -> Array:
	return _karte.rufe.filter(func(r: Array) -> bool: return r[0] == EoFakeKarte.RUF_PROGNOSE_WAHL).map(
			func(r: Array) -> Array: return r[1])


func _linien_panel() -> LinienPanel:
	_karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, LINIE_ID)
	_o._process(0.0)
	_karte.rufe.clear()
	return _o.inhalt_knoten() as LinienPanel


func _grundsaetze() -> GrundsaetzeBlatt:
	_o.leiste().kontor_getippt.emit()
	(_o.inhalt_knoten() as Kontor).tippen(Kontor.EINTRAG_GRUNDSAETZE)
	_o._process(0.0)
	_karte.rufe.clear()
	return _o.grundsaetze_blatt()


func test_prognose_wahl_linien_panel_zielwert_ruft_karte_mit_linie_und_stufe() -> void:
	var lp: LinienPanel = _linien_panel()
	assert_bool(lp.plus()).is_true()
	_sicht_liefern(STUFE)
	_o._process(0.0)
	_o._process(0.0)
	assert_array(_wahl_rufe()).is_equal([[Karte.WAHL_LINIE, LINIE_ID, STUFE]])


func test_prognose_wahl_linien_panel_ziel_zurueck_ruft_wahl_keine() -> void:
	var lp: LinienPanel = _linien_panel()
	lp.plus()
	_sicht_liefern(STUFE)
	_o._process(0.0)
	lp.minus()
	_o._process(0.0)
	assert_array(_wahl_rufe()).is_equal([[Karte.WAHL_LINIE, LINIE_ID, STUFE], [Karte.WAHL_KEINE, -1, 0]])


func test_prognose_wahl_linien_panel_schliessen_ruft_wahl_keine() -> void:
	var lp: LinienPanel = _linien_panel()
	lp.plus()
	_sicht_liefern(STUFE)
	_o._process(0.0)
	_o.schliessen()
	assert_array(_wahl_rufe().back()).is_equal([Karte.WAHL_KEINE, -1, 0])


func test_prognose_wahl_grundsaetze_wahl_ruft_karte_mit_heimathafen_und_stufe() -> void:
	var blatt: GrundsaetzeBlatt = _grundsaetze()
	assert_bool(blatt.tippen(0)).is_true()
	_sicht_liefern(STUFE)
	_o._process(0.0)
	_o._process(0.0)
	assert_array(_wahl_rufe()).is_equal([[Karte.WAHL_HAFEN, HEIMATHAFEN, STUFE]])


func test_prognose_wahl_grundsaetze_nach_dem_senden_ruft_wahl_keine() -> void:
	var blatt: GrundsaetzeBlatt = _grundsaetze()
	blatt.tippen(0)
	_sicht_liefern(STUFE)
	_o._process(0.0)
	assert_object(blatt.bestaetigen(T0_MS)).is_not_null()
	_o._process(0.0)
	assert_array(_wahl_rufe().back()).is_equal([Karte.WAHL_KEINE, -1, 0])


func test_prognose_wahl_grundsaetze_schliessen_ruft_wahl_keine() -> void:
	var blatt: GrundsaetzeBlatt = _grundsaetze()
	blatt.tippen(0)
	_sicht_liefern(STUFE)
	_o._process(0.0)
	_o.schliessen()
	assert_array(_wahl_rufe().back()).is_equal([Karte.WAHL_KEINE, -1, 0])


# Wortlaut eines Schlüssels der Prognose-Zeile.
func _wort(schluessel: String) -> String:
	return PrognoseZeile.Werte.aus_text(_lesen(HostOberflaeche.PFAD_PROGNOSE_ZEILE)).texte[schluessel]


func test_prognose_zeile_linien_panel_zeigt_stufe_der_wahl() -> void:
	# Arrange
	var lp: LinienPanel = _linien_panel()
	lp.plus()
	_sicht_liefern(STUFE)

	# Act
	_o._process(0.0)

	# Assert: Stufe −2 ist „Minus · mittel“ (Wortlaut der Prognose, EO Regel 16).
	var text: String = (_o.inhalt_knoten() as LinienPanel).prognose_text()
	assert_str(text).starts_with(_wort(PrognoseZeile.S_MINUS) + _wort(PrognoseZeile.S_TRENNER) + _wort("prognose.stufe.mittel"))


func test_prognose_zeile_linien_panel_vor_dem_messpunkt_erst_ab_rechnet_ab_wird_gerechnet() -> void:
	# Arrange
	var lp: LinienPanel = _linien_panel()
	lp.plus()
	var rechnet_ab: int = PrognoseZeile.Werte.aus_text(_lesen(HostOberflaeche.PFAD_PROGNOSE_ZEILE)).rechnet_ab_ms

	# Act + Assert: vor rechnet_ab_ms leer, danach „wird gerechnet“.
	_jetzt_ms = T0_MS + rechnet_ab - 1
	_o._process(0.0)
	assert_str((_o.inhalt_knoten() as LinienPanel).prognose_text()).is_empty()
	_jetzt_ms = T0_MS + rechnet_ab
	_o._process(0.0)
	assert_str((_o.inhalt_knoten() as LinienPanel).prognose_text()).is_equal(_wort(PrognoseZeile.S_GERECHNET))


func test_prognose_zeile_linien_panel_ohne_wahl_leer() -> void:
	# Arrange
	var lp: LinienPanel = _linien_panel()
	lp.plus()
	_sicht_liefern(STUFE)
	_o._process(0.0)

	# Act
	lp.minus()
	_o._process(0.0)

	# Assert
	assert_str((_o.inhalt_knoten() as LinienPanel).prognose_text()).is_empty()
