## Erster Zug der KI erst nach dem Vorlauf der Gründung (KI Story 019, GDD Regel 3, Formel `ki_erster_zug`, AC-50 (a) und
## AC-1; ADR-0005 §1, Nachtrag 2026-12-24). Ohne Kern und ohne Dateizugriff.
extends GdUnitTestSuite

const KiWeltKlasse := preload("res://tests/fixtures/ki-reederei/ki_welt.gd")

const TAKT_S: int = 3600


func _regeldaten() -> KiRegeldaten:
	var regionen: Dictionary = {}
	for h: int in range(1, KiWeltKlasse.HAEFEN + 1):
		regionen[h] = KiWeltKlasse.region_von(h)
	var a: Dictionary = {"ki_takt_s": str(TAKT_S), "ki_reserve_tage": "2", "ki_hochsee_sm": "400",
		"ki_schwelle_teu": "120", "ki_last_pm": "1500", "ki_ruhe_s": "86400", "ki_heimathafen_ersatz": "1",
		"ki_heimathaefen": [{"besitzer": "2", "hafen": "5"}]}
	var p: KiRegeldaten.Pruefung = KiRegeldaten.aus_abschnitt(a, KiWeltKlasse.DECKEL_TEU, KiWeltKlasse.KAPAZITAET_H,
			KiWeltKlasse.STAU_DAUER_S, regionen)
	assert_bool(p.ok()).is_true()
	return p.regeldaten


# Hülle, angelegt bei [param anlage_s] mit [param vorlauf_s] in der Gründung.
func _huelle(vorlauf_s: int, anlage_s: int) -> KiReederei:
	var huelle: KiReederei = KiReederei.new([2] as Array[int], _regeldaten())
	var g: Gruendung = Gruendung.new()
	g.vorlauf_s = vorlauf_s
	var systeme: Array[Fachsystem] = []
	huelle.startzustand_anlegen(g, LesesichtRegister.new(Spielzeit.new(anlage_s), systeme))
	return huelle


# AC-50 (a), dazu AC-1 mit Vorlauf 0 und die Grenzen um die volle Stunde.
func test_der_erste_zug_liegt_auf_der_ersten_vollen_stunde_nach_dem_vorlauf(vorlauf_s: int, erwartet_s: int,
		_test_parameters := [[0, 3600], [3599, 3600], [3600, 7200], [9750, 10_800], [10_799, 10_800],
		[10_800, 14_400]]) -> void:
	var t0: int = KiWeltKlasse.T_W
	var huelle: KiReederei = _huelle(vorlauf_s, t0)

	var plan: Array[Ereignis] = huelle.geplante_ereignisse()
	assert_int(plan.size()).is_equal(1)
	assert_int(plan[0].zeit - t0).is_equal(erwartet_s)

	# Der nächste Zug folgt im Takt.
	huelle.ereignis_behandeln(plan[0])
	assert_int(huelle.geplante_ereignisse()[0].zeit - t0).is_equal(erwartet_s + TAKT_S)


# Der Vorlauf zählt ab der Anlage, auch wenn sie nicht auf einer vollen Stunde liegt.
func test_anlage_neben_der_vollen_stunde() -> void:
	var t0: int = KiWeltKlasse.T_W
	assert_int(_huelle(9750, t0 + 1200).geplante_ereignisse()[0].zeit).is_equal(t0 + 14_400)
	assert_int(_huelle(0, t0 + 1200).geplante_ereignisse()[0].zeit).is_equal(t0 + 3600)
