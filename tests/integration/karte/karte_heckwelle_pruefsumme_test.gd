## Karte Story 004, Schiffe AC-53: `SR` läuft einmal mit Heckwelle und einmal ohne; P ist gleich. Die Karte liest je Stunde
## die echte Lesesicht von Schiffe und Reisen und baut Rümpfe und Heckwellen; sie schreibt nichts zurück.
extends GdUnitTestSuite

const SCHRITT_S: int = 3600


static func _lage(hafen: int) -> Variant:
	return Vector2(40.0 * hafen, 60.0 * hafen)


static func _ohne_bogen(_von: int, _nach: int) -> PackedVector2Array:
	return PackedVector2Array()


static func _rumpf(s: SchiffeLesesicht.SchiffSicht) -> EbeneRumpf.Rumpf:
	var r: EbeneRumpf.Rumpf = EbeneRumpf.Rumpf.new()
	r.quelle = s.quelle
	r.besitzer = s.besitzer
	r.faehrt = s.zustand == SchiffeLesesicht.ZUSTAND_FAEHRT or s.zustand == SchiffeLesesicht.ZUSTAND_UEBERFUEHRUNG
	r.hafen = s.hafen
	r.ziel_hafen = s.ziel_hafen
	r.t_start = s.t_start
	r.t_ankunft = s.t_ankunft
	return r


# Läuft `SR` stundenweise; [param karte] 0 ohne Karte, 1 mit Heckwelle, 2 ohne Heckwelle. Liefert [P, Heckwellen].
func _lauf(karte: int) -> Array:
	var werte: KarteWerte = KarteFakes.werte()
	var a: SrLauf = SrLauf.bauen()
	a.kommandos_planen()
	var wellen: int = 0
	var t: int = SrLauf.T
	while t < SrLauf.ENDE_S:
		t = mini(t + SCHRITT_S, SrLauf.ENDE_S)
		a.bis(t)
		if karte == 0:
			continue
		var sicht: SchiffeLesesicht = a.schiffe.lesesicht(a.register) as SchiffeLesesicht
		var ruempfe: Array[EbeneRumpf.Rumpf] = []
		for s: SchiffeLesesicht.SchiffSicht in sicht.schiffe():
			ruempfe.append(_rumpf(s))
		var erg: EbeneRumpf.Ergebnis = EbeneRumpf.bauen(ruempfe, float(t) + 0.5, SrLauf.BESITZER_SPIELER,
				werte.hausfarbe_rueckfall, werte, _ohne_bogen, _lage, karte == 1, (t - SrLauf.T) * 1000)
		wellen += erg.heckwellen.size()
	return [a.pruefsumme(), wellen, a.fehler()]


func test_ac53_p_ist_mit_und_ohne_heckwelle_gleich() -> void:
	var ohne_karte: Array = _lauf(0)
	var mit_welle: Array = _lauf(1)
	var ohne_welle: Array = _lauf(2)
	# Der Vergleich ist nicht leer: mit Heckwelle entstehen Heckwellen-Elemente, ohne keine.
	assert_int(mit_welle[1] as int).is_greater(0)
	assert_int(ohne_welle[1] as int).is_equal(0)
	assert_str(mit_welle[0] as String).is_equal(ohne_welle[0] as String)
	assert_str(mit_welle[0] as String).is_equal(ohne_karte[0] as String)
	assert_int((mit_welle[2] as int) + (ohne_welle[2] as int) + (ohne_karte[2] as int)).is_equal(0)
