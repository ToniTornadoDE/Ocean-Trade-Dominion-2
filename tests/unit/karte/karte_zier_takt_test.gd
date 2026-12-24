## Karte Regeln 16 und 17 (AC-8 Anteil Belebung, AC-49, AC-50; Formel `bildrate`; Story karte/029): eigene Zier-Uhr, ein
## gemeinsamer Takt mit den Rümpfen und das Verhalten der Zier je Darstellung.
extends GdUnitTestSuite

const SPIELER: int = 1
const KI: int = 2
const LINIE: int = 10
const BILD_S: float = 1.0 / 60.0

var _reduziert: bool = false
var _angekuendigt: Array[bool] = []


func before_test() -> void:
	_reduziert = false
	_angekuendigt = []


func _kuesten() -> Array:
	var ecken: Array[Vector2] = [Vector2(230, 300), Vector2(340, 300), Vector2(340, 480), Vector2(230, 480)]
	var stuecke: Array = []
	for i: int in 4:
		stuecke.append([ecken[i], (ecken[i] + ecken[(i + 1) % 4]) * 0.5, ecken[(i + 1) % 4]])
	return [{Darstellung.UMRISS_STUECKE: stuecke}]


# Karte mit Küste, Linie 1–2 und einem fahrenden Rumpf von [param besitzer] (0: keiner); die Spielzeit steigt je Bild.
func _karte(besitzer: int = 0) -> Karte:
	var lagen: Dictionary = {1: Vector2(100, 150), 2: Vector2(150, 650)}
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(LINIE, SPIELER, [1, 2])
	var schiffe: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	if besitzer > 0:
		schiffe.fahrend_dazu(5, besitzer, 1, 2)
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: netz, Karte.SICHT_SCHIFFE: schiffe}
	var host: KarteHostPort = KarteHostPort.new()
	host.zeichnen_angekuendigt_ziel = func(ja: bool) -> void: _angekuendigt.append(ja)
	var karte: Karte = auto_free(Karte.new())
	karte.einrichten(port, Callable(), NachweisSchliesszeiten.new(400, 1000, 1600), func() -> bool: return _reduziert,
			KarteSeams.new(), host, KarteFakes.werte())
	karte.size = Vector2(390, 844)
	karte.weltdaten_setzen(KarteWeltdaten.neu(PackedInt64Array(lagen.keys()), func(h: int) -> Variant: return lagen.get(h),
			func(_a: int, _b: int) -> Array: return [], func(_h: int) -> StringName: return &"see",
			func(h: int) -> String: return "H%d" % h, SPIELER, _kuesten))
	karte.zeit_quelle_setzen(func() -> int: return 0)
	karte.platzwahl_messgeraet_setzen(func() -> int: return 0)
	_bilder(karte, 30)
	return karte


func _bilder(karte: Karte, n: int, delta: float = BILD_S) -> void:
	for i: int in n:
		karte._process(delta)


# Gezeigte Phase vorher und nachher über eine Sekunde: bewegt sie sich?
func _bewegt(karte: Karte) -> bool:
	var vorher: float = karte.zier_uhr().phase_ms
	_bilder(karte, 60)
	return karte.zier_uhr().phase_ms > vorher


func test_ac8_bildrate_mit_bewegter_belebung() -> void:
	var w: KarteWerte = KarteFakes.werte()
	for ruempfe: Array in [[true, false], [false, true], [false, false]]:
		assert_float(KarteTakt.bildrate(ruempfe[0], ruempfe[1], false, w, true)).is_equal(w.zier_fps)
	assert_float(KarteTakt.bildrate(true, false, false, w, false)).is_equal(w.welle_fps)
	assert_float(KarteTakt.bildrate(false, true, false, w, false)).is_equal(1.0)
	assert_float(KarteTakt.bildrate(false, false, false, w, false)).is_equal(0.0)


func test_ac8_zwei_raten_teilen_sich_die_bilder() -> void:
	# Ungleiche Bildabstände, der zweite Takt beginnt später: Bilder zählen nur einmal.
	for raten: Array in [[10000, 10000, 10], [1000, 10000, 10], [10000, 15000, 15], [15000, 4000, 15], [0, 10000, 10]]:
		var takt: KarteTakt = KarteTakt.new()
		for i: int in 5:
			takt.gemeinsam(17.0, raten[0], 0)
		var bilder: int = 0
		var rumpf: int = 0
		var zier: int = 0
		for i: int in 1200:
			var f: int = takt.gemeinsam([9.0, 17.0, 24.0][i % 3], raten[0], raten[1])
			bilder += int(f != 0)
			rumpf += int(f & KarteTakt.RUMPF != 0)
			zier += int(f & KarteTakt.ZIER != 0)
		# 1200 Bilder sind 20 s; der ganzzahlige Abstand rundet die Rate bei 15/s auf 66 ms.
		assert_int(bilder).is_between(int(raten[2]) * 20 - 4, int(raten[2]) * 20 + 4)
		assert_int(rumpf).is_between(int(raten[0]) / 50 - 5, int(raten[0]) / 50 + 5)
		assert_int(zier).is_between(int(raten[1]) / 50 - 5, int(raten[1]) / 50 + 5)


func test_ac8_karte_mit_belebung_hat_zehn_bilder_in_jedem_fall() -> void:
	for besitzer: int in [SPIELER, KI, 0]:
		var karte: Karte = _karte(besitzer)
		assert_int(karte.bildrate_milli()).is_equal(10000)
		karte.sheet_oberkante(400.0)
		_bilder(karte, 1)
		assert_int(karte.bildrate_milli()).is_equal({SPIELER: 10000, KI: 1000, 0: 0}[besitzer])


func test_belebung_zeichnet_die_karte_nicht_neu() -> void:
	var karte: Karte = _karte()
	var karte_vorher: int = karte.zeichen_anforderungen()
	var zier_vorher: int = karte.zier_bilder()
	_bilder(karte, 60)
	assert_int(karte.zeichen_anforderungen() - karte_vorher).is_equal(0)
	assert_int(karte.zier_bilder() - zier_vorher).is_between(9, 11)


func test_jedes_zierbild_ist_im_bild_davor_angekuendigt() -> void:
	var karte: Karte = _karte()
	_angekuendigt.clear()
	var zuvor: int = karte.zier_bilder()
	var gezaehlt: int = 0
	for i: int in 60:
		karte._process(BILD_S)
		if karte.zier_bilder() > zuvor and i > 0:
			gezaehlt += 1
			assert_bool(_angekuendigt[i - 1]).is_true()
		zuvor = karte.zier_bilder()
	assert_int(gezaehlt).is_greater(5)
	assert_bool(_angekuendigt.has(false)).is_true()


func test_ac49_stand_je_darstellung() -> void:
	# lauf, reduziert, haelt an
	assert_str(KarteZierUhr.stand(false, false, false)).is_equal(KarteZierUhr.BEWEGT)
	assert_str(KarteZierUhr.stand(false, false, true)).is_equal(KarteZierUhr.STEHT)
	assert_str(KarteZierUhr.stand(false, true, true)).is_equal(KarteZierUhr.RUHELAGE)
	for reduziert: bool in [false, true]:
		for haelt: bool in [false, true]:
			assert_str(KarteZierUhr.stand(true, reduziert, haelt)).is_equal(KarteZierUhr.FEHLT)


func test_ac49_folge_der_darstellungen() -> void:
	var karte: Karte = _karte()
	assert_bool(_bewegt(karte)).is_true()
	karte.sheet_oberkante(400.0)
	assert_bool(_bewegt(karte)).is_false()
	assert_float(karte.meer_zier().deckkraft()).is_equal(1.0)
	karte.sheet_oberkante(844.0)
	assert_bool(_bewegt(karte)).is_true()
	karte.fokus([[1, Karte.BRENNPUNKT_ORT_HAFEN]])
	var phase: float = karte.zier_uhr().phase_ms
	_bilder(karte, 60)
	assert_float(karte.meer_zier().deckkraft()).is_equal_approx(0.3, 0.001)
	assert_float(karte.zier_uhr().phase_ms).is_equal(phase)
	karte.fokus([])
	_bilder(karte, 30)
	assert_bool(_bewegt(karte)).is_true()
	# Nachweis-Folge: eine Phase der Folgen hält die Zier an.
	karte.folgen().phase = KarteFolgen.PHASE_NACHWEIS
	assert_str(karte.zier_stand()).is_equal(KarteZierUhr.STEHT)
	karte.folgen().phase = KarteFolgen.PHASE_KEINE
	phase = karte.zier_uhr().phase_ms
	karte.lauf(true)
	_bilder(karte, 60)
	assert_bool(karte.meer_zier().visible).is_false()
	assert_float(karte.zier_uhr().phase_ms).is_equal(phase)
	karte.lauf(false)
	_bilder(karte, 6 * 60)
	assert_bool(karte.meer_zier().visible).is_true()
	assert_float(karte.zier_uhr().phase_ms).is_greater(phase)


# Ein Logbuch über der ganzen Karte meldet 0 (kein Auto-Versatz); darunter steht die Zier ebenso.
func test_ac49_offenes_halbblatt_und_logbuch_halten_an() -> void:
	var karte: Karte = _karte()
	for oben: float in [500.0, 0.0]:
		karte.halbblatt_oberkante(oben)
		assert_str(karte.zier_stand()).is_equal(KarteZierUhr.STEHT)
	karte.halbblatt_oberkante(844.0)
	assert_str(karte.zier_stand()).is_equal(KarteZierUhr.BEWEGT)


func test_ac49_hintergrund_holt_nichts_nach() -> void:
	var karte: Karte = _karte()
	_bilder(karte, 30)
	var vorher: float = karte.zier_uhr().phase_ms
	karte._process(60.0)
	assert_float(karte.zier_uhr().phase_ms).is_equal(vorher)
	_bilder(karte, 60)
	assert_float(karte.zier_uhr().phase_ms - vorher).is_between(800.0, 1100.0)


# Zwischen zwei Bildern im Leerlauf unter einem Sheet vergeht viel Zeit; sie zählt nach dem Schließen nicht.
func test_zeit_im_stand_zaehlt_nicht() -> void:
	var karte: Karte = _karte()
	karte.sheet_oberkante(400.0)
	_bilder(karte, 2)
	var vorher: float = karte.zier_uhr().phase_ms
	karte.sheet_oberkante(844.0)
	karte._process(0.9)
	assert_float(karte.zier_uhr().phase_ms).is_equal(vorher)


func test_ac50_reduzierte_bewegung_steht_in_ruhelage() -> void:
	var karte: Karte = _karte(SPIELER)
	_bilder(karte, 30)
	var phase: float = karte.zier_uhr().phase_ms
	_reduziert = true
	_bilder(karte, 2)
	var ruhe: float = karte.meer_zier().phase_ms()
	assert_float(ruhe).is_equal(KarteFakes.werte().zier_ruhe_ms)
	var bilder: int = karte.zier_bilder()
	_bilder(karte, 120)
	assert_float(karte.meer_zier().phase_ms()).is_equal(ruhe)
	assert_int(karte.zier_bilder()).is_equal(bilder)
	assert_bool(karte.meer_zier().visible).is_true()
	assert_int(karte.kielwasser().size()).is_equal(0)
	_reduziert = false
	_bilder(karte, 12)
	assert_float(karte.meer_zier().phase_ms()).is_between(phase, phase + 300.0)


# Zier folgt der Karte: Lage und Maßstab im selben Bild wie Land und Küste.
func test_zier_folgt_dem_ausschnitt() -> void:
	var karte: Karte = _karte()
	karte.nah()
	for i: int in 40:
		karte._process(BILD_S)
		var t: KarteTransform = karte.bild().transform
		assert_vector(karte.meer_zier().position).is_equal_approx(t.versatz, Vector2.ONE * 0.01)
		assert_vector(karte.meer_zier().scale).is_equal_approx(Vector2.ONE * t.massstab, Vector2.ONE * 0.001)


# Ein geschlossenes Blatt bleibt zu, wenn das Bild danach höher wird (Browserleiste klappt ein, Drehen).
func test_geschlossenes_blatt_bleibt_zu_wenn_das_bild_waechst() -> void:
	var karte: Karte = _karte()
	for blatt: Callable in [karte.sheet_oberkante, karte.halbblatt_oberkante]:
		karte.size.y = 844.0
		blatt.call(500.0)
		assert_bool(karte.frei()).is_false()
		blatt.call(844.0)
		karte.size.y = 932.0
		assert_str(karte.zier_stand()).is_equal(KarteZierUhr.BEWEGT)
		assert_bool(karte.frei()).is_true()


# Der Zeitraffer meldet eine gebrochene Bildhöhe auf ganze dp abgeschnitten; auch das heißt „zu“.
func test_geschlossenes_blatt_bei_gebrochener_bildhoehe() -> void:
	var karte: Karte = _karte()
	karte.size.y = 920.73
	for blatt: Callable in [karte.sheet_oberkante, karte.halbblatt_oberkante]:
		blatt.call(500.0)
		assert_str(karte.zier_stand()).is_equal(KarteZierUhr.STEHT)
		blatt.call(920.0)
		assert_str(karte.zier_stand()).is_equal(KarteZierUhr.BEWEGT)
		assert_bool(karte.frei()).is_true()
