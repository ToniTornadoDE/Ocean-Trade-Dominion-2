## Heckwelle kurz nach dem Ablegen (Karte AC-47; Entscheidung des Nutzers 2026-12-23, „Variante 1“): Eine Marke erscheint
## erst, wenn sie ganz neben dem Hafenpunkt des Starthafens liegt.
extends GdUnitTestSuite

const SPIELER: int = 1
const TOL: float = 0.01
const LAGEN: Dictionary = {1: Vector2(100, 100), 2: Vector2(300, 700)}
const DAUER_S: int = 1000

var _w: KarteWerte = null


func before_test() -> void:
	_w = KarteFakes.werte()


# Marken eines Küstenfrachters, der [param l] dp vom Starthafen (0, 0) Richtung (100, 0) steht, zur Phase 0.
func _marken(l: float, ueberfuehrung: bool = false) -> Array[Zeichenliste.Element]:
	var r: EbeneRumpf.Rumpf = EbeneRumpf.Rumpf.new()
	r.besitzer = SPIELER
	r.faehrt = true
	r.hafen = 1
	r.ziel_hafen = 2
	r.t_ankunft = DAUER_S
	r.ueberfuehrung = ueberfuehrung
	var lage: Callable = func(h: int) -> Variant: return Vector2.ZERO if h == 1 else Vector2(100, 0)
	var ohne: Callable = func(_a: int, _b: int) -> PackedVector2Array: return PackedVector2Array()
	return EbeneRumpf.bauen([r] as Array[EbeneRumpf.Rumpf], l * 10.0, SPIELER, _w, ohne, lage, true, 0).heckwellen


# Der Rumpf ist 14 dp lang, die Marken liegen 11, 19 und 27 dp hinter seiner Mitte, der Hafenpunkt reicht bis 5 dp.
func test_ac47_marken_erscheinen_nacheinander_neben_dem_hafenpunkt() -> void:
	for satz: Array in [[2.0, 0], [17.9, 0], [18.1, 1], [25.9, 1], [26.1, 2], [33.9, 2], [34.1, 3], [60.0, 3]]:
		assert_int(_marken(float(satz[0])).size()).override_failure_message("Strich bei %s dp" % satz[0]).is_equal(satz[1])


# Punkte einer Überführung messen 2 dp statt 4 dp und erscheinen 1 dp früher.
func test_ac47_gilt_auch_fuer_die_punkte_einer_ueberfuehrung() -> void:
	for satz: Array in [[16.9, 0], [17.1, 1], [25.1, 2], [33.1, 3]]:
		assert_int(_marken(float(satz[0]), true).size()).override_failure_message("Punkt bei %s dp" % satz[0]).is_equal(satz[1])


# Auf der Karte zählt der Abstand im Bild, nicht im Referenzraum: Es fehlen genau die Marken auf oder hinter dem Hafenpunkt.
func test_ac47_auf_der_karte_zaehlt_der_abstand_im_bild() -> void:
	var schiffe: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	schiffe.fahrend_dazu(1, SPIELER, 1, 2)
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: KarteFakes.FakeLinien.new(), Karte.SICHT_SCHIFFE: schiffe}
	var gesehen: Dictionary[int, bool] = {}
	for prozent: int in range(0, 26):
		schiffe.liste[0].t_start = -prozent
		schiffe.liste[0].t_ankunft = 100 - prozent
		var karte: Karte = auto_free(Karte.new())
		karte.einrichten(port, Callable(), NachweisSchliesszeiten.new(400, 1000, 1600), Callable(), KarteSeams.new(),
				KarteHostPort.new(), _w)
		karte.size = Vector2(390, 844)
		karte.weltdaten_setzen(KarteFakes.weltdaten(LAGEN))
		karte.zeit_quelle_setzen(func() -> int: return 0)
		add_child(karte)
		karte._process(1.0 / 60.0)
		var massstab: float = karte.bild().transform.massstab
		assert_float(absf(massstab - 1.0)).is_greater(0.05)
		var weg: float = LAGEN[1].distance_to(LAGEN[2]) * massstab * float(prozent) / 100.0
		var soll: int = 0
		for i: int in 3:
			# Phase von Schiff 1: 1 ms von 1600.
			soll += 1 if weg - 7.0 - (float(i) + 0.5 + 1.0 / 1600.0) * 8.0 - 2.0 >= 5.0 else 0
		var ist: int = 0
		for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
			ist += 1 if KarteWellen.ist_welle(e.form) else 0
		assert_int(ist).override_failure_message("%d %%, %.2f dp: %d statt %d" % [prozent, weg, ist, soll]).is_equal(soll)
		gesehen[ist] = true
	assert_int(gesehen.size()).is_equal(4)
