## Prüft die Welt-Ladung je Hafen und Ziel in der Lesesicht `FrachtLesesicht` (Fracht Story 032; GDD Fracht Regel 14,
## TR-fracht-009; Bedarf der KI-Reederei: `welt_wartend(a, b)` und `offen(z)`, TR-ki-008).
extends GdUnitTestSuite

const T0: int = 1794096000

var _fracht: Fracht


func before_test() -> void:
	_fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
	_fracht.fehler_port_setzen(FehlerPort.new())


# Aufbau wie AC-41 (Story 022): Hafen 2 mit Welt-Ladung nach 3, 1, 5 und einer Ladung von Besitzer 2 nach 3.
func _aufbau() -> void:
	var z: FrachtZustand = _fracht.zustand()
	z.ladung_anlegen(2, 3, 40, 0, 2, T0 - 100)
	z.ladung_anlegen(2, 1, 20, 0, 2, T0 - 100)
	z.ladung_anlegen(2, 5, 30, 0, 2, T0 - 100)
	z.ladung_anlegen(2, 3, 50, 2, 2, T0 - 100)


func _abschnitt() -> Array:
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	_fracht.abschnitt_schreiben(schreiber)
	return schreiber.werte()


# AC-1: nur Besitzer 0, je Ziel; Paarabfrage; Summe gleich wartend_welt.
func test_ac1_welt_je_ziel_ohne_fremde_besitzer() -> void:
	_aufbau()
	var sicht: FrachtLesesicht = _fracht.lesesicht_aufbauen(T0)
	assert_dict(sicht.wartend_welt_je_ziel(2)).is_equal({3: 40, 1: 20, 5: 30})
	assert_int(sicht.wartend_welt_nach(2, 3)).is_equal(40)
	assert_int(sicht.wartend_welt_nach(2, 4)).is_equal(0)
	assert_int(sicht.wartend_welt_nach(9, 3)).is_equal(0)
	assert_dict(sicht.wartend_welt_je_ziel(9)).is_empty()
	var summe: int = 0
	for teu: int in sicht.wartend_welt_je_ziel(2).values():
		summe += teu
	assert_int(summe).is_equal(sicht.wartend_welt(2))


# AC-2: Welt-Ladung, die an Hafen 2 zum Umladen wartet (Herkunft 1), zählt unter ihrem Endziel 5.
func test_ac2_umladung_zaehlt_unter_dem_endziel() -> void:
	_aufbau()
	_fracht.zustand().ladung_anlegen(1, 5, 12, 0, 2, T0 - 50)
	var sicht: FrachtLesesicht = _fracht.lesesicht_aufbauen(T0)
	assert_int(sicht.wartend_welt_nach(2, 5)).is_equal(42)
	assert_int(sicht.wartend_je_ziel(2)[5]).is_equal(42)


# AC-2, Gegenprobe: fahrende Welt-Ladung (Hafen 0) zählt nicht als wartend.
func test_fahrende_welt_ladung_zaehlt_nicht() -> void:
	_aufbau()
	_fracht.zustand().ladung_anlegen(2, 3, 99, 0, 0, T0)
	var sicht: FrachtLesesicht = _fracht.lesesicht_aufbauen(T0)
	assert_int(sicht.wartend_welt_nach(2, 3)).is_equal(40)


# AC-3: Schreibversuch in die Rückgabe ändert Sicht, Abschnitt und Zustand nicht; zwei Lesungen sind gleich.
func test_ac3_rueckgabe_ist_kopie_und_lesungen_gleich() -> void:
	_aufbau()
	var vorher: Array = _abschnitt()
	var sicht: FrachtLesesicht = _fracht.lesesicht_aufbauen(T0)
	var je_ziel: Dictionary[int, int] = sicht.wartend_welt_je_ziel(2)
	je_ziel[3] = 1
	je_ziel[77] = 5
	assert_dict(sicht.wartend_welt_je_ziel(2)).is_equal({3: 40, 1: 20, 5: 30})
	assert_bool(_abschnitt() == vorher).is_true()
	var zweite: FrachtLesesicht = _fracht.lesesicht_aufbauen(T0)
	assert_dict(zweite.wartend_welt_je_ziel(2)).is_equal(sicht.wartend_welt_je_ziel(2))
