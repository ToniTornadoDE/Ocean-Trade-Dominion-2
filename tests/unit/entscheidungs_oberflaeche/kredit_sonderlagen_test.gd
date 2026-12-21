## Kredit- und Tilgen-Sheet, Sonderlagen (EO Story 013): Wirtschaft AC-53, AC-54, AC-55.
extends GdUnitTestSuite

const KOMMANDO_WERTE: String = """{"sichern_verzug_ms": 100, "sichern_verzug_min_ms": 50, "sichern_verzug_max_ms": 300,
	"texte": {"eo_sichern": "Wird gesichert", "eo_gesetzt": "Maßnahme gesetzt"}}"""
const BESITZER: int = 1
const SNAPSHOT: int = 7
const SNAPSHOT_NEU: int = 8
const VERZUG_JOURNAL_MS: int = 2000
const TIPPANTWORT_MS: int = 100
const SATZ_NICHT_GESICHERT: String = "Nicht gesichert."
const ERWARTET: Dictionary = {
	&"rahmen_ueberschritten": "Der Kreditrahmen reicht dafür nicht.",
	&"kasse_reicht_nicht": "Die Kasse reicht dafür nicht.",
	&"keine_schuld": "Es ist kein Kredit offen.",
	&"schuld_kleiner": "Der Betrag ist größer als der offene Kredit.",
	&"betrag_ungueltig": "Der Betrag muss größer als null sein.",
}

var _werte: KreditSheet.Werte
var _gruende: KreditSheet.Gruende
var _beendet: Array = []


func before_test() -> void:
	_werte = KreditSheet.Werte.aus_text(FileAccess.get_file_as_string(KreditSheet.Werte.DATEI))
	_gruende = KreditSheet.Gruende.aus_text(
			FileAccess.get_file_as_string(KreditSheet.Gruende.DATEI))
	_beendet = []


func _lage(kasse: int, schuld: int, rahmen: int) -> KreditSheet.Lage:
	var l := KreditSheet.Lage.new()
	l.kasse = kasse
	l.schuld = schuld
	l.rahmen = rahmen
	l.zins_bp = 100
	l.zinsdeckel_pm = 150
	l.tilgung_pm = 300
	return l


func _kern_satz(g: StringName) -> String:
	return SATZ_NICHT_GESICHERT if g == JournalWeg.GRUND_NICHT_GESICHERT else String(g)


func _sheet(kern: EoFakeKern, modus: KreditSheet.Modus, lage: KreditSheet.Lage) -> KreditSheet:
	var weg := KommandoWeg.new(kern, KommandoWeg.Werte.aus_text(KOMMANDO_WERTE), null, _gruende.quelle(_kern_satz))
	var s: KreditSheet = auto_free(KreditSheet.new())
	s.einrichten(modus, lage, _werte, weg, SNAPSHOT, BESITZER, func() -> int: return 0)
	s.beendet.connect(func(f: Bestaetigungsstreifen.Folge) -> void: _beendet.append(f))
	return s


func _chips(s: KreditSheet) -> Array:
	var t: Array = []
	for i: int in s.chips().anzahl():
		t.append(s.chips().chip(i).text)
	return t


func _kopf(s: Node) -> String:
	return (s.get_child(1) as Label).text


func _abgelehnt(grund: StringName) -> PruefErgebnis:
	var e := PruefErgebnis.new()
	e.grund = grund
	return e


func _kommando(art: StringName, betrag: int) -> Kommando:
	var k := Kommando.new()
	k.besitzer = BESITZER
	k.art = art
	k.nutzdaten = {Wirtschaft.NUTZ_BETRAG: betrag}
	return k


# --- Wirtschaft AC-53 ---

func test_kredit_sonderlagen_ac53_satz_je_grund_am_sheet() -> void:
	for grund: StringName in ERWARTET:
		var kern := EoFakeKern.new()
		kern.antwort_senden = _abgelehnt(grund)
		var modus := KreditSheet.Modus.KREDIT if grund == Wirtschaft.GRUND_RAHMEN_UEBERSCHRITTEN \
				else KreditSheet.Modus.TILGEN
		var art := Wirtschaft.KOMMANDO_KREDIT_AUFNEHMEN if modus == KreditSheet.Modus.KREDIT \
				else Wirtschaft.KOMMANDO_KREDIT_TILGEN
		var s := _sheet(kern, modus, _lage(2_000_000, 3_600_000, 3_600_000))
		s.weg().senden(_kommando(art, 100), 0)
		assert_str(s.satz()).is_equal(ERWARTET[grund])
		assert_str(s.primaerknopf().text).is_equal(ERWARTET[grund])
		assert_array(_beendet).is_empty()


func test_kredit_sonderlagen_ac53_kasse_und_schuld_unveraendert() -> void:
	for grund: StringName in ERWARTET:
		var kern := EoFakeKern.new()
		kern.antwort_senden = _abgelehnt(grund)
		var s := _sheet(kern, KreditSheet.Modus.TILGEN, _lage(2_000_000, 3_600_000, 3_600_000))
		var kopf_vorher := _kopf(s)
		s.weg().senden(_kommando(Wirtschaft.KOMMANDO_KREDIT_TILGEN, 100), 0)
		assert_int(s.lage().kasse).is_equal(2_000_000)
		assert_int(s.lage().schuld).is_equal(3_600_000)
		assert_str(_kopf(s)).is_equal(kopf_vorher)


func test_kredit_sonderlagen_gruende_aus_text_lehnt_fehlenden_satz_ab() -> void:
	var roh := FileAccess.get_file_as_string(KreditSheet.Gruende.DATEI).replace("keine_schuld", "x")
	assert_object(KreditSheet.Gruende.aus_text(roh)).is_null()


func test_kredit_sonderlagen_gruende_fremder_grund_geht_an_kern_quelle() -> void:
	assert_str(_gruende.satz(JournalWeg.GRUND_NICHT_GESICHERT, _kern_satz)).is_equal(SATZ_NICHT_GESICHERT)


# --- Wirtschaft AC-54 ---

func _ac54_sheet(kern: EoFakeKernJournal) -> KreditSheet:
	kern.verzug_ms = VERZUG_JOURNAL_MS
	var s := _sheet(kern, KreditSheet.Modus.KREDIT, _lage(10_000_000, 0, 3_600_000))
	s.stufe_tippen(1)
	s.primaer_tippen()
	return s


func test_kredit_sonderlagen_ac54_knopf_sofort_gesperrt_und_wird_gesichert_ab_100ms() -> void:
	var kern := EoFakeKernJournal.new()
	var s := _ac54_sheet(kern)
	assert_int(kern.gesendet.size()).is_equal(1)
	assert_int(int(kern.gesendet[0].nutzdaten[Wirtschaft.NUTZ_BETRAG])).is_equal(1_800_000)
	assert_bool(s.primaerknopf().disabled).is_true()
	s.weg().aktualisieren(TIPPANTWORT_MS)
	assert_str(s.primaerknopf().text).is_equal("Wird gesichert")
	assert_bool(s.primaerknopf().disabled).is_true()


func test_kredit_sonderlagen_ac54_betraege_erst_nach_bestaetigung() -> void:
	var kern := EoFakeKernJournal.new()
	var s := _ac54_sheet(kern)
	assert_bool(s.lage_melden(_lage(11_800_000, 1_800_000, 3_600_000), SNAPSHOT_NEU)).is_false()
	kern.zeit(VERZUG_JOURNAL_MS - 1)
	assert_int(s.lage().kasse).is_equal(10_000_000)
	assert_int(s.lage().schuld).is_equal(0)
	assert_str(_kopf(s)).is_equal("Freier Rahmen: 36 000")
	assert_array(_beendet).is_empty()
	kern.zeit(VERZUG_JOURNAL_MS)
	assert_array(_beendet).is_equal([Bestaetigungsstreifen.Folge.ZUR_HERKUNFT])
	assert_str(StufenChips.betrag_text(s.lage().kasse, _werte.geld_skala, _werte.tausender_trenner)).is_equal("118 000")
	assert_str(StufenChips.betrag_text(s.lage().schuld, _werte.geld_skala, _werte.tausender_trenner)).is_equal("18 000")


func test_kredit_sonderlagen_ac54_nicht_gesichert_laesst_betraege_stehen() -> void:
	var kern := EoFakeKernJournal.new()
	kern.journal_grund = JournalWeg.GRUND_NICHT_GESICHERT
	var s := _ac54_sheet(kern)
	kern.zeit(VERZUG_JOURNAL_MS)
	assert_int(s.lage().kasse).is_equal(10_000_000)
	assert_int(s.lage().schuld).is_equal(0)
	assert_str(s.satz()).is_equal(SATZ_NICHT_GESICHERT)
	assert_str(s.primaerknopf().text).is_equal(SATZ_NICHT_GESICHERT)
	assert_array(_beendet).is_empty()


# --- Wirtschaft AC-55 ---

func test_kredit_sonderlagen_ac55_stichtag_rechnet_rahmen_und_stufen_neu() -> void:
	var kern := EoFakeKernJournal.new()
	var s := _sheet(kern, KreditSheet.Modus.KREDIT, _lage(13_600_000, 3_600_000, 3_600_000))
	var chips_vorher := s.chips()
	assert_str(_kopf(s)).is_equal("Freier Rahmen: 0")
	assert_bool(s.lage_melden(_lage(14_100_200, 3_370_200, 3_600_000), SNAPSHOT_NEU)).is_true()
	assert_str(_kopf(s)).is_equal("Freier Rahmen: 2 298")
	assert_array(_chips(s)).is_equal(["575", "1 149", "1 724", "2 298"])
	assert_str(StufenChips.betrag_text(s.lage().kasse, _werte.geld_skala, _werte.tausender_trenner)).is_equal("141 002")
	assert_object(s.chips()).is_same(chips_vorher)
	assert_bool(is_instance_valid(s)).is_true()
	assert_array(_beendet).is_empty()


func test_kredit_sonderlagen_ac55_neue_kandidaten_werden_gesendet() -> void:
	var kern := EoFakeKernJournal.new()
	var s := _sheet(kern, KreditSheet.Modus.KREDIT, _lage(13_600_000, 3_600_000, 3_600_000))
	s.lage_melden(_lage(14_100_200, 3_370_200, 3_600_000), SNAPSHOT_NEU)
	assert_bool(s.stufe_tippen(3)).is_true()
	s.primaer_tippen()
	assert_int(int(kern.gesendet[0].nutzdaten[Wirtschaft.NUTZ_BETRAG])).is_equal(229_800)


func test_kredit_sonderlagen_neue_lage_verwirft_nicht_mehr_angebotene_stufe() -> void:
	var kern := EoFakeKernJournal.new()
	var s := _sheet(kern, KreditSheet.Modus.KREDIT, _lage(10_000_000, 0, 3_600_000))
	s.stufe_tippen(1)
	s.lage_melden(_lage(10_000_000, 400_000, 3_600_000), SNAPSHOT_NEU)
	assert_int(s.weg().wahl()).is_equal(KommandoWeg.KEINE_WAHL)
	assert_bool(s.primaerknopf().disabled).is_true()


func test_kredit_sonderlagen_neue_lage_behaelt_weiter_angebotene_stufe() -> void:
	var kern := EoFakeKernJournal.new()
	var s := _sheet(kern, KreditSheet.Modus.KREDIT, _lage(10_000_000, 0, 3_600_000))
	s.stufe_tippen(1)
	s.lage_melden(_lage(12_000_000, 0, 3_600_000), SNAPSHOT_NEU)
	assert_int(s.weg().wahl()).is_equal(1)
	assert_int(kern.geprueft.size()).is_equal(8)
