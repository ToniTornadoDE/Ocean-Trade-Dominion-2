## Story 049: Laden, Journal-Wiedergabe und Nachholen im echten [Kern] (Schritte 7 bis 11, ADR-0002 §9).
## Ein Protokoll-Testsystem zeichnet die Hook-Reihenfolge auf; der Speicher ist der [FakeSpeicher].
extends GdUnitTestSuite

const ABWESENHEIT_S: int = 60
const ART_ZUG: StringName = &"test_zug"
const SCHLUESSEL_KOMMANDOS: StringName = &"wirtschaft"
const SCHLUESSEL_PROTOKOLL: StringName = &"schiffe"
const T_ERSTES: int = 15
const T_ZWEITES: int = 25


## Zeichnet Hooks und Zeitpunkte des ersten Kommandos auf.
class ProtokollSystem extends TestSystemBasis:
	var protokoll: Array[String] = []
	var verletzt: bool = false

	func nach_laden_ableiten(_lesesichten: LesesichtRegister) -> void:
		protokoll.append("ableiten")

	func nach_laden(_kontext: Ladekontext) -> void:
		protokoll.append("nach_laden")

	func invarianten() -> Array[Invariante]:
		var i: Invariante = Invariante.new()
		i.name = &"protokoll_invariante"
		i.pruefung = func(_s: LesesichtRegister) -> bool:
			protokoll.append("invariante")
			return not verletzt
		return [i]


var _sz: SzFabrik.SzAufbau
var _protokoll: ProtokollSystem
var _kommandos: TestSystemKommandos
var _klasse_b: Dictionary


func before_test() -> void:
	_sz = _bauen()


func _bauen() -> SzFabrik.SzAufbau:
	var aufbau: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	# sz_bauen registriert die Testsysteme; hier ersetzen wir zwei Stellen durch eigene Systeme.
	aufbau.kern = Kern.new(aufbau.uhr, aufbau.scheibe, aufbau.speicher, aufbau.regeln, null,
			KernEinstellungen.new())
	_klasse_b = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)
	aufbau.kern.rueckstand_max_setzen(_klasse_b[&"live_rueckstand_max_s"] as int)
	aufbau.kern.nachhol_sicherung_setzen(_klasse_b[&"nachhol_sicherung_s"] as int)
	aufbau.kern.ereignisse_je_sekunde_setzen(7000)
	_protokoll = ProtokollSystem.new(SCHLUESSEL_PROTOKOLL)
	_kommandos = TestSystemKommandos.new(SCHLUESSEL_KOMMANDOS)
	var vorgaben: Dictionary = {aufbau.termine.schluessel(): aufbau.termine,
			SCHLUESSEL_PROTOKOLL: _protokoll, SCHLUESSEL_KOMMANDOS: _kommandos}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		aufbau.kern.modul_registrieren(system)
	assert_bool(aufbau.kern.starten()).is_true()
	return aufbau


func _kommando(zeit_s: int) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = TestSystemKommandos.ART_B
	k.besitzer = 1
	k.zeitstempel = zeit_s
	return k


# Gültiger Platz bei Spielzeit 0, Log-Ende 5, zwei Journal-Einträge.
func _stand(angewendet: int = 0, mit_journal: bool = true) -> LadeStand:
	var stand: LadeStand = LadeStand.new()
	for modul: Fachsystem in _sz.kern.module_in_ordnung():
		var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
		schreiber.schluessel = modul.schluessel()
		schreiber.version = modul.version()
		modul.abschnitt_schreiben(schreiber)
		stand.abschnitte[String(modul.schluessel())] = LadeStand.Abschnitt.new(schreiber.version, schreiber.werte())
	stand.abschnitte[String(SCHLUESSEL_KOMMANDOS)] = LadeStand.Abschnitt.new(1, [angewendet])
	stand.kopf.spielzeit_s = 0
	stand.kopf.journal_basis = 1
	stand.log_ende = 5
	for i: int in 5:
		stand.log.append(_kommando(0))
	if mit_journal:
		stand.eintraege = [
			JournalWiedergabe.Eintrag.aus_kommando(5, 1, _kommando(T_ERSTES)),
			JournalWiedergabe.Eintrag.aus_kommando(6, 1, _kommando(T_ZWEITES)),
		]
	return stand


func _summe(aufbau: SzFabrik.SzAufbau) -> String:
	var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(aufbau.kern.abschnitte_schreiben())
	assert_bool(e.ok).is_true()
	return e.als_text()


# Schreibt einen gültigen Platz in den Fake (Vorbereitung), damit der Speicher L1 meldet.
func _platz_vorbereiten() -> int:
	_sz.speicher.platz_schreiben({"x": [1]}, PlatzKopf.new())
	var vorher: int = _sz.speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)
	return vorher


func _laden(stand: LadeStand) -> void:
	_platz_vorbereiten()
	_sz.uhr.vorwaerts(ABWESENHEIT_S)
	assert_bool(_sz.kern.laden_starten(func() -> LadeStand: return stand)).is_true()


func _ergebnis(code: StringName, grund: StringName) -> LadeErgebnis:
	var e: LadeErgebnis = LadeErgebnis.new()
	e.code = code
	e.grund = grund
	return e


# AC-1
func test_laden_ruft_die_schritte_in_reihenfolge_und_wechselt_vor_dem_journal() -> void:
	_laden(_stand())
	assert_array(_protokoll.protokoll).is_equal(["ableiten", "nach_laden", "invariante"])
	assert_str(String(_sz.kern.zustand())).is_equal("nachholen")
	assert_int(_kommandos.angewendet_anzahl).is_equal(0)
	assert_int(_sz.kern.spielzeit_s()).is_equal(0)


# AC-2
func test_nachholen_bis_zur_zielzeit_spielt_das_journal_und_gleicht_dem_ununterbrochenen_lauf() -> void:
	_laden(_stand())
	_sz.scheibe.budget_setzen(1)
	var scheiben: int = 0
	while _sz.kern.zustand() == &"nachholen" and scheiben < 100:
		_sz.kern.nachholen_scheibe()
		scheiben += 1
	assert_str(String(_sz.kern.zustand())).is_equal("live")
	assert_int(_kommandos.angewendet_anzahl).is_equal(2)
	assert_int(_sz.kern.spielzeit_s()).is_equal(ABWESENHEIT_S)
	# Der ununterbrochene Lauf: beide Kommandos stehen schon im Stand, nichts ist nachzuholen.
	var referenz: SzFabrik.SzAufbau = _bauen_referenz()
	assert_str(_summe(_sz)).is_equal(_summe(referenz))


func _bauen_referenz() -> SzFabrik.SzAufbau:
	var vorher: SzFabrik.SzAufbau = _sz
	var kommandos_vorher: TestSystemKommandos = _kommandos
	var protokoll_vorher: ProtokollSystem = _protokoll
	var referenz: SzFabrik.SzAufbau = _bauen()
	_sz = referenz
	_sz.uhr.vorwaerts(ABWESENHEIT_S)
	_platz_vorbereiten()
	var stand: LadeStand = _stand(2, false)
	stand.kopf.spielzeit_s = ABWESENHEIT_S
	assert_bool(_sz.kern.laden_starten(func() -> LadeStand: return stand)).is_true()
	assert_str(String(_sz.kern.zustand())).is_equal("live")
	_sz = vorher
	_kommandos = kommandos_vorher
	_protokoll = protokoll_vorher
	return referenz


# AC-3
@warning_ignore("unused_parameter")
func test_scheitern_laesst_den_kern_in_laden_und_schreibt_nichts(
		code: StringName, grund: StringName,
		test_parameters: Array = [[&"L2", &"leer"], [&"L4", &"x"], [&"L5", &"x"], [&"L6", &"x"], [&"L7", &"x"], [&"L8", &"x"], [&"L9", &"x"]]) -> void:
	var summe: String = _summe(_sz)
	var angefragt: Array[int] = [0]
	var stand: LadeStand = _stand()
	var quelle: Callable = func() -> LadeStand:
		angefragt[0] += 1
		return stand
	_sz.uhr.vorwaerts(ABWESENHEIT_S)
	# Der leere Fake meldet L2 selbst; danach meldet der Test das Ergebnis, wie der Spielstand es täte.
	assert_bool(_sz.kern.laden_starten(quelle)).is_true()
	_sz.speicher.geladen.emit(_ergebnis(code, grund))
	assert_str(String(_sz.kern.zustand())).is_equal("laden")
	assert_int(angefragt[0]).is_equal(0)
	assert_str(_summe(_sz)).is_equal(summe)
	assert_int(_kommandos.angewendet_anzahl).is_equal(0)
	assert_int(_sz.speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)).is_equal(0)


# AC-3, Gegenprobe
func test_gueltiger_platz_wechselt_nach_nachholen() -> void:
	_laden(_stand())
	assert_str(String(_sz.kern.zustand())).is_equal("nachholen")
	assert_str(String(_sz.kern.lade_grund())).is_equal("")


# AC-3, kein halb geladener Zustand
func test_unlesbarer_abschnitt_aendert_nichts_und_bleibt_in_laden() -> void:
	var stand: LadeStand = _stand(0)
	stand.abschnitte[String(SCHLUESSEL_KOMMANDOS)] = LadeStand.Abschnitt.new(1, ["kein_int"])
	stand.abschnitte[String(SCHLUESSEL_PROTOKOLL)] = LadeStand.Abschnitt.new(1, [])
	var summe: String = _summe(_sz)
	_laden(stand)
	assert_str(String(_sz.kern.zustand())).is_equal("laden")
	assert_str(String(_sz.kern.lade_grund())).is_equal("abschnitt_unlesbar")
	assert_str(_summe(_sz)).is_equal(summe)
	assert_int(_sz.kern.spielzeit_s()).is_equal(0)
	# Nur der Platz der Vorbereitung; der Kern schrieb nichts.
	assert_int(_sz.speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)).is_equal(1)


# AC-4
func test_verletzte_invariante_erhoeht_e_und_das_laden_gelingt() -> void:
	_protokoll.verletzt = true
	_laden(_stand())
	assert_str(String(_sz.kern.zustand())).is_equal("nachholen")
	assert_int(_sz.kern.fehler_wert()).is_equal(1)
	assert_str(String(_sz.kern.erster_fehler_art())).is_equal("protokoll_invariante")


# AC-5
func test_abwesenheit_null_geht_ohne_scheiben_nach_live() -> void:
	_platz_vorbereiten()
	assert_bool(_sz.kern.laden_starten(func() -> LadeStand: return _stand())).is_true()
	assert_str(String(_sz.kern.zustand())).is_equal("live")
	assert_int(_sz.kern.scheiben_geplant()).is_equal(0)
	assert_bool(_sz.kern.auf_zielzeit_vorruecken()).is_false()


func test_auf_zielzeit_vorruecken_rechnet_mit_dem_echten_nachholen() -> void:
	_laden(_stand())
	_sz.scheibe.budget_setzen(1)
	assert_int(_sz.kern.scheiben_geplant()).is_equal(-1)
	assert_bool(_sz.kern.auf_zielzeit_vorruecken()).is_true()
	assert_int(_kommandos.angewendet_anzahl).is_equal(2)
	assert_int(_sz.kern.scheiben_geplant()).is_greater(0)
	assert_str(String(_sz.kern.zustand())).is_equal("live")


# AC-6
func test_nachholen_ueber_die_frist_schreibt_einen_platz_ueber_den_kern_seam() -> void:
	var frist_ms: int = (_klasse_b[&"nachhol_sicherung_s"] as int) * 1000
	var stand: LadeStand = _stand()
	stand.termine = func(lauf: EreignisLauf) -> void:
		for e: Ereignis in _sz.termine.geplante_ereignisse():
			lauf.ereignis_planen(e, _sz.phasen[ART_ZUG] as int)
	_laden(stand)
	_sz.scheibe.budget_setzen(1)
	_sz.kern.sichtbare_zeit_setzen(1000)
	_sz.kern.nachholen_scheibe()
	assert_int(_sz.speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)).is_equal(1)
	_sz.kern.sichtbare_zeit_setzen(1000 + frist_ms)
	_sz.kern.nachholen_scheibe()
	assert_int(_sz.speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)).is_equal(2)
	assert_int(_sz.speicher.platz_nummer(&"A") + _sz.speicher.platz_nummer(&"B")).is_greater(0)
	# Review 049: Der Kopf des Seam-Platzes trägt Spielzeit und echte Regeldaten-Version.
	var neuester: StringName = &"A" if _sz.speicher.platz_nummer(&"A") > _sz.speicher.platz_nummer(&"B") else &"B"
	var inhalt: Array = bytes_to_var(_sz.speicher.platz_bytes(neuester)) as Array
	var kopf: Dictionary = inhalt[1] as Dictionary
	assert_int(kopf[&"regeldaten_version"] as int).is_equal(_sz.regeln.version())
	assert_int(kopf[&"spielzeit_s"] as int).is_equal(_sz.kern.spielzeit_s())
