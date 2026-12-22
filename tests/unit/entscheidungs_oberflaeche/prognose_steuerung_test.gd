## EO Story 007: Prognose-Steuerung ([PrognoseSteuerung]; GDD Entscheidungs-Oberfläche Regeln 3, 14, 15, AC-10, AC-19;
## TR-oberflaeche-005; ADR-0006 §2). Der `Stufen-Double` ist [EoFakeStufen].
extends GdUnitTestSuite

## N = `massnahmen_je_brennpunkt` (Startwert 3).
const N: int = 3
const TAKT_S: int = 43200
const TAKT_NEU_S: int = 28800
const SCHIFFE: int = 4

var _stufen: EoFakeStufen
var _st: PrognoseSteuerung


func before_test() -> void:
	_stufen = EoFakeStufen.new()
	_st = PrognoseSteuerung.new(_stufen, N)


func _kommando(art: StringName, nutzdaten: Dictionary) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = art
	k.nutzdaten = nutzdaten
	return k


## Katalog von `BM_R` (Brennpunkt an Linie R): Takt, Schiffszahl, Grundsatz; [param takt_s] ist das Ziel des Takts.
func _bm_r(takt_s: int = TAKT_S) -> Array[Kommando]:
	var aus: Array[Kommando] = [
		_kommando(&"takt_setzen", {"linie": 1, "takt_s": takt_s}),
		_kommando(&"schiffszahl_setzen", {"linie": 1, "anzahl": SCHIFFE}),
		_kommando(&"grundsatz_setzen", {"grundsatz": &"kurz_laden", "an": true}),
	]
	return aus


func _anlaesse() -> Array[StringName]:
	var aus: Array[StringName] = []
	for a: Array in _stufen.anforderungen:
		aus.append(a[2])
	return aus


func test_ac10_vier_annehmbare_massnahmen_ergeben_drei_felder_in_lieferreihenfolge() -> void:
	var katalog: Array[Kommando] = _bm_r()
	katalog.append(_kommando(&"takt_setzen", {"linie": 2, "takt_s": TAKT_S}))
	var felder: Array[Kommando] = PrognoseSteuerung.felder(katalog, N)
	assert_int(felder.size()).is_equal(N)
	for i: int in N:
		assert_object(felder[i]).is_same(katalog[i])


func test_ac10_prognose_erhaelt_hoechstens_drei_kandidaten() -> void:
	var katalog: Array[Kommando] = _bm_r()
	katalog.append(_kommando(&"takt_setzen", {"linie": 2, "takt_s": TAKT_S}))
	_st.oeffnen(PrognoseSteuerung.QUELLE_BRENNPUNKT, katalog)
	assert_int((_stufen.anforderungen[0][1] as Array).size()).is_equal(N)


func test_ac19_gleicher_katalog_kein_lauf_geaendertes_ziel_einmal_katalog_neu() -> void:
	_st.oeffnen(PrognoseSteuerung.QUELLE_BRENNPUNKT, _bm_r())
	_st.snapshot(_bm_r())
	_st.snapshot(_bm_r(TAKT_NEU_S))
	assert_array(_anlaesse()).is_equal([PrognoseSteuerung.ANLASS_OEFFNEN, PrognoseSteuerung.ANLASS_KATALOG_NEU])
	assert_str(String(_stufen.anforderungen[0][0])).is_equal(String(PrognoseSteuerung.QUELLE_BRENNPUNKT))


func test_ac19_hafen_panel_als_ebene_2_verwirft_zurueck_startet_dritten_lauf() -> void:
	_st.oeffnen(PrognoseSteuerung.QUELLE_BRENNPUNKT, _bm_r())
	_st.snapshot(_bm_r(TAKT_NEU_S))
	_st.ueberdecken()
	_st.snapshot(_bm_r(TAKT_S))
	assert_array(_stufen.verworfen).is_equal([PrognoseSteuerung.ANLASS_UEBERDECKT])
	assert_int(_stufen.anforderungen.size()).is_equal(2)
	_st.zurueck(_bm_r(TAKT_S))
	assert_int(_stufen.anforderungen.size()).is_equal(3)
	assert_str(String(_anlaesse()[2])).is_equal(String(PrognoseSteuerung.ANLASS_ZURUECK))


func test_tr005_schliessen_verwirft_den_lauf() -> void:
	_st.oeffnen(PrognoseSteuerung.QUELLE_BRENNPUNKT, _bm_r())
	_st.schliessen()
	_st.snapshot(_bm_r(TAKT_NEU_S))
	assert_array(_stufen.verworfen).is_equal([PrognoseSteuerung.ANLASS_SCHLIESSEN])
	assert_int(_stufen.anforderungen.size()).is_equal(1)


func test_tr005_gleicher_inhalt_in_neuen_objekten_startet_keinen_lauf() -> void:
	_st.oeffnen(PrognoseSteuerung.QUELLE_BRENNPUNKT, _bm_r())
	_st.snapshot(_bm_r())
	assert_int(_stufen.anforderungen.size()).is_equal(1)
	var umgestellt: Array[Kommando] = _bm_r()
	umgestellt.reverse()
	_st.snapshot(umgestellt)
	assert_int(_stufen.anforderungen.size()).is_equal(2)


func test_tr005_bestaetigen_ergibt_genau_einen_neuen_lauf() -> void:
	var katalog: Array[Kommando] = _bm_r()
	_st.oeffnen(PrognoseSteuerung.QUELLE_BRENNPUNKT, katalog)
	_stufen.kommando_angenommen(katalog[0])
	_st.bestaetigt(katalog[0])
	var danach: Array[Kommando] = _bm_r()
	danach.remove_at(0)
	_st.snapshot(danach)
	assert_array(_anlaesse()).is_equal([PrognoseSteuerung.ANLASS_OEFFNEN, &"bestaetigt"])


# Das Linien-Panel baut das bestätigte Kommando neu; es ist nie dasselbe Objekt wie der Kandidat (Review 2026-12-22).
func test_tr005_bestaetigen_mit_gleichem_inhalt_in_neuem_objekt_entfernt_den_kandidaten() -> void:
	_st.oeffnen(PrognoseSteuerung.QUELLE_BRENNPUNKT, _bm_r())
	_st.bestaetigt(_bm_r()[0])
	var laeufe: int = _stufen.anforderungen.size()
	_st.snapshot(_bm_r().slice(1))
	assert_int(_stufen.anforderungen.size()).is_equal(laeufe)


func test_tr005_wahl_liefert_genau_die_gewaehlte_aenderung() -> void:
	var takt: Kommando = _bm_r()[0]
	_st.oeffnen(&"linie", [] as Array[Kommando])
	assert_int(_stufen.anforderungen.size()).is_equal(0)
	_st.waehlen(takt)
	assert_int(_stufen.anforderungen.size()).is_equal(1)
	assert_array(_stufen.anforderungen[0][1]).is_equal([takt])
	assert_str(String(_anlaesse()[0])).is_equal(String(PrognoseSteuerung.ANLASS_WAHL))


func test_tr005_aeltere_lesesicht_gilt_nicht_neuere_schon() -> void:
	_st.oeffnen(PrognoseSteuerung.QUELLE_BRENNPUNKT, _bm_r())
	_st.snapshot(_bm_r(TAKT_NEU_S))
	var nummer: int = _st.anforderungsnummer()
	var alt: PrognoseLesesicht = PrognoseLesesicht.leer(PrognoseLesesicht.ZUSTAND_RECHNET, nummer - 1, N)
	var gleich: PrognoseLesesicht = PrognoseLesesicht.leer(PrognoseLesesicht.ZUSTAND_RECHNET, nummer, N)
	var neuer: PrognoseLesesicht = PrognoseLesesicht.leer(PrognoseLesesicht.ZUSTAND_RECHNET, nummer + 1, N)
	assert_bool(_st.sicht_gilt(alt)).is_false()
	assert_bool(_st.sicht_gilt(gleich)).is_true()
	assert_bool(_st.sicht_gilt(neuer)).is_true()
	assert_object(_st.kandidat_zu(alt, _bm_r(TAKT_NEU_S)[1])).is_null()
	assert_int(_st.kandidat_zu(gleich, _bm_r(TAKT_NEU_S)[1]).kandidat_idx).is_equal(1)
