## Prüft den Abschnitt `fracht` Version 1 am echten Kern mit Fake-Speicher (Fracht Story 003,
## ADR-0005 §2, ADR-0002 §8, GDD Regel 13, AC-45 Inhalt, AC-47).
##
## Abweichung zum GDD: Es gibt keinen eigenen Fehlerzähler F; Fracht meldet über den FehlerPort an
## E des Kerns (ADR-0005 §13). "F bleibt 0" wird als `fehler_wert() == 0` geprüft.
extends GdUnitTestSuite


class Aufbau extends RefCounted:
	var sz: SzFabrik.SzAufbau
	var kern: Kern
	var haus: Fracht


func _bauen() -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.sz = SzFabrik.sz_bauen()
	a.haus = Fracht.new(KernEinstellungen.new(), FrachtRegeln.new())
	a.kern = Kern.new(a.sz.uhr, a.sz.scheibe, a.sz.speicher, a.sz.regeln, null, KernEinstellungen.new())
	var vorgaben: Dictionary = {&"fracht": a.haus, a.sz.termine.schluessel(): a.sz.termine}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		a.kern.modul_registrieren(system)
	a.kern.api_anmelden(&"fracht", &"FrachtApi", a.haus.api())
	a.kern.api_anmelden(&"engpass", &"EngpassApi", EngpassDouble.new())
	a.kern.api_anmelden(&"wirtschaft", &"WirtschaftApi", WaDouble.new())
	assert_bool(a.kern.starten()).is_true()
	return a


# Füllt jede Gruppe des Abschnitts, auch Ladungen in nicht aufsteigender Einfügereihenfolge.
func _fuellen(z: FrachtZustand) -> void:
	z.aufkommen_setzen(5, 120)
	z.aufkommen_setzen(2, 80)
	z.anziehung_setzen(5, 300)
	z.anziehung_setzen(3, 40)
	z.faktor_setzen(5, 2000, 90000)
	z.faktor_setzen(2, 500, 50000)
	z.ladung_anlegen(5, 2, 12, 0, 5, 100)
	z.ladung_anlegen(2, 5, 7, 1, 2, 50)
	var fahrend: Ladung = z.ladung_anlegen(2, 3, 9, 1, 0, 60)
	fahrend.lade_hafen = 2
	z.index_n_setzen(5, 4)
	z.index_n_setzen(2, 9)
	z.bedient_setzen(8388609, true)
	z.bedient_setzen(8388608, true)
	z.abgeliefert_buchen(1, 3, 20)
	z.abgeliefert_buchen(0, 5, 4)
	z.abgeliefert_buchen(1, 2, 6)


func _schreiben(haus: Fracht) -> AbschnittSchreiber:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	haus.abschnitt_schreiben(s)
	return s


func _summe(a: Aufbau) -> String:
	var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(a.kern.abschnitte_schreiben())
	assert_bool(e.ok).is_true()
	return e.als_text()


func _bytes(haus: Fracht) -> PackedByteArray:
	var e: WertbaumKodierer.Ergebnis = _schreiben(haus).kodieren()
	assert_bool(e.ok).is_true()
	return e.bytes


# Stand mit allen Abschnitten der Module von `quelle`; `fracht` lässt sich danach ändern.
func _stand(quelle: Aufbau) -> LadeStand:
	var stand: LadeStand = LadeStand.new()
	for s: AbschnittSchreiber in quelle.kern.abschnitte_schreiben():
		stand.abschnitte[String(s.schluessel)] = LadeStand.Abschnitt.new(s.version, s.werte())
	stand.kopf.spielzeit_s = 60
	stand.kopf.journal_basis = 1
	stand.log_ende = 0
	return stand


func _laden(a: Aufbau, stand: LadeStand) -> void:
	Laden.new(a.sz.speicher).platz_sichern({"x": [1]}, PlatzKopf.new(), 0)
	a.sz.uhr.vorwaerts(60)
	assert_bool(a.kern.laden_starten(func() -> LadeStand: return stand)).is_true()


# AC-45: Version und Reihenfolge
func test_ac45_version_1_und_abschnitt_unter_schluessel_fracht() -> void:
	var a: Aufbau = _bauen()
	assert_int(a.haus.version()).is_equal(1)
	var schluessel: Array[StringName] = []
	for s: AbschnittSchreiber in a.kern.abschnitte_schreiben():
		schluessel.append(s.schluessel)
	assert_bool(schluessel.has(&"fracht")).is_true()


# AC-45: leerer Zustand
func test_ac45_leerer_zustand_schreibt_acht_nullen_und_liest_zurueck() -> void:
	var haus: Fracht = Fracht.new(KernEinstellungen.new(), FrachtRegeln.new())
	var werte: Array = _schreiben(haus).werte()
	assert_array(werte).is_equal([0, 0, 0, 0, 0, 0, 0, 0])
	var frisch: Fracht = Fracht.new(KernEinstellungen.new(), FrachtRegeln.new())
	assert_bool(frisch.abschnitt_lesen(AbschnittLeser.new(werte), 1)).is_true()
	assert_int(frisch.zustand().ladungen_anzahl()).is_equal(0)


# AC-45: feste Feldreihenfolge, aufsteigend, Ladungen nach Kennung
func test_ac45_feldreihenfolge_ist_fest_und_aufsteigend() -> void:
	var haus: Fracht = Fracht.new(KernEinstellungen.new(), FrachtRegeln.new())
	_fuellen(haus.zustand())
	var w: Array = _schreiben(haus).werte()
	# Gewichte: Häfen 2, 3, 5.
	assert_array(w.slice(0, 10)).is_equal([3, 2, 80, 0, 3, 0, 40, 5, 120, 300])
	# Faktoren: 2, 5.
	assert_array(w.slice(10, 17)).is_equal([2, 2, 500, 50000, 5, 2000, 90000])
	# Kennungszähler: 2 -> 2, 5 -> 1.
	assert_array(w.slice(17, 22)).is_equal([2, 2, 2, 5, 1])
	# Index: 2 -> 9, 5 -> 4.
	assert_array(w.slice(22, 27)).is_equal([2, 2, 9, 5, 4])
	# Ladungen: Kennung (2,0), (2,1), (5,0).
	assert_int(w[27]).is_equal(3)
	assert_array(w.slice(28, 37)).is_equal([2, 0, 2, 5, 7, 1, 2, 50, 0])
	assert_array(w.slice(37, 46)).is_equal([2, 1, 2, 3, 9, 1, 0, 60, 2])
	assert_array(w.slice(46, 55)).is_equal([5, 0, 5, 2, 12, 0, 5, 100, 0])
	# Bediente Linien, gesamt, heute.
	assert_array(w.slice(55, 58)).is_equal([2, 8388608, 8388609])
	assert_array(w.slice(58, 63)).is_equal([2, 0, 4, 1, 26])
	assert_array(w.slice(63, 73)).is_equal([3, 0, 5, 4, 1, 2, 6, 1, 3, 20])
	assert_int(w.size()).is_equal(73)
	for v: Variant in w:
		assert_int(typeof(v)).is_equal(TYPE_INT)


# AC-45: kein Wegplan im Abschnitt (alle Werte sind Ganzzahlen, keine Liste, keine Tabelle).
func test_ac45_abschnitt_hat_keinen_wegplan() -> void:
	var haus: Fracht = Fracht.new(KernEinstellungen.new(), FrachtRegeln.new())
	_fuellen(haus.zustand())
	for v: Variant in _schreiben(haus).werte():
		assert_bool(v is int).is_true()
	var quelle: String = FileAccess.get_file_as_string("res://src/systeme/fracht/fracht.gd")
	var rumpf: String = quelle.substr(quelle.find("func abschnitt_schreiben"),
			quelle.find("func abschnitt_lesen") - quelle.find("func abschnitt_schreiben"))
	assert_bool(rumpf.contains("wegplan")).is_false()


# AC-45: frische Instanz liefert denselben Zustand und dieselbe Prüfsumme.
func test_ac45_frische_instanz_liefert_denselben_zustand_und_dieselbe_pruefsumme() -> void:
	var quelle: Aufbau = _bauen()
	_fuellen(quelle.haus.zustand())
	var summe: String = _summe(quelle)
	var a: Aufbau = _bauen()
	_laden(a, _stand(quelle))
	assert_str(String(a.kern.lade_grund())).is_empty()
	assert_str(String(a.kern.zustand())).is_not_equal("laden")
	assert_str(_summe(a)).is_equal(summe)
	assert_bool(_bytes(a.haus) == _bytes(quelle.haus)).is_true()
	var z: FrachtZustand = a.haus.zustand()
	assert_int(z.ladungen_anzahl()).is_equal(3)
	assert_int(z.wartende().size()).is_equal(2)
	assert_int(z.fahrende().size()).is_equal(1)
	assert_int(z.fahrende()[0].lade_hafen).is_equal(2)
	assert_int(z.faktor_pm(5)).is_equal(2000)
	assert_int(z.faktor_ende_s(5)).is_equal(90000)
	assert_int(z.naechster_kennungszaehler(2)).is_equal(2)
	assert_int(z.index_n(2)).is_equal(9)
	assert_array(z.bediente_linien()).is_equal([8388608, 8388609])
	assert_int(z.abgeliefert_gesamt(1)).is_equal(26)
	assert_int(z.abgeliefert_heute(1, 3)).is_equal(20)
	assert_int(z.aufkommen(5)).is_equal(120)
	assert_int(z.anziehung(3)).is_equal(40)
	assert_int(a.kern.fehler_wert()).is_equal(0)


# AC-47: Abschnitt fehlt -> Laden scheitert wie Regel 12 (Abschnitt eines Systems fehlt), F bleibt 0.
func test_ac47_fehlender_abschnitt_laesst_das_laden_scheitern() -> void:
	var quelle: Aufbau = _bauen()
	_fuellen(quelle.haus.zustand())
	var stand: LadeStand = _stand(quelle)
	stand.abschnitte.erase("fracht")
	var a: Aufbau = _bauen()
	var summe: String = _summe(a)
	_laden(a, stand)
	assert_str(String(a.kern.zustand())).is_equal("laden")
	assert_str(String(a.kern.lade_grund())).is_equal("abschnitt_fehlt")
	assert_int(a.haus.zustand().ladungen_anzahl()).is_equal(0)
	assert_str(_summe(a)).is_equal(summe)
	assert_int(a.kern.fehler_wert()).is_equal(0)


# AC-47: Version 2 -> Fracht lehnt ab, Laden scheitert, nichts ändert sich, F bleibt 0.
func test_ac47_version_2_laesst_das_laden_scheitern() -> void:
	var quelle: Aufbau = _bauen()
	_fuellen(quelle.haus.zustand())
	var stand: LadeStand = _stand(quelle)
	var alt: LadeStand.Abschnitt = stand.abschnitte["fracht"]
	stand.abschnitte["fracht"] = LadeStand.Abschnitt.new(2, alt.werte)
	var a: Aufbau = _bauen()
	var summe: String = _summe(a)
	_laden(a, stand)
	assert_str(String(a.kern.zustand())).is_equal("laden")
	assert_str(String(a.kern.lade_grund())).is_equal("abschnitt_unlesbar")
	assert_int(a.haus.zustand().ladungen_anzahl()).is_equal(0)
	assert_str(_summe(a)).is_equal(summe)
	assert_int(a.kern.fehler_wert()).is_equal(0)


func test_version_0_und_2_lehnt_abschnitt_lesen_mit_false_ab() -> void:
	var haus: Fracht = Fracht.new(KernEinstellungen.new(), FrachtRegeln.new())
	var werte: Array = _schreiben(haus).werte()
	assert_bool(haus.abschnitt_lesen(AbschnittLeser.new(werte), 0)).is_false()
	assert_bool(haus.abschnitt_lesen(AbschnittLeser.new(werte), 2)).is_false()
	assert_bool(haus.abschnitt_lesen(AbschnittLeser.new(werte), 1)).is_true()


# Fehlerhafte Formen: false, der eigene Zustand bleibt.
func test_formfehler_geben_false_und_lassen_den_zustand_unberuehrt() -> void:
	var quelle: Fracht = Fracht.new(KernEinstellungen.new(), FrachtRegeln.new())
	_fuellen(quelle.zustand())
	var gut: Array = _schreiben(quelle).werte()
	var haus: Fracht = Fracht.new(KernEinstellungen.new(), FrachtRegeln.new())
	haus.zustand().aufkommen_setzen(9, 1)
	var vorher: PackedByteArray = _bytes(haus)
	var kaputt: Array[Array] = []
	kaputt.append(gut.slice(0, gut.size() - 1))                        # zu kurz
	kaputt.append(gut + [0])                                           # Rest am Ende
	var absteigend: Array = gut.duplicate()
	absteigend[1] = 9                                                  # Hafen 9 vor 3, 5
	kaputt.append(absteigend)
	var negativ: Array = gut.duplicate()
	negativ[2] = -1                                                    # aufkommen < 0
	kaputt.append(negativ)
	var null_menge: Array = gut.duplicate()
	null_menge[32] = 0                                                 # menge der ersten Ladung
	kaputt.append(null_menge)
	var text_statt_zahl: Array = gut.duplicate()
	text_statt_zahl[0] = "3"
	kaputt.append(text_statt_zahl)
	var negative_zahl: Array = gut.duplicate()
	negative_zahl[0] = -3
	kaputt.append(negative_zahl)
	for werte: Array in kaputt:
		assert_bool(haus.abschnitt_lesen(AbschnittLeser.new(werte), 1)).is_false()
		assert_bool(_bytes(haus) == vorher).is_true()
