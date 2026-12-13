## Sicherungs-Seam in [Nachholen] (Story 048): AC-1 bis AC-7. Der Fake-Fristgeber ist der Test selbst:
## er meldet feste Werte der sichtbaren Zeit über [method Nachholen.sichtbare_zeit_setzen].
## Je Scheibe läuft genau ein Ereignis (Budget 1 mal JE_EREIGNIS_US), damit jede Scheibe ein Ereignisrand ist.
extends GdUnitTestSuite

const JE_EREIGNIS_US: int = 100
const ART_ZUG: StringName = &"test_zug"
const T0_MS: int = 1000000

var SICHERUNG_MS: int = 0
var _sz: SzFabrik.SzAufbau
var _spielzeit: Spielzeit
var _lauf: EreignisLauf
var _schlange: EreignisWarteschlange
var _systeme: Array[Fachsystem]
var _kz: KernZustand
var _aufrufe: Array[Dictionary] = []


func before_test() -> void:
	var werte: Dictionary = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)
	assert_bool(werte.has(&"nachhol_sicherung_s")).is_true()
	SICHERUNG_MS = (werte[&"nachhol_sicherung_s"] as int) * 1000
	_sz = SzFabrik.sz_bauen()
	assert_bool(_sz.kern.starten()).is_true()
	_systeme = _sz.kern.module_in_ordnung()
	_schlange = EreignisWarteschlange.new()
	_spielzeit = Spielzeit.new(_sz.uhr.jetzt_s())
	_lauf = EreignisLauf.new(_schlange, _spielzeit, Fehlerzaehler.new(), _systeme, 7000)
	for ereignis: Ereignis in _sz.termine.geplante_ereignisse():
		assert_bool(_lauf.ereignis_planen(ereignis, _sz.phasen[ART_ZUG] as int)).is_true()
	_aufrufe.clear()


func _ziel_s() -> int:
	var summe: int = _sz.uhr.jetzt_s()
	for schritt: int in _sz.uhr_schritte_s:
		summe += schritt
	return summe


func _bauen(je_scheibe: int, haken: Callable = Callable(), weg: JournalWeg = null) -> Nachholen:
	_sz.scheibe.zuwachs_setzen(0, JE_EREIGNIS_US)
	_sz.scheibe.budget_setzen(je_scheibe * JE_EREIGNIS_US)
	_kz = KernZustand.new(KernStatus.new())
	_kz.geladen()
	var melden: Callable = func(_zeit_s: int) -> void:
		_sz.scheibe.ereignis_melden(1)
	var nachholen: Nachholen = Nachholen.new(_lauf, _spielzeit, _sz.scheibe, _kz,
			KernEinstellungen.new(), [], null, melden)
	if haken.is_valid():
		nachholen.sicherung_anbinden(haken, SICHERUNG_MS, weg)
	return nachholen


# Haken, der Zahl der Ereignisse, laufenden Schlüssel und Spielzeit festhält.
func _beobachter(nachholen_ref: Array) -> Callable:
	return func(zeit_s: int) -> void:
		_aufrufe.append({
			&"ereignisse": (nachholen_ref[0] as Nachholen).ereignisse(),
			&"laufend_null": _schlange.laufender_schluessel() == null,
			&"zeit_s": zeit_s,
			&"spielzeit_s": _spielzeit.sekunden(),
		})


func _summe() -> int:
	var schreiber: Array[AbschnittSchreiber] = []
	for system: Fachsystem in _systeme:
		var s: AbschnittSchreiber = AbschnittSchreiber.new()
		s.schluessel = system.schluessel()
		s.version = system.version()
		system.abschnitt_schreiben(s)
		schreiber.append(s)
	return Pruefsumme.ueber_abschnitte(schreiber).wert


func _abschnitte() -> Dictionary:
	var abschnitte: Dictionary = {}
	for system: Fachsystem in _systeme:
		var s: AbschnittSchreiber = AbschnittSchreiber.new()
		s.schluessel = system.schluessel()
		s.version = system.version()
		system.abschnitt_schreiben(s)
		abschnitte[String(s.schluessel)] = s.werte()
	return abschnitte


func _start(nachholen: Nachholen) -> void:
	nachholen.sichtbare_zeit_setzen(T0_MS)
	assert_bool(nachholen.starten(_ziel_s())).is_true()


# AC-1
func test_haken_feuert_erst_bei_voller_frist_genau_einmal() -> void:
	var ref: Array = [null]
	var n: Nachholen = _bauen(1, _beobachter(ref))
	ref[0] = n
	_start(n)
	n.sichtbare_zeit_setzen(T0_MS + SICHERUNG_MS - 1)
	n.scheibe_rechnen()
	assert_int(_aufrufe.size()).is_equal(0)
	n.sichtbare_zeit_setzen(T0_MS + SICHERUNG_MS)
	n.scheibe_rechnen()
	assert_int(_aufrufe.size()).is_equal(1)
	n.scheibe_rechnen()
	assert_int(_aufrufe.size()).is_equal(1)


# AC-2
func test_haken_sieht_keinen_halb_gerechneten_eintrag() -> void:
	var ref: Array = [null]
	var n: Nachholen = _bauen(1, _beobachter(ref))
	ref[0] = n
	_start(n)
	n.sichtbare_zeit_setzen(T0_MS + SICHERUNG_MS)
	n.scheibe_rechnen()
	assert_int(_aufrufe.size()).is_equal(1)
	assert_bool(_aufrufe[0][&"laufend_null"]).is_true()
	assert_int(_aufrufe[0][&"ereignisse"]).is_equal(1)
	assert_int(_aufrufe[0][&"zeit_s"]).is_equal(_aufrufe[0][&"spielzeit_s"])


# AC-3
func test_vergleich_beginnt_nach_jeder_sicherung_neu() -> void:
	var ref: Array = [null]
	var n: Nachholen = _bauen(1, _beobachter(ref))
	ref[0] = n
	_start(n)
	var t1: int = T0_MS + SICHERUNG_MS
	n.sichtbare_zeit_setzen(t1)
	n.scheibe_rechnen()
	assert_int(_aufrufe.size()).is_equal(1)
	n.sichtbare_zeit_setzen(t1 + SICHERUNG_MS - 1)
	n.scheibe_rechnen()
	assert_int(_aufrufe.size()).is_equal(1)
	n.sichtbare_zeit_setzen(t1 + SICHERUNG_MS)
	n.scheibe_rechnen()
	assert_int(_aufrufe.size()).is_equal(2)


# AC-4
func test_offener_journal_eintrag_haelt_die_sicherung_bis_zur_bestaetigung() -> void:
	var laden: Laden = Laden.new(_sz.speicher)
	var weg: JournalWeg = JournalWeg.new(_sz.speicher)
	var haken: Callable = func(zeit_s: int) -> void:
		laden.platz_sichern(_abschnitte(), Nachholen.sicherung_kopf(zeit_s, 5, []), 0)
	var n: Nachholen = _bauen(1, haken, weg)
	_start(n)
	_sz.speicher.modus_setzen(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.VERSPAETET)
	var kommando: Kommando = Kommando.new()
	kommando.art = &"t_setze"
	weg.anhaengen(0, kommando)
	assert_bool(weg.wartet()).is_true()
	n.sichtbare_zeit_setzen(T0_MS + SICHERUNG_MS)
	n.scheibe_rechnen()
	assert_int(_sz.speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)).is_equal(0)
	assert_int(n.sicherungen()).is_equal(0)
	_sz.speicher.ausliefern()
	assert_bool(weg.wartet()).is_false()
	n.scheibe_rechnen()
	assert_int(_sz.speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)).is_equal(1)
	assert_int(n.sicherungen()).is_equal(1)


# AC-5
@warning_ignore("unused_parameter")
func test_haken_aendert_keinen_zustand(
		je_scheibe: int, test_parameters: Array = [[1], [7], [1000]]) -> void:
	var ohne: Nachholen = _bauen(je_scheibe)
	assert_bool(ohne.starten(_ziel_s())).is_true()
	while ohne.laeuft():
		ohne.scheibe_rechnen()
	var summe_ohne: int = _summe()
	var ereignisse_ohne: int = ohne.ereignisse()
	var zeit_ohne: int = _spielzeit.sekunden()
	before_test()
	var laden: Laden = Laden.new(_sz.speicher)
	var haken: Callable = func(zeit_s: int) -> void:
		laden.platz_sichern(_abschnitte(), Nachholen.sicherung_kopf(zeit_s, 5, []), 0)
	var mit: Nachholen = _bauen(je_scheibe, haken)
	_start(mit)
	var t: int = T0_MS
	while mit.laeuft():
		t += SICHERUNG_MS
		mit.sichtbare_zeit_setzen(t)
		mit.scheibe_rechnen()
	assert_int(mit.sicherungen()).is_greater(0)
	assert_int(_summe()).is_equal(summe_ohne)
	assert_int(mit.ereignisse()).is_equal(ereignisse_ohne)
	assert_int(_spielzeit.sekunden()).is_equal(zeit_ohne)


# AC-6
func test_platz_kopf_traegt_journal_basis_der_offenen_generation() -> void:
	var laden: Laden = Laden.new(_sz.speicher)
	var offene: Array[Array] = [[4]]
	var haken: Callable = func(zeit_s: int) -> void:
		var generationen: Array[int] = []
		for g: int in offene[0]:
			generationen.append(g)
		laden.platz_sichern(_abschnitte(), Nachholen.sicherung_kopf(zeit_s, 5, generationen), 0)
	var n: Nachholen = _bauen(1, haken)
	_start(n)
	n.sichtbare_zeit_setzen(T0_MS + SICHERUNG_MS)
	n.scheibe_rechnen()
	var mit_offen: Dictionary = _letzter_kopf()
	assert_int(mit_offen[&"journal_basis"]).is_equal(4)
	assert_int(mit_offen[&"spielzeit_s"]).is_equal(_spielzeit.sekunden())
	offene[0] = []
	n.sichtbare_zeit_setzen(T0_MS + 2 * SICHERUNG_MS)
	n.scheibe_rechnen()
	assert_int(_letzter_kopf()[&"journal_basis"]).is_equal(5)


func _letzter_kopf() -> Dictionary:
	var name: StringName = &"A"
	if _sz.speicher.platz_nummer(&"B") > _sz.speicher.platz_nummer(&"A"):
		name = &"B"
	var inhalt: Array = bytes_to_var(_sz.speicher.platz_bytes(name))
	return inhalt[1] as Dictionary


# AC-7
func test_ohne_abwesenheit_und_ausserhalb_des_nachholens_feuert_der_haken_nie() -> void:
	var ref: Array = [null]
	var n: Nachholen = _bauen(1, _beobachter(ref))
	ref[0] = n
	n.sichtbare_zeit_setzen(T0_MS)
	assert_bool(n.starten(_spielzeit.sekunden())).is_false()
	n.sichtbare_zeit_setzen(T0_MS + 10 * SICHERUNG_MS)
	assert_int(n.scheibe_rechnen()).is_equal(0)
	assert_int(_aufrufe.size()).is_equal(0)
	# Nach dem Ende des Nachholens bleibt der Haken still.
	assert_bool(n.starten(_ziel_s())).is_true()
	while n.laeuft():
		n.scheibe_rechnen()
	var davor: int = _aufrufe.size()
	n.sichtbare_zeit_setzen(T0_MS + 20 * SICHERUNG_MS)
	n.scheibe_rechnen()
	assert_int(_aufrufe.size()).is_equal(davor)


func test_fork_hat_keinen_haken_und_schreibt_nie_in_den_speicher() -> void:
	var quelle: String = FileAccess.get_file_as_string("res://src/kern/kern_fork.gd")
	assert_bool(quelle.is_empty()).is_false()
	assert_bool(quelle.contains("sicherung_anbinden")).is_false()
	assert_bool(quelle.contains("platz_schreiben")).is_false()
	assert_int(_sz.speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)).is_equal(0)
