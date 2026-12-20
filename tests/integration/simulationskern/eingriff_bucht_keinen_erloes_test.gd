## Story simulationskern/070 AC-6 (ADR-0015 Lücke 1): Kein Eingriff bucht in seiner eigenen Wirkung Erlös. Testbau mit
## echtem Kern und echter Wirtschaft ([EchterKernAufbau]); das Kommando läuft über `kommando_senden` und Phase 255.
## `wert_kumuliert(erloes)` der Wirtschaft-Lesesicht ist vor und nach `kommando_anwenden` gleich; sonst gilt Option 1c
## für `erl_ti` und die Story geht an technical-director.
extends GdUnitTestSuite

const TAG_S: int = 86400


func _start() -> EchterKernAufbau:
	var a: EchterKernAufbau = EchterKernAufbau.bauen()
	assert_array(a.startfehler).is_empty()
	assert_bool(a.gruenden()).is_true()
	a.abarbeiten()
	a.bestuecken()
	# Erlöse müssen schon aufgelaufen sein, sonst prüft 0 == 0 nichts.
	a.live(3 * TAG_S, 3600)
	return a


func _sicht(a: EchterKernAufbau) -> WirtschaftLesesicht:
	return (a.system(&"wirtschaft") as Wirtschaft).lesesicht_aufbauen(EchterKernAufbau.BESITZER)


func _kommando(art: StringName, nutz: Dictionary) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = art
	k.besitzer = EchterKernAufbau.BESITZER
	k.nutzdaten = nutz
	return k


func _eingriffe() -> Dictionary:
	var l: int = EchterKernAufbau.LINIE
	return {
		&"takt_setzen": _kommando(Liniennetz.ART_TAKT_SETZEN, {Liniennetz.NUTZ_LINIE: l, Liniennetz.NUTZ_STUFE: 0}),
		&"schiffszahl_setzen": _kommando(SchiffeSystem.ART_SCHIFFSZAHL_SETZEN,
				{SchiffeSystem.NUTZ_LINIE: l, SchiffeSystem.NUTZ_SOLL: 0}),
		&"grundsatz_setzen": _kommando(Engpass.ART_GRUNDSATZ_SETZEN,
				{Engpass.NUTZ_FACH: "am_kai", Engpass.NUTZ_WAHL: "dichter_takt"}),
		&"linie_aufloesen": _kommando(Liniennetz.ART_LINIE_AUFLOESEN, {Liniennetz.NUTZ_LINIE: l}),
	}


# Der Kern wendet ein Kommando erst an, wenn die Spielzeit die Annahmesekunde verlassen hat. Der Test lässt darum
# einen zweiten, bitgleichen Kern ohne Eingriff dieselbe Sekunde rechnen (Kontrolle) und vergleicht den kumulierten
# Erlös beider. Ein Erlös, den der Eingriff in seiner Wirkung bucht, bliebe als Unterschied stehen.
func _erloes_nach_einer_sekunde(a: EchterKernAufbau, eingriff: Kommando) -> int:
	var t: int = _sicht(a).gueltig_ab_s
	if eingriff != null:
		var ergebnis: PruefErgebnis = a.kern.kommando_dienst().kommando_senden(eingriff)
		assert_bool(ergebnis.angenommen).override_failure_message(
				"%s nicht angenommen: %s" % [eingriff.art, ergebnis.grund]).is_true()
	a.live(1, 1)
	assert_int(a.kern.fehler_wert()).override_failure_message("%s: E=%d %s" % [
			eingriff.art if eingriff != null else &"ohne", a.kern.fehler_wert(), a.kern.erster_fehler_art()]).is_equal(0)
	return _sicht(a).wert_kumuliert(WirtschaftLesesicht.ART_ERLOES, t)


func test_ac6_kein_eingriff_aendert_den_kumulierten_erloes() -> void:
	var eingriffe: Dictionary = _eingriffe()
	for name: StringName in eingriffe:
		var kontrolle: EchterKernAufbau = _start()
		var erloes_vorher: int = _sicht(kontrolle).wert_kumuliert(WirtschaftLesesicht.ART_ERLOES,
				_sicht(kontrolle).gueltig_ab_s)
		assert_int(erloes_vorher).is_greater(0)
		var ohne: int = _erloes_nach_einer_sekunde(kontrolle, null)
		var a: EchterKernAufbau = _start()
		var mit: int = _erloes_nach_einer_sekunde(a, eingriffe[name] as Kommando)
		assert_int(mit).override_failure_message("Eingriff %s bucht Erlös" % name).is_equal(ohne)
		# Der Eingriff hat gewirkt; sonst bewiese die Gleichheit nichts.
		match name:
			&"takt_setzen":
				assert_int((a.system(&"liniennetz") as Liniennetz).zustand().linie(EchterKernAufbau.LINIE).takt_stufe).is_equal(0)
			&"schiffszahl_setzen":
				assert_int(SchiffszahlPruefung.zugeteilt((a.system(&"schiffe") as SchiffeSystem).zustand(),
						EchterKernAufbau.LINIE)).is_equal(0)
			&"grundsatz_setzen":
				assert_str(String((a.system(&"engpass") as Engpass).zustand().grundsaetze(
						EchterKernAufbau.BESITZER).am_kai)).is_equal("dichter_takt")
			&"linie_aufloesen":
				assert_int((a.system(&"liniennetz") as Liniennetz).zustand().linie(EchterKernAufbau.LINIE).status).is_equal(
						Linie.Status.AUFGELOEST)


# Käufe: Die Kaufkommandos fehlen noch; `kauf_buchen` bucht als Zeile KAUF und lässt den Erlös unberührt.
func test_ac6_kauf_buchen_aendert_den_erloes_nicht() -> void:
	var a: EchterKernAufbau = _start()
	var w: Wirtschaft = a.system(&"wirtschaft") as Wirtschaft
	var vorher: WirtschaftLesesicht = _sicht(a)
	var t: int = vorher.gueltig_ab_s
	var erloes_vorher: int = vorher.wert_kumuliert(WirtschaftLesesicht.ART_ERLOES, t)
	# Art 1: „andere Arten“ (Linie, Kai, Region); Art Schiff mit der Klasse des Aufbaus.
	assert_bool(w.kauf_buchen(EchterKernAufbau.BESITZER, 1, 1, 0)).is_true()
	assert_bool(w.kauf_buchen(EchterKernAufbau.BESITZER, 1, Wirtschaft.KAUF_ART_SCHIFF,
			EchterKernAufbau.KLASSE_K)).is_true()
	assert_int(_sicht(a).wert_kumuliert(WirtschaftLesesicht.ART_ERLOES, t)).is_equal(erloes_vorher)
