## Misst das Startbudget der Regeldaten-Prüfung, Stufen 1 bis 6, soweit der Lader sie hat
## (Weltdaten Story 011, GDD AC-28, ADR-0004 Abschnitt 8). Summe über 100 Läufe geteilt durch 100.
## Der Wanduhr-Aufruf liegt hier im Test, nicht im Lader. Headless-Richtwert: das Budget gilt für
## das iPhone, das nicht gemessen wird. Beleg: production/qa/evidence/weltdaten-startbudget.md.
extends GdUnitTestSuite

const _LAEUFE: int = 100
## Schwelle MVP-Umfang in ms (vorläufig, ADR-0004 Abschnitt 8).
const _SCHWELLE_MVP_MS: float = 100.0
## Schwelle bei 25 Häfen und 300 Distanzen in ms (vorläufig).
const _SCHWELLE_GROSS_MS: float = 250.0


func _mittelwert_ms(roh: String) -> float:
	var lader: RegeldatenLader = RegeldatenLader.new()
	var start: int = Time.get_ticks_usec()
	for i: int in _LAEUFE:
		lader.laden(roh, "", "", "")
	var summe_us: int = Time.get_ticks_usec() - start
	return float(summe_us) / 1000.0 / float(_LAEUFE)


func _gueltig(roh: String) -> bool:
	return RegeldatenLader.new().laden(roh, "", "", "").ist_gueltig()


func test_fabrik_katalog_ist_gueltig() -> void:
	var mvp: String = WeltKatalogFabrik.regeldaten_roh(6, 12, 2)
	var gross: String = WeltKatalogFabrik.regeldaten_roh(8, 25, 2)
	assert_bool(_gueltig(mvp)).is_true()
	assert_bool(_gueltig(gross)).is_true()
	assert_int((WeltKatalogFabrik.welt(6, 12, 2)["distanzen"] as Array).size()).is_equal(66)
	assert_int((WeltKatalogFabrik.welt(8, 25, 2)["distanzen"] as Array).size()).is_equal(300)


# AC 1: MVP-Umfang (6 Regionen, 12 Häfen, 66 Distanzen, 2 Klassen), Mittelwert <= 100 ms.
func test_startbudget_mvp() -> void:
	var ms: float = _mittelwert_ms(WeltKatalogFabrik.regeldaten_roh(6, 12, 2))
	print("STARTBUDGET mvp_ms=%.3f" % ms)
	assert_float(ms).override_failure_message("MVP %.3f ms > %.0f ms" % [ms, _SCHWELLE_MVP_MS]).is_less_equal(_SCHWELLE_MVP_MS)


# AC 2: 25 Häfen, 300 Distanzen, Mittelwert <= 250 ms.
func test_startbudget_25_haefen() -> void:
	var ms: float = _mittelwert_ms(WeltKatalogFabrik.regeldaten_roh(8, 25, 2))
	print("STARTBUDGET gross_ms=%.3f" % ms)
	assert_float(ms).override_failure_message("25 Häfen %.3f ms > %.0f ms" % [ms, _SCHWELLE_GROSS_MS]).is_less_equal(_SCHWELLE_GROSS_MS)
