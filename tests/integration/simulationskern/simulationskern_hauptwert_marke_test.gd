## Hauptwert sichern und Marke `zwischenstand_hier` (Story 038): AC-68, AC-72, AC-76 und die Reihenfolge der
## Schritte 1 bis 6 beim ersten Eingriff. Der Aufzeichnungs-Nachweis ([FensterAufbau.Aufzeichnung]) merkt
## sich Aufrufe samt dem Wert des Hauptverlaufs im Moment des Aufrufs.
extends GdUnitTestSuite

const T: int = 100000

var _a: FensterAufbau


func before_test() -> void:
	_a = FensterAufbau.bauen(T)


func _max() -> int:
	return _a.b[&"fenster_max_s"]


func _pause() -> int:
	return _a.b[&"besuch_pause_s"]


func _senden(a: FensterAufbau, eingriff: bool, uhr_s: int) -> PruefErgebnis:
	var ergebnis: PruefErgebnis = a.zwischenstand.senden(FensterAufbau.kommando(eingriff), uhr_s)
	assert_bool(ergebnis.angenommen).is_true()
	return ergebnis


func _eintraege(a: FensterAufbau, anzahl: int) -> Array[JournalWiedergabe.Eintrag]:
	var liste: Array[JournalWiedergabe.Eintrag] = []
	for i: int in anzahl:
		liste.append(JournalWiedergabe.Eintrag.aus_kommando(i, 1, a.verlauf.log.eintrag(i)))
	return liste


func _auftrag(eingriff_id: int, t_ende: int) -> KontrollAuftrag:
	var auftrag: KontrollAuftrag = KontrollAuftrag.new()
	auftrag.t_z = T
	auftrag.eingriff_id = eingriff_id
	auftrag.halt = HaltMarke.new()
	auftrag.halt.t_s = t_ende
	auftrag.halt.vor_log_index = -1
	return auftrag


# Ein geladener Platz: Verlauf als Kopie des Standes bei T, vor allen Eingriffen.
func _platz_aufbau(platz: KernFork) -> FensterAufbau:
	var n: FensterAufbau = FensterAufbau.bauen_auf(platz.als_verlauf(), platz.kommandos as KommandoDienst, _a.speicher)
	n.besuch.laden(T, -1)
	return n


func test_schritte_1_bis_6_beim_ersten_eingriff_und_weitere_eingriffe_lassen_2_und_3_aus() -> void:
	_a.besuch.oeffnen_feststellen(T)
	_senden(_a, true, T)
	assert_array(_a.nachweis.aufrufe).contains_exactly(["zwischenstand:%d:0" % T, "kommando:0:%d" % T, "grenze"])
	_a.nachweis.aufrufe.clear()
	_a.zwischenstand.rechnen_bis(T + 10)
	_senden(_a, true, T + 10)
	assert_array(_a.nachweis.aufrufe).contains_exactly(["kommando:1:%d" % (T + 10), "grenze"])
	assert_int(_a.verwaltung.zwischenstand_anzahl()).is_equal(1)


func test_marke_traegt_fenster_max_im_journal_eintrag_des_ersten_eingriffs_nur() -> void:
	_a.besuch.oeffnen_feststellen(T)
	_senden(_a, true, T)
	_a.zwischenstand.rechnen_bis(T + 10)
	_senden(_a, true, T + 10)
	assert_int(_a.verlauf.log.eintrag(0).nutzdaten[ZwischenstandAblauf.NUTZ_MARKE]).is_equal(_max())
	assert_bool(_a.verlauf.log.eintrag(1).nutzdaten.has(ZwischenstandAblauf.NUTZ_MARKE)).is_false()


func test_abgelehntes_kommando_legt_keinen_zwischenstand_an() -> void:
	var k: Kommando = FensterAufbau.kommando(true)
	k.art = &"unbekannte_art"
	assert_bool(_a.zwischenstand.senden(k, T).angenommen).is_false()
	assert_int(_a.verwaltung.zwischenstand_anzahl()).is_equal(0)
	assert_array(_a.nachweis.aufrufe).is_empty()


func test_ac68_neuer_eingriff_eines_spaeteren_besuchs_sichert_den_wert_ohne_ihn_gleich_dem_neuen_zwischenstand() -> void:
	# Arrange: Eingriff X1 im ersten Besuch (Wert 10), zweiter Besuch nach der Pause
	_a.besuch.oeffnen_feststellen(T)
	_senden(_a, true, T)
	var spaeter: int = T + _pause()
	_a.zwischenstand.rechnen_bis(spaeter)
	assert_bool(_a.besuch.oeffnen_feststellen(spaeter)).is_true()
	_a.nachweis.aufrufe.clear()
	_a.nachweis.werte.clear()
	# Act: neuer Eingriff X in einem späteren Besuch
	_senden(_a, true, spaeter)
	# Assert: Hauptwert (ohne X) gleicht dem Wert des neuen Zwischenstands; X wirkt erst danach
	assert_array(_a.nachweis.aufrufe).contains_exactly(["fensterende:%d:1" % spaeter, "zwischenstand:%d:1" % spaeter,
			"kommando:1:%d" % spaeter, "grenze"])
	assert_array(_a.nachweis.werte).contains_exactly([10, 10])
	assert_int(_a.wert()).is_equal(20)


func test_ac72_neuladen_ohne_neuen_platz_legt_den_zwischenstand_vor_dem_ersten_eingriff_neu_an() -> void:
	# Arrange: Platz vor dem Besuch, zwei Eingriffe, der erste trägt die Marke
	_a.besuch.oeffnen_feststellen(T)
	var platz: KernFork = KernFork.erzeugen(&"platz", KernFork.KEIN_ERSATZ, _a.verlauf)
	_senden(_a, true, T)
	_a.zwischenstand.rechnen_bis(T + 30)
	_senden(_a, true, T + 30)
	_a.zwischenstand.rechnen_bis(T + 100)
	_a.verwaltung.auftrag_ablegen(_auftrag(1, T + 100))
	# Act: Neuladen, Wiedergabe des Journals
	var n: FensterAufbau = _platz_aufbau(platz)
	assert_int(n.zwischenstand.wiedergeben(_eintraege(_a, 2), 0, 1)).is_equal(2)
	n.verwaltung.auftrag_ablegen(_auftrag(1, T + 100))
	# Assert: gleicher Zwischenstand (t_z, Log-Index, Prüfsumme) und gleiches Kontrollergebnis
	assert_array(n.verwaltung.abdruck()).is_equal(_a.verwaltung.abdruck())
	assert_int(n.verwaltung.zwischenstand_anzahl()).is_equal(1)
	assert_array(n.nachweis.aufrufe).contains_exactly(["zwischenstand:%d:0" % T])
	var live: Kontrollverlauf = _a.verwaltung.versuch_starten(T, 1, _a.verlauf.log)
	var neu: Kontrollverlauf = n.verwaltung.versuch_starten(T, 1, n.verlauf.log)
	assert_bool(live.rechnen(_auftrag(1, T + 100).halt)).is_true()
	assert_bool(neu.rechnen(_auftrag(1, T + 100).halt)).is_true()
	assert_int(neu.fork().zustand_pruefsumme()).is_equal(live.fork().zustand_pruefsumme())


func test_ac76_fenster_der_wiedergabe_endet_mit_dem_wert_der_marke_und_sichert_den_gleichen_hauptwert() -> void:
	# Arrange: Lauf ohne Neuladen: X1 bei T, Kommandos eine Sekunde vor und nach der Grenze
	_a.besuch.oeffnen_feststellen(T)
	var platz: KernFork = KernFork.erzeugen(&"platz", KernFork.KEIN_ERSATZ, _a.verlauf)
	var grenze: int = T + _max()
	_senden(_a, true, T)
	_a.zwischenstand.rechnen_bis(grenze - 1)
	_senden(_a, false, grenze - 1)
	assert_bool(_a.zwischenstand.rechnen_bis(grenze + 1)).is_true()
	_senden(_a, false, grenze + 1)
	var erwartet: int = _a.nachweis.fensterende_wert
	assert_array(_a.nachweis.aufrufe).contains(["fensterende:%d:-1" % grenze])
	# Act: Neuladen mit geänderter Klasse-B-Datei (fenster_max_s = 100) und Nachholen bis hinter die Grenze
	var n: FensterAufbau = _platz_aufbau(platz)
	n.zwischenstand = ZwischenstandAblauf.new(n.verlauf, n.dienst, n.verwaltung, n.nachweis, LesesichtRegister.new(),
			n.besuch, n.fenster, 100)
	assert_int(n.zwischenstand.wiedergeben(_eintraege(_a, 3), 0, 1)).is_equal(3)
	assert_int(n.fenster.grenze_s()).is_equal(grenze)
	assert_bool(n.zwischenstand.rechnen_bis(grenze + 1)).is_true()
	# Assert: Fenster endet an t0 + Wert aus der Marke; gesicherter Hauptwert gleicht dem Lauf ohne Neuladen (11)
	assert_array(n.nachweis.aufrufe).contains(["fensterende:%d:-1" % grenze])
	assert_int(n.nachweis.fensterende_wert).is_equal(erwartet)
	assert_int(erwartet).is_equal(11)
