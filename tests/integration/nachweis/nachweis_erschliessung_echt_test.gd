## Nachweis Story 024, GDD AC-57: `region_erschliessen` trägt die Eingriffs-ID 0 und bekommt weder Eintrag noch
## Kontrollauftrag (GDD nachweis.md Regel 1; GDD investitionen Regel 8). Seit investitionen/008 folgt im selben Fenster
## `linie_kaufen` mit Häfen der Region: eigener Eintrag und Auftrag, kein Rest bei k = 1. Echter Kern, echte Fachsysteme ([EchterKernAufbau]).
extends GdUnitTestSuite

const SPIELER: int = 1
const REGION: int = 2
## Häfen der Region 2 (Weltdaten): Hafen 3 und 4.
const HAEFEN_REGION: Array[int] = [3, 4]

## Fenstergrenze (`fenster_max_s`), damit das Fenster nach acht Stunden endet.
const FENSTER_S: int = 28_800

var _a: EchterKernAufbau
var _nachweis: Nachweis
var _eingaben: NachweisFertigstellen.FertigEingaben


func before_test() -> void:
	_a = EchterKernAufbau.bauen()
	assert_array(_a.startfehler).is_empty()
	var kb: Dictionary = Fracht30Lauf.klasse_b_lesen()
	kb["fenster_max_s"] = str(FENSTER_S)
	assert_bool(_a.kern.klasse_b_uebernehmen(kb)).is_true()
	_nachweis = Nachweis.new()
	_a.kern.nachweis_anmelden(_nachweis)
	_nachweis.planer_quelle_setzen(_a.kern.kontroll_planer)
	_nachweis.stellschrauben_setzen(_a.befund.nachweis_stellschrauben)
	var p: PrognoseEinstellungen = _a.befund.prognose_einstellungen
	var pm: Array[int] = [p.stufe_klein_pm, p.stufe_mittel_pm, p.stufe_gross_pm]
	_nachweis.fenster_max_quelle_setzen(func() -> int: return FENSTER_S)
	_nachweis.schwellen_quelle_setzen(func() -> Array[int]: return pm)
	_eingaben = NachweisFertigstellen.FertigEingaben.new()
	_eingaben.messpunkte_s = p.messpunkte_s
	_eingaben.bk_min = 1
	_eingaben.erloes_grund = 1
	_eingaben.n_je_klasse = [1]
	_eingaben.kosten_tag_je_klasse = [1]
	_nachweis.fertig_quelle_setzen(func() -> NachweisFertigstellen.FertigEingaben: return _eingaben)
	assert_bool(_a.gruenden()).is_true()
	_a.bestuecken()
	_a.abarbeiten()


func after_test() -> void:
	_a = null
	_nachweis = null


func _senden(region: int) -> PruefErgebnis:
	var k: Kommando = Kommando.new()
	k.art = &"region_erschliessen"
	k.besitzer = SPIELER
	k.nutzdaten = {"region": region}
	return _a.kern.zwischenstand_ablauf().senden(k, _a.kern.spielzeit_s())


func test_ac57_region_erschliessung_hat_eingriffs_id_null_keinen_eintrag_und_keinen_auftrag() -> void:
	var e: PruefErgebnis = _senden(REGION)
	assert_str(String(e.grund)).is_equal("")
	assert_bool(e.angenommen).is_true()
	_a.abarbeiten()
	assert_int(e.eingriff_id).is_equal(Kennungen.KEIN_EINGRIFF)
	assert_int(_a.kern.log_laenge()).is_equal(1)
	assert_int(_nachweis.eintraege().size()).is_equal(0)
	assert_int(_a.kern.kontroll_verwaltung().offene_in_reihenfolge().size()).is_equal(0)
	var inv: Investitionen = _a.system(&"investitionen") as Investitionen
	assert_bool(inv.regionen(SPIELER).has(REGION)).is_true()


func test_ac57_region_unbekannte_region_wird_abgelehnt_und_nicht_geloggt() -> void:
	var e: PruefErgebnis = _senden(99)
	assert_bool(e.angenommen).is_false()
	assert_str(String(e.grund)).is_equal("region_unbekannt")
	assert_int(_a.kern.log_laenge()).is_equal(0)
	assert_int(_nachweis.eintraege().size()).is_equal(0)


func _linie_kaufen() -> PruefErgebnis:
	var inv: Investitionen = _a.system(&"investitionen") as Investitionen
	var nutz: Dictionary = Investitionen.linie_nutzdaten(HAEFEN_REGION, 0, inv.regeldaten().linie_preis())
	nutz[KommandoDienst.NUTZ_STAMM_NEU] = 1
	nutz[KommandoDienst.NUTZ_EINGRIFF] = true
	var k: Kommando = Kommando.new()
	k.art = &"linie_kaufen"
	k.besitzer = SPIELER
	k.nutzdaten = nutz
	return _a.kern.zwischenstand_ablauf().senden(k, _a.kern.spielzeit_s())


func test_ac57_linie_kaufen_nach_erschliessung_hat_eigenen_eintrag_und_auftrag_ohne_rest() -> void:
	var region: PruefErgebnis = _senden(REGION)
	assert_bool(region.angenommen).is_true()
	_a.abarbeiten()
	var linie: PruefErgebnis = _linie_kaufen()
	assert_str(String(linie.grund)).is_equal("")
	assert_bool(linie.angenommen).is_true()
	_a.abarbeiten()
	assert_int(region.eingriff_id).is_equal(Kennungen.KEIN_EINGRIFF)
	assert_int(linie.eingriff_id).is_not_equal(Kennungen.KEIN_EINGRIFF)
	assert_int(_a.kern.log_laenge()).is_equal(2)
	# Genau ein Eintrag: der der Linie; die Region hat weder Eintrag noch Kontrollverlauf.
	var eintraege: Array[NachweisEintrag] = _nachweis.eintraege()
	assert_int(eintraege.size()).is_equal(1)
	assert_int(eintraege[0].eingriff_id).is_equal(linie.eingriff_id)
	assert_str(String(eintraege[0].kommando_art)).is_equal("linie_kaufen")
	var offen: Array[KontrollAuftrag] = _a.kern.kontroll_verwaltung().offene_in_reihenfolge()
	assert_int(offen.size()).is_equal(1)
	assert_int(offen[0].eingriff_id).is_equal(linie.eingriff_id)
	var inv: Investitionen = _a.system(&"investitionen") as Investitionen
	assert_bool(inv.regionen(SPIELER).has(REGION)).is_true()
	# Fensterende: Grenze erreichen, eine Sekunde weiter, dann ist das Fenster fertig.
	var t_z: int = eintraege[0].t_z
	_a.uhr.vorwaerts(FENSTER_S)
	_a.kern.zeit_pruefen()
	_a.kern.auf_zielzeit_vorruecken()
	_a.abarbeiten()
	_a.uhr.vorwaerts(1)
	_a.kern.zeit_pruefen()
	_a.kern.auf_zielzeit_vorruecken()
	_a.abarbeiten()
	var eintrag: NachweisEintrag = _nachweis.eintrag_finden(linie.eingriff_id)
	assert_object(eintrag).is_not_null()
	assert_bool(eintrag.fertig).is_true()
	assert_int(_nachweis.eintraege().size()).is_equal(1)
	assert_object(_nachweis.eintrag_finden(Kennungen.KEIN_EINGRIFF)).is_null()
	var fenster: NachweisFenster = _nachweis.fenster_zu(t_z)
	assert_object(fenster).is_not_null()
	assert_object(fenster.rest).is_null()
