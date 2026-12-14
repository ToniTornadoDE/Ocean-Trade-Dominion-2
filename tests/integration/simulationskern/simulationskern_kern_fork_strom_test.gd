## Story 050 Teil C: Fork (AC-1), Ereignisstrom und Puffer (AC-2, AC-3), Kostensonde (AC-4) und Fork-Zufall (AC-B1)
## am echten [Kern].
extends GdUnitTestSuite

const ART_ZUG: StringName = &"test_zug"
const ID_ZUG: int = 7
const ZEITRAFFER_US: int = 2000000
const ABWESENHEIT_S: int = 3600
const TAG_S: int = 86400

## Scheibe, die die Uhrlesungen zählt.
class ZaehlScheibe extends FakeScheibe:
	var lesungen: int = 0

	func messen_us() -> int:
		lesungen += 1
		return super.messen_us()


var _sz: SzFabrik.SzAufbau
var _scheibe: ZaehlScheibe
var _kern: Kern


func before_test() -> void:
	_bauen()


# Baut Kern und Testsysteme mit den Klasse-B-Werten der Fixture; [param ueberschreiben] ersetzt einzelne Werte.
func _bauen(ueberschreiben: Dictionary = {}, messbau: bool = false) -> void:
	_sz = SzFabrik.sz_bauen()
	_scheibe = ZaehlScheibe.new()
	var einstellungen: KernEinstellungen = KernEinstellungen.new()
	einstellungen.messbau = messbau
	_kern = Kern.new(_sz.uhr, _scheibe, _sz.speicher, _sz.regeln, null, einstellungen)
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	var b: Dictionary = (daten["klasse_b"] as Dictionary).duplicate()
	b["puffer_max"] = "65536"
	b["ereignisse_pro_tag"] = str(TAG_S)
	b.merge(ueberschreiben, true)
	assert_bool(_kern.klasse_b_uebernehmen(b)).is_true()
	var a: Dictionary = daten["klasse_a"] as Dictionary
	_kern.kontroll_grenzen_setzen(Ganzzahl.lesen(a["zwischenstand_max"]).wert,
			Ganzzahl.lesen(a["kontroll_versuche_max"]).wert)
	_kern.ereignisse_je_sekunde_setzen(7000)
	_kern.welt_seed_setzen(_sz.welt_seed)
	_kern.ereignis_tabellen_setzen({ART_ZUG: ID_ZUG}, {})
	var vorgaben: Dictionary = {_sz.termine.schluessel(): _sz.termine,
			&"wirtschaft": TestSystemKommandos.new(&"wirtschaft", 77)}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		_kern.modul_registrieren(system)
	assert_bool(_kern.starten()).is_true()
	_kern.stand_uebernehmen(_sz.uhr.jetzt_s())
	_kern.zeit_pruefen()
	for ereignis: Ereignis in _sz.termine.geplante_ereignisse():
		assert_bool(_kern.warteschlange().planen(ereignis, _sz.phasen[ART_ZUG] as int,
				_kern.fehler_port().zaehler())).is_true()


func _summe() -> int:
	var ergebnis: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(_kern.abschnitte_schreiben())
	assert_bool(ergebnis.ok).is_true()
	return ergebnis.wert


# Lässt die Uhr um ABWESENHEIT_S vorgehen und rechnet bis Live; [param abnehmer] entnimmt nach jedem Bild.
func _nachholen_bis_live(abnehmer: bool = false) -> int:
	_sz.uhr.vorwaerts(ABWESENHEIT_S)
	_kern.zeit_pruefen()
	var entnommen: int = 0
	var n: int = 0
	while _kern.zustand() == KernZustand.NACHHOLEN and n < 1000:
		_kern.bild()
		if abnehmer:
			entnommen += _kern.ereignisstrom().entnehmen(100).size() / Ereignisstrom.WERTE_JE_EINTRAG
		n += 1
	assert_str(String(_kern.zustand())).is_equal(String(KernZustand.LIVE))
	return entnommen


func _ki_kommando() -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = TestSystemKommandos.ART_B
	k.besitzer = 2
	return k


# AC-1: Ein Fork mit KI- und Prognose-Kommandos, Fehlaufruf und Rechnen lässt den Hauptverlauf unberührt.
func test_ac1_fork_mit_kommandos_und_fehler_laesst_hauptverlauf_und_journal_unveraendert() -> void:
	var log_vorher: int = _kern._log.groesse()
	var e_vorher: int = _kern.fehler_wert()
	var summe_vorher: int = _summe()
	var speicher_vorher: int = _sz.speicher.aufrufe(FakeSpeicher.Aufruf.JOURNAL)
	var strom: Ereignisstrom = _kern.ereignisstrom() as Ereignisstrom
	strom.abonnieren(ZEITRAFFER_US)
	var fork: KernFork = _kern.fork(&"prognose", 0)
	assert_object(fork).is_not_null()
	assert_bool(fork.kommandos.kommando_senden(_ki_kommando()).angenommen).is_true()
	fork.fehler_port().melden(&"fehlaufruf", 1)
	fork.bis(ABWESENHEIT_S)
	assert_int(fork.spielzeit_s()).is_equal(ABWESENHEIT_S)
	assert_int(fork.fehler_wert()).is_greater(0)
	fork = null
	assert_int(_kern._log.groesse()).is_equal(log_vorher)
	assert_int(_kern.fehler_wert()).is_equal(e_vorher)
	assert_int(strom.eintraege()).is_equal(0)
	assert_int(_sz.speicher.aufrufe(FakeSpeicher.Aufruf.JOURNAL)).is_equal(speicher_vorher)
	assert_int(_summe()).is_equal(summe_vorher)
	# Gleicher Lauf ohne Fork endet mit gleicher Prüfsumme.
	_nachholen_bis_live()
	var mit_fork: int = _summe()
	_bauen()
	_nachholen_bis_live()
	assert_int(_summe()).is_equal(mit_fork)


func test_ac1_fork_vor_dem_start_ist_null() -> void:
	var kern: Kern = Kern.new(_sz.uhr, _scheibe, _sz.speicher, _sz.regeln, null, KernEinstellungen.new())
	assert_object(kern.fork(&"prognose", 0)).is_null()


# AC-2: Der Kern bemisst den Puffer nach Ereignisstrom.bemessen mit Abwesenheit und ereignisse_pro_tag.
func test_ac2_puffer_wird_aus_abwesenheit_und_ereignissen_pro_tag_bemessen() -> void:
	var strom: Ereignisstrom = _kern.ereignisstrom() as Ereignisstrom
	assert_bool(_kern.ereignisstrom().abonnieren(ZEITRAFFER_US)).is_true()
	_sz.uhr.vorwaerts(ABWESENHEIT_S)
	_kern.zeit_pruefen()
	_kern.bild()
	assert_int(strom.kapazitaet()).is_equal(Planung.ereignis_puffer(ZEITRAFFER_US, ABWESENHEIT_S, TAG_S, 65536))
	assert_int(strom.kapazitaet()).is_equal(ABWESENHEIT_S)


func test_ac2_puffer_ist_mindestens_1_und_hoechstens_puffer_max() -> void:
	_bauen({"ereignisse_pro_tag": "1"})
	_kern.ereignisstrom().abonnieren(ZEITRAFFER_US)
	_sz.uhr.vorwaerts(ABWESENHEIT_S)
	_kern.zeit_pruefen()
	_kern.bild()
	assert_int((_kern.ereignisstrom() as Ereignisstrom).kapazitaet()).is_equal(1)
	_bauen({"puffer_max": "50"})
	_kern.ereignisstrom().abonnieren(ZEITRAFFER_US)
	_sz.uhr.vorwaerts(ABWESENHEIT_S)
	_kern.zeit_pruefen()
	_kern.bild()
	assert_int((_kern.ereignisstrom() as Ereignisstrom).kapazitaet()).is_equal(50)


func test_ac2_abonnieren_mit_null_ueberspringt_ohne_puffer() -> void:
	var strom: Ereignisstrom = _kern.ereignisstrom() as Ereignisstrom
	_kern.ereignisstrom().abonnieren(0)
	_sz.uhr.vorwaerts(ABWESENHEIT_S)
	_kern.zeit_pruefen()
	assert_bool(strom.abonniert()).is_false()
	assert_int(strom.kapazitaet()).is_equal(0)
	_nachholen_bis_live()
	assert_int(strom.eintraege()).is_equal(0)


func test_ac2_ohne_puffer_max_gibt_es_keinen_strom() -> void:
	_bauen({"puffer_max": "0"})
	assert_object(_kern.ereignisstrom()).is_null()


# AC-3: Voller Puffer hält das Rechnen an; nach dem Entnehmen erreicht der Kern die Zielzeit mit gleicher Prüfsumme.
func test_ac3_voller_puffer_haelt_das_nachholen_an_bis_entnommen_wird() -> void:
	_bauen({"puffer_max": "2"})
	var strom: Ereignisstrom = _kern.ereignisstrom() as Ereignisstrom
	strom.abonnieren(ZEITRAFFER_US)
	_sz.uhr.vorwaerts(ABWESENHEIT_S)
	_kern.zeit_pruefen()
	for i: int in 5:
		_kern.bild()
	assert_bool(strom.gegendruck()).is_true()
	assert_int(strom.eintraege()).is_equal(2)
	assert_str(String(_kern.zustand())).is_equal(String(KernZustand.NACHHOLEN))
	var stand_s: int = _kern.spielzeit_s()
	for i: int in 5:
		_kern.bild()
	assert_int(_kern.spielzeit_s()).is_equal(stand_s)
	assert_int(strom.eintraege()).is_equal(2)
	assert_int(strom.entnehmen(2).size()).is_equal(2 * Ereignisstrom.WERTE_JE_EINTRAG)
	var n: int = 0
	while _kern.zustand() == KernZustand.NACHHOLEN and n < 1000:
		_kern.bild()
		strom.entnehmen(100)
		n += 1
	assert_str(String(_kern.zustand())).is_equal(String(KernZustand.LIVE))
	assert_int(strom.verworfene()).is_equal(0)
	var mit_abnehmer: int = _summe()
	_bauen({"puffer_max": "2"})
	_nachholen_bis_live()
	assert_int(_summe()).is_equal(mit_abnehmer)


func test_ac3_abmelden_hebt_den_gegendruck_auf() -> void:
	_bauen({"puffer_max": "1"})
	var strom: Ereignisstrom = _kern.ereignisstrom() as Ereignisstrom
	strom.abonnieren(ZEITRAFFER_US)
	_sz.uhr.vorwaerts(ABWESENHEIT_S)
	_kern.zeit_pruefen()
	for i: int in 3:
		_kern.bild()
	assert_bool(strom.gegendruck()).is_true()
	_kern.ereignisstrom().abmelden()
	var n: int = 0
	while _kern.zustand() == KernZustand.NACHHOLEN and n < 1000:
		_kern.bild()
		n += 1
	assert_str(String(_kern.zustand())).is_equal(String(KernZustand.LIVE))


# AC-4: Mit Messbau liefert die Sonde Werte je Art; ohne Messbau liest sie die Uhr nie. Der Zustand bleibt gleich.
func test_ac4_messbau_liefert_werte_und_ohne_messbau_keine_uhrlesung_der_sonde() -> void:
	_bauen({}, false)
	_nachholen_bis_live()
	var lesungen_ohne: int = _scheibe.lesungen
	var summe_ohne: int = _summe()
	var e_ohne: int = _kern.fehler_wert()
	var log_ohne: int = _kern._log.groesse()
	assert_int(_kern.kosten_sonde().anzahl(ART_ZUG)).is_equal(0)
	assert_array(_kern.kosten_sonde().arten()).is_empty()
	_bauen({}, true)
	_nachholen_bis_live()
	assert_array(_kern.kosten_sonde().arten()).contains_exactly([ART_ZUG])
	assert_int(_kern.kosten_sonde().anzahl(ART_ZUG)).is_equal(3)
	# Zwei Uhrlesungen je Ereignis, sonst läuft nichts anders.
	assert_int(_scheibe.lesungen - lesungen_ohne).is_equal(2 * 3)
	assert_int(_summe()).is_equal(summe_ohne)
	assert_int(_kern.fehler_wert()).is_equal(e_ohne)
	assert_int(_kern._log.groesse()).is_equal(log_ohne)


func test_ac4_fork_erbt_die_sonde_nicht() -> void:
	_bauen({}, true)
	var fork: KernFork = _kern.fork(&"prognose", 0)
	var lesungen: int = _scheibe.lesungen
	fork.bis(ABWESENHEIT_S)
	assert_int(_scheibe.lesungen).is_equal(lesungen)
	assert_int(_kern.kosten_sonde().anzahl(ART_ZUG)).is_equal(0)


# AC-B1: Zwei Forks vom selben Stand ziehen denselben Zufall; der Zufall stammt vom Hauptverlauf.
func test_acb1_zwei_forks_ziehen_denselben_zufall_und_enden_mit_gleicher_summe() -> void:
	var haupt: ZufallZustand = _kern.zufall_zustand()
	haupt.ziehen(_sz.welt_seed, 5, 9, 0, _kern.fehler_port().zaehler())
	var a: KernFork = _kern.fork(&"zwischenstand", 0)
	var b: KernFork = _kern.fork(&"zwischenstand", 0)
	assert_int(a.zufall_zustand().letzter_index(5, 9)).is_equal(0)
	assert_int(a.ziehen(5, 9, 1)).is_equal(b.ziehen(5, 9, 1))
	assert_int(a.ziehen(5, 9, 1 + 1)).is_equal(Zufall.zufall_wert(_sz.welt_seed, 5, 9, 2))
	assert_int(haupt.letzter_index(5, 9)).is_equal(0)
	assert_bool(a.kommandos.kommando_senden(_ki_kommando()).angenommen).is_true()
	assert_bool(b.kommandos.kommando_senden(_ki_kommando()).angenommen).is_true()
	a.bis(ABWESENHEIT_S)
	b.bis(ABWESENHEIT_S)
	assert_int(a.spielzeit_s()).is_equal(b.spielzeit_s())
	assert_int(a.fehler_wert()).is_equal(b.fehler_wert())


func test_acb1_besuch_verdrahtung_nutzt_den_zufall_des_hauptverlaufs() -> void:
	assert_object(_kern.zwischenstand_ablauf()).is_not_null()
	assert_object(_kern.zwischenstand_ablauf()._verlauf.zufall).is_same(_kern.zufall_zustand())
	assert_int(_kern.zwischenstand_ablauf()._verlauf.welt_seed).is_equal(_sz.welt_seed)
