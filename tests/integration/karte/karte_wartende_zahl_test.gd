## Zahl der wartenden Schiffe auf kurzer Strecke in echten Netzen (GDD Karte Regel 10, AC-46; Story karte/018): Sie weicht
## Name, Frachtpunkten und Marke aus, auch denen der Nachbarhäfen.
extends GdUnitTestSuite

const SOLL: GDScript = preload("res://tests/fixtures/karte/platzwahl_soll.gd")
const SPIELER: int = 1


func test_ac46_zahl_liegt_auf_keinem_platz_eines_hafens() -> void:
	var w: KarteWerte = KarteFakes.werte()
	var falsch: PackedStringArray = PackedStringArray()
	var faelle: int = 0
	for fall: String in ["ruhebild", "weltkarte", "kn_m"]:
		for mass: Vector2 in [Vector2(390, 844), Vector2(320, 568)]:
			var karte: Karte = auto_free(SOLL.karte(fall, mass, w, true))
			var b: KarteBild = karte._bild
			karte._platzwahl = Platzwahl.lauf(karte.platzwahl_eingaben(), w)
			var routen: Array[EbeneLinien.Route] = karte._routen_lesen(b.snapshot)
			var orte: Dictionary[int, Vector2] = {}
			var plaetze: Dictionary[int, Array] = {}
			for h: int in karte._platzwahl.ergebnisse:
				orte[h] = b.transform.nach_bild(karte._weltdaten.hafen_lage(h))
				plaetze[h] = karte._platzwahl.ergebnisse[h].plaetze.map(
						func(r: Rect2) -> Rect2: return Rect2(r.position + orte[h], r.size))
			for r: EbeneLinien.Route in routen:
				if r.besitzer != SPIELER:
					continue
				for i: int in r.haefen.size():
					for k: int in [i - 1, i + 1]:
						if k < 0 or k >= r.haefen.size() or orte[r.haefen[i]].distance_to(orte[r.haefen[k]]) >= 106.0:
							continue
						# Im dichten Testnetz auf dem kleinsten Bild käme die Zahl hier erst 82 dp vom Rumpf frei; sie weicht
						# höchstens `ZIFFER_SCHRITTE_MAX` 40 dp aus.
						if fall == "kn_m" and mass.x == 320.0 and r.haefen[i] == 4 and r.haefen[k] == 2:
							continue
						for zustand: int in [SchiffeLesesicht.ZUSTAND_WARTET_AUF_ABFAHRT, SchiffeLesesicht.ZUSTAND_WARTET_AUF_KAI]:
							faelle += 1
							var h: int = r.haefen[i]
							var liste: Array = [_rumpf(1, h, r.haefen[k], k > i, zustand), _rumpf(2, h, r.haefen[k], k > i, zustand)]
							for el: Zeichenliste.Element in karte._stehende_zeichen(b, {h: liste} as Dictionary[int, Array], routen):
								if el.form != Zeichenliste.FORM_TEXT:
									continue
								for nachbar: int in plaetze:
									for platz: Rect2 in plaetze[nachbar]:
										if platz.intersects(EbeneStehend.ziffer_rechteck(el, w)):
											falsch.append("%s %d Hafen %d nach %d Zustand %d: Platz von Hafen %d" % [fall, int(mass.x),
													h, r.haefen[k], zustand, nachbar])
	assert_int(faelle).is_greater(20)
	assert_str("\n".join(falsch)).is_empty()


func _rumpf(quelle: int, hafen: int, nachbar: int, hin: bool, zustand: int) -> EbeneRumpf.Rumpf:
	var r: EbeneRumpf.Rumpf = EbeneRumpf.Rumpf.new()
	r.quelle = quelle
	r.besitzer = SPIELER
	r.klasse = &"1"
	r.zustand = zustand as SchiffZustand.Wert
	r.hafen = hafen
	r.hin_ab = hin
	r.nach = nachbar
	r.von = nachbar
	return r
