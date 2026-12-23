## Karte Regel 10, Formel `platz_kosten` (Story karte/019): Routen stehen fest, bevor die Frachtpunkte wählen. Punkte und Zahl
## liegen deshalb auf keiner Linie, auch nicht auf einer fremden und auch nicht neben dem eigenen Sektor (Befund der
## Bildabnahme vom 2026-12-23: Zahl von Santos auf der Linie nach Buenos Aires).
extends GdUnitTestSuite

const SOLL: GDScript = preload("res://tests/fixtures/karte/platzwahl_soll.gd")


func test_regel10_frachtpunkte_und_zahl_liegen_auf_keiner_linie() -> void:
	var w: KarteWerte = KarteFakes.werte()
	for fall: String in ["tipplauf", "ruhebild", "weltkarte", "kn_m"]:
		for mass: Vector2 in [Vector2(390, 844), Vector2(393, 852), Vector2(320, 568), Vector2(430, 932)]:
			for leisten: bool in [false, true]:
				_pruefen(fall, mass, leisten, w)


# Santos (5) und Durban (8) mit je einer fremden Linie zu jedem anderen Hafen.
func test_regel10_santos_und_durban_neben_jeder_fremden_linie() -> void:
	var w: KarteWerte = KarteFakes.werte()
	for a: int in [5, 8]:
		for b: int in range(1, 13):
			if a != b:
				for mass: Vector2 in [Vector2(390, 844), Vector2(320, 568)]:
					_pruefen("fremd_%d_%d" % [a, b], mass, true, w)


# Knoten mit vier Linien und einer breiten Lücke rechts (Lage von Lissabon im Beleg karte/020): Bei 30 dp liegt die Zahl hinter
# fünf Punkten auf der nächsten Linie. Die Punkte rücken dann bis 10 dp nach außen, statt auf 1 Punkt zurückzufallen (Regel 10).
func test_regel10_fuenf_punkte_ruecken_nach_aussen_statt_auf_einen_zu_fallen() -> void:
	var w: KarteWerte = KarteFakes.werte()
	var e: PlatzwahlHafen.Eingabe = PlatzwahlHafen.Eingabe.new()
	e.kennung = 3
	e.ort = Vector2(195, 383)
	e.rand = Rect2(0, 47, 390, 690)
	e.name_breite = 50.0
	e.name_kurz_breite = 24.0
	for r: Vector2 in [Vector2(-100, -250), Vector2(110, -230), Vector2(-80, 240)]:
		e.eigene_routen.append(r)
		e.eigene_hin.append(true)
	e.fremde_routen.append(Vector2(110, 220))
	var erg: PlatzwahlHafen.Ergebnis = PlatzwahlHafen.rechnen(e, w)
	assert_str(String(erg.fracht_form)).is_equal(String(PlatzwahlHafen.FRACHT_FUENF))
	assert_float(erg.fracht_radius).is_between(EbeneFracht.radius(w), EbeneFracht.radius(w) + 10.0)
	var plaetze: Array[Rect2] = EbeneFracht.platz(e.ort, erg.fracht_sektor, erg.fracht_form, erg.fracht_radius, w)
	for r: Vector2 in e.eigene_routen + e.fremde_routen:
		for platz: Rect2 in plaetze:
			assert_bool(PlatzwahlHafen._strecke_trifft_rect(e.ort, e.ort + r, platz.grow(w.fremd_strich * 0.5))).is_false()


# Das Ausrücken der fünf Punkte kostet keinen Namen seinen Direktplatz: „Perth“ (12, ohne Linie) steht im Ruhebild rechts
# neben dem Hafen, auf dessen Höhe.
func test_regel10_ausruecken_nimmt_perth_den_direktplatz_nicht() -> void:
	var w: KarteWerte = KarteFakes.werte()
	var karte: Karte = auto_free(SOLL.karte("ruhebild", Vector2(390, 844), w, true))
	var erg: PlatzwahlHafen.Ergebnis = Platzwahl.lauf(karte.platzwahl_eingaben(), w).ergebnisse[12]
	assert_float(erg.name_versatz.y).is_equal_approx(0.0, 0.01)
	assert_float(erg.name_versatz.x).is_between(1.0, 40.0)


func _pruefen(fall: String, mass: Vector2, leisten: bool, w: KarteWerte) -> void:
	var karte: Karte = auto_free(SOLL.karte(fall, mass, w, leisten))
	var ein: Array[PlatzwahlHafen.Eingabe] = karte.platzwahl_eingaben()
	var p: Platzwahl = Platzwahl.lauf(ein, w)
	var falsch: PackedStringArray = PackedStringArray()
	for e: PlatzwahlHafen.Eingabe in ein:
		# Im dichten Testnetz auf dem kleinsten Bild kreuzt an Hafen 2 jede Lage eine Linie, auch mit 1 Punkt.
		if fall == "kn_m" and mass.x == 320.0 and leisten and e.kennung == 2:
			continue
		var erg: PlatzwahlHafen.Ergebnis = p.ergebnisse[e.kennung]
		var strecken: Array[PackedVector2Array] = e.strecken.duplicate()
		for r: Vector2 in e.eigene_routen + e.fremde_routen:
			strecken.append(PackedVector2Array([e.ort, e.ort + r.normalized() * 60.0]))
		var plaetze: Array[Rect2] = EbeneFracht.platz(e.ort, erg.fracht_sektor, erg.fracht_form, erg.fracht_radius, w)
		for st: PackedVector2Array in strecken:
			if plaetze.any(func(r: Rect2) -> bool: return _trifft(st, r.grow(w.fremd_strich * 0.5))):
				falsch.append("Hafen %d (%s)" % [e.kennung, erg.fracht_form])
				break
	assert_str(", ".join(falsch)).override_failure_message("%s %dx%d Leisten %s: Fracht auf Linie: %s" % [
			fall, int(mass.x), int(mass.y), leisten, ", ".join(falsch)]).is_empty()


func _trifft(st: PackedVector2Array, r: Rect2) -> bool:
	for i: int in range(1, st.size()):
		if PlatzwahlHafen._strecke_trifft_rect(st[i - 1], st[i], r):
			return true
	return false
