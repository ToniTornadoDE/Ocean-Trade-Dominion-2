## Engpass Story 036 (AC-2 der Brennpunkte-Story 020): der Hook `Engpass.lesesicht(register)` liefert die
## Fassade [EngpassRegisterLesesicht]; sie baut Besitzer- und Paarsicht bei jedem Aufruf neu (ADR-0005 §3).
extends GdUnitTestSuite

const HAFEN: int = 1
const BESITZER: int = 1
const STAU_DAUER_S: int = 14400
const PHASEN: Dictionary = {&"nachfrage_wandel": 5, &"fracht_entsteht": 10, &"fracht_start": 20,
		&"nachfrage_phase": 30}

## Double der [SchiffeApi]: nimmt nur Rückrufe auf.
class SchiffeDouble extends SchiffeApi:
	func kai_zugewiesen(_schiff: int) -> void:
		return

	func takt_geaendert(_linie: int) -> void:
		return

	func linie_aufgeloest(_linie: int) -> void:
		return

	func schiff_anlegen_pruefen(_besitzer: int, _hafen: int, _klasse: int) -> PruefErgebnis:
		return PruefErgebnis.new()

	func schiff_anlegen(_quelle: int, _besitzer: int, _hafen: int, _klasse: int) -> void:
		return


var _sz: SzFabrik.SzAufbau
var _kern: Kern
var _haus: Engpass


func before_test() -> void:
	var p: EngpassRegeldaten.Pruefung = EngpassRegeldaten.pruefen(STAU_DAUER_S, 600, 60, 1200, 6, 300, 120)
	assert_bool(p.ok()).is_true()
	_haus = Engpass.new(KernEinstellungen.new(), p.regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))
	_sz = SzFabrik.sz_bauen()
	_kern = Kern.new(_sz.uhr, _sz.scheibe, _sz.speicher, Regeldaten.new(1, null, PHASEN), null, KernEinstellungen.new())
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle({&"engpass": _haus}):
		_kern.modul_registrieren(system)
	_kern.api_anmelden(&"schiffe", &"SchiffeApi", SchiffeDouble.new())
	_kern.api_anmelden(&"wirtschaft", &"WirtschaftApi", WaDouble.new())
	_kern.api_anmelden(&"engpass", &"EngpassApi", _haus.api())
	assert_bool(_kern.starten()).is_true()
	assert_str(_kern.startfehler()).is_empty()
	assert_int(_kern.welt_gruenden(_gruendung())).is_greater_equal(0)


func _gruendung() -> Gruendung:
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = HAFEN
	g.welt_seed = 20261215
	return g


func _stau_legen(hafen: int, alter_s: int) -> void:
	var paar: EngpassZustand.EngpassPaar = EngpassZustand.EngpassPaar.new()
	paar.warteschlange.append(EngpassZustand.EngpassAnfrage.neu(1001, 1, 0))
	paar.stau_seit = _kern._lesesichten.laufzeit_s() - alter_s
	_haus.zustand().paar_setzen(BESITZER, hafen, paar)


# Der Hook liefert die Fassade; das Register setzt snapshot_id -1.
func test_hook_liefert_fassade_mit_snapshot_minus_eins() -> void:
	var sicht: Lesesicht = _kern._lesesichten.sicht(&"engpass")
	assert_object(sicht).is_instanceof(EngpassRegisterLesesicht)
	assert_int(sicht.snapshot_id).is_equal(-1)


# Die Fassade baut mit Besitzer und Hafen; kein Zwischenspeicher: eine Änderung im Zustand ist beim
# nächsten Aufruf sichtbar, auch an derselben Fassade.
func test_fassade_baut_bei_jedem_aufruf_neu() -> void:
	var f: EngpassRegisterLesesicht = _kern._lesesichten.sicht(&"engpass") as EngpassRegisterLesesicht
	assert_int(f.besitzer_sicht(BESITZER).gesamtzahl).is_equal(0)
	assert_int(f.paar_sicht(BESITZER, HAFEN).lage).is_equal(EngpassPaarSicht.Lage.FREI)
	_stau_legen(HAFEN, 2 * STAU_DAUER_S)
	var b: EngpassBesitzerSicht = f.besitzer_sicht(BESITZER)
	assert_int(b.gesamtzahl).is_equal(1)
	assert_int(b.engpaesse[0].hafen).is_equal(HAFEN)
	assert_int(b.engpaesse[0].schwere_pm).is_equal(2000)
	assert_int(f.paar_sicht(BESITZER, HAFEN).lage).is_equal(EngpassPaarSicht.Lage.KAI_ENGPASS)
	assert_object(f.besitzer_sicht(BESITZER)).is_not_same(b)


# Parameter wählen die Sicht: ein anderer Besitzer und ein anderer Hafen sehen den Stau nicht.
func test_parameter_wahlen_besitzer_und_hafen() -> void:
	_stau_legen(HAFEN, 2 * STAU_DAUER_S)
	var f: EngpassRegisterLesesicht = _kern._lesesichten.sicht(&"engpass") as EngpassRegisterLesesicht
	assert_int(f.besitzer_sicht(2).gesamtzahl).is_equal(0)
	assert_int(f.paar_sicht(BESITZER, 2).lage).is_not_equal(EngpassPaarSicht.Lage.KAI_ENGPASS)


# `kais` nennt dieselbe Zahl wie die Paar-Sicht: `start_kais` ohne Eintrag, sonst die gespeicherte Abweichung.
func test_kais_gleicht_der_paar_sicht() -> void:
	# Arrange
	var f: EngpassRegisterLesesicht = _kern._lesesichten.sicht(&"engpass") as EngpassRegisterLesesicht
	var start: int = _haus.kais_von(BESITZER, HAFEN)
	assert_int(f.kais(BESITZER, HAFEN)).is_equal(start)
	var paar: EngpassZustand.EngpassPaar = EngpassZustand.EngpassPaar.new()
	paar.kais = start + 2

	# Act
	_haus.zustand().paar_setzen(BESITZER, HAFEN, paar)

	# Assert
	assert_int(f.kais(BESITZER, HAFEN)).is_equal(start + 2)
	assert_int(f.paar_sicht(BESITZER, HAFEN).kais).is_equal(start + 2)


# Das Lesen schreibt nichts: Zustand und Paarzahl bleiben gleich.
func test_lesen_aendert_den_zustand_nicht() -> void:
	var f: EngpassRegisterLesesicht = _kern._lesesichten.sicht(&"engpass") as EngpassRegisterLesesicht
	var vorher: int = _haus.zustand().paar_anzahl()
	f.besitzer_sicht(BESITZER)
	f.paar_sicht(BESITZER, HAFEN)
	assert_int(_haus.zustand().paar_anzahl()).is_equal(vorher)


# Im Fork liest die Fassade das Engpass-Modul des Forks: ein Stau im Hauptverlauf nach dem Fork bleibt
# dort unsichtbar.
func test_fork_liest_sein_eigenes_modul() -> void:
	var fork: KernFork = _kern.fork(&"prognose", 0)
	_stau_legen(HAFEN, 2 * STAU_DAUER_S)
	var haupt: EngpassRegisterLesesicht = _kern._lesesichten.sicht(&"engpass") as EngpassRegisterLesesicht
	var im_fork: EngpassRegisterLesesicht = fork.register.sicht(&"engpass") as EngpassRegisterLesesicht
	assert_int(haupt.besitzer_sicht(BESITZER).gesamtzahl).is_equal(1)
	assert_int(im_fork.besitzer_sicht(BESITZER).gesamtzahl).is_equal(0)
