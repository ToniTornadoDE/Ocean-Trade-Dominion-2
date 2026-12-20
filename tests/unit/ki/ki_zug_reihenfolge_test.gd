## Prüft die Reihenfolge mehrerer KI in einer Sekunde (KI Story 004, AC-38, Ordnungsteil): Sekunde, Phase, Quelle.
## Der Kommando-Teil (höchstens ein Kommando je Zug) folgt mit der Leiter aus story-006. Ohne Kern, ohne Dateizugriff.
extends GdUnitTestSuite

const KiWeltKlasse := preload("res://tests/fixtures/ki-reederei/ki_welt.gd")

const PHASE_STICHTAG: int = 50
const PHASE_ZUG: int = 60
const PHASE_KOMMANDO: int = 255


func _huelle() -> KiReederei:
	var regionen: Dictionary = {}
	for h: int in range(1, KiWeltKlasse.HAEFEN + 1):
		regionen[h] = KiWeltKlasse.region_von(h)
	var a: Dictionary = {"ki_takt_s": "3600", "ki_reserve_tage": "2", "ki_hochsee_sm": "400",
		"ki_schwelle_teu": "120", "ki_last_pm": "1500", "ki_ruhe_s": "86400", "ki_heimathafen_ersatz": "1",
		"ki_heimathaefen": [{"besitzer": "2", "hafen": "5"}, {"besitzer": "3", "hafen": "7"},
			{"besitzer": "4", "hafen": "9"}]}
	var p: KiRegeldaten.Pruefung = KiRegeldaten.aus_abschnitt(a, KiWeltKlasse.DECKEL_TEU, KiWeltKlasse.KAPAZITAET_H,
			KiWeltKlasse.STAU_DAUER_S, regionen)
	assert_bool(p.ok()).is_true()
	var huelle: KiReederei = KiReederei.new([4, 2, 3] as Array[int], p.regeldaten)
	var systeme: Array[Fachsystem] = []
	huelle.startzustand_anlegen(Gruendung.new(), LesesichtRegister.new(Spielzeit.new(0), systeme))
	return huelle


func _schluessel(e: Ereignis, phase: int) -> EreignisSchluessel:
	return EreignisSchluessel.bilden(e.zeit, phase, e.quelle, e.nummer)


# AC-38: drei Züge in +3600, Quellen q(K2) < q(K3) < q(K4); die Schlüsselordnung ist 2, 3, 4.
func test_ac38_drei_zuege_laufen_in_der_reihenfolge_der_besitzer() -> void:
	var liste: Array[Ereignis] = _huelle().geplante_ereignisse()
	assert_int(liste.size()).is_equal(3)
	for e: Ereignis in liste:
		assert_int(e.zeit).is_equal(3600)
	assert_bool(liste[0].quelle < liste[1].quelle and liste[1].quelle < liste[2].quelle).is_true()
	assert_int(liste[0].quelle).is_equal(Kennungen.konto_quelle(2))
	assert_int(liste[2].quelle).is_equal(Kennungen.konto_quelle(4))
	assert_int(EreignisSchluessel.vergleichen(_schluessel(liste[0], PHASE_ZUG), _schluessel(liste[1], PHASE_ZUG))).is_less(0)
	assert_int(EreignisSchluessel.vergleichen(_schluessel(liste[1], PHASE_ZUG), _schluessel(liste[2], PHASE_ZUG))).is_less(0)


# AC-2 (Ordnung): in derselben Sekunde läuft `stichtag` (50) vor `ki_zug` (60), dieser vor einem Kommando (255).
func test_ac2_phase_60_liegt_zwischen_stichtag_und_kommando() -> void:
	var zug: Ereignis = _huelle().geplante_ereignisse()[0]
	var stichtag: EreignisSchluessel = EreignisSchluessel.bilden(zug.zeit, PHASE_STICHTAG, zug.quelle, 0)
	var kommando: EreignisSchluessel = EreignisSchluessel.bilden(zug.zeit, PHASE_KOMMANDO, zug.quelle, 0)
	assert_int(EreignisSchluessel.vergleichen(stichtag, _schluessel(zug, PHASE_ZUG))).is_less(0)
	assert_int(EreignisSchluessel.vergleichen(_schluessel(zug, PHASE_ZUG), kommando)).is_less(0)


func test_jeder_besitzer_plant_genau_einen_nachfolger() -> void:
	var huelle: KiReederei = _huelle()
	for e: Ereignis in huelle.geplante_ereignisse():
		huelle.ereignis_behandeln(e)
	var danach: Array[Ereignis] = huelle.geplante_ereignisse()
	assert_int(danach.size()).is_equal(3)
	for e: Ereignis in danach:
		assert_int(e.zeit).is_equal(7200)
