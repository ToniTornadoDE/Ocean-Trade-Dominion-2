## Prüft das Testgerüst von Fracht und Nachfrage (Fracht Story 005; TR-fracht-003, TR-fracht-006):
## Fixtures `FN-Welt12`, `R0`, `WP`, `WG`, `ZW-Stub`, `SR-Double`, `WA-Double`.
extends GdUnitTestSuite

const T: int = 1794096000


## Aufzeichnende Fracht-Schnittstelle für das Prüfen von [SrDouble].
class SchnittstellenSpion extends FrachtApi:
	var aufrufe: Array[String] = []

	func ladung_holen(hafen: int, linie: int, richtung: Linie.Richtung, frei: int) -> Array[Posten]:
		aufrufe.append("holen %d %d %d %d" % [hafen, linie, richtung, frei])
		return [Posten.neu(5, 30, 3)]

	func ladung_abgeben(hafen: int, posten: Array[Posten]) -> void:
		aufrufe.append("abgeben %d %d" % [hafen, posten.size()])

	func ladung_zurueck(hafen: int, posten: Array[Posten]) -> void:
		aufrufe.append("zurueck %d %d" % [hafen, posten.size()])

	func linie_bedient(linie: int, bedient: bool) -> void:
		aufrufe.append("bedient %d %s" % [linie, bedient])

	func linie_angelegt(_linie: int) -> void:
		return

	func linie_aufgeloest(_linie: int) -> void:
		return

	func nachfrage_faktor(_hafen: int, _faktor_pm: int, _dauer_s: int) -> bool:
		return false


# AC-1: zwölf Häfen mit Kennungen 1 bis 12, Regionen, aufkommen und basis der Tabelle.
func test_ac1_welt12_hat_zwoelf_haefen_mit_startwerten() -> void:
	var h: Array[int] = FnWelt12.haefen()
	assert_int(h.size()).is_equal(12)
	assert_int(h[0]).is_equal(1)
	assert_int(h[11]).is_equal(12)
	assert_str(FnWelt12.name_von(1)).is_equal("Hamburg")
	assert_str(FnWelt12.name_von(12)).is_equal("Perth")
	assert_int(FnWelt12.region(3)).is_equal(2)
	assert_int(FnWelt12.region(12)).is_equal(6)
	assert_int(FnWelt12.aufkommen(10)).is_equal(700)
	assert_int(FnWelt12.basis(7)).is_equal(40)
	var summe_a: int = 0
	var summe_b: int = 0
	for k: int in h:
		summe_a += FnWelt12.aufkommen(k)
		summe_b += FnWelt12.basis(k)
	assert_int(summe_a).is_equal(4500)
	assert_int(summe_b).is_equal(1000)
	assert_int(FnWelt12.distanz(2, 1)).is_equal(65)
	assert_int(FnWelt12.distanz(1, 9)).is_equal(0)


# AC-1: R0 besteht die Prüfung von FrachtRegeln; "alle Wellen bei 0" setzt jedes amp auf 0.
func test_ac1_r0_besteht_die_pruefung_und_hat_sechs_paare() -> void:
	var r: FrachtRegeln = RegeldatenR0.regeldaten()
	assert_object(r).is_not_null()
	assert_int(r.paare().size()).is_equal(6)
	assert_int(r.wert(&"menge_max")).is_equal(60)
	assert_int(r.wert(&"deckel_teu")).is_equal(600)
	assert_int(r.aufkommen_max(2)).is_equal(1240)
	var null_wellen: FrachtRegeln = RegeldatenR0.regeldaten(true)
	assert_object(null_wellen).is_not_null()
	for p: FrachtRegeln.Paar in null_wellen.paare():
		assert_int(p.amp).is_equal(0)
	assert_int(RegeldatenR0.regeldaten().paare()[1].amp).is_equal(15)


# AC-1: WP legt die Linien in Anlegereihenfolge L, Q, M, N an; Distanzen W1 sind lesbar.
func test_ac1_wp_linien_in_anlegereihenfolge() -> void:
	var namen: Array[StringName] = []
	for d: NetzWp.LinienDef in NetzWp.linien():
		namen.append(d.name)
	assert_array(namen).is_equal([&"L", &"Q", &"M", &"N"])
	assert_array(NetzWp.linie(&"Q").haefen).is_equal([1, 3, 6, 5])
	assert_int(NetzWp.linie(&"N").besitzer).is_equal(2)
	assert_object(NetzWp.linie(&"X")).is_null()
	assert_int(NetzWp.DISTANZEN.size()).is_equal(15)
	assert_int(NetzWp.distanz(3, 1)).is_equal(300)
	assert_int(NetzWp.distanz(6, 5)).is_equal(120)
	var leser: WeltLeser = WeltLeser.aus_abschnitt(NetzWp.welt_abschnitt())
	assert_int(leser.haefen().size()).is_equal(6)
	assert_int(leser.distanz(2, 6)).is_equal(60)


# AC-1: WG hat vier Häfen mit Distanz 100 und die Linien A, B, C (B und C auf Wunsch vertauscht).
func test_ac1_wg_gleichstand_netz() -> void:
	var d: Array[Vector3i] = NetzWg.distanzen()
	assert_int(d.size()).is_equal(6)
	for v: Vector3i in d:
		assert_int(v.z).is_equal(100)
	var namen: Array[StringName] = []
	for l: NetzWp.LinienDef in NetzWg.linien():
		namen.append(l.name)
	assert_array(namen).is_equal([&"A", &"B", &"C"])
	var vertauscht: Array[StringName] = []
	for l: NetzWp.LinienDef in NetzWg.linien(true):
		vertauscht.append(l.name)
	assert_array(vertauscht).is_equal([&"A", &"C", &"B"])
	assert_array(NetzWg.linien()[0].haefen).is_equal([2, 1, 3])
	var leser: WeltLeser = WeltLeser.aus_abschnitt(NetzWg.welt_abschnitt())
	assert_int(leser.haefen().size()).is_equal(4)
	assert_int(leser.distanz(1, 4)).is_equal(100)


# AC-2: Rückfallwert nach Formel, Tabelle geht vor, Aufrufe werden protokolliert.
func test_ac2_stub_rueckfall_tabelle_und_protokoll() -> void:
	var s: ZwStub = ZwStub.new()
	var erwartet: int = (3 * 2654435761 + 1 * 40503 + 2 * 97) & 0xFFFFFFFF
	assert_int(s.zufall_wert(1, 2, 3)).is_equal(erwartet)
	assert_int(ZwStub.rueckfall(1, 2, 3)).is_equal(erwartet)
	assert_int(ZwStub.rueckfall(0, 0, 0)).is_equal(0)
	s.setzen(1, 2, 3, 2555591991)
	assert_int(s.zufall_wert(1, 2, 3)).is_equal(2555591991)
	assert_int(s.zufall_wert(1, 2, 4)).is_equal(ZwStub.rueckfall(1, 2, 4))
	assert_array(s.protokoll).is_equal([Vector3i(1, 2, 3), Vector3i(1, 2, 3), Vector3i(1, 2, 4)])
	assert_array(s.indizes(1, 2)).is_equal([3, 3, 4])
	assert_int(ZwStub.rueckfall(1, 2, 100000)).is_between(0, 0xFFFFFFFF)


# AC-2 Selbsttest: gleiche Werte bei vertauschter Aufrufreihenfolge.
func test_ac2_stub_ist_reihenfolgeunabhaengig() -> void:
	var a: ZwStub = ZwStub.new()
	var b: ZwStub = ZwStub.new()
	a.setzen(1, 7, 1, 1234567890)
	b.setzen(1, 7, 1, 1234567890)
	var punkte: Array[Vector3i] = [Vector3i(1, 7, 0), Vector3i(1, 7, 1), Vector3i(2, 7, 0), Vector3i(1, 8, 5)]
	var vorwaerts: Array[int] = []
	for p: Vector3i in punkte:
		vorwaerts.append(a.zufall_wert(p.x, p.y, p.z))
	var rueckwaerts: Array[int] = []
	for i: int in range(punkte.size() - 1, -1, -1):
		rueckwaerts.push_front(b.zufall_wert(punkte[i].x, punkte[i].y, punkte[i].z))
	assert_array(rueckwaerts).is_equal(vorwaerts)


# AC-3: SR-Double ruft die vier Methoden mit den Werten durch.
func test_ac3_sr_double_ruft_die_vier_methoden() -> void:
	var api: SchnittstellenSpion = SchnittstellenSpion.new()
	var sr: SrDouble = SrDouble.new(api)
	var posten: Array[Posten] = sr.holen(1, 42, Linie.Richtung.HIN, 50)
	assert_int(posten.size()).is_equal(1)
	sr.abgeben(3, posten)
	sr.zurueck(2, posten)
	sr.bedient_melden(42, false)
	assert_array(api.aufrufe).is_equal(["holen 1 42 0 50", "abgeben 3 1", "zurueck 2 1", "bedient 42 false"])


# AC-3: nach dem Anlegen meldet das Double "bedient", außer der Test setzt etwas anderes.
func test_ac3_sr_double_meldet_nach_anlegen_bedient() -> void:
	var api: SchnittstellenSpion = SchnittstellenSpion.new()
	var sr: SrDouble = SrDouble.new(api)
	sr.bedient_setzen(7, false)
	sr.nach_anlegen(5)
	sr.nach_anlegen(7)
	sr.standard_bedient = false
	sr.nach_anlegen(9)
	assert_array(api.aufrufe).is_equal(["bedient 5 true", "bedient 7 false", "bedient 9 false"])
	assert_array(sr.bedient_protokoll).is_equal([Vector2i(5, 1), Vector2i(7, 0), Vector2i(9, 0)])


# AC-3: WA-Double protokolliert jede Ablieferung.
func test_ac3_wa_double_protokolliert_ablieferungen() -> void:
	var wa: WaDouble = WaDouble.new()
	assert_int(wa.fracht_abgeliefert(1, 1, 3, 30)).is_equal(0)
	wa.fracht_abgeliefert(2, 5, 6, 10)
	wa.fracht_abgeliefert(1, 2, 5, 40)
	assert_int(wa.abgeliefert.size()).is_equal(3)
	var e: WaDouble.Ablieferung = wa.abgeliefert[0]
	assert_array([e.besitzer, e.herkunft, e.ziel, e.menge]).is_equal([1, 1, 3, 30])
	assert_int(wa.summe_teu(1)).is_equal(70)
	assert_bool(wa.kauf_pruefen(1, 1)).is_false()
