## Story 050 Teil B: RechenPlaner (AC-B2), KontrollPlaner (AC-B3) und NachweisVorlauf (AC-B4) am echten [Kern].
## Belegt AC-29, AC-39, AC-81, AC-84 (Kontingente), AC-82 (Vorlauf im Nachholen) und die Rangfolge nach Regel 25.
extends GdUnitTestSuite

const ART: StringName = TestSystemKommandos.ART_B
const BETRAG: int = 77

## Nachweis-Spion: ein Auftrag je Eingriff, dazu einmal je Fenster der Verlauf ohne alle (ID 0).
class Spion extends TestNachweis:
	var _fenster: Dictionary = {}

	func kommando_angenommen(_kommando: Kommando, log_index: int, zeit: int, _wirkung: Wirkung, _sichten: LesesichtRegister) -> Array[KontrollAuftrag]:
		var liste: Array[KontrollAuftrag] = []
		var auftrag: KontrollAuftrag = KontrollAuftrag.new()
		auftrag.t_z = zeit
		auftrag.eingriff_id = log_index + 1
		liste.append(auftrag)
		if not _fenster.has(zeit):
			_fenster[zeit] = true
			var ohne: KontrollAuftrag = KontrollAuftrag.new()
			ohne.t_z = zeit
			ohne.eingriff_id = Kennungen.KEIN_EINGRIFF
			liste.append(ohne)
		return liste


## Zählende Prognose: hat Arbeit, verbraucht ihr Budget, merkt das Verwerfen.
class PrognoseDouble extends RechenPlaner.PrognoseRechner:
	var aufrufe: int = 0
	var verworfen: int = 0

	func hat_arbeit() -> bool:
		return true

	func rechnen(budget_us: int) -> int:
		aufrufe += 1
		return budget_us

	func verwerfen() -> void:
		verworfen += 1


var _sz: SzFabrik.SzAufbau
var _kern: Kern
var _spion: Spion


func before_test() -> void:
	_bauen({})


# Baut einen Kern mit den Klasse-B-Werten der Fixture; [param ueberschreiben] ersetzt einzelne Werte.
func _bauen(ueberschreiben: Dictionary) -> void:
	_sz = SzFabrik.sz_bauen()
	_kern = Kern.new(_sz.uhr, _sz.scheibe, _sz.speicher, _sz.regeln, null, KernEinstellungen.new())
	_spion = Spion.new()
	_kern.nachweis_anmelden(_spion)
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	var b: Dictionary = (daten["klasse_b"] as Dictionary).duplicate()
	b.merge(ueberschreiben, true)
	assert_bool(_kern.klasse_b_uebernehmen(b)).is_true()
	var a: Dictionary = daten["klasse_a"] as Dictionary
	_kern.kontroll_grenzen_setzen(Ganzzahl.lesen(a["zwischenstand_max"]).wert,
			Ganzzahl.lesen(a["kontroll_versuche_max"]).wert)
	var vorgaben: Dictionary = {&"wirtschaft": TestSystemKommandos.new(&"wirtschaft", BETRAG)}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		_kern.modul_registrieren(system)
	assert_bool(_kern.starten()).is_true()
	_kern.stand_uebernehmen(_sz.uhr.jetzt_s())
	_kern.zeit_pruefen()


func _eingriff() -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = ART
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	return k


func _senden(anzahl: int) -> void:
	for n: int in anzahl:
		assert_bool(_kern.zwischenstand_ablauf().senden(_eingriff(), _sz.uhr.jetzt_s()).angenommen).is_true()


func _ids() -> Array[int]:
	var ids: Array[int] = []
	for auftrag: KontrollAuftrag in _kern.kontroll_verwaltung().offene_in_reihenfolge():
		ids.append(auftrag.eingriff_id)
	return ids


# AC-B3: Die Fixture trägt beide Kontingente, der Kern übergibt sie an den Planer (AC-84 Kern-Teil).
func test_acb3_kern_liest_beide_kontingentwerte_aus_der_fixture() -> void:
	assert_object(_kern.kontroll_planer()).is_not_null()
	assert_bool(_kern.kontroll_planer().abgelehnt()).is_false()
	assert_int(_kern.kontroll_planer().eingriffe_nachweis_max).is_equal(SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)[&"eingriffe_nachweis_max"])
	assert_int(_kern.kontroll_planer().investitionen_nachweis_max).is_equal(SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)[&"investitionen_nachweis_max"])


# AC-B3 (AC-84): Verletzt das Paar INV-1, gelten die Vorgaben, der Planer protokolliert, der Kern startet.
func test_acb3_inv1_verletzt_vorgaben_gelten_protokoll() -> void:
	_bauen({"eingriffe_nachweis_max": "3", "investitionen_nachweis_max": "3"})
	assert_bool(_kern.kontroll_planer().abgelehnt()).is_true()
	assert_int(_kern.kontroll_planer().eingriffe_nachweis_max).is_equal(KontrollPlaner.VORGABE_EINGRIFFE)
	assert_int(_kern.kontroll_planer().protokoll().size()).is_equal(1)


# AC-B3 (AC-39): Der vierte Eingriff wirkt, bekommt aber weder Auftrag noch kontrolle_nicht_ermittelt.
func test_acb3_eingriff_ohne_platz_hat_keinen_auftrag_und_kein_nicht_ermittelt() -> void:
	_senden(4)
	var ids: Array[int] = _ids()
	assert_int(ids.size()).is_equal(4)
	assert_int(ids.count(Kennungen.KEIN_EINGRIFF)).is_equal(1)
	assert_int(ids[ids.size() - 1]).is_equal(Kennungen.KEIN_EINGRIFF)
	assert_array(_spion.nicht_ermittelt_aufrufe).is_empty()


# AC-B3 (AC-81): Ein einzelner Eingriff hat keinen Verlauf ohne alle; der zweite löst ihn aus.
func test_acb3_verlauf_ohne_alle_erst_ab_zwei_plaetzen() -> void:
	_senden(1)
	assert_array(_ids()).has_size(1)
	_senden(1)
	assert_array(_ids()).has_size(3)
	assert_bool(_ids().has(Kennungen.KEIN_EINGRIFF)).is_true()


# AC-B2: In Nachholen rechnet der Hauptverlauf über den Planer bis Live; bild() ohne Start ist wirkungslos.
func test_acb2_bild_rechnet_das_nachholen_ueber_den_planer() -> void:
	_sz.uhr.vorwaerts(3600)
	_kern.zeit_pruefen()
	assert_str(String(_kern.zustand())).is_equal(String(KernZustand.NACHHOLEN))
	var vorher: int = _kern.spielzeit_s()
	var n: int = 0
	while _kern.zustand() == KernZustand.NACHHOLEN and n < 1000:
		_kern.bild()
		n += 1
	assert_str(String(_kern.zustand())).is_equal(String(KernZustand.LIVE))
	assert_int(_kern.spielzeit_s()).is_greater(vorher)


# AC-B2: Rückfall nach Nachholen verwirft die Prognose; der Rechner bleibt gesetzt (Prognose Story 010).
func test_acb2_rueckfall_nach_nachholen_ruft_prognose_verwerfen() -> void:
	var prognose: PrognoseDouble = PrognoseDouble.new()
	_kern.rechen_planer().prognose_setzen(prognose)
	_kern.bild()
	assert_int(prognose.aufrufe).is_equal(1)
	_sz.uhr.vorwaerts(3600)
	_kern.zeit_pruefen()
	assert_str(String(_kern.zustand())).is_equal(String(KernZustand.NACHHOLEN))
	_kern.bild()
	assert_int(prognose.verworfen).is_equal(1)
	assert_object(_kern.rechen_planer().prognose()).is_same(prognose)


# AC-B2: Kontrolle rechnet bei sichtbarem Tab in Live; bei unsichtbarem Tab oder gedrosselt gibt es keinen Versuch.
func test_acb2_kontrolle_ruht_bei_unsichtbarem_tab_und_gedrosselt_ohne_versuch() -> void:
	_senden(1)
	var auftrag: KontrollAuftrag = _kern.kontroll_verwaltung().offene_in_reihenfolge()[0]
	auftrag.halt = HaltMarke.new()
	auftrag.halt.t_s = _kern.spielzeit_s()
	auftrag.halt.vor_log_index = -1
	_kern.rechen_planer().prognose_setzen(null)
	_sz.scheibe.gedrosselt_setzen(true)
	_kern.bild()
	assert_int(auftrag.versuche).is_equal(0)
	# Story 069 AC-3: Zurückstellen wegen Drosselung meldet kein kontrolle_gestartet.
	assert_array(_spion.gestartet_aufrufe).is_empty()
	_sz.scheibe.gedrosselt_setzen(false)
	_kern._tab_sichtbar = false
	_kern.bild()
	assert_int(auftrag.versuche).is_equal(0)
	assert_array(_spion.gestartet_aufrufe).is_empty()
	_kern._tab_sichtbar = true
	_kern.bild()
	assert_int(auftrag.versuche).is_equal(1)
	assert_array(_spion.gestartet_aufrufe).is_equal(
			[{"t_z": auftrag.t_z, "ohne_eingriff": auftrag.eingriff_id, "versuch": 1}])
	assert_int(_spion.reihenfolge.find(&"kontrolle_gestartet")).is_less(_spion.reihenfolge.find(&"kontrolle_am_halt"))
	assert_bool(_spion.halt_aufrufe.size() > 0).is_true()


# AC-B4 (AC-82): Der Kern legt den Vorlauf an, liest Kontingent und Anteil aus Klasse B und bindet ihn an den Planer.
func test_acb4_vorlauf_aus_klasse_b_am_echten_planer() -> void:
	var b: Dictionary = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)
	assert_object(_kern.nachweis_vorlauf()).is_not_null()
	assert_int(_kern.nachweis_vorlauf().kontingent_us).is_equal(b[&"nachweis_vorlauf_us"])
	assert_int(_kern.rechen_planer()._vorlauf_anteil).is_equal(b[&"vorlauf_anteil"])
	assert_int(_kern.rechen_planer().kontroll_anteil_min).is_equal(b[&"kontroll_anteil_min"])


# AC-B4: Im Nachholen rechnet der Vorlauf die fälligen Verläufe, und sein Kontingent wird je Öffnen erneuert.
func test_acb4_vorlauf_rechnet_im_nachholen_und_oeffnen_erneuert_das_kontingent() -> void:
	_senden(2)
	for auftrag: KontrollAuftrag in _kern.kontroll_verwaltung().offene_in_reihenfolge():
		auftrag.halt = HaltMarke.new()
		auftrag.halt.t_s = _kern.spielzeit_s()
		auftrag.halt.vor_log_index = -1
	_sz.uhr.vorwaerts(3600)
	_kern.zeit_pruefen()
	assert_str(String(_kern.zustand())).is_equal(String(KernZustand.NACHHOLEN))
	_kern.bild()
	assert_int(_kern.nachweis_vorlauf().fertige()).is_greater(0)
	_kern.nachweis_vorlauf()._verbraucht_us = 999
	_kern.sichtbarkeit_setzen(false)
	_kern.sichtbarkeit_setzen(true)
	assert_int(_kern.nachweis_vorlauf().verbraucht_us()).is_equal(0)


# AC-B4: Ungültige Planungswerte sind ein Startfehler; fehlende lassen den Vorlauf aus.
func test_acb4_ungueltige_planungswerte_sind_startfehler_fehlende_schalten_aus() -> void:
	var kern: Kern = Kern.new(_sz.uhr, _sz.scheibe, _sz.speicher, _sz.regeln, null, KernEinstellungen.new())
	var b: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary)["klasse_b"] as Dictionary
	var schlecht: Dictionary = b.duplicate()
	schlecht["vorlauf_anteil"] = "101"
	assert_bool(kern.klasse_b_uebernehmen(schlecht)).is_false()
	assert_str(kern.startfehler()).contains("vorlauf_anteil")
	var ohne: Dictionary = b.duplicate()
	for name: String in ["nachweis_vorlauf_us", "vorlauf_anteil", "kontroll_anteil_min"]:
		ohne.erase(name)
	var kern2: Kern = Kern.new(_sz.uhr, _sz.scheibe, _sz.speicher, _sz.regeln, null, KernEinstellungen.new())
	assert_bool(kern2.klasse_b_uebernehmen(ohne)).is_true()
