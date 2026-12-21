## Zeitraffer Story 006: Sichtbarkeit im Lauf und Rückkehr einmal je Besuch, mit echtem Kern (SZ, Fake-Uhr,
## Fake-Scheibe, Fake-Wanduhr). Sichtbarkeit wird über [method Kern.sichtbarkeit_setzen] eingespeist (headless gibt es
## kein Signal). GDD `zeitraffer-rueckkehr-logbuch.md` Regel 15, Regel 18a, Edge Cases „Tab im Lauf versteckt“ vor und
## nach `besuch_pause_s`; AC-22, AC-28 (Teil Logik; Kopf und VERLAUF → Story 014); TR-zeitraffer-010.
##
## Reihenfolge je Bild wie im Host: Snapshot lesen, Besuchsgrenze, Abnehmer (Zustand, Lauf-Uhr, Grenze, Entnahme),
## dann [method Kern.bild].
extends GdUnitTestSuite

const PFAD_REGELN: String = "res://assets/data/darstellung/zeitraffer_regeln.json"
## `besuch_pause_s` aus `tests/fixtures/simulationskern/kern_regeln.json`.
const BESUCH_PAUSE_S: int = 300
## Fake-Scheibe: jede Zeitmessung rückt 100 µs vor; mit gleichem Budget endet jede Scheibe nach einem Schritt.
const JE_AUFRUF_US: int = 100
const ART_ZUG: StringName = &"test_zug"
const ID_ZUG: int = 7
## Abwesenheit hinter dem letzten SZ-Termin; F1 gibt `lauf_ms` = 5 000, der Lauf dauert gut 300 Bilder.
const ABWESENHEIT_S: int = 90000
## Wanduhrzeit je Bild in ms (60 fps).
const BILD_MS: int = 16
## Bilder im Lauf vor dem Verstecken: deutlich unter der Laufdauer, deutlich über null.
const LAUF_BILDER: int = 60
## Bilder bei verstecktem Tab bzw. nach dem Zeigen.
const PAUSE_BILDER: int = 5
## Obergrenze der Bilder bis Live; ein Hängen bricht hier ab.
const BILDER_MAX: int = 3000
## Besuchsgrenze aus einem früheren Besuch (Abschnitt `logbuch`).
const GESEHEN_ALT_S: int = 1000
const NEU_AB_ALT_S: int = 500
const KASSE_GESEHEN_ALT: int = 7000
const KASSE_NEU_AB_ALT: int = 4000

const _Z := ZeitrafferZustand.Zustand

var _sz: SzFabrik.SzAufbau
var _kern: Kern
var _lesesicht: LesesichtPort
var _regeln: ZeitrafferRegeln
var _zustand: ZeitrafferZustand
var _lauf_uhr: LaufUhr
var _abnehmer: ZeitrafferAbnehmer
var _quelle: LogbuchQuelle
var _grenze: Besuchsgrenze
# Fake-Wanduhr in ms und Spielzeit des letzten Snapshots (Quelle `t_fertig` der Lauf-Uhr).
var _ms: Array[int] = [0]
var _letzt_s: Array[int] = [0]
# Mitschrift der Zustandswechsel als [alt, neu].
var _wechsel: Array = []


func before_test() -> void:
	_ms = [0]
	_letzt_s = [0]
	_wechsel = []
	_regeln = ZeitrafferRegeln.aus_text(FileAccess.get_file_as_string(PFAD_REGELN), BESUCH_PAUSE_S)
	assert_object(_regeln).is_not_null()


# Baut SZ mit echtem Kern und öffnet nach ABWESENHEIT_S; dann Zeitraffer mit Besuchsgrenze aus einem früheren Besuch.
func _aufbauen() -> void:
	_sz = SzFabrik.sz_bauen()
	_kern = Kern.new(_sz.uhr, _sz.scheibe, _sz.speicher, _sz.regeln, null, KernEinstellungen.new())
	_kern.nachweis_anmelden(TestNachweis.new())
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	var b: Dictionary = (daten["klasse_b"] as Dictionary).duplicate()
	b["puffer_max"] = "65536"
	b["ereignisse_pro_tag"] = "86400"
	assert_bool(_kern.klasse_b_uebernehmen(b)).is_true()
	_kern.ereignis_tabellen_setzen({ART_ZUG: ID_ZUG}, {})
	var a: Dictionary = daten["klasse_a"] as Dictionary
	_kern.kontroll_grenzen_setzen(Ganzzahl.lesen(a["zwischenstand_max"]).wert,
			Ganzzahl.lesen(a["kontroll_versuche_max"]).wert)
	var vorgaben: Dictionary = {_sz.termine.schluessel(): _sz.termine}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		_kern.modul_registrieren(system)
	assert_bool(_kern.starten()).is_true()
	_kern.stand_uebernehmen(_sz.uhr.jetzt_s())
	_kern.zeit_pruefen()
	var phase: int = _sz.phasen[ART_ZUG] as int
	for ereignis: Ereignis in _sz.termine.geplante_ereignisse():
		assert_bool(_kern.warteschlange().planen(ereignis, phase, Fehlerzaehler.new())).is_true()
	_sz.scheibe.zuwachs_setzen(JE_AUFRUF_US, 0)
	_sz.scheibe.budget_setzen(JE_AUFRUF_US)
	_kern.sichtbarkeit_setzen(false)
	_sz.uhr.vorwaerts(ABWESENHEIT_S)
	_kern.sichtbarkeit_setzen(true)
	assert_int(_kern.kern_status().oeffnen_seit).is_equal(_sz.uhr.jetzt_s())
	_lesesicht = _kern.lesesicht_port()

	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	_zustand = ZeitrafferZustand.new(_lesesicht, _sz.uhr, _regeln)
	_lauf_uhr = LaufUhr.new(_regeln, fehler, func() -> int: return _ms[0], func() -> int: return _letzt_s[0])
	_abnehmer = ZeitrafferAbnehmer.new(_kern.ereignisstrom(), _zustand, _lauf_uhr, _regeln, fehler)
	_quelle = LogbuchQuelle.new()
	_quelle.zeiten_setzen(GESEHEN_ALT_S, NEU_AB_ALT_S)
	_quelle.kasse_gesehen_setzen(KASSE_GESEHEN_ALT)
	_quelle.kasse_neu_ab_setzen(KASSE_NEU_AB_ALT)
	_grenze = Besuchsgrenze.new(_quelle, _zustand, Callable())


# Ein Bild: Snapshot, Besuchsgrenze, Abnehmer, Kern.
func _bild() -> void:
	var snapshot: Snapshot = _lesesicht.snapshot()
	_letzt_s[0] = snapshot.spielzeit_s
	_ms[0] += BILD_MS
	_grenze.bild(snapshot)
	_abnehmer.bild(snapshot)
	_kern.bild()


func _wechsel_mitschreiben() -> void:
	_zustand.zustand_geaendert.connect(func(alt: int, neu: int) -> void: _wechsel.append([alt, neu]))


func _im_lauf() -> bool:
	return _zustand.zustand() == _Z.LAUF or _zustand.zustand() == _Z.WARTEN


# Tab für [param sekunden] Spielsekunden verstecken; währenddessen laufen [constant PAUSE_BILDER] Bilder.
func _verstecken(sekunden: int) -> void:
	_kern.sichtbarkeit_setzen(false)
	for i: int in PAUSE_BILDER:
		_bild()
	_sz.uhr.vorwaerts(sekunden)
	_kern.sichtbarkeit_setzen(true)


# Lauf, Tipp vor Live (Aufholen), bis Einsetzen, Folge endet (Rückkehr), Weiter: geschlossene Rückkehr-Ansicht.
func _rueckkehr_schliessen() -> void:
	_bild()
	assert_int(_zustand.zustand()).is_equal(_Z.LAUF)
	assert_bool(_abnehmer.tipp()).is_true()
	var bilder: int = 0
	while _zustand.zustand() != _Z.EINSETZEN and bilder < BILDER_MAX:
		_bild()
		bilder += 1
	assert_int(_zustand.zustand()).is_equal(_Z.EINSETZEN)
	assert_bool(_zustand.ereignis(ZeitrafferZustand.E_FOLGE_ENDET)).is_true()
	assert_int(_zustand.zustand()).is_equal(_Z.RUECKKEHR)
	assert_bool(_zustand.ereignis(ZeitrafferZustand.E_SCHLIESSEN)).is_true()
	assert_int(_zustand.zustand()).is_equal(_Z.RUHE)


# AC-22: Nach geschlossener Rückkehr-Ansicht und einer Pause von `besuch_pause_s` − 1 erscheint kein Halbblatt.
func test_ac22_kurze_pause_nach_geschlossener_rueckkehr_zeigt_kein_halbblatt() -> void:
	# Arrange
	_aufbauen()
	_rueckkehr_schliessen()
	_wechsel_mitschreiben()

	# Act
	_verstecken(BESUCH_PAUSE_S - 1)
	for i: int in PAUSE_BILDER:
		_bild()

	# Assert
	assert_int(_kern.kern_status().oeffnen_seit).is_equal(ZeitrafferZustand.KEIN_OEFFNEN)
	assert_int(_zustand.zustand()).is_equal(_Z.RUHE)
	assert_array(_wechsel).is_empty()


# AC-22, Gegenprobe: dieselbe Lage mit `besuch_pause_s` + 1 ist ein neues Öffnen und verlässt Ruhe.
func test_ac22_pause_ueber_besuch_pause_nach_rueckkehr_oeffnet_neuen_besuch() -> void:
	# Arrange
	_aufbauen()
	_rueckkehr_schliessen()
	_wechsel_mitschreiben()

	# Act
	_verstecken(BESUCH_PAUSE_S + 1)
	_bild()

	# Assert
	assert_int(_kern.kern_status().oeffnen_seit).is_equal(_sz.uhr.jetzt_s())
	assert_int(_zustand.zustand()).is_not_equal(_Z.RUHE)
	assert_array(_wechsel).is_not_empty()


# AC-28: Lange Pause im Lauf beendet den Lauf ohne Einsetz-Folge; der neue Lauf beginnt bei t0 = letztes t_lauf, die
# Besuchsgrenze steht auf dem Wert vor dem abgebrochenen Besuch, ebenso die Lesung `neu_ab_s`.
func test_ac28_lange_pause_im_lauf_startet_neuen_lauf_ab_t_lauf_mit_alter_grenze() -> void:
	# Arrange
	_aufbauen()
	for i: int in LAUF_BILDER:
		_bild()
	assert_bool(_im_lauf()).is_true()
	var t_vor: int = _lauf_uhr.t_lauf()
	assert_int(t_vor).is_greater(_zustand.geladen_s)
	var gesehen_vor: int = _grenze.gesehen_bis_s()
	var neu_ab_vor: int = _grenze.neu_ab_s()
	var kasse_neu_ab_vor: Variant = _grenze.kasse_neu_ab()
	var t_start: Array[int] = [-1]
	_zustand.zustand_geaendert.connect(func(alt: int, neu: int) -> void:
		if alt == _Z.RUHE and neu == _Z.LAUF:
			t_start[0] = _lauf_uhr.t_lauf())
	_wechsel_mitschreiben()

	# Act
	_verstecken(BESUCH_PAUSE_S + 1)
	var t_pause: int = _lauf_uhr.t_lauf()
	_bild()

	# Assert: im versteckten Tab ruhte die Lauf-Uhr.
	assert_int(t_pause).is_equal(t_vor)
	# Alter Lauf endet ohne Einsetzen und Rückkehr, neuer Lauf direkt danach.
	assert_int(_wechsel.size()).is_equal(2)
	assert_int(_wechsel[0][1]).is_equal(_Z.RUHE)
	assert_array([_Z.LAUF, _Z.WARTEN]).contains([_wechsel[0][0]])
	assert_array(_wechsel[1]).is_equal([_Z.RUHE, _Z.LAUF])
	assert_bool(_abnehmer.angemeldet()).is_true()
	# Neuer Lauf ab t0 = letztes t_lauf.
	assert_int(_zustand.geladen_s).is_equal(t_vor)
	assert_int(t_start[0]).is_equal(t_vor)
	# Grenzen wie vor dem abgebrochenen Besuch (dort: neu_ab := gesehen_bis, kasse_neu_ab := kasse_gesehen).
	assert_int(gesehen_vor).is_equal(GESEHEN_ALT_S)
	assert_int(neu_ab_vor).is_equal(GESEHEN_ALT_S)
	assert_int(kasse_neu_ab_vor as int).is_equal(KASSE_GESEHEN_ALT)
	assert_int(_quelle.gesehen_bis_s()).is_equal(gesehen_vor)
	assert_int(_quelle.neu_ab_s()).is_equal(neu_ab_vor)
	assert_int(_quelle.kasse_neu_ab()).is_equal(kasse_neu_ab_vor as int)
	# Lesung, aus der Kopf „Seit …“ und Block VERLAUF lesen (Story 014).
	assert_int(_grenze.neu_ab_s()).is_equal(neu_ab_vor)


# Edge Case „Tab im Lauf versteckt, vor `besuch_pause_s` zurück“: Lauf-Uhr ruht, der Lauf läuft an derselben Stelle weiter.
func test_kurze_pause_im_lauf_haelt_lauf_uhr_und_laeuft_an_derselben_stelle_weiter() -> void:
	# Arrange
	_aufbauen()
	for i: int in LAUF_BILDER:
		_bild()
	assert_bool(_im_lauf()).is_true()
	var t_vor: int = _lauf_uhr.t_lauf()
	var e_vor: int = _lauf_uhr.e_ms()
	_wechsel_mitschreiben()

	# Act
	_verstecken(BESUCH_PAUSE_S - 1)
	var t_pause: int = _lauf_uhr.t_lauf()
	var e_pause: int = _lauf_uhr.e_ms()
	_bild()

	# Assert
	assert_int(t_pause).is_equal(t_vor)
	assert_int(e_pause).is_equal(e_vor)
	assert_int(_lauf_uhr.e_ms()).is_less_equal(e_vor + BILD_MS)
	assert_int(_kern.kern_status().oeffnen_seit).is_equal(ZeitrafferZustand.KEIN_OEFFNEN)
	assert_bool(_im_lauf()).is_true()
	assert_array(_wechsel).is_empty()
	assert_bool(_abnehmer.angemeldet()).is_true()
