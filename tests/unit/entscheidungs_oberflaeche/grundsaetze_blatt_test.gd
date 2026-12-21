## Tests des Grundsätze-Blatts (EO Story 015; Engpass und Grundsätze AC-39, AC-40, AC-42, AC-43; TR-oberflaeche-003,
## TR-engpass-010). Kein Datei-I/O: Werte stehen als Text im Test.
extends GdUnitTestSuite

const Fx: GDScript = preload("res://tests/unit/entscheidungs_oberflaeche/fixtures/eo_masse_fixture.gd")

const WEG_JSON: String = """{"sichern_verzug_ms": 100, "sichern_verzug_min_ms": 50, "sichern_verzug_max_ms": 300,
	"texte": {"eo_sichern": "Wird gesichert", "eo_gesetzt": "Maßnahme gesetzt"}}"""
## Gleich `assets/data/darstellung/grundsaetze_blatt.json` (gekürzt auf die Pflichtfelder, Wortlaute aus der GDD).
const BLATT_JSON: String = """{"reiter_h": 56, "lesezeile_h": 18, "reiter": [
	{"fach": "am_kai", "name": "Am Kai", "wahlen": ["zuerst_da", "dichter_takt", "wenig_arbeit"]},
	{"fach": "beim_laden", "name": "Beim Laden", "wahlen": ["aelteste", "direkt", "wertvoll"]},
	{"fach": "bei_stau", "name": "Bei Stau", "wahlen": ["voll_laden", "kurz_laden"]}],
	"texte": {"eg_titel": "Grundsätze der Reederei", "eg_gilt_jetzt": "gilt jetzt",
		"eg_gilt_ab": "Gilt ab der nächsten Zuweisung.",
		"eg_feste_regeln": "Feste Regeln: Umsteige-Bremse und Alterssicherung gelten immer.",
		"eg_knopf": "Grundsatz setzen"},
	"wahl_namen": {"zuerst_da": "Wer zuerst kommt", "dichter_takt": "Dichter Takt zuerst",
		"wenig_arbeit": "Wenig Arbeit zuerst", "aelteste": "Älteste zuerst", "direkt": "Direkte Fracht zuerst",
		"wertvoll": "Wertvolle Fracht zuerst", "voll_laden": "Voll laden", "kurz_laden": "Kurz laden"},
	"wahl_folgen": {"zuerst_da": "Schiffe gehen in der Reihenfolge ihrer Ankunft an den Kai.",
		"dichter_takt": "Linien mit kürzerem Takt gehen vor. Andere Linien warten länger.",
		"wenig_arbeit": "Schiffe mit wenig Ladung zum Löschen gehen vor. Volle warten länger.",
		"aelteste": "Die Fracht, die am längsten wartet, fährt zuerst.",
		"direkt": "Fracht ohne Umstieg fährt vor Umsteigern.", "wertvoll": "Fracht mit weitem Ziel fährt zuerst.",
		"voll_laden": "Schiffe laden immer bis zur vollen Kapazität.",
		"kurz_laden": "Warten weitere Schiffe, lädt ein Schiff höchstens {n} TEU und macht schneller Platz."},
	"ablehnungen": {"fach_unbekannt": "Diese Einstellung gibt es nicht.",
		"wahl_unbekannt": "Diese Einstellung gibt es nicht.", "wahl_unveraendert": "Dieser Grundsatz gilt schon.",
		"hafen_unbekannt": "Diesen Hafen gibt es nicht.", "kais_ungueltig": "Ein Hafen hat 1 bis {n} Kais.",
		"kais_unveraendert": "Der Hafen hat schon {n} Kais.", "kais_unveraendert_1": "Der Hafen hat schon 1 Kai."}}"""
## Regeldaten-Startwerte (Boundary: genau diese Zahlen stehen im Satz, AC-42, AC-43).
const KURZ_TEU: int = 60
const KAIS_MAX: int = 4
const GELTENDE: Dictionary = {"am_kai": "zuerst_da", "beim_laden": "aelteste", "bei_stau": "kurz_laden"}
## Höchste Anzeigezeit nach einer Wahl (TR-engpass-010).
const ANZEIGE_MAX_MS: int = 100

var _kern: EoFakeKernGrundsatz
var _prognose: EoFakePrognose
var _blatt: GrundsaetzeBlatt


func before_test() -> void:
	_kern = EoFakeKernGrundsatz.new()
	_kern.geltende = GELTENDE.duplicate()
	_prognose = EoFakePrognose.new()
	var steuerung: PrognoseSteuerung = PrognoseSteuerung.new(_prognose, 3)
	_blatt = GrundsaetzeBlatt.new(_kern, KommandoWeg.Werte.aus_text(WEG_JSON), GrundsaetzeBlatt.Werte.aus_text(BLATT_JSON),
		auto_free(EingabeSperre.new()), steuerung, KURZ_TEU, KAIS_MAX, _kern_text, 1)


func _kern_text(grund: StringName) -> String:
	return "kern:" + String(grund)


func _start(reiter: int) -> void:
	_blatt.oeffnen(1, GELTENDE, reiter)


# AC-39 -----------------------------------------------------------------------------------------------------------------

func test_grundsaetze_blatt_ac39_zwanzig_wahlen_aendern_anzeige_sofort_ohne_kommando() -> void:
	_start(GrundsaetzeBlatt.REITER_AM_KAI)
	var vorher: PackedStringArray = _blatt.kopf_zeilen()
	for i: int in 20:
		var index: int = 1 + (i % 2)
		var t0: int = Time.get_ticks_msec()
		assert_bool(_blatt.tippen(index)).is_true()
		var kopf: PackedStringArray = _blatt.kopf_zeilen()
		var dauer: int = Time.get_ticks_msec() - t0
		assert_bool(_blatt.gewaehlt(index)).is_true()
		assert_str(kopf[0]).is_not_equal(vorher[0])
		assert_int(dauer).is_less_equal(ANZEIGE_MAX_MS)
		vorher = kopf
	assert_int(_kern.gesendet.size()).is_equal(0)


func test_grundsaetze_blatt_ac39_geltende_wahl_sperrt_knopf_und_sendet_nicht() -> void:
	_start(GrundsaetzeBlatt.REITER_AM_KAI)
	assert_bool(_blatt.tippen(0)).is_false()
	assert_int(_blatt.knopf()).is_equal(KommandoWeg.Knopf.GESPERRT)
	assert_object(_blatt.bestaetigen(0)).is_null()
	assert_int(_kern.gesendet.size()).is_equal(0)


func test_grundsaetze_blatt_ac39_wahl_liefert_prognose_genau_einen_kandidaten() -> void:
	_start(GrundsaetzeBlatt.REITER_AM_KAI)
	_blatt.tippen(2)
	assert_int(_prognose.anforderungen.size()).is_greater(0)
	var letzte: Array = _prognose.anforderungen.back()[1]
	assert_int(letzte.size()).is_equal(1)
	assert_str(letzte[0].nutzdaten["wahl"]).is_equal("wenig_arbeit")


# AC-40 -----------------------------------------------------------------------------------------------------------------

func test_grundsaetze_blatt_ac40_verzug_300_druck_bis_100_dann_wird_gesichert() -> void:
	_kern.verzug_ms = 300
	_start(GrundsaetzeBlatt.REITER_BEI_STAU)
	_blatt.tippen(0)
	assert_object(_blatt.bestaetigen(0)).is_not_null()
	assert_object(_blatt.bestaetigen(1)).is_null()
	assert_int(_blatt.knopf()).is_equal(KommandoWeg.Knopf.DRUCK)
	_blatt.aktualisieren(99)
	assert_int(_blatt.knopf()).is_equal(KommandoWeg.Knopf.DRUCK)
	assert_str(_blatt.knopf_text()).is_equal("Grundsatz setzen")
	_blatt.aktualisieren(100)
	assert_int(_blatt.knopf()).is_equal(KommandoWeg.Knopf.SICHERN)
	assert_str(_blatt.knopf_text()).is_equal("Wird gesichert")
	_kern.zeit(300)
	assert_bool(_blatt.feld_gesetzt(0)).is_true()
	assert_str(_blatt.feld_zeile2(0)).is_equal("Maßnahme gesetzt")
	assert_bool(_blatt.kopf_zeilen().has("Gilt ab der nächsten Zuweisung.")).is_true()
	assert_int(_kern.gesendet.size()).is_equal(1)


func test_grundsaetze_blatt_ac40_verzug_50_zeigt_wird_gesichert_nie() -> void:
	_kern.verzug_ms = 50
	_start(GrundsaetzeBlatt.REITER_BEI_STAU)
	_blatt.tippen(0)
	_blatt.bestaetigen(0)
	for ms: int in [10, 30, 49]:
		_blatt.aktualisieren(ms)
		assert_str(_blatt.knopf_text()).is_not_equal("Wird gesichert")
	_kern.zeit(50)
	_blatt.aktualisieren(100)
	assert_str(_blatt.knopf_text()).is_not_equal("Wird gesichert")
	assert_bool(_blatt.feld_gesetzt(0)).is_true()


func test_grundsaetze_blatt_ac40_ablehnung_zeigt_grund_im_selben_aufruf() -> void:
	_kern.journal_grund = &"wahl_unbekannt"
	_start(GrundsaetzeBlatt.REITER_BEIM_LADEN)
	_blatt.tippen(1)
	_blatt.bestaetigen(0)
	assert_str(_blatt.feld_zeile2(1)).is_equal("Diese Einstellung gibt es nicht.")
	assert_bool(_blatt.gewaehlt(1)).is_true()


# AC-42 -----------------------------------------------------------------------------------------------------------------

func test_grundsaetze_blatt_ac42_ablehnungstexte_aus_der_tabelle() -> void:
	assert_str(_blatt.ablehnung_text(&"fach_unbekannt")).is_equal("Diese Einstellung gibt es nicht.")
	assert_str(_blatt.ablehnung_text(&"wahl_unbekannt")).is_equal("Diese Einstellung gibt es nicht.")
	assert_str(_blatt.ablehnung_text(&"wahl_unveraendert")).is_equal("Dieser Grundsatz gilt schon.")
	assert_str(_blatt.ablehnung_text(&"hafen_unbekannt")).is_equal("Diesen Hafen gibt es nicht.")
	assert_str(_blatt.ablehnung_text(&"kais_ungueltig")).is_equal("Ein Hafen hat 1 bis 4 Kais.")
	assert_str(_blatt.ablehnung_text(&"kais_unveraendert", 2)).is_equal("Der Hafen hat schon 2 Kais.")
	assert_str(_blatt.ablehnung_text(&"kais_unveraendert", 1)).is_equal("Der Hafen hat schon 1 Kai.")


func test_grundsaetze_blatt_ac42_ablehnung_in_knochenweiss_kern_grund_am_knopf() -> void:
	assert_str(String(GrundsaetzeBlatt.FARBE_ABLEHNUNG)).is_equal("knochenweiss")
	_kern.journal_grund = &"nicht_gesichert"
	_start(GrundsaetzeBlatt.REITER_AM_KAI)
	_blatt.tippen(1)
	_blatt.bestaetigen(0)
	assert_str(_blatt.knopf_text()).is_equal("kern:nicht_gesichert")
	assert_str(_blatt.feld_zeile2(1)).is_equal("")


func test_grundsaetze_blatt_ac42_test_hook_loest_unerreichbaren_grund_aus() -> void:
	_kern.journal_grund = &"fach_unbekannt"
	_start(GrundsaetzeBlatt.REITER_AM_KAI)
	_blatt.tippen(2)
	_blatt.weg().senden(_blatt.weg().gewaehltes_kommando(), 0)
	assert_str(_blatt.feld_zeile2(2)).is_equal("Diese Einstellung gibt es nicht.")


# AC-43 -----------------------------------------------------------------------------------------------------------------

func test_grundsaetze_blatt_ac43_drei_reiter_acht_wahlen_mit_namen() -> void:
	_start(GrundsaetzeBlatt.REITER_AM_KAI)
	assert_array(_blatt.reiter_namen()).is_equal(["Am Kai", "Beim Laden", "Bei Stau"])
	var namen: Array[String] = []
	for r: int in 3:
		_blatt.reiter_waehlen(r)
		for i: int in _blatt.anzahl_wahlen():
			assert_str(_blatt.wahl_name(i)).is_not_empty()
			namen.append(_blatt.wahl_name(i))
	assert_int(namen.size()).is_equal(8)


func test_grundsaetze_blatt_ac43_bei_stau_kurz_laden_satz_mit_n_60_und_gilt_jetzt() -> void:
	_start(GrundsaetzeBlatt.REITER_BEI_STAU)
	var kopf: PackedStringArray = _blatt.kopf_zeilen()
	assert_str(kopf[0]).contains("höchstens 60 TEU")
	assert_str(kopf[kopf.size() - 1]).contains("Umsteige-Bremse").contains("Alterssicherung")
	assert_str(_blatt.feld_zeile2(1)).is_equal("gilt jetzt")
	_blatt.tippen(0)
	assert_str(_blatt.kopf_zeilen()[0]).is_equal("Schiffe laden immer bis zur vollen Kapazität.")


func test_grundsaetze_blatt_ac43_reiterwechsel_verwirft_wahl() -> void:
	_start(GrundsaetzeBlatt.REITER_AM_KAI)
	_blatt.tippen(1)
	assert_bool(_blatt.reiter_waehlen(GrundsaetzeBlatt.REITER_BEI_STAU)).is_true()
	assert_int(_blatt.weg().wahl()).is_equal(KommandoWeg.KEINE_WAHL)
	assert_int(_blatt.knopf()).is_equal(KommandoWeg.Knopf.GESPERRT)


func test_grundsaetze_blatt_ac43_jedes_bedienelement_mindestens_44_dp() -> void:
	_start(GrundsaetzeBlatt.REITER_BEI_STAU)
	var m: OberflaecheMasse = Fx.masse()
	for bild: Dictionary in [Fx.REF, Fx.SE, Fx.KLEIN]:
		var s: Sheet = _blatt.sheet_zu(60.0)
		var flaechen: Array[Rect2] = []
		for e: Dictionary in s.bedienelemente(m, bild, Fx.kf_oben(bild)):
			if e["name"] != Sheet.ELEMENT_REITER:
				flaechen.append(e["rect"])
		var reiter: Array[Rect2] = _blatt.reiter_flaechen(m, bild, 60.0)
		assert_int(reiter.size()).is_equal(3)
		flaechen.append_array(reiter)
		for r: Rect2 in flaechen:
			assert_float(r.size.x).is_greater_equal(44.0)
			assert_float(r.size.y).is_greater_equal(44.0)


func test_grundsaetze_blatt_ac43_reiter_direkt_unter_daumen_oben() -> void:
	_start(GrundsaetzeBlatt.REITER_BEI_STAU)
	var m: OberflaecheMasse = Fx.masse()
	var s: Sheet = _blatt.sheet_zu(60.0)
	for r: Rect2 in _blatt.reiter_flaechen(m, Fx.REF, 60.0):
		assert_float(r.end.y).is_less_equal(s.bedien_oben(m, Fx.REF) + 0.001)
		assert_float(r.position.y).is_equal_approx(s.bedien_oben(m, Fx.REF) - r.size.y, 0.001)


# Regression Story 015 (offener Punkt „liste_min Reiter-Lücke“): Reiter unter dem Kopf ----------------------------------

## Unterkante der letzten sichtbaren Kopfzeile: `sheet_oben + griff_h + kopf_h`, höchstens `daumen_oben` (ein zu hoher
## Kopf scrollt in sich, Edge Case Kopf).
func _kopf_unten(s: Sheet, m: OberflaecheMasse, bild: Dictionary) -> float:
	var oben: float = s.oberkante(m, bild, Fx.kf_oben(bild))
	return minf(oben + m.griff_h + m.kopf_h(s.kopf_zeilen()), s.daumen_oben(m, bild))


func _reiter_unter_kopf_pruefen() -> void:
	var m: OberflaecheMasse = Fx.masse()
	var s: Sheet = _blatt.sheet_zu(60.0)
	assert_int(s.kopf_zeilen().size()).is_equal(_blatt.kopf_zeilen().size())
	for bild: Dictionary in [Fx.REF, Fx.SE, Fx.KLEIN]:
		var kopf_unten: float = _kopf_unten(s, m, bild)
		var reiter: Array[Rect2] = _blatt.reiter_flaechen(m, bild, 60.0)
		for e: Dictionary in s.bedienelemente(m, bild, Fx.kf_oben(bild)):
			if e["name"] == Sheet.ELEMENT_REITER:
				reiter.append(e["rect"])
		assert_int(reiter.size()).is_equal(6)
		for r: Rect2 in reiter:
			assert_float(r.position.y).is_greater_equal(kopf_unten - 0.001)
			assert_float(r.end.y).is_less_equal(s.bedien_oben(m, bild) + 0.001)


func test_grundsaetze_blatt_reiter_oberkante_unter_letzter_kopfzeile() -> void:
	_start(GrundsaetzeBlatt.REITER_AM_KAI)
	_reiter_unter_kopf_pruefen()


func test_grundsaetze_blatt_reiter_unter_kopf_auch_mit_gilt_ab_zeile() -> void:
	_kern.verzug_ms = 300
	_start(GrundsaetzeBlatt.REITER_AM_KAI)
	_blatt.tippen(1)
	assert_object(_blatt.bestaetigen(0)).is_not_null()
	_kern.zeit(300)
	assert_bool(_blatt.kopf_zeilen().has("Gilt ab der nächsten Zuweisung.")).is_true()
	_reiter_unter_kopf_pruefen()


func test_grundsaetze_blatt_voller_kopf_passt_auf_ref() -> void:
	_start(GrundsaetzeBlatt.REITER_AM_KAI)
	var m: OberflaecheMasse = Fx.masse()
	var s: Sheet = _blatt.sheet_zu(60.0)
	var oben: float = s.oberkante(m, Fx.REF, Fx.kf_oben(Fx.REF))
	assert_float(oben + m.griff_h + m.kopf_h(s.kopf_zeilen())).is_less_equal(s.daumen_oben(m, Fx.REF) + 0.001)


# Regression Story 015 (Bild eg-grundsaetze-blatt-web.png, 390 px): eine Kopfzeile bricht auf zwei Zeilen um ------------

## Lesezeilenhöhe aus [constant BLATT_JSON] (`lesezeile_h`).
const LESEZEILE_H: float = 18.0


func test_grundsaetze_blatt_kopfzeile_mit_zwei_zeilen_ist_doppelt_hoch() -> void:
	_start(GrundsaetzeBlatt.REITER_AM_KAI)
	var n: int = _blatt.kopf_zeilen().size()
	var zeilen: PackedInt32Array = PackedInt32Array()
	zeilen.resize(n)
	zeilen.fill(1)
	zeilen[n - 1] = 2
	var s: Sheet = _blatt.sheet_zu(60.0, zeilen)
	assert_int(s.kopf_lesezeilen.size()).is_equal(n)
	assert_float(s.kopf_lesezeilen[n - 1]).is_equal_approx(2.0 * LESEZEILE_H, 0.001)
	assert_float(s.kopf_lesezeilen[0]).is_equal_approx(LESEZEILE_H, 0.001)


func test_grundsaetze_blatt_reiter_unter_umgebrochener_kopfzeile() -> void:
	_start(GrundsaetzeBlatt.REITER_AM_KAI)
	var m: OberflaecheMasse = Fx.masse()
	var n: int = _blatt.kopf_zeilen().size()
	var zeilen: PackedInt32Array = PackedInt32Array()
	zeilen.resize(n)
	zeilen.fill(1)
	zeilen[n - 1] = 2
	var s: Sheet = _blatt.sheet_zu(60.0, zeilen)
	for bild: Dictionary in [Fx.REF, Fx.SE, Fx.KLEIN]:
		var oben: float = s.oberkante(m, bild, Fx.kf_oben(bild))
		# Unabhängig gerechnet: Titel plus (n + 1) Lesezeilen, höchstens daumen_oben (Kopf scrollt in sich).
		var kopf_unten: float = minf(oben + m.griff_h + m.titel_h + float(n + 1) * LESEZEILE_H, s.daumen_oben(m, bild))
		for r: Rect2 in _blatt.reiter_flaechen(m, bild, 60.0, zeilen):
			assert_float(r.position.y).is_greater_equal(kopf_unten - 0.001)


func test_grundsaetze_blatt_ohne_zeilenzahlen_eine_zeile_je_kopfzeile() -> void:
	_start(GrundsaetzeBlatt.REITER_AM_KAI)
	var s: Sheet = _blatt.sheet_zu(60.0, PackedInt32Array([0]))
	for h: float in s.kopf_lesezeilen:
		assert_float(h).is_equal_approx(LESEZEILE_H, 0.001)


func test_grundsaetze_blatt_umbruch_zeilen_misst_langen_text_mehrzeilig() -> void:
	var texte: PackedStringArray = PackedStringArray(["A", "Feste Regeln: Umsteige-Bremse und Alterssicherung gelten immer."])
	var z: PackedInt32Array = GrundsaetzeBlatt.umbruch_zeilen(texte, ThemeDB.fallback_font, 14, 120.0)
	assert_int(z.size()).is_equal(2)
	assert_int(z[0]).is_equal(1)
	assert_int(z[1]).is_greater(1)


func test_grundsaetze_blatt_umbruch_zeilen_ohne_schrift_je_eine_zeile() -> void:
	var z: PackedInt32Array = GrundsaetzeBlatt.umbruch_zeilen(PackedStringArray(["x", "y"]), null, 14, 120.0)
	assert_array(Array(z)).is_equal([1, 1])
