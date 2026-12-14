## Prüft AnziehungRechnung (Fracht Story 009, GDD Regel 6, AC-15, AC-16, AC-17; TR-fracht-003, TR-fracht-004).
## Welt `FN-Welt12`, Regeldaten `R0`, Zufall über `ZW-Stub`.
extends GdUnitTestSuite

const HAMBURG: int = 1
const PERTH: int = 12
const SCHANGHAI: int = 10
const SYDNEY: int = 11
const ART_NACHFRAGE_PHASE: int = 4


# AC-15: amp 25, P 28, Phase 0; Schanghai 140, Sydney 70.
func test_ac15_tabelle() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var zeilen: Array = [[0, -25], [1, -21], [7, 0], [13, 21], [14, 25], [21, 0], [28, -25]]
	for z: Array in zeilen:
		var w: int = AnziehungRechnung.welle(25, 28, 0, z[0], fehler)
		assert_int(w).is_equal(z[1])
		assert_int(140 + w).is_equal(140 + z[1])
		assert_int(70 - w).is_equal(70 - z[1])
	assert_int(fehler.wert).is_equal(0)


func _regeln_p28() -> FrachtRegeln:
	var paare: Array[FrachtRegeln.Paar] = RegeldatenR0.paare()
	paare[5] = FrachtRegeln.Paar.neu(SCHANGHAI, SYDNEY, 25, 28)
	return FrachtRegeln.pruefen(RegeldatenR0.skalare(), paare, RegeldatenR0.startwerte(),
			FnWelt12.haefen()).regeldaten


func test_ac15_anziehung_je_hafen() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var r: FrachtRegeln = _regeln_p28()
	assert_object(r).is_not_null()
	var phasen: Array[int] = [0, 0, 0, 0, 0, 0]
	var zeilen: Array = [[0, 115, 95], [1, 119, 91], [7, 140, 70], [13, 161, 49], [14, 165, 45],
			[21, 140, 70], [28, 115, 95]]
	for z: Array in zeilen:
		assert_int(AnziehungRechnung.anziehung(r, phasen, SCHANGHAI, z[0], fehler)).is_equal(z[1])
		assert_int(AnziehungRechnung.anziehung(r, phasen, SYDNEY, z[0], fehler)).is_equal(z[2])
	assert_int(fehler.wert).is_equal(0)


# AC-16: Hamburg-Perth amp 15, P 26, Phase aus dem ZW-Stub.
func test_ac16_phase_und_tabelle() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var stub: ZwStub = ZwStub.new()
	stub.setzen(HAMBURG, ART_NACHFRAGE_PHASE, AnziehungRechnung.PHASE_INDEX, 2555591991)
	var ph: int = AnziehungRechnung.phase(stub.zufall_wert(HAMBURG, ART_NACHFRAGE_PHASE, 0), 26, fehler)
	assert_int(ph).is_equal(15)
	var r: FrachtRegeln = RegeldatenR0.regeldaten()
	var phasen: Array[int] = [0, ph, 0, 0, 0, 0]
	var zeilen: Array = [[0, 10, 110, 30], [1, 8, 108, 32], [11, -15, 85, 55], [24, 15, 115, 25],
			[26, 10, 110, 30]]
	for z: Array in zeilen:
		assert_int(AnziehungRechnung.welle(15, 26, ph, z[0], fehler)).is_equal(z[1])
		assert_int(AnziehungRechnung.anziehung(r, phasen, HAMBURG, z[0], fehler)).is_equal(z[2])
		assert_int(AnziehungRechnung.anziehung(r, phasen, PERTH, z[0], fehler)).is_equal(z[3])
	assert_int(fehler.wert).is_equal(0)


func _phasen_stub(r: FrachtRegeln, fehler: Fehlerzaehler) -> Array[int]:
	var stub: ZwStub = ZwStub.new()
	var phasen: Array[int] = []
	for p: FrachtRegeln.Paar in r.paare():
		phasen.append(AnziehungRechnung.phase(
				stub.zufall_wert(p.a, ART_NACHFRAGE_PHASE, 0), p.periode, fehler))
	return phasen


# AC-17: Summe 1000, Boden 25, Wert hängt nur vom Tag ab.
func test_ac17_summe_boden_und_ohne_drift() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var r: FrachtRegeln = RegeldatenR0.regeldaten()
	var phasen: Array[int] = _phasen_stub(r, fehler)
	var direkt: Dictionary[int, int] = AnziehungRechnung.anziehung_aller(r, phasen, 400, fehler)
	var letzter: Dictionary[int, int] = {}
	for d: int in range(0, 401):
		var alle: Dictionary[int, int] = AnziehungRechnung.anziehung_aller(r, phasen, d, fehler)
		assert_int(alle.size()).is_equal(12)
		var summe: int = 0
		for h: int in alle:
			summe += alle[h]
			assert_bool(alle[h] >= 25).is_true()
		assert_int(summe).is_equal(1000)
		letzter = alle
	assert_dict(letzter).is_equal(direkt)
	assert_int(fehler.wert).is_equal(0)


func test_spieltag_und_negative_phase_mod() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(AnziehungRechnung.spieltag_aus(86399, fehler)).is_equal(0)
	assert_int(AnziehungRechnung.spieltag_aus(86400, fehler)).is_equal(1)
	# Wert hängt nur von (tag + phase) mod P ab.
	assert_int(AnziehungRechnung.welle(25, 28, 0, 1 + 28, fehler)).is_equal(-21)
	assert_int(AnziehungRechnung.welle(25, 28, 27, 2, fehler)).is_equal(-21)
	assert_int(AnziehungRechnung.welle(25, 0, 0, 1, fehler)).is_equal(0)
	assert_int(fehler.wert).is_equal(1)


# Periode unter 1: Fehlaufruf, E steigt um 1, Welle 0, kein Zustand geändert
func test_welle_mit_periode_null_zaehlt_fehler() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(AnziehungRechnung.welle(15, 0, 3, 7, fehler)).is_equal(0)
	assert_int(fehler.wert).is_equal(1)
