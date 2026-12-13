## Prüft die sättigende Geldrechnung (Wirtschaft Story 002, TR-wirtschaft-002).
extends GdUnitTestSuite

const MAX: int = 9223372036854775807


# AC-1: Überlauf nach oben sättigt und zählt 1
func test_addieren_ueber_obergrenze_saettigt_und_zaehlt() -> void:
	var senke: FehlerPort = FehlerPort.new()
	assert_int(GeldRechnung.geld_addieren(MAX - 100, 1000, senke)).is_equal(MAX)
	assert_int(senke.wert()).is_equal(1)
	assert_str(String(senke.erste_art())).is_equal("geld_saettigung")


# AC-2: Überlauf nach unten sättigt auf -(2^63-1) und zählt 1
func test_addieren_unter_untergrenze_saettigt_und_zaehlt() -> void:
	var senke: FehlerPort = FehlerPort.new()
	assert_int(GeldRechnung.geld_addieren(-MAX + 100, -1000, senke)).is_equal(-MAX)
	assert_int(senke.wert()).is_equal(1)
	assert_str(String(senke.erste_art())).is_equal("geld_saettigung")


# AC-3: Grenze selbst ist gültig, kein Fehler
func test_addieren_genau_auf_grenze_ist_gueltig() -> void:
	var senke: FehlerPort = FehlerPort.new()
	assert_int(GeldRechnung.geld_addieren(MAX - 100, 100, senke)).is_equal(MAX)
	assert_int(senke.wert()).is_equal(0)
	assert_int(GeldRechnung.geld_addieren(-MAX + 100, -100, senke)).is_equal(-MAX)
	assert_int(senke.wert()).is_equal(0)


# AC-4: Wert, der in GDScript umliefe, wird nicht negativ
func test_max_plus_eins_wird_nicht_negativ() -> void:
	var senke: FehlerPort = FehlerPort.new()
	var ergebnis: int = GeldRechnung.geld_addieren(MAX, 1, senke)
	assert_int(ergebnis).is_equal(MAX)
	assert_bool(ergebnis < 0).is_false()
	assert_int(senke.wert()).is_equal(1)


func test_gewoehnliche_summe_ohne_fehler() -> void:
	var senke: FehlerPort = FehlerPort.new()
	assert_int(GeldRechnung.geld_addieren(-5, 3, senke)).is_equal(-2)
	assert_int(GeldRechnung.geld_addieren(MAX, -MAX, senke)).is_equal(0)
	assert_int(senke.wert()).is_equal(0)


func test_subtrahieren_ist_addition_des_gegenwerts() -> void:
	var senke: FehlerPort = FehlerPort.new()
	assert_int(GeldRechnung.geld_subtrahieren(10, 4, senke)).is_equal(6)
	assert_int(GeldRechnung.geld_subtrahieren(-MAX + 100, 1000, senke)).is_equal(-MAX)
	assert_int(senke.wert()).is_equal(1)
	assert_int(GeldRechnung.geld_subtrahieren(MAX - 100, -1000, senke)).is_equal(MAX)
	assert_int(senke.wert()).is_equal(2)


func test_senke_saettigt_selbst_nicht_negativ() -> void:
	var zaehler: Fehlerzaehler = Fehlerzaehler.new()
	zaehler.wert = MAX
	var senke: FehlerPort = FehlerPort.new(zaehler)
	GeldRechnung.geld_addieren(MAX, 1, senke)
	assert_int(senke.wert()).is_equal(MAX)


# Grenzwert gültig: keine Meldung, kein erster Fehler
func test_grenzwert_meldet_nicht() -> void:
	var senke: FehlerPort = FehlerPort.new()
	GeldRechnung.geld_addieren(MAX - 100, 100, senke)
	assert_bool(senke.hat_ersten_fehler()).is_false()
