## Prüft L10 und den Zustand "Ohne Speicher" über die Hauptszene (einstieg/005; GDD Einstieg Regel 2 Zeile L10,
## ADR-0002 §9 und §17, ADR-0003 §2): Fake-Adapter ohne Datenbank, echter Kern und echte Systeme. Der Einstieg wird an
## `geladen` gehängt; die Gründung läuft über `Host.gruendung_bestaetigen`. Der Adapter erhält keinen Schreibaufruf.
##
## Produktweg (einstieg/006): Der Test ersetzt nur Uhr, Scheiben, Adapter und zählt Journal-Aufrufe an der Brücke. Gründung
## ([HostGruendung]), Einstieg am Ladebildschirm und der Ruf `kern_ist_live` nach Live kommen aus dem Host.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const SPIELER: int = KommandoDienst.BESITZER_SPIELER
const UHR_START_S: int = 1_700_000_000
const SCHEIBEN_SCHRITT_US: int = 1000
const GRUENDUNG_NAME: String = "Nordsee Linie"
const GRUENDUNG_HEIMATHAFEN: int = 3
## Obergrenze der Frames bis Live nach der Gründung.
const MAX_FRAMES_BIS_LIVE: int = 60
## Im Host zählen die Aufträge ab 1: 1 und 3 sind die beiden Beanspruchen-Aufträge, 2 das neue Öffnen
## (Muster 500, 501, 502 in spielstand_zustaende_test).
const BEANSPRUCHEN_ERSTER: int = 1
const BEANSPRUCHEN_ZWEITER: int = 3

## Fall 0: keine Datenbank; Fall 1: Beanspruchen scheitert zweimal.
const FALL_KEINE_DATENBANK: int = 0
const FALL_BEANSPRUCHEN: int = 1


## Brücke, die die Aufrufe von `journal_anhaengen` zählt.
class ZaehlBruecke extends SpeicherBruecke:
	var journal_aufrufe: int = 0

	func journal_anhaengen(log_index: int, kommando: Kommando) -> int:
		journal_aufrufe += 1
		return super.journal_anhaengen(log_index, kommando)


var _einstieg: Einstieg = null
var _adapter: FakeAdapter = null
var _bruecke: ZaehlBruecke = null
var _uhr_us: int = 0
var _ursache: StringName = &""
var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


## Baut Einstieg, Adapter für [param fall] und Hauptszene.
func _aufbauen(fall: int) -> Host:
	_einstieg = null
	_uhr_us = 0
	_ursache = &""
	if fall == FALL_BEANSPRUCHEN:
		_adapter = FakeAdapter.new()
		_adapter.plan_setzen(BEANSPRUCHEN_ERSTER, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONABORT))
		_adapter.plan_setzen(BEANSPRUCHEN_ZWEITER, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONABORT))
	else:
		_adapter = FakeAdapter.ohne_datenbank()
	return _hauptszene()


func _hauptszene() -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return UHR_START_S
		e.scheiben_zeit = func() -> int:
			_uhr_us += SCHEIBEN_SCHRITT_US
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		e.tag_quelle = func(_name: StringName) -> bool: return false
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.adapter_fabrik = func() -> SpeicherAdapter: return _adapter
		# Nur ein Zähler an der Brücke des Hosts: dieselbe Gründung und dieselben Module wie in der Produktion.
		_bruecke = ZaehlBruecke.new(e.spielstand_fabrik.call(), e.gruendung, host._module_des_kerns)
		e.speicher = _bruecke
		e.speicher.geladen.connect(func(le: LadeErgebnis) -> void: _ursache = le.ursache)
	add_child(host)
	_einstieg = host.start_ergebnis().einstieg
	return auto_free(host)


## Bestätigt die Gründung und wartet auf Live; scheitert mit Assert, wenn der Kern nicht rechtzeitig Live ist.
func _gruenden(host: Host) -> void:
	assert_bool(host.gruendung_bestaetigen(GRUENDUNG_NAME, &"blau", GRUENDUNG_HEIMATHAFEN)).is_true()
	var kern: Kern = host.start_ergebnis().kern
	for _i: int in MAX_FRAMES_BIS_LIVE:
		if kern.zustand() == KernZustand.LIVE and _einstieg.zustand() == Einstieg.ZUSTAND_OHNE_SPEICHER:
			return
		await get_tree().process_frame
	assert_str(String(kern.zustand())).is_equal(String(KernZustand.LIVE))
	assert_str(String(_einstieg.zustand())).is_equal(String(Einstieg.ZUSTAND_OHNE_SPEICHER))


# AC-1: L10 zeigt das Sheet, nach dem Schließen das Gründungsblatt.
func test_ac1_l10_zeigt_sheet_und_danach_das_gruendungsblatt() -> void:
	var host: Host = _aufbauen(FALL_KEINE_DATENBANK)
	assert_str(String(host.start_ergebnis().fehler)).is_empty()
	assert_bool(_einstieg.ist_verteilt()).is_true()
	assert_str(String(_einstieg.wahl().code)).is_equal("L10")
	assert_int(_einstieg.bildschirm()).is_equal(Verteilung.Bildschirm.SHEET_SPEICHERN_NICHT_MOEGLICH)
	assert_bool(_einstieg.sheet_schliessen()).is_true()
	assert_int(_einstieg.bildschirm()).is_equal(Verteilung.Bildschirm.GRUENDUNGSBLATT)


# AC-1: Beide Ursachen laufen über Host und Spielstand zu L10 und zeigen denselben Bildschirm.
func test_ac1_beide_ursachen_zeigen_denselben_bildschirm() -> void:
	var gesehen: Array[Dictionary] = []
	var ursachen: Array[StringName] = []
	for fall: int in [FALL_KEINE_DATENBANK, FALL_BEANSPRUCHEN]:
		var host: Host = _aufbauen(fall)
		assert_str(String(host.start_ergebnis().fehler)).is_empty()
		ursachen.append(_ursache)
		var s: Dictionary = {
			&"code": _einstieg.wahl().code,
			&"bildschirm": _einstieg.bildschirm(),
			&"zustand": _einstieg.zustand(),
			&"folge_bildschirm": _einstieg.wahl().folge_bildschirm,
			&"folge_zustand": _einstieg.wahl().folge_zustand,
		}
		_einstieg.sheet_schliessen()
		s[&"nach_sheet"] = _einstieg.bildschirm()
		gesehen.append(s)
		assert_int(_adapter.schreibvorgaenge()).is_equal(0)
	assert_array(ursachen).is_equal([&"keine_datenbank", &"beanspruchen_gescheitert"] as Array[StringName])
	assert_dict(gesehen[0]).is_equal(gesehen[1])
	assert_int(gesehen[0][&"nach_sheet"]).is_equal(Verteilung.Bildschirm.GRUENDUNGSBLATT)


# AC-2: Gründung, Kern Live, Zustand Ohne Speicher, kein Schreibaufruf, Spielerkommando abgelehnt.
func test_ac2_nach_der_gruendung_ohne_speicher_schreibt_nichts_und_lehnt_kommandos_ab() -> void:
	var host: Host = _aufbauen(FALL_KEINE_DATENBANK)
	var kern: Kern = host.start_ergebnis().kern
	_einstieg.sheet_schliessen()
	await _gruenden(host)
	assert_str(String(_einstieg.zustand())).is_equal("ohne_speicher")
	assert_int(_einstieg.bildschirm()).is_equal(Verteilung.Bildschirm.KARTE)
	assert_str(_einstieg.hinweisband()).is_equal(EinstiegTexte.laden().hinweisband_ohne_speicher)
	var k: Kommando = Kommando.new()
	# Engpass besteht die Systemprüfung (Fach und Wahl gültig, Wahl nicht die geltende); abgelehnt wird erst im Journal-Weg.
	k.art = Engpass.ART_GRUNDSATZ_SETZEN
	k.besitzer = SPIELER
	k.nutzdaten[Engpass.NUTZ_FACH] = "am_kai"
	k.nutzdaten[Engpass.NUTZ_WAHL] = "dichter_takt"
	assert_bool(kern.kommando_dienst().kommando_pruefen(k).angenommen).is_true()
	var journal_vorher: int = _bruecke.journal_aufrufe
	var antwort: PruefErgebnis = kern.kommando_dienst().kommando_senden(k)
	assert_bool(antwort.angenommen).is_false()
	assert_str(String(antwort.grund)).is_equal("nicht_gesichert")
	assert_int(_bruecke.journal_aufrufe).is_equal(journal_vorher + 1)
	await get_tree().process_frame
	assert_int(_adapter.schreibvorgaenge()).is_equal(0)


# AC-3: Kein Bedienelement öffnet das Gründungsblatt erneut.
func test_ac3_ohne_speicher_oeffnet_nichts_das_gruendungsblatt_erneut() -> void:
	var host: Host = _aufbauen(FALL_KEINE_DATENBANK)
	_einstieg.sheet_schliessen()
	await _gruenden(host)
	assert_bool(_einstieg.darf_gruendungsblatt_oeffnen()).is_false()
	assert_bool(_einstieg.gruendungsblatt_oeffnen()).is_false()
	assert_int(_einstieg.bildschirm()).is_equal(Verteilung.Bildschirm.KARTE)
