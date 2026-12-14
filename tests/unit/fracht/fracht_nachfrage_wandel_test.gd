## Prüft das Ereignis `nachfrage_wandel` (Fracht Story 011, GDD Regeln 6 und 14, AC-19, AC-20, AC-73).
## Welt `FN-Welt12`, Regeldaten `R0`.
extends GdUnitTestSuite

const HAMBURG: int = 1
const TAG_S: int = 86400


func _fracht(wellen_null: bool = true) -> Fracht:
	var f: Fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten(wellen_null))
	for h: int in FnWelt12.haefen():
		f.zustand().aufkommen_setzen(h, FnWelt12.aufkommen(h))
		f.zustand().anziehung_setzen(h, FnWelt12.basis(h))
	return f


func _wandel(f: Fracht, tag: int) -> void:
	var e: Ereignis = Ereignis.new()
	e.zeit = tag * TAG_S
	e.art = Fracht.EREIGNIS_NACHFRAGE_WANDEL
	f.ereignis_behandeln(e)


func _summe(f: Fracht) -> int:
	var s: int = 0
	for h: int in FnWelt12.haefen():
		s += f.zustand().aufkommen(h)
	return s


# AC-19: Hamburg 480, Maximum 960, 50 Promille, Tage 1 bis 20.
func test_ac19_wachstum_hamburg() -> void:
	var f: Fracht = _fracht()
	assert_int(RegeldatenR0.regeldaten(true).aufkommen_max(HAMBURG)).is_equal(960)
	assert_int(f.zustand().aufkommen(HAMBURG)).is_equal(480)
	var erwartet: Dictionary[int, int] = {1: 504, 2: 529, 3: 555, 4: 583, 5: 612, 10: 781, 14: 949,
			15: 960, 16: 960, 17: 960, 18: 960, 19: 960, 20: 960}
	for d: int in range(1, 21):
		_wandel(f, d)
		if erwartet.has(d):
			assert_int(f.zustand().aufkommen(HAMBURG)).is_equal(erwartet[d])


# AC-20: Summe aller aufkommen nach 14 und 15 Ereignissen; wachstum_pm 0 ändert nichts.
func test_ac20_summe_14_und_15() -> void:
	var f: Fracht = _fracht()
	for d: int in range(1, 15):
		_wandel(f, d)
	assert_int(_summe(f)).is_equal(8919)
	_wandel(f, 15)
	assert_int(_summe(f)).is_equal(9000)


func test_ac20_wachstum_null_laesst_aufkommen() -> void:
	var skalare: Dictionary[StringName, int] = RegeldatenR0.skalare()
	skalare[&"wachstum_pm"] = 0
	var r: FrachtRegeln = FrachtRegeln.pruefen(skalare, RegeldatenR0.paare(true),
			RegeldatenR0.startwerte(), FnWelt12.haefen()).regeldaten
	assert_object(r).is_not_null()
	var f: Fracht = Fracht.new(KernEinstellungen.new(), r)
	for h: int in FnWelt12.haefen():
		f.zustand().aufkommen_setzen(h, FnWelt12.aufkommen(h))
	_wandel(f, 1)
	_wandel(f, 2)
	for h: int in FnWelt12.haefen():
		assert_int(f.zustand().aufkommen(h)).is_equal(FnWelt12.aufkommen(h))


# AC-73: Tageszähler 0, Gesamtzähler bleibt, neue Ablieferung zählt ab 0.
func test_ac73_tageszaehler() -> void:
	var f: Fracht = _fracht()
	f.zustand().abgeliefert_buchen(1, 3, 150)
	f.zustand().abgeliefert_gesamt_setzen(1, 900)
	_wandel(f, 1)
	assert_int(f.zustand().abgeliefert_heute(1, 3)).is_equal(0)
	assert_int(f.zustand().abgeliefert_gesamt(1)).is_equal(900)
	f.zustand().abgeliefert_buchen(1, 3, 40)
	assert_int(f.zustand().abgeliefert_heute(1, 3)).is_equal(40)
	assert_int(f.zustand().abgeliefert_gesamt(1)).is_equal(940)


# Anziehung des neuen Tags kommt aus Tag und Phasen; das nächste Ereignis liegt auf 00:00 des Folgetags.
func test_anziehung_und_naechster_tag() -> void:
	var f: Fracht = _fracht(false)
	var phasen: Array[int] = [0, 0, 0, 0, 0, 0]
	f.phasen_setzen(phasen)
	_wandel(f, 14)
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var r: FrachtRegeln = RegeldatenR0.regeldaten()
	for h: int in FnWelt12.haefen():
		assert_int(f.zustand().anziehung(h)).is_equal(AnziehungRechnung.anziehung(r, phasen, h, 14, fehler))
	assert_int(f.naechster_wandel_s()).is_equal(15 * TAG_S)
	assert_int(f.geplante_ereignisse().size()).is_equal(1)
	assert_int(f.geplante_ereignisse()[0].zeit).is_equal(15 * TAG_S)


# Der Rechenweg zählt keinen Fehler in E.
func test_kein_fehler_in_e() -> void:
	var f: Fracht = _fracht()
	var port: FehlerPort = FehlerPort.new()
	f.fehler_port_setzen(port)
	_wandel(f, 1)
	assert_int(port.wert()).is_equal(0)
