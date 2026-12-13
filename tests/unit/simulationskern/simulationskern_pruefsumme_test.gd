## Prüft die Prüfsumme des Simulationszustands (Story 014, GDD Formel `pruefsumme`,
## Regel 10 und 26, AC-16 und AC-17).
extends GdUnitTestSuite

const SUMME_LEER: int = 2147483649  # 2^31 + 1


func _abschnitt(schluessel: StringName, version: int, werte: Array) -> AbschnittSchreiber:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	s.schluessel = schluessel
	s.version = version
	for wert: Variant in werte:
		s.ganzzahl(wert)
	return s


func _zustand() -> Array[AbschnittSchreiber]:
	var liste: Array[AbschnittSchreiber] = []
	liste.append(_abschnitt(&"kern", 1, [0, 12]))
	liste.append(_abschnitt(&"identitaet", 1, [3, 4]))
	liste.append(_abschnitt(&"schiffe", 2, [-5, 9]))
	return liste


func _summe(abschnitte: Array[AbschnittSchreiber]) -> int:
	var ergebnis: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(abschnitte)
	assert_bool(ergebnis.ok).is_true()
	return ergebnis.wert


func test_h1_von_5_und_7_ist_1431104176() -> void:
	# AC-16
	assert_int(Pruefsumme.h1(PackedInt64Array([5, 7]))).is_equal(1431104176)
	assert_int(Pruefsumme.h1(PackedInt64Array([5]))).is_equal(1000008)


func test_leere_wortfolge_ergibt_2_hoch_31_plus_1() -> void:
	# AC-16
	assert_int(Pruefsumme.ueber_woerter(PackedInt64Array())).is_equal(SUMME_LEER)
	assert_int(Pruefsumme.ueber_abschnitte([] as Array[AbschnittSchreiber]).wert).is_equal(SUMME_LEER)


func test_zwei_worte_geben_h1_mal_2_hoch_31_plus_h2() -> void:
	# AC-16: Aufbau der Summe
	var summe: int = Pruefsumme.ueber_woerter(PackedInt64Array([5, 7]))

	assert_int(summe >> 31).is_equal(1431104176)
	assert_int(summe & 0x7FFFFFFF).is_equal(Pruefsumme.h2(PackedInt64Array([5, 7])))
	assert_int(summe).is_between(0, 1 << 62)


func test_aenderung_eines_einzelnen_worts_aendert_die_summe() -> void:
	# AC-16: 64 Wörter, jedes einzeln geändert
	var woerter: PackedInt64Array = PackedInt64Array()
	for i: int in 64:
		woerter.append(i * 67108859 + 3)
	var basis: int = Pruefsumme.ueber_woerter(woerter)

	for i: int in 64:
		var geaendert: PackedInt64Array = woerter.duplicate()
		geaendert[i] = (geaendert[i] + 1) & 0xFFFFFFFF
		assert_int(Pruefsumme.ueber_woerter(geaendert)).is_not_equal(basis)


func test_woerter_teilen_int_in_zwei_32_bit_worte_niederwertig_zuerst() -> void:
	var kodiert: WertbaumKodierer.Ergebnis = WertbaumKodierer.kodieren(-2)

	var woerter: PackedInt64Array = Pruefsumme.woerter_aus_bytes(kodiert.bytes)

	# Typmarke Ganzzahl (0), dann niederwertig, dann höherwertig.
	assert_array(Array(woerter)).is_equal([0, 0xFFFFFFFE, 0xFFFFFFFF])


func test_zeichenketten_sind_laenge_plus_ein_wort_je_utf8_byte() -> void:
	var kodiert: WertbaumKodierer.Ergebnis = WertbaumKodierer.kodieren("aé")

	var woerter: PackedInt64Array = Pruefsumme.woerter_aus_bytes(kodiert.bytes)

	# Typmarke 1, Länge 3 (a, 0xC3, 0xA9) in zwei Wörtern, drei Byte-Wörter.
	assert_array(Array(woerter)).is_equal([1, 3, 0, 0x61, 0xC3, 0xA9])


func test_verwaltungsdaten_aendern_die_summe_nicht() -> void:
	# AC-17
	var a: Array[AbschnittSchreiber] = _zustand()
	var b: Array[AbschnittSchreiber] = _zustand()
	var verwaltung: Array[StringName] = [
		&"generation", &"sicherungsnummer", &"zuletzt_aktiv", &"daten_pruefsumme",
		&"versuchszaehler", &"fensterwerte", &"nachweis_ergebnisse", &"kontrollauftraege",
		&"zwischenstaende", &"prognose", &"messung", &"einstieg", &"logbuch",
	]
	for i: int in verwaltung.size():
		b.append(_abschnitt(verwaltung[i], 1, [i + 100]))

	assert_int(_summe(b)).is_equal(_summe(a))


func test_journal_basis_aendert_die_summe_nicht() -> void:
	# AC-17
	var a: Array[AbschnittSchreiber] = _zustand()
	a.append(_abschnitt(&"journal_basis", 1, [4]))
	var b: Array[AbschnittSchreiber] = _zustand()
	b.append(_abschnitt(&"journal_basis", 1, [9]))

	assert_int(_summe(a)).is_equal(_summe(b))
	assert_int(_summe(a)).is_equal(_summe(_zustand()))


func test_identitaet_und_fehlerzaehler_im_kern_gehoeren_zur_summe() -> void:
	# Regel 26, Edge Case Fehlerzähler
	var basis: int = _summe(_zustand())
	var andere_identitaet: Array[AbschnittSchreiber] = _zustand()
	andere_identitaet[1] = _abschnitt(&"identitaet", 1, [3, 5])
	var anderer_fehler: Array[AbschnittSchreiber] = _zustand()
	anderer_fehler[0] = _abschnitt(&"kern", 1, [1, 12])

	assert_int(_summe(andere_identitaet)).is_not_equal(basis)
	assert_int(_summe(anderer_fehler)).is_not_equal(basis)


func test_version_eines_abschnitts_gehoert_zur_summe() -> void:
	var neu: Array[AbschnittSchreiber] = _zustand()
	neu[2] = _abschnitt(&"schiffe", 3, [-5, 9])

	assert_int(_summe(neu)).is_not_equal(_summe(_zustand()))


func test_einfuegefolge_der_abschnitte_spielt_keine_rolle() -> void:
	# Systemordnung, nicht Übergabefolge
	var umgekehrt: Array[AbschnittSchreiber] = _zustand()
	umgekehrt.reverse()

	assert_int(_summe(umgekehrt)).is_equal(_summe(_zustand()))


func test_tabellenfolge_spielt_keine_rolle() -> void:
	var a: AbschnittSchreiber = AbschnittSchreiber.new()
	a.schluessel = &"schiffe"
	a.tabelle({"x": 1, "y": 2})
	var b: AbschnittSchreiber = AbschnittSchreiber.new()
	b.schluessel = &"schiffe"
	b.tabelle({"y": 2, "x": 1})

	assert_int(Pruefsumme.ueber_abschnitte([a] as Array[AbschnittSchreiber]).wert).is_equal(
		Pruefsumme.ueber_abschnitte([b] as Array[AbschnittSchreiber]).wert)


func test_fliesskomma_im_abschnitt_scheitert_mit_meldung() -> void:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	s.schluessel = &"schiffe"
	s.liste([1.5])

	var ergebnis: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte([s] as Array[AbschnittSchreiber])

	assert_bool(ergebnis.ok).is_false()
	assert_str(ergebnis.fehler_text).contains("schiffe")


func test_summe_als_text_ist_dezimal() -> void:
	assert_str(Pruefsumme.ueber_abschnitte([] as Array[AbschnittSchreiber]).als_text()).is_equal("2147483649")


func test_zaehlende_abschnitte_sind_kern_plus_systemordnung() -> void:
	# Drift-Wächter: die Liste der Prüfsumme folgt der Systemordnung des Kerns.
	var erwartet: Array[StringName] = [&"kern"]
	erwartet.append_array(Kern.SYSTEMORDNUNG)

	assert_array(Pruefsumme.ZAEHLENDE_ABSCHNITTE).is_equal(erwartet)
