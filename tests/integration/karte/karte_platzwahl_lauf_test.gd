## Karte Story 006: Platzwahl nur bei geänderter Geometrie, in Schritten mit Anmeldung beim Host (AC-14, AC-44, AC-38).
extends GdUnitTestSuite

const SPIELER: int = 1
const MITTE: Vector2 = Vector2(195, 422)
const RADIUS: float = 150.0
## Feste Kosten je Hafen in µs, die das Messgerät meldet (AC-44).
const KOSTEN_JE_HAFEN: int = 400

var _anmeldungen: int = 0
var _uhr_us: int = 0
var _jetzt_ms: int = 0


## Hafen 1 in der Mitte, Häfen 2 bis 13 auf den Winkelhalbierenden der 12 Sektoren um ihn (Hafen 2 + s in Sektor s).
func _lagen() -> Dictionary:
	var l: Dictionary = {1: MITTE}
	for s: int in PlatzwahlHafen.SEKTOREN:
		l[2 + s] = MITTE + PlatzwahlHafen.mitte(s) * RADIUS
	return l


# Messgerät: jeder Aufruf liegt KOSTEN_JE_HAFEN später; zwischen Anfang und Ende eines Hafens liegt so genau ein Hafen.
func _messgeraet() -> int:
	_uhr_us += KOSTEN_JE_HAFEN
	return _uhr_us


func _karte(netz: KarteFakes.FakeLinien, budget_us: int) -> Karte:
	var host: KarteHostPort = KarteHostPort.new()
	host.bildkosten_anmelden_ziel = func(_us: int) -> void: _anmeldungen += 1
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.ids = []
	for i: int in 400:
		port.ids.append(i + 1)
	port.sichten = {Karte.SICHT_LINIENNETZ: netz, Karte.SICHT_SCHIFFE: KarteFakes.FakeSchiffe.new()}
	var karte: Karte = auto_free(Karte.new())
	karte.einrichten(port, Callable(), NachweisSchliesszeiten.new(400, 1000, 1600), Callable(), KarteSeams.new(), host,
			KarteFakes.werte())
	karte.size = Vector2(390, 844)
	karte.weltdaten_setzen(KarteFakes.weltdaten(_lagen()))
	karte.platzwahl_bild_us_setzen(budget_us)
	karte.platzwahl_messgeraet_setzen(_messgeraet)
	karte.zeit_quelle_setzen(func() -> int: return _jetzt_ms)
	return karte


func before_test() -> void:
	_anmeldungen = 0
	_uhr_us = 0
	_jetzt_ms = 0


# Bilder, bis kein Lauf mehr läuft (höchstens 50).
func _bis_fertig(karte: Karte) -> int:
	var n: int = 0
	karte._process(0.0)
	while karte.platzwahl_laeuft() and n < 50:
		karte._process(0.0)
		n += 1
	return n


func test_ac14_ohne_geaenderte_geometrie_kein_neuer_lauf() -> void:
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	var karte: Karte = _karte(netz, 1000000)
	_bis_fertig(karte)
	var start: int = karte.platzwahl_laeufe()
	karte.ausschnitt().nah = true
	_bis_fertig(karte)
	var nach_nah: int = karte.platzwahl_laeufe()
	for i: int in 100:
		karte.ausschnitt().versatz_nah = Vector2(i, -i)
		karte._process(0.0)
	assert_int(karte.platzwahl_laeufe() - nach_nah).is_equal(0)
	assert_int(nach_nah - start).is_equal(1)
	netz.linie_dazu(10, SPIELER, [1, 2])
	_bis_fertig(karte)
	assert_int(karte.platzwahl_laeufe() - nach_nah).is_equal(1)
	karte.ausschnitt().nah = false
	_bis_fertig(karte)
	assert_int(karte.platzwahl_laeufe() - nach_nah).is_equal(2)


# Fenster ohne Platz für ein Feld innerhalb von `platz_rand` (headless etwa 64 x 64): kein Lauf, keine Anmeldung, das Bild
# steht trotzdem. Bei normaler Größe kommt danach genau das Ergebnis einer Karte, die nie klein war.
func test_zu_kleine_kartenflaeche_beginnt_keinen_lauf() -> void:
	var karte: Karte = _karte(KarteFakes.FakeLinien.new(), 1000000)
	for klein: Vector2 in [Vector2(64, 64), Vector2(390, 40), Vector2(20, 844)]:
		karte.size = klein
		for i: int in 5:
			karte._process(0.0)
			assert_bool(karte.platzwahl_laeuft()).override_failure_message("Lauf bei %s" % klein).is_false()
	assert_int(karte.platzwahl_laeufe()).is_equal(0)
	assert_int(_anmeldungen).is_equal(0)
	assert_object(karte.bild()).is_not_null()
	karte.size = Vector2(390, 844)
	_bis_fertig(karte)
	assert_int(karte.platzwahl_laeufe()).is_equal(1)
	var frisch: Karte = _karte(KarteFakes.FakeLinien.new(), 1000000)
	_bis_fertig(frisch)
	assert_int(karte.platzwahl().ergebnisse.size()).is_equal(13)
	for h: int in frisch.platzwahl().ergebnisse:
		var soll: PlatzwahlHafen.Ergebnis = frisch.platzwahl().ergebnisse[h]
		var ist: PlatzwahlHafen.Ergebnis = karte.platzwahl().ergebnisse[h]
		assert_array([ist.name_sektor, ist.name_abstand, ist.name_form, ist.fracht_sektor, ist.reede_sektor, ist.stufe]) \
				.is_equal([soll.name_sektor, soll.name_abstand, soll.name_form, soll.fracht_sektor, soll.reede_sektor,
				soll.stufe])


# Wird das Fenster vorübergehend zu klein, bleibt die letzte Platzwahl stehen; die alte Größe rechnet nicht neu.
func test_voruebergehend_zu_klein_behaelt_die_platzwahl() -> void:
	var karte: Karte = _karte(KarteFakes.FakeLinien.new(), 1000000)
	_bis_fertig(karte)
	var alt: Platzwahl = karte.platzwahl()
	karte.size = Vector2(64, 64)
	_bis_fertig(karte)
	karte.size = Vector2(390, 844)
	_bis_fertig(karte)
	assert_object(karte.platzwahl()).is_same(alt)
	assert_int(karte.platzwahl_laeufe()).is_equal(1)


func test_ac44_lauf_in_schritten_gleicht_dem_lauf_am_stueck() -> void:
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(10, SPIELER, [1, 2, 5])
	netz.linie_dazu(20, 2, [3, 1, 9])
	var karte: Karte = _karte(netz, 1000)
	karte._process(0.0)
	var eingaben: Array[PlatzwahlHafen.Eingabe] = karte._platzwahl_eingaben(karte.bild())
	var am_stueck: Platzwahl = Platzwahl.lauf(eingaben, KarteFakes.werte())
	var lauf: PlatzwahlLauf = PlatzwahlLauf.starten(eingaben)
	while not lauf.fertig():
		lauf.schritt(KarteFakes.werte(), 1000, _messgeraet)
	# 13 Häfen, 400 µs je Hafen, Budget 1000: je Schritt 3 Häfen (1200 ≥ 1000), also 5 Schritte.
	assert_int(lauf.schritte()).is_equal(5)
	for h: int in am_stueck.ergebnisse:
		var a: PlatzwahlHafen.Ergebnis = am_stueck.ergebnisse[h]
		var b: PlatzwahlHafen.Ergebnis = lauf.ergebnis().ergebnisse[h]
		assert_int(b.name_sektor).is_equal(a.name_sektor)
		assert_int(b.fracht_sektor).is_equal(a.fracht_sektor)
		assert_int(b.reede_sektor).is_equal(a.reede_sektor)
		assert_int(b.stufe).is_equal(a.stufe)
		assert_str(String(b.name_form)).is_equal(String(a.name_form))
		assert_bool(b.ring_einzeln).is_equal(a.ring_einzeln)


func test_ac44_waehrend_des_laufs_altes_bild_und_eine_anmeldung_vor_jedem_schritt() -> void:
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	var karte: Karte = _karte(netz, 1000)
	_bis_fertig(karte)
	var alt_id: int = karte.bild().snapshot_id
	var alt_platzwahl: Platzwahl = karte.platzwahl()
	var alte_namen: int = karte.bild().zeichenliste.anzahl()
	netz.linie_dazu(10, SPIELER, [1, 2])
	_anmeldungen = 0
	karte._process(0.0)
	var schritte_vorher: int = 0
	var bilder: int = 0
	while karte.platzwahl_laeuft():
		assert_int(karte.bild().snapshot_id).is_equal(alt_id)
		assert_object(karte.platzwahl()).is_same(alt_platzwahl)
		assert_int(karte.bild().zeichenliste.anzahl()).is_equal(alte_namen)
		var schritte: int = karte._lauf.schritte()
		# Vor jedem Schritt genau eine Anmeldung: Anmeldungen = gerechnete Schritte + die für den nächsten.
		assert_int(_anmeldungen).is_equal(schritte + 1)
		schritte_vorher = schritte
		karte._process(0.0)
		bilder += 1
	assert_int(_anmeldungen).is_equal(schritte_vorher + 1)
	assert_int(bilder).is_equal(5)
	assert_int(karte.bild().snapshot_id).is_greater(alt_id)
	assert_object(karte.platzwahl()).is_not_same(alt_platzwahl)


# Sektor des Namens von Hafen 1 vor dem Wechsel; die neue Route führt durch genau diesen Sektor.
func _wechsel_vorbereiten(karte: Karte, netz: KarteFakes.FakeLinien) -> int:
	_bis_fertig(karte)
	var s: int = karte.platzwahl().ergebnisse[1].name_sektor
	assert_int(s).is_greater_equal(0)
	netz.linie_dazu(10, SPIELER, [1, 2 + s])
	_bis_fertig(karte)
	assert_int(karte.platzwahl().ergebnisse[1].name_sektor).is_not_equal(s)
	return s


func test_ac38_name_gleitet_in_150_ms_in_den_neuen_sektor() -> void:
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	var karte: Karte = _karte(netz, 1000000)
	_bis_fertig(karte)
	var erg: PlatzwahlHafen.Ergebnis = karte.platzwahl().ergebnisse[1]
	var alt: Vector2 = PlatzwahlHafen.mitte(erg.name_sektor) * erg.name_abstand
	_wechsel_vorbereiten(karte, netz)
	var neu_erg: PlatzwahlHafen.Ergebnis = karte.platzwahl().ergebnisse[1]
	var neu: Vector2 = PlatzwahlHafen.mitte(neu_erg.name_sektor) * neu_erg.name_abstand
	assert_vector(karte.name_versatz(1) as Vector2).is_equal_approx(alt, Vector2(0.01, 0.01))
	_jetzt_ms = 75
	assert_vector(karte.name_versatz(1) as Vector2).is_equal_approx(alt.lerp(neu, 0.5), Vector2(0.01, 0.01))
	_jetzt_ms = 150
	assert_vector(karte.name_versatz(1) as Vector2).is_equal_approx(neu, Vector2(0.01, 0.01))


func test_ac38_reduzierte_bewegung_steht_im_naechsten_bild_dort() -> void:
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	var karte: Karte = _karte(netz, 1000000)
	karte.bewegung_reduziert_setzen(true)
	_wechsel_vorbereiten(karte, netz)
	var erg: PlatzwahlHafen.Ergebnis = karte.platzwahl().ergebnisse[1]
	assert_vector(karte.name_versatz(1) as Vector2).is_equal_approx(PlatzwahlHafen.mitte(erg.name_sektor) * erg.name_abstand,
			Vector2(0.01, 0.01))


func test_klasse_b_wert_kommt_aus_den_stellschrauben() -> void:
	assert_int(Host.platzwahl_bild_us(FileAccess.get_file_as_string("res://assets/data/stellschrauben/stellschrauben.json"))) \
			.is_equal(8000)
	assert_int(Host.platzwahl_bild_us("{}")).is_equal(Karte.PLATZWAHL_BILD_US_RUECKFALL)
