## Fracht Story 026 AC-B5 (Entscheidung TD 2026-12-14, Sprint 17 V3): Eine Auftrags-ID unter 0 vom SpeicherPort gilt
## sofort als gescheitert; die Brücke meldet jeden -1-Pfad an eine Senke und hat keinen FehlerPort.
extends GdUnitTestSuite

var _gemeldet: Array[StringName] = []


func _bruecke() -> SpeicherBruecke:
	_gemeldet = []
	var b: SpeicherBruecke = SpeicherBruecke.new(Spielstand.new(), null, func() -> Array[Fachsystem]:
		return [] as Array[Fachsystem])
	b.senke_setzen(func(weg: StringName) -> void: _gemeldet.append(weg))
	return b


func test_acb5_platz_sichern_ohne_schreiber_haelt_keinen_offenen_auftrag() -> void:
	var b: SpeicherBruecke = _bruecke()
	var laden: Laden = Laden.new(b)
	var antworten: Array[bool] = []
	laden.platz_beantwortet.connect(func(ok: bool) -> void: antworten.append(ok))
	laden.platz_sichern({}, PlatzKopf.new(), 0)
	assert_bool(laden.get(&"_offen").has(-1)).is_false()
	assert_bool(laden.nicht_gesichert()).is_true()
	assert_bool(b.schreibt()).is_false()
	assert_array(antworten).is_equal([false] as Array[bool])
	assert_array(_gemeldet).is_equal([&"platz_schreiben"] as Array[StringName])


func test_acb5_journal_ohne_journal_endet_gescheitert_und_bleibt_nicht_offen() -> void:
	var b: SpeicherBruecke = _bruecke()
	var weg: JournalWeg = JournalWeg.new(b)
	weg.anhaengen(0, Kommando.new())
	assert_bool(weg.wartet()).is_false()
	assert_bool(weg.gesichert()).is_false()
	assert_array(_gemeldet).is_equal([&"journal_anhaengen"] as Array[StringName])


func test_acb5_jeder_minus_eins_pfad_meldet_einmal_je_aufruf() -> void:
	var b: SpeicherBruecke = _bruecke()
	assert_int(b.journal_kuerzen(0)).is_equal(-1)
	assert_int(b.klein_schreiben(&"x", 1)).is_equal(-1)
	assert_int(b.welt_anlegen({}, PlatzKopf.new())).is_equal(-1)
	assert_array(_gemeldet).is_equal([&"journal_kuerzen", &"klein_schreiben", &"welt_anlegen"] as Array[StringName])


func test_acb5_ohne_senke_geht_nichts_an_den_fehlerport() -> void:
	var b: SpeicherBruecke = SpeicherBruecke.new(Spielstand.new(), null, func() -> Array[Fachsystem]:
		return [] as Array[Fachsystem])
	var zaehler: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(b.journal_kuerzen(0)).is_equal(-1)
	assert_int(zaehler.wert).is_equal(0)
