## Prüft die Burst-Grenze je Spielsekunde aus Sicht von Schiffe (Schiffe Story 032, GDD AC-59 und AC-60,
## ADR-0001 Entscheidung 1). Die Grenze selbst gehört dem Kern; der Test prüft, dass Schiffe sich dabei richtig
## verhält: höchstens 2 Ereignisse je Schiff und Sekunde, `t_start` der verschobenen Abfahrten gleich t + 1.
## Die Zahl 7000 liest der Test aus `kern_regeln.json`; nur der Grenzwerttest nennt sie als Zahl.
extends GdUnitTestSuite

const T: int = Last3500Schiffe.T


func _phase(a: Dictionary, phase: int) -> int:
	return (a["gelaufen"] as Dictionary).get(phase, 0) as int


func _gesamt(a: Dictionary) -> int:
	var n: int = 0
	for v: Variant in (a["gelaufen"] as Dictionary).values():
		n += v as int
	return n


func _schiff(l: Last3500Schiffe, quelle: int) -> Schiff:
	return l.haus.zustand().schiff(quelle)


# AC-59: 2 x 150 Schiffe, alle liegezeit_ende in t: genau 600 Ereignisse, nichts verschoben, E bleibt.
func test_ac59_zwei_mal_150_schiffe_laufen_mit_600_ereignissen_ohne_verschiebung() -> void:
	var l: Last3500Schiffe = Last3500Schiffe.bauen(300, 2)
	var e_vorher: int = l.fehler.wert
	var r: Dictionary = l.sekunde_laufen(T)
	assert_int(_gesamt(r)).is_equal(600)
	assert_int(_phase(r, 20)).is_equal(300)
	assert_int(_phase(r, 30)).is_equal(300)
	assert_int(r["verschoben"] as int).is_equal(0)
	assert_int(l.fehler.wert).is_equal(e_vorher)
	assert_int(l.fehler_schiffe.wert).is_equal(0)
	assert_int(l.lauf.ereignisse_in_sekunde()).is_equal(600)


# AC-59: Grenzen, aus denen höchstens 2 Ereignisse je Schiff und Sekunde folgen.
func test_ac59_grund_und_reise_mindestens_so_lang_dass_zwei_ereignisse_je_schiff_bleiben() -> void:
	var regeln: SchiffeRegeldaten = SchiffeFixture.regeldaten()
	assert_int(regeln.grund_s).is_greater_equal(600)
	var kleinste_reise: int = 1 << 40
	for d: Array in SchiffeFixture.W1:
		for k: Array in SchiffeFixture.KLASSEN:
			var s: int = SchiffeFormeln.reise_s(d[2] as int, k[2] as int, regeln.zeit_faktor_pm, Fehlerzaehler.new())
			kleinste_reise = mini(kleinste_reise, s)
	assert_int(kleinste_reise).is_greater_equal(720)


# AC-59: `SR` über 7 Tage, Nachholen in einem Aufruf: kein Schiff erzeugt in einer Sekunde mehr als 2 Ereignisse.
func test_ac59_sr_erzeugt_je_schiff_und_sekunde_hoechstens_zwei_ereignisse() -> void:
	var a: SrLauf = SrLauf.bauen()
	a.kommandos_planen()
	a.bis(SrLauf.ENDE_S)
	var je_schiff_sekunde: Dictionary = {}
	var groesster: int = 0
	var ereignisse: int = 0
	for zeile: String in a.protokoll:
		var teile: PackedStringArray = zeile.split("|")
		if teile[1] == "kommando":
			continue
		ereignisse += 1
		var schluessel: String = "%s|%s" % [teile[0], teile[2]]
		var n: int = (je_schiff_sekunde.get(schluessel, 0) as int) + 1
		je_schiff_sekunde[schluessel] = n
		groesster = maxi(groesster, n)
	assert_int(ereignisse).is_greater(0)
	assert_int(groesster).is_less_equal(2)


# AC-60 (Grenze): 3500 Schiffe liegezeit_ende in t: 7000 Ereignisse laufen, E bleibt.
func test_ac60_3500_schiffe_erreichen_die_grenze_ohne_verschiebung() -> void:
	var l: Last3500Schiffe = Last3500Schiffe.bauen(3500)
	assert_int(l.max_je_sekunde).is_equal(7000)
	var r: Dictionary = l.sekunde_laufen(T)
	assert_int(_gesamt(r)).is_equal(7000)
	assert_int(_phase(r, 20)).is_equal(3500)
	assert_int(_phase(r, 30)).is_equal(3500)
	assert_int(r["verschoben"] as int).is_equal(0)
	assert_int(l.fehler.wert).is_equal(0)
	assert_int(l.fehler_schiffe.wert).is_equal(0)


# AC-60 (Überlauf): 3501 Schiffe: 3501 in Phase 20, 3499 in Phase 30, die 2 abfahrt der größten quelle wandern.
func test_ac60_3501_schiffe_verschieben_die_zwei_abfahrten_der_groessten_quelle() -> void:
	var l: Last3500Schiffe = Last3500Schiffe.bauen(3501)
	var grenze: int = l.max_je_sekunde
	var r: Dictionary = l.sekunde_laufen(T)
	assert_int(_phase(r, 20)).is_equal(3501)
	assert_int(_phase(r, 30)).is_equal(grenze - 3501)
	assert_int(_gesamt(r)).is_equal(grenze)
	assert_int(r["verschoben"] as int).is_equal(2)
	assert_int(l.fehler.wert).is_equal(2)
	var n: int = l.quellen.size()
	var verschoben: Array[int] = [l.quellen[n - 2], l.quellen[n - 1]]
	for q: int in l.quellen:
		var s: Schiff = _schiff(l, q)
		if verschoben.has(q):
			assert_int(s.zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_ABFAHRT)
		else:
			assert_int(s.zustand).is_equal(SchiffZustand.Wert.FAEHRT)
			assert_int(s.t_start).is_equal(T)
	# Die Verschiebung ändert weder Quelle noch Nummer: t + 1 führt beide aus, `t_start` ist t + 1.
	var r2: Dictionary = l.sekunde_laufen(T + 1)
	assert_int(_phase(r2, 30)).is_equal(2)
	assert_int(r2["verschoben"] as int).is_equal(0)
	for q: int in verschoben:
		var s2: Schiff = _schiff(l, q)
		assert_int(s2.zustand).is_equal(SchiffZustand.Wert.FAEHRT)
		assert_int(s2.t_start).is_equal(T + 1)
		assert_int(s2.t_ankunft - s2.t_start).is_equal(_schiff(l, l.quellen[0]).t_ankunft - T)
	assert_int(l.fehler.wert).is_equal(2)
	assert_int(l.fehler_schiffe.wert).is_equal(0)


# Gleiche Kette mit dem Folgeplan des Kerns und kleinem Limit: `abfahrt` entsteht erst durch `liegezeit_ende`.
func test_ac60_kette_mit_folgeplan_verschiebt_die_abfahrt_der_groessten_quelle() -> void:
	var l: Last3500Schiffe = Last3500Schiffe.bauen(6, 1, 11, true)
	var r: Dictionary = l.sekunde_laufen(T)
	assert_int(_phase(r, 20)).is_equal(6)
	assert_int(_phase(r, 30)).is_equal(5)
	assert_int(r["verschoben"] as int).is_equal(1)
	assert_int(l.fehler.wert).is_equal(1)
	l.sekunde_laufen(T + 1)
	assert_int(_schiff(l, l.quellen[5]).t_start).is_equal(T + 1)
	assert_int(_schiff(l, l.quellen[0]).t_start).is_equal(T)
