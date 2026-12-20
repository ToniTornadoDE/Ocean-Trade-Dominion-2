## Nachweis Story 024: Einträge nur für Eingriffe, mit echtem Kern und echten Fachsystemen (GDD nachweis.md AC-49, Regel 1;
## TR-nachweis-001). Kern, Wirtschaft, Liniennetz, Schiffe und Investitionen sind echt ([EchterKernAufbau]); Uhr, Scheibe
## und Speicher sind Fakes. Der echte [Nachweis] hängt vor der ersten Maschine am Kern, wie es der Host tut.
##
## Geprüft ist AC-1 vollständig: `schiff_kaufen` (ID 0), `region_erschliessen` (ID 0), `kai_kaufen` (ID ≠ 0), `takt_setzen`
## (ID ≠ 0) und ein KI-Kommando; genau `kai_kaufen` und `takt_setzen` bekommen einen Eintrag. AC-2 steht in
## `nachweis_erschliessung_echt_test.gd`.
extends GdUnitTestSuite

const SPIELER: int = 1
const KI: int = 2
const KLASSE: int = 1
## Taktstufe für `takt_setzen` (eine andere als die der bestückten Linie).
const STUFE: int = 2
const KI_LINIE: int = 2
const KI_HAEFEN: Array[int] = [5, 6]
## Region 2 (Weltdaten: Häfen 3 und 4) für `region_erschliessen`.
const REGION: int = 2
## Kasse des Spielers: reicht für Schiff, Region und Kai, die nun wirklich buchen (Preise aus den Regeldaten).
const KASSE: int = 60_000_000

var _a: EchterKernAufbau
var _nachweis: Nachweis


func before_test() -> void:
	_a = EchterKernAufbau.bauen()
	assert_array(_a.startfehler).is_empty()
	_nachweis = Nachweis.new()
	_a.kern.nachweis_anmelden(_nachweis)
	_nachweis.planer_quelle_setzen(_a.kern.kontroll_planer)
	assert_bool(_a.gruenden()).is_true()
	var wirtschaft: Wirtschaft = _a.system(&"wirtschaft") as Wirtschaft
	assert_bool(WirtschaftSeams.new(true).kasse_setzen(wirtschaft.konto(SPIELER), KASSE)).is_true()
	_a.bestuecken()
	_a.abarbeiten()


func after_test() -> void:
	_a = null
	_nachweis = null


# Spielerkommando über den Weg des Hosts (ZwischenstandAblauf). [param eingriff] fordert die Eingriffs-ID an.
func _senden(art: StringName, nutzdaten: Dictionary, eingriff: bool) -> PruefErgebnis:
	var k: Kommando = Kommando.new()
	k.art = art
	k.besitzer = SPIELER
	k.nutzdaten = nutzdaten.duplicate()
	if eingriff:
		k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	return _a.kern.zwischenstand_ablauf().senden(k, _a.kern.spielzeit_s())


# Muss angenommen sein, sonst wäre „kein Eintrag“ leer wahr.
func _angenommen(e: PruefErgebnis) -> PruefErgebnis:
	assert_str(String(e.grund)).is_equal("")
	assert_bool(e.angenommen).is_true()
	return e


func _kai_nutzdaten() -> Dictionary:
	var inv: Investitionen = _a.system(&"investitionen") as Investitionen
	var engpass: Engpass = _a.system(&"engpass") as Engpass
	var hafen: int = EchterKernAufbau.HEIMATHAFEN
	var zahl: int = engpass.kais_von(SPIELER, hafen) + 1
	return Investitionen.kai_nutzdaten(hafen, zahl, inv.regeldaten().kai_preis())


func test_ac1_nur_eingriffe_bekommen_einen_eintrag() -> void:
	var kauf: PruefErgebnis = _angenommen(_senden(&"schiff_kaufen",
			InvestitionenKauf.schiff_nutzdaten(EchterKernAufbau.HEIMATHAFEN, KLASSE), false))
	var region: PruefErgebnis = _angenommen(_senden(&"region_erschliessen", {"region": REGION}, false))
	var kai: PruefErgebnis = _angenommen(_senden(&"kai_kaufen", _kai_nutzdaten(), true))
	assert_int((_a.system(&"engpass") as Engpass).kais_von(SPIELER, EchterKernAufbau.HEIMATHAFEN)).is_equal(2)
	var takt: PruefErgebnis = _angenommen(_senden(Liniennetz.ART_TAKT_SETZEN,
			{Liniennetz.NUTZ_LINIE: EchterKernAufbau.LINIE, Liniennetz.NUTZ_STUFE: STUFE}, true))
	# KI: schiffszahl_setzen auf eigener Linie, ohne Zwischenstand und ohne Nachweis.
	(_a.system(&"liniennetz") as Liniennetz).zustand().setzen(Linie.new(KI_LINIE, KI, KI_HAEFEN, 1))
	(_a.system(&"fracht") as Fracht).api().linie_angelegt(KI_LINIE)
	(_a.system(&"schiffe") as SchiffeSystem).api().schiff_anlegen(KI * 8388608 + 1, KI, KI_HAEFEN[0], KLASSE)
	var ki: Kommando = Kommando.new()
	ki.art = SchiffeSystem.ART_SCHIFFSZAHL_SETZEN
	ki.besitzer = KI
	ki.nutzdaten = {SchiffeSystem.NUTZ_LINIE: KI_LINIE, SchiffeSystem.NUTZ_SOLL: 1}
	var ki_e: PruefErgebnis = _a.kern.kommando_dienst().kommando_senden(ki)
	_a.abarbeiten()
	assert_str(String(ki_e.grund)).is_equal("")
	assert_bool(ki_e.angenommen).is_true()
	assert_int(kauf.eingriff_id).is_equal(Kennungen.KEIN_EINGRIFF)
	assert_int(region.eingriff_id).is_equal(Kennungen.KEIN_EINGRIFF)
	assert_int(ki_e.eingriff_id).is_equal(Kennungen.KEIN_EINGRIFF)
	assert_int(kai.eingriff_id).is_not_equal(Kennungen.KEIN_EINGRIFF)
	assert_int(takt.eingriff_id).is_not_equal(Kennungen.KEIN_EINGRIFF)
	# Alle fünf Kommandos liegen im Log; genau die zwei Eingriffe haben einen Eintrag.
	assert_int(_a.kern.log_laenge()).is_equal(5)
	var eintraege: Array[NachweisEintrag] = _nachweis.eintraege()
	assert_int(eintraege.size()).is_equal(2)
	# `kai_kaufen` zählt im Planer als Investition (Kontingent `investitionen_nachweis_max`), `takt_setzen` als Maßnahme.
	assert_bool(KontrollPlaner.ist_investition(&"kai_kaufen")).is_true()
	assert_bool(KontrollPlaner.ist_investition(Liniennetz.ART_TAKT_SETZEN)).is_false()
	assert_int(eintraege[0].eingriff_id).is_equal(kai.eingriff_id)
	assert_str(String(eintraege[0].kommando_art)).is_equal("kai_kaufen")
	assert_int(eintraege[1].eingriff_id).is_equal(takt.eingriff_id)
	assert_str(String(eintraege[1].kommando_art)).is_equal(String(Liniennetz.ART_TAKT_SETZEN))
	assert_object(_nachweis.eintrag_finden(Kennungen.KEIN_EINGRIFF)).is_null()


func test_ac1_schiff_kaufen_mit_eingriffs_id_null_hat_keinen_eintrag_und_keinen_auftrag() -> void:
	_angenommen(_senden(&"schiff_kaufen", InvestitionenKauf.schiff_nutzdaten(EchterKernAufbau.HEIMATHAFEN, KLASSE), false))
	assert_int(_a.kern.log_laenge()).is_equal(1)
	assert_int(_nachweis.eintraege().size()).is_equal(0)
	assert_int(_a.kern.kontroll_verwaltung().offene_in_reihenfolge().size()).is_equal(0)


func test_ac1_ein_eingriff_legt_eintrag_und_auftrag_an() -> void:
	var takt: PruefErgebnis = _angenommen(_senden(Liniennetz.ART_TAKT_SETZEN,
			{Liniennetz.NUTZ_LINIE: EchterKernAufbau.LINIE, Liniennetz.NUTZ_STUFE: STUFE}, true))
	assert_int(_nachweis.eintraege().size()).is_equal(1)
	var offen: Array[KontrollAuftrag] = _a.kern.kontroll_verwaltung().offene_in_reihenfolge()
	assert_int(offen.size()).is_equal(1)
	assert_int(offen[0].eingriff_id).is_equal(takt.eingriff_id)
