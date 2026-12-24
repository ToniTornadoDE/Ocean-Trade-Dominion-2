## Im Vorlauf der Gründung handelt die KI nicht (KI Story 019, GDD AC-50 (b)). Echter Kern mit den Systemen des Hosts und
## den Regeldaten des Spiels.
extends GdUnitTestSuite

const VORLAUF_S: int = 9750
const BESITZER_KI: int = 2
const MAX_BILDER: int = 100_000


func _kommandos_der_ki(e: EchterKernAufbau) -> int:
	var zahl: int = 0
	for eintrag: LogEintrag in e.kern._log.lesen(0, e.kern._log.naechster_index()):
		if eintrag.besitzer == BESITZER_KI:
			zahl += 1
	return zahl


func test_bis_zum_ende_des_vorlaufs_steht_kein_kommando_der_ki_im_log() -> void:
	var e: EchterKernAufbau = EchterKernAufbau.bauen()
	# Wie `Host._ki_port_binden`: Ohne Port gäbe die KI nie ein Kommando.
	(e.system(&"ki") as KiReederei).kommando_port_quelle_setzen(e.kern.kommando_dienst)
	assert_bool(e.gruenden(VORLAUF_S)).is_true()
	var bilder: int = 0
	while e.kern.zustand() != KernZustand.LIVE and bilder < MAX_BILDER:
		e.kern.bild()
		bilder += 1
	assert_int(e.kern.spielzeit_s()).is_equal(EchterKernAufbau.UHR_START_S)
	assert_int(_kommandos_der_ki(e)).is_equal(0)

	# Gegenprobe: Ab der ersten vollen Stunde in Live handelt sie.
	e.live(2 * 3600, 600)
	assert_int(_kommandos_der_ki(e)).is_greater(0)
	assert_int(e.kern.fehler_wert()).is_equal(0)
