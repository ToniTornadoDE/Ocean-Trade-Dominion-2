## Zielhafen fahrender Schiffe in der Lesesicht des echten Kerns (Schiffe und Reisen AC-46, Lesesicht für die UI): Karte und
## Zeitzeile lesen ihn aus dem Snapshot. Ohne ihn liegt ein fahrender Rumpf auf der Karte still, und der Zeitzeile fehlt der
## Hafenname.
extends GdUnitTestSuite

const LINIE_1: int = 12_582_912
const SCHIFF_1: int = 12_582_913
const SCHIFF_KI: int = 20_971_521


func _gegruendet() -> EchterKernAufbau:
	var e: EchterKernAufbau = EchterKernAufbau.bauen()
	assert_bool(e.gruenden()).is_true()
	assert_array(e.startfehler).is_empty()
	return e


func _haefen(e: EchterKernAufbau, linie: int) -> PackedInt32Array:
	return PackedInt32Array((e.system(&"liniennetz") as Liniennetz).zustand().linie(linie).haefen)


func test_der_snapshot_nennt_den_zielhafen_fahrender_schiffe() -> void:
	var e: EchterKernAufbau = _gegruendet()
	var sicht: SchiffeLesesicht = e.kern.lesesicht_port().snapshot().sicht(&"schiffe") as SchiffeLesesicht
	if sicht == null:
		sicht = e.kern._lesesichten.sicht(&"schiffe") as SchiffeLesesicht
	for quelle: int in [SCHIFF_1, SCHIFF_KI]:
		var s: SchiffeLesesicht.SchiffSicht = sicht.schiff(quelle)
		assert_int(s.zustand).is_equal(SchiffeLesesicht.ZUSTAND_FAEHRT)
		assert_int(s.ziel_hafen).is_equal(_haefen(e, s.linie)[1])


func test_die_sicht_im_fork_nennt_denselben_zielhafen() -> void:
	var e: EchterKernAufbau = _gegruendet()
	var fork: KernFork = e.kern.fork(&"prognose", 1)
	var s: SchiffeLesesicht.SchiffSicht = (fork.register.sicht(&"schiffe") as SchiffeLesesicht).schiff(SCHIFF_1)
	assert_int(s.ziel_hafen).is_equal(_haefen(e, LINIE_1)[1])


## Die Sicht des Liniennetzes liest die Schiffe; der gegenseitige Bezug darf ihre Zahl je Linie nicht verfälschen.
func test_die_liniennetz_sicht_zaehlt_ihre_schiffe_weiter() -> void:
	var e: EchterKernAufbau = _gegruendet()
	var netz: LiniennetzLesesicht = e.kern._lesesichten.sicht(&"liniennetz") as LiniennetzLesesicht
	var haus: Liniennetz = e.system(&"liniennetz") as Liniennetz
	var zahl: Dictionary[int, int] = {}
	for l: Linie in haus.zustand().linien():
		zahl[l.quelle] = 1
	var erwartet: LiniennetzLesesicht = LiniennetzLesesicht.aufbauen(haus.zustand(), haus._regeldaten, haus._umlauf_quelle,
			zahl, e.kern.spielzeit_s())
	assert_int(netz.linie(LINIE_1).lage).is_equal(erwartet.linie(LINIE_1).lage)
	assert_int(netz.linie(LINIE_1).lage_grund).is_equal(erwartet.linie(LINIE_1).lage_grund)
	assert_int((e.kern._lesesichten.sicht(&"schiffe") as SchiffeLesesicht).schiffe_zugeteilt(LINIE_1)).is_equal(1)
