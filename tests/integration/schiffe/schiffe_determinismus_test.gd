## Prüft Determinismus, Nachholen sowie Speichern und Laden im Standardszenario `SR` (Schiffe Story 031, GDD AC-43
## bis AC-45; ADR-0001, ADR-0008 §4). Die Story schreibt keine Produktionslogik. Das echte Liniennetz und das echte
## Schiffe-System laufen über [SrLauf] mit der echten [EreignisWarteschlange]; Fracht und Engpass sind Doubles.
## Der Web-Teil von AC-43 (Chromium, Safari) gehört dem Golden-Run des Hosts und fehlt hier.
extends GdUnitTestSuite


# Rechnet `SR` in einem Stück bis zum Ende nach Tag 6 (Nachholen).
func _nachholen(umgekehrt: bool = false) -> SrLauf:
	var a: SrLauf = SrLauf.bauen(umgekehrt)
	a.kommandos_planen()
	a.bis(SrLauf.ENDE_S)
	return a


# Rechnet `SR` sekundenweise (live).
func _live() -> SrLauf:
	var a: SrLauf = SrLauf.bauen()
	a.kommandos_planen()
	for t: int in range(SrLauf.T, SrLauf.ENDE_S + 1):
		a.bis(t)
	return a


# Rechnet bis Ende Tag 3, speichert, lädt in frische Systeme und rechnet weiter bis zum Ende.
func _mit_speichern_und_laden() -> SrLauf:
	var vor: SrLauf = SrLauf.bauen()
	vor.kommandos_planen()
	vor.bis(SrLauf.TAG3_ENDE_S)
	var stand: Dictionary = vor.speichern()
	var nach: SrLauf = SrLauf.laden(stand, vor.fracht, vor.engpass)
	nach.kommandos_planen(SrLauf.T + 4 * SrLauf.TAG)
	nach.bis(SrLauf.ENDE_S)
	return nach


# AC-43 (headless): zwei Läufe, einer mit umgekehrter Einfügefolge, haben denselben Abschnitt `schiffe`, dasselbe Log
# und dasselbe P; E ist 0.
func test_ac43_umgekehrte_einfuegefolge_gibt_bitgleichen_abschnitt_log_und_p() -> void:
	var a: SrLauf = _nachholen()
	var b: SrLauf = _nachholen(true)
	assert_int(a.fehler()).is_equal(0)
	assert_int(b.fehler()).is_equal(0)
	assert_int(a.protokoll.size()).is_greater(20)
	assert_array(b.abschnittswerte(b.schiffe)).is_equal(a.abschnittswerte(a.schiffe))
	assert_array(b.protokoll).is_equal(a.protokoll)
	assert_array(b.kommando_log.als_wertbaum()).is_equal(a.kommando_log.als_wertbaum())
	assert_str(b.pruefsumme()).is_equal(a.pruefsumme())


# AC-44: sekundenweise live, in einem Stück nachgeholt und mit Speichern und Laden am Ende von Tag 3 gleicht P.
func test_ac44_live_nachholen_und_laden_geben_dasselbe_p() -> void:
	var nachgeholt: SrLauf = _nachholen()
	var live: SrLauf = _live()
	var geladen: SrLauf = _mit_speichern_und_laden()
	assert_str(live.pruefsumme()).is_equal(nachgeholt.pruefsumme())
	assert_str(geladen.pruefsumme()).is_equal(nachgeholt.pruefsumme())
	assert_array(geladen.abschnittswerte(geladen.schiffe)).is_equal(nachgeholt.abschnittswerte(nachgeholt.schiffe))
	assert_int(live.fehler() + geladen.fehler() + nachgeholt.fehler()).is_equal(0)


# Gegenprobe: ohne das Kommando von Tag 4 (`linie_aufloesen`) ändert sich P, der Vergleich unterscheidet also.
func test_ac44_gegenprobe_ohne_aufloesen_aendert_sich_p() -> void:
	var voll: SrLauf = _nachholen()
	var ohne: SrLauf = SrLauf.bauen()
	ohne.kommandos_planen()
	ohne.bis(SrLauf.T + 4 * SrLauf.TAG - 1)
	ohne.bis(SrLauf.ENDE_S - 2 * SrLauf.TAG)
	assert_str(ohne.pruefsumme()).is_not_equal(voll.pruefsumme())


# AC-45 (Szenario): Zustand unter `schiffe`, Version 1, Schiffe aufsteigend nach `quelle`, keine Zufallsziehung.
func test_ac45_zustand_liegt_unter_schiffe_version_1_aufsteigend_ohne_zufall() -> void:
	var a: SrLauf = _nachholen()
	assert_str(String(a.schiffe.schluessel())).is_equal("schiffe")
	assert_int(a.schiffe.version()).is_equal(1)
	var letzte: int = 0
	var alle: Array[Schiff] = a.schiffe.zustand().schiffe()
	assert_int(alle.size()).is_equal(7)
	for s: Schiff in alle:
		assert_int(s.quelle).is_greater(letzte)
		letzte = s.quelle
	assert_bool(a.schiffe.has_method(&"zufall_setzen")).is_false()
	assert_bool(a.schiffe.has_method(&"zufall_ziehen")).is_false()


# AC-45: Ein Fork führt `schiffszahl_setzen` aus; P des Hauptverlaufs bleibt gleich, und der Hauptlauf rechnet danach
# wie der Lauf ohne Fork zu Ende.
func test_ac45_fork_mit_schiffszahl_setzen_laesst_p_des_hauptverlaufs_unveraendert() -> void:
	var referenz: SrLauf = _nachholen()
	var haupt: SrLauf = SrLauf.bauen()
	haupt.kommandos_planen()
	haupt.bis(SrLauf.T + 3 * SrLauf.TAG - 1)
	var vorher: String = haupt.pruefsumme()
	var werte_vorher: Array = haupt.abschnittswerte(haupt.schiffe)
	var fork: SrLauf = haupt.fork()
	var k: Kommando = Kommando.new()
	k.besitzer = SrLauf.BESITZER_SPIELER
	k.art = SrLauf.ART_SCHIFFSZAHL
	k.nutzdaten = {"linie": SrLauf.M, "soll": 1}
	fork.kommando_einreihen(k, haupt.zeit + 1)
	fork.bis(haupt.zeit + SrLauf.TAG)
	assert_int(fork.kommando_log.groesse()).is_equal(1)
	assert_str(fork.pruefsumme()).is_not_equal(vorher)
	assert_str(haupt.pruefsumme()).is_equal(vorher)
	assert_array(haupt.abschnittswerte(haupt.schiffe)).is_equal(werte_vorher)
	haupt.bis(SrLauf.ENDE_S)
	assert_str(haupt.pruefsumme()).is_equal(referenz.pruefsumme())
	assert_int(haupt.fehler()).is_equal(0)


# Letztes AC: Das Kommando-Log trägt die Art als Name `schiffszahl_setzen`, nie als Nummer.
func test_log_traegt_kommandoart_als_name_nie_als_nummer() -> void:
	var a: SrLauf = _nachholen()
	var eintraege: Array = a.kommando_log.als_wertbaum()
	assert_int(eintraege.size()).is_greater_equal(4)
	var namen: Array[String] = []
	for eintrag: Dictionary in eintraege:
		assert_int(typeof(eintrag["art"])).is_equal(TYPE_STRING)
		namen.append(eintrag["art"] as String)
	assert_bool(namen.has("schiffszahl_setzen")).is_true()
	assert_bool(namen.has("takt_setzen")).is_true()
	assert_bool(namen.has("linie_aufloesen")).is_true()
