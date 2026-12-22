## Karte Story 015: Schließ-Folge des Nachweises im Besuch (States „Nachweis-Folge (im Besuch)“; AC-43; Nachweis AC-74;
## ADR-0013, ADR-0007 §2 Nachtrag `nachweis_folge_begonnen`). Rufe von 17 wie von `FAKE_17` (`fokus`), Meldungen an 16 und
## 17 werden gezählt, der Host ist ein Double über [KarteHostPort]; die Fenster kommen aus der Lesesicht des Fake-Ports.
extends GdUnitTestSuite

const NF := preload("res://tests/fixtures/karte/nachweis_fenster.gd")

const SPIELER: int = 1
const HAMBURG: int = 1
const ROTTERDAM: int = 2
const DAKAR: int = 6
const NORD: int = 7
const L_HR: int = 10
const L_RD: int = 11
const L_HD: int = 12
const L_HN: int = 13
const F1: int = 100
const F2: int = 200
const F3: int = 300
const BILD_S: float = 0.05
const BILD_MS: int = 50

var _reduziert: bool = false
var _gemeldet: Array[int] = []
var _meldungen_16_17: int = 0
var _port: KarteFakes.FakePort = null


func before_test() -> void:
	_reduziert = false
	_gemeldet.clear()
	_meldungen_16_17 = 0


# Karte im Besuch: `ende()` von 16 ohne Lauf, Einsetz-Folge abgewartet, Zähler danach geleert.
func _karte() -> Karte:
	var karte: Karte = _karte_ohne_besuch()
	karte.ende()
	_bilder(karte, 6)
	_meldungen_16_17 = 0
	_gemeldet.clear()
	return karte


func _karte_ohne_besuch() -> Karte:
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(L_HR, SPIELER, [HAMBURG, ROTTERDAM])
	netz.linie_dazu(L_RD, SPIELER, [ROTTERDAM, DAKAR])
	netz.linie_dazu(L_HD, SPIELER, [HAMBURG, DAKAR])
	netz.linie_dazu(L_HN, SPIELER, [HAMBURG, NORD])
	_port = KarteFakes.FakePort.new()
	_port.sichten = {Karte.SICHT_LINIENNETZ: netz}
	var host: KarteHostPort = KarteHostPort.new()
	host.nachweis_folge_begonnen_ziel = func(t_z: int) -> void: _gemeldet.append(t_z)
	var karte: Karte = auto_free(Karte.new())
	karte.einrichten(_port, Callable(), NF.schliesszeiten(), func() -> bool: return _reduziert, KarteSeams.new(), host,
			KarteFakes.werte())
	karte.size = Vector2(390, 844)
	karte.weltdaten_setzen(KarteFakes.weltdaten({HAMBURG: Vector2(190, 100), ROTTERDAM: Vector2(150, 250),
			DAKAR: Vector2(120, 600), NORD: Vector2(330, 60)}))
	karte.zeit_quelle_setzen(func() -> int: return 0)
	karte.platzwahl_messgeraet_setzen(func() -> int: return 0)
	var zaehlen: Callable = func(_a: Variant = null, _b: Variant = null, _c: Variant = null) -> void: _meldungen_16_17 += 1
	karte.einsetz_folge_beendet.connect(zaehlen)
	karte.tipp_im_lauf.connect(zaehlen)
	karte.treffer.connect(zaehlen)
	karte.ausschnitt_zustand.connect(zaehlen)
	karte.element_rechtecke.connect(zaehlen)
	_bilder(karte, 5)
	return karte


func _bilder(karte: Karte, n: int) -> void:
	for i: int in n:
		karte._process(BILD_S)


# Farbe der Nachweis-Bahn (Ebene 6) des Fensters [param t_z]; schwarz ohne Bahn.
func _bahn_farbe(karte: Karte, t_z: int) -> Color:
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == Zeichenliste.EBENE_BAHNEN and e.quelle == t_z:
			return e.farbe
	return Color.BLACK


func test_ac43_in_ruhe_laeuft_die_folge_sofort_ohne_meldung_an_16_und_17() -> void:
	var karte: Karte = _karte()
	_port.nachweis = NF.sicht({F1: L_HR})
	_bilder(karte, 1)
	assert_array(_gemeldet).contains_exactly([F1])
	assert_int(karte.folgen().phase).is_equal(KarteFolgen.PHASE_NACHWEIS)
	assert_bool(karte.folgen().rueckkehr).is_false()
	_bilder(karte, 30)
	assert_int(karte.folgen().phase).is_equal(KarteFolgen.PHASE_KEINE)
	assert_str(_bahn_farbe(karte, F1).to_html(false)).is_equal(KarteFakes.werte().knochen_1.to_html(false))
	assert_int(_meldungen_16_17).is_equal(0)
	# Die Meldung an den Host kommt je Fenster genau einmal, auch wenn das Fenster in der Sicht Bereit bleibt.
	assert_array(_gemeldet).contains_exactly([F1])


func test_ac43_offener_fokus_haelt_die_strichelung_bis_fake17_den_fokus_beendet() -> void:
	var karte: Karte = _karte()
	karte.fokus([[ROTTERDAM, Karte.BRENNPUNKT_ORT_HAFEN]])
	_bilder(karte, 5)
	_port.nachweis = NF.sicht({F1: L_HR})
	_bilder(karte, 20)
	assert_array(_gemeldet).is_empty()
	assert_str(_bahn_farbe(karte, F1).to_html(false)).is_equal(KarteFakes.werte().messing.to_html(false))
	karte.fokus([])
	_bilder(karte, 1)
	assert_array(_gemeldet).contains_exactly([F1])
	assert_int(karte.folgen().phase).is_equal(KarteFolgen.PHASE_NACHWEIS)


func test_ac43_fokus_waehrend_der_folge_zeigt_im_selben_bild_das_schlussbild_dann_200_ms_einblenden() -> void:
	var karte: Karte = _karte()
	_port.nachweis = NF.sicht({F1: L_HR})
	_bilder(karte, 3)
	assert_float(karte.folgen().fortschritt(F1)).is_less(1.0)
	karte.fokus([[ROTTERDAM, Karte.BRENNPUNKT_ORT_HAFEN]])
	_bilder(karte, 1)
	assert_float(karte.folgen().fortschritt(F1)).is_equal(1.0)
	assert_str(_bahn_farbe(karte, F1).to_html(false)).is_equal(KarteFakes.werte().knochen_1.to_html(false))
	assert_float(karte.abdeckung().deckkraft.jetzt()).is_less(0.7)
	_bilder(karte, 4)
	assert_float(karte.abdeckung().deckkraft.jetzt()).is_equal_approx(0.7, 0.001)


func test_ac74_drei_fenster_f1_und_f2_schliessen_in_2000_ms_f3_sofort_alle_gemeldet() -> void:
	var karte: Karte = _karte()
	_port.nachweis = NF.sicht({F1: L_HR, F2: L_RD, F3: L_HD})
	# Schritt 0.
	_bilder(karte, 1)
	assert_array(_gemeldet).contains_exactly([F1, F2, F3])
	var folgen: KarteFolgen = karte.folgen()
	assert_int(folgen.ende_ms()).is_less_equal(NF.HALTEN_MS + NF.MAX_ZWEI_MS)
	# Erstes Bild nach Schritt 0: F3 im Schlussbild, F1 und F2 halten.
	_bilder(karte, 1)
	assert_float(folgen.fortschritt(F3)).is_equal(1.0)
	assert_float(folgen.fortschritt(F1)).is_equal(0.0)
	assert_float(folgen.fortschritt(F2)).is_equal(0.0)
	# F1 schließt zuerst, F2 danach.
	var f1_fertig_ms: int = -1
	var f2_begann_ms: int = -1
	for i: int in 2000 / BILD_MS:
		_bilder(karte, 1)
		if f1_fertig_ms < 0 and folgen.fortschritt(F1) >= 1.0:
			f1_fertig_ms = folgen.zeit_ms()
		if f2_begann_ms < 0 and folgen.fortschritt(F2) > 0.0:
			f2_begann_ms = folgen.zeit_ms()
	assert_int(f1_fertig_ms).is_greater(NF.HALTEN_MS)
	assert_int(f2_begann_ms).is_greater_equal(f1_fertig_ms)
	assert_float(folgen.fortschritt(F1)).is_equal(1.0)
	assert_float(folgen.fortschritt(F2)).is_equal(1.0)
	assert_int(folgen.zeit_ms()).is_less_equal(2000)
	assert_int(folgen.phase).is_equal(KarteFolgen.PHASE_KEINE)
	assert_array(_gemeldet).contains_exactly([F1, F2, F3])


func test_obergrenze_zwei_fenster_kuerzt_lange_folgen_auf_1600_ms() -> void:
	var f: KarteFolgen = KarteFolgen.new()
	var t_zs: Array[int] = [F1, F2]
	var bahnen: Array[int] = [8, 8]
	f.nachweis_planen(t_zs, bahnen, false, NF.schliesszeiten(), KarteFakes.werte())
	assert_int(f.ende_ms()).is_less_equal(NF.HALTEN_MS + NF.MAX_ZWEI_MS)
	assert_int(f.ende_ms()).is_greater(NF.HALTEN_MS + NF.MAX_ZWEI_MS - 3)
	var ein: KarteFolgen = KarteFolgen.new()
	var nur_f1: Array[int] = [F1]
	var acht: Array[int] = [8]
	ein.nachweis_planen(nur_f1, acht, false, NF.schliesszeiten(), KarteFakes.werte())
	assert_int(ein.ende_ms()).is_less_equal(NF.HALTEN_MS + NF.MAX_EIN_MS)


func test_meldung_auch_ohne_animation_bei_reduzierter_bewegung() -> void:
	_reduziert = true
	var karte: Karte = _karte()
	_port.nachweis = NF.sicht({F1: L_HR, F2: L_RD})
	_bilder(karte, 1)
	assert_array(_gemeldet).contains_exactly([F1, F2])
	assert_float(karte.folgen().fortschritt(F1)).is_equal(1.0)
	assert_int(karte.folgen().phase).is_equal(KarteFolgen.PHASE_KEINE)


func test_bahn_ausserhalb_des_ausschnitts_schlussbild_ohne_animation_mit_meldung() -> void:
	var karte: Karte = _karte()
	karte.nah()
	_bilder(karte, 8)
	assert_bool(karte.ausschnitt().nah).is_true()
	_meldungen_16_17 = 0
	_port.nachweis = NF.sicht({F1: L_HN})
	_bilder(karte, 1)
	assert_array(_gemeldet).contains_exactly([F1])
	assert_float(karte.folgen().fortschritt(F1)).is_equal(1.0)
	assert_int(karte.folgen().phase).is_equal(KarteFolgen.PHASE_KEINE)


func test_offenes_halbblatt_haelt_die_folge_bis_es_schliesst() -> void:
	var karte: Karte = _karte()
	karte.halbblatt_oberkante(500.0)
	_port.nachweis = NF.sicht({F1: L_HR})
	_bilder(karte, 5)
	assert_array(_gemeldet).is_empty()
	karte.halbblatt_oberkante(844.0)
	_bilder(karte, 1)
	assert_array(_gemeldet).contains_exactly([F1])


func test_halbblatt_ohne_quelle_richtet_sich_nach_den_bahnen_aus_der_nachweis_sicht() -> void:
	var karte: Karte = _karte()
	_port.nachweis = NF.sicht({F1: L_RD}, NachweisZustand.Wert.GESEHEN)
	_bilder(karte, 1)
	karte.halbblatt_oberkante(300.0)
	_bilder(karte, 10)
	# Rotterdam–Dakar liegt unter 300 dp: Die Karte fährt hoch.
	assert_float(karte.abdeckung().dy.jetzt()).is_less(0.0)


# Nachweis Zustände, Zeile „Bereit“: Der Auslöser kommt beim ersten Öffnen danach. Vor dem ersten Besuch (kein `lauf`, kein
# `ende` von 16) beginnt keine Folge, auch wenn die Karte frei ist.
func test_vor_dem_ersten_besuch_beginnt_keine_folge() -> void:
	var karte: Karte = _karte_ohne_besuch()
	_port.nachweis = NF.sicht({F1: L_HR})
	_bilder(karte, 10)
	assert_array(_gemeldet).is_empty()
	assert_int(karte.folgen().phase).is_equal(KarteFolgen.PHASE_KEINE)
