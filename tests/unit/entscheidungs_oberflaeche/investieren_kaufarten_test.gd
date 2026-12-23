## Preis und „fehlen N“ der Einträge Linie, Kai und Region im Investieren-Blatt (Story 024, Investitionen AC-37; UX
## `design/ux/investieren.md`, IV5).
extends GdUnitTestSuite

const TEXTE: String = "res://assets/data/darstellung/oberflaeche_texte.json"
const PREIS_LINIE: int = 2_000_000
const PREIS_KAI: int = 3_000_000
const PREIS_REGION: int = 3_500_000
const KASSE_KNAPP: int = 2_999_999
const GELD_SKALA: int = 100

var _texte: Dictionary
var _bogen: Abrechnungsbogen.Werte


func before_test() -> void:
	_texte = HostOberflaeche.texte_aus(FileAccess.get_file_as_string(TEXTE))
	_bogen = Abrechnungsbogen.Werte.new()
	_bogen.geld_skala = GELD_SKALA


func _text(schluessel: StringName) -> String:
	return _texte[String(schluessel)]


func _sicht(kasse: int) -> InvestitionenLesesicht.BesitzerSicht:
	var b := InvestitionenLesesicht.BesitzerSicht.new()
	b.kasse_bekannt = true
	b.kasse = kasse
	b.preis_linie = PREIS_LINIE
	b.preis_kai = PREIS_KAI
	b.preis_naechste_region = PREIS_REGION
	b.gedeckt_linie = kasse >= PREIS_LINIE
	b.gedeckt_kai = kasse >= PREIS_KAI
	b.gedeckt_region = kasse >= PREIS_REGION
	return b


func _knoten(sicht: InvestitionenLesesicht.BesitzerSicht) -> EoInvestierenBlattKnoten:
	var q := InvestierenBlatt.Quellen.new()
	q.kaufarten = func() -> Dictionary: return HostOberflaeche._kaufarten(sicht, null)
	q.eintraege = func() -> Dictionary: return {"region": 2}
	var blatt := InvestierenBlatt.new(InvestierenBlatt.Wurzel.new(), q, Hafenwahl.new(Callable(), Callable(), Callable()), null)
	return auto_free(EoInvestierenBlattKnoten.new(blatt, Callable(), _text))


func test_kasse_knapp_unter_kai_preis_markiert_kai_und_region_nicht_die_linie() -> void:
	# Arrange / Act
	var arten: Dictionary = HostOberflaeche._kaufarten(_sicht(KASSE_KNAPP), null)
	# Assert
	assert_str(arten[Investitionen.ART_LINIE_KAUFEN]["fehlt"]).is_empty()
	assert_str(arten[Investitionen.ART_KAI_KAUFEN]["fehlt"]).is_not_empty()
	assert_str(arten[Investitionen.ART_REGION_ERSCHLIESSEN]["fehlt"]).is_not_empty()


func test_fehlt_ein_bruchteil_steht_eins_und_nicht_null() -> void:
	# Arrange / Act
	var arten: Dictionary = HostOberflaeche._kaufarten(_sicht(KASSE_KNAPP), _bogen)
	# Assert
	assert_str(arten[Investitionen.ART_KAI_KAUFEN]["fehlt"]).is_equal("1")


func test_ohne_offene_region_fehlt_ihr_preis() -> void:
	# Arrange
	var sicht: InvestitionenLesesicht.BesitzerSicht = _sicht(KASSE_KNAPP)
	sicht.preis_naechste_region = InvestitionenLesesicht.KEIN_PREIS
	# Act
	var arten: Dictionary = HostOberflaeche._kaufarten(sicht, null)
	# Assert
	assert_bool(arten.has(Investitionen.ART_REGION_ERSCHLIESSEN)).is_false()


func test_eintrag_zeigt_gruppe_preis_und_fehlbetrag() -> void:
	# Arrange / Act
	var k: EoInvestierenBlattKnoten = _knoten(_sicht(KASSE_KNAPP))
	# Assert
	var kai := k.knopf(EoInvestierenBlattKnoten.T_KAI_KAUFEN) as EoZweiZeilenEintrag
	var linie := k.knopf(EoInvestierenBlattKnoten.T_NEUE_LINIE) as EoZweiZeilenEintrag
	assert_str(kai.unterzeile_text()).starts_with("Kais · ").contains("fehlen")
	assert_str(linie.unterzeile_text()).starts_with("Linien · ").not_contains("fehlen")


func test_kasse_steigt_nimmt_den_fehlbetrag_beim_naechsten_bild_weg() -> void:
	# Arrange
	var sicht: InvestitionenLesesicht.BesitzerSicht = _sicht(KASSE_KNAPP)
	var k: EoInvestierenBlattKnoten = _knoten(sicht)
	# Act
	sicht.kasse = PREIS_KAI
	sicht.gedeckt_kai = true
	k.aktualisieren(null)
	# Assert
	var kai := k.knopf(EoInvestierenBlattKnoten.T_KAI_KAUFEN) as EoZweiZeilenEintrag
	assert_str(kai.unterzeile_text()).not_contains("fehlen")
