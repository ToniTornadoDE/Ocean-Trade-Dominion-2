## Prüft den Zustandsabschnitt `ereignisse` v1 (Ereignisse Story 006; GDD Regel 12, AC-19; Sprint 17 V2: F als Zahl).
extends GdUnitTestSuite

const S: int = 1794096000
const W: int = 8388608 + 4194304
const F_ZWEI: int = 2


func _haus() -> Ereignisse:
	return Ereignisse.new(KernEinstellungen.new(), null)


func _eintrag(kennung: int, hafen: int, anlass: StringName, faktor: int, beginn: int, dauer: int, zustand: int) -> Dictionary:
	return {"kennung": kennung, "hafen": hafen, "anlass": String(anlass), "faktor": faktor, "beginn": beginn,
			"dauer": dauer, "zustand": zustand}


# Zustand nach AC-10, über `ereignisse_setzen` hergestellt (Einträge bewusst in ungeordneter Reihenfolge).
func _nach_ac10(f: int = 0) -> Ereignisse:
	var e: KernEinstellungen = KernEinstellungen.new()
	e.testbau = true
	e.einfrieren()
	var seams: EreignisseSeams = EreignisseSeams.new(e)
	var liste: Array[Dictionary] = [
		_eintrag(5, 9, &"hafenstreik", 550, S + 176400, 172800, EreignisEintrag.ANGEKUENDIGT),
		_eintrag(3, 2, &"ernte", 1600, S + 90000, 86400, EreignisEintrag.AKTIV),
		_eintrag(2, 1, &"zollstreit", 700, S + 80000, 86400, EreignisEintrag.ANGEKUENDIGT),
		_eintrag(4, 3, &"hafenmesse", 1400, S + 100000, 86400, EreignisEintrag.BEENDET),
	]
	assert_bool(seams.ereignisse_setzen(6, S + 103550, liste, f)).is_true()
	var haus: Ereignisse = _haus()
	haus.zustand().quelle = W
	var z: EreignisseZustand = EreignisseZustand.aus_seams(seams, W)
	haus.zustand().k = z.k
	haus.zustand().naechste_planung = z.naechste_planung
	haus.zustand().eintraege_ersetzen(z.eintraege())
	for i: int in f:
		haus.kommando_anwenden(Kommando.new())
	return haus


func _werte(haus: Fachsystem) -> Array:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	haus.abschnitt_schreiben(s)
	return s.werte()


# AC-19: Version 1, quelle W, k 6, nächste Planung, vier Ereignisse nach Kennung aufsteigend, F.
func test_ac19_abschnitt_traegt_alle_felder_in_fester_reihenfolge() -> void:
	var haus: Ereignisse = _nach_ac10(F_ZWEI)
	assert_int(haus.version()).is_equal(1)
	assert_that(haus.schluessel()).is_equal(&"ereignisse")
	var w: Array = _werte(haus)
	assert_array(w).is_equal([W, 6, S + 103550, 4,
			2, 1, "zollstreit", 700, S + 80000, 86400, 0,
			3, 2, "ernte", 1600, S + 90000, 86400, 1,
			4, 3, "hafenmesse", 1400, S + 100000, 86400, 2,
			5, 9, "hafenstreik", 550, S + 176400, 172800, 0,
			F_ZWEI])


# Rundlauf: schreiben, in frische Instanz lesen, erneut schreiben ergibt dieselben Werte und Bytes.
func test_rundlauf_schreiben_lesen_schreiben_bitgleich() -> void:
	var a: Ereignisse = _nach_ac10()
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	a.abschnitt_schreiben(s)
	var b: Ereignisse = _haus()
	assert_bool(b.abschnitt_lesen(AbschnittLeser.new(s.werte()), 1)).is_true()
	var s2: AbschnittSchreiber = AbschnittSchreiber.new()
	b.abschnitt_schreiben(s2)
	assert_array(s2.werte()).is_equal(s.werte())
	var k1: WertbaumKodierer.Ergebnis = s.kodieren()
	var k2: WertbaumKodierer.Ergebnis = s2.kodieren()
	assert_bool(k1.ok and k2.ok).is_true()
	assert_array(k2.bytes).is_equal(k1.bytes)
	assert_that(b.zustand().eintrag(5).anlass).is_equal(&"hafenstreik")
	assert_int(b.zustand().eintrag(3).zustand).is_equal(EreignisEintrag.AKTIV)
	assert_int(b.zustand().quelle).is_equal(W)


# V2: F = 2 übersteht Schreiben, Lesen und kopieren().
func test_f_zwei_uebersteht_schreiben_lesen_und_kopieren() -> void:
	var a: Ereignisse = _nach_ac10(F_ZWEI)
	assert_int(a.fehlerzaehler()).is_equal(F_ZWEI)
	var b: Ereignisse = _haus()
	assert_bool(b.abschnitt_lesen(AbschnittLeser.new(_werte(a)), 1)).is_true()
	assert_int(b.fehlerzaehler()).is_equal(F_ZWEI)
	var kopie: Fachsystem = b.kopieren()
	assert_int(kopie.fehlerzaehler()).is_equal(F_ZWEI)
	assert_array(_werte(kopie)).is_equal(_werte(a))


# Die Kopie ist tief: Änderungen am Original erreichen sie nicht.
func test_kopieren_ist_tief() -> void:
	var a: Ereignisse = _nach_ac10(F_ZWEI)
	var vorher: Array = _werte(a)
	var kopie: Ereignisse = a.kopieren() as Ereignisse
	a.zustand().eintrag(5).faktor = 1
	a.zustand().k = 99
	a.zustand().eintrag_setzen(EreignisEintrag.new())
	assert_array(_werte(kopie)).is_equal(vorher)
	assert_object(kopie.zustand().eintrag(5)).is_not_same(a.zustand().eintrag(5))


# Unbekannte Version liefert false und lässt den Zustand unverändert.
func test_unbekannte_version_false_zustand_unveraendert() -> void:
	var a: Ereignisse = _nach_ac10(F_ZWEI)
	var b: Ereignisse = _nach_ac10()
	var vorher: Array = _werte(b)
	assert_bool(b.abschnitt_lesen(AbschnittLeser.new(_werte(a)), 2)).is_false()
	assert_bool(b.abschnitt_lesen(AbschnittLeser.new(_werte(a)), 0)).is_false()
	assert_array(_werte(b)).is_equal(vorher)


# Beschädigte Abschnitte scheitern und lassen den Zustand unverändert.
func test_beschaedigte_abschnitte_scheitern_ohne_wirkung() -> void:
	var gut: Array = _werte(_nach_ac10(F_ZWEI))
	var b: Ereignisse = _nach_ac10()
	var vorher: Array = _werte(b)
	var faelle: Array[Array] = []
	faelle.append(gut.slice(0, gut.size() - 1))
	faelle.append(gut.slice(0, 8))
	faelle.append(gut + [7])
	var falsche_art: Array = gut.duplicate()
	falsche_art[6] = 5
	faelle.append(falsche_art)
	var schlechter_zustand: Array = gut.duplicate()
	schlechter_zustand[10] = 3
	faelle.append(schlechter_zustand)
	var unsortiert: Array = gut.duplicate()
	unsortiert[11] = 1
	faelle.append(unsortiert)
	var negatives_f: Array = gut.duplicate()
	negatives_f[gut.size() - 1] = -1
	faelle.append(negatives_f)
	var zu_lang: Array = gut.duplicate()
	zu_lang[3] = 9
	faelle.append(zu_lang)
	for fall: Array in faelle:
		assert_bool(b.abschnitt_lesen(AbschnittLeser.new(fall), 1)).is_false()
		assert_array(_werte(b)).is_equal(vorher)


# Leerer Zustand: Rundlauf ohne Ereignisse.
func test_leerer_zustand_rundlauf() -> void:
	var a: Ereignisse = _haus()
	var w: Array = _werte(a)
	assert_array(w).is_equal([0, 0, 0, 0, 0])
	var b: Ereignisse = _haus()
	assert_bool(b.abschnitt_lesen(AbschnittLeser.new(w), 1)).is_true()
	assert_array(_werte(b)).is_equal(w)
