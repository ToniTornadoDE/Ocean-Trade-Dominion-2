## Prüft NachfrageFaktor (Fracht Story 010, GDD Regel 6, AC-21 bis AC-24; TR-fracht-008).
## Welt `FN-Welt12`, Regeldaten `R0`, alle Wellen bei 0; Hamburg `aufkommen` 480, `anziehung` 100.
extends GdUnitTestSuite

const HAMBURG: int = 1
const T: int = 10000


# Lesesichten mit einstellbarer Laufzeit.
class Uhr:
	extends LesesichtRegister
	var jetzt: int = 0

	func laufzeit_s() -> int:
		return jetzt


func _zustand() -> FrachtZustand:
	var z: FrachtZustand = FrachtZustand.new()
	z.aufkommen_setzen(HAMBURG, 480)
	z.anziehung_setzen(HAMBURG, 100)
	for h: int in FnWelt12.haefen():
		if h != HAMBURG:
			z.aufkommen_setzen(h, FnWelt12.aufkommen(h))
			z.anziehung_setzen(h, FnWelt12.basis(h))
	return z


func _fracht() -> Fracht:
	var f: Fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten(true))
	f.zustand().aufkommen_setzen(HAMBURG, 480)
	f.zustand().anziehung_setzen(HAMBURG, 100)
	return f


# P des Abschnitts `fracht`.
func _p(f: Fracht) -> Array:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	f.abschnitt_schreiben(s)
	return s.werte().duplicate(true)


func _eff(z: FrachtZustand, jetzt: int) -> Array[int]:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var r: Array[int] = [NachfrageFaktor.faktor(z, HAMBURG, jetzt),
			NachfrageFaktor.auf_eff(z, HAMBURG, jetzt, fehler),
			NachfrageFaktor.anz_eff(z, HAMBURG, jetzt, fehler)]
	assert_int(fehler.wert).is_equal(0)
	return r


# AC-21: Tabelle bis T + 3599, danach f = 1000 ohne Ereignis.
func test_ac21_tabelle_und_ende() -> void:
	var tabelle: Array = [[1500, 1500, 720, 150], [100, 250, 120, 25], [5000, 3000, 1440, 300]]
	for zeile: Array in tabelle:
		var z: FrachtZustand = _zustand()
		assert_bool(NachfrageFaktor.setzen(z, HAMBURG, zeile[0], 3600, T)).is_true()
		var erwartet: Array[int] = [zeile[1], zeile[2], zeile[3]]
		assert_array(_eff(z, T)).is_equal(erwartet)
		assert_array(_eff(z, T + 3599)).is_equal(erwartet)
		assert_array(_eff(z, T + 3600)).is_equal([1000, 480, 100] as Array[int])
		assert_array(_eff(z, T + 999999)).is_equal([1000, 480, 100] as Array[int])


# AC-21 über die API von Fracht, Zeit aus den Lesesichten.
func test_ac21_ueber_api() -> void:
	var f: Fracht = _fracht()
	var uhr: Uhr = Uhr.new()
	uhr.jetzt = T
	f.lesesichten_setzen(uhr)
	assert_bool(f.api().nachfrage_faktor(HAMBURG, 1500, 3600)).is_true()
	assert_int(NachfrageFaktor.faktor(f.zustand(), HAMBURG, T + 3599)).is_equal(1500)
	assert_int(NachfrageFaktor.faktor(f.zustand(), HAMBURG, T + 3600)).is_equal(1000)


# AC-22: jede Ablehnung lässt P gleich.
func test_ac22_ablehnung_laesst_p() -> void:
	var f: Fracht = _fracht()
	var port: FehlerPort = FehlerPort.new()
	f.fehler_port_setzen(port)
	var vorher: Array = _p(f)
	assert_bool(f.api().nachfrage_faktor(HAMBURG, 1500, 0)).is_false()
	assert_bool(f.api().nachfrage_faktor(HAMBURG, 1500, -5)).is_false()
	assert_bool(f.api().nachfrage_faktor(99, 1500, 3600)).is_false()
	assert_array(_p(f)).is_equal(vorher)
	assert_int(port.wert()).is_equal(0)


# AC-23: ein neuer Faktor ersetzt den alten, der alte wirkt nie wieder.
func test_ac23_neuer_faktor_ersetzt() -> void:
	var z: FrachtZustand = _zustand()
	NachfrageFaktor.setzen(z, HAMBURG, 1500, 3600, T)
	NachfrageFaktor.setzen(z, HAMBURG, 500, 7200, T + 100)
	assert_int(NachfrageFaktor.faktor(z, HAMBURG, T + 100)).is_equal(500)
	assert_int(NachfrageFaktor.faktor(z, HAMBURG, T + 3700)).is_equal(500)
	assert_int(NachfrageFaktor.faktor(z, HAMBURG, T + 7299)).is_equal(500)
	assert_int(NachfrageFaktor.faktor(z, HAMBURG, T + 7300)).is_equal(1000)
	assert_int(z.faktor_haefen().size()).is_equal(1)


# AC-24: das geplante Ereignis bleibt; die nächste Ziehung nutzt T = 4200 (auf_eff 720).
func test_ac24_naechster_abstand_mit_neuem_faktor() -> void:
	var z: FrachtZustand = _zustand()
	var r: FrachtRegeln = RegeldatenR0.regeldaten(true)
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(AbstandRechnung.t_mittel(NachfrageFaktor.auf_eff(z, HAMBURG, T, fehler), r, fehler)).is_equal(6300)
	NachfrageFaktor.setzen(z, HAMBURG, 1500, 3600, T + 1000)
	# Setzen berührt kein Ereignis und keine Ladung; erst die Ziehung bei T + 5000 sieht den Faktor.
	assert_int(z.ladungen_anzahl()).is_equal(0)
	var auf: int = NachfrageFaktor.auf_eff(z, HAMBURG, T + 1000, fehler)
	assert_int(auf).is_equal(720)
	assert_int(AbstandRechnung.t_mittel(auf, r, fehler)).is_equal(4200)
	assert_int(fehler.wert).is_equal(0)


# Klemmen an den Grenzen.
func test_klemmen_grenzen() -> void:
	var z: FrachtZustand = _zustand()
	NachfrageFaktor.setzen(z, HAMBURG, 249, 10, T)
	assert_int(z.faktor_pm(HAMBURG)).is_equal(250)
	NachfrageFaktor.setzen(z, HAMBURG, 3001, 10, T)
	assert_int(z.faktor_pm(HAMBURG)).is_equal(3000)
	NachfrageFaktor.setzen(z, HAMBURG, 250, 10, T)
	assert_int(z.faktor_pm(HAMBURG)).is_equal(250)
