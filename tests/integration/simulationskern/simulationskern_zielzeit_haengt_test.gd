## Zielzeit eines endenden Fensters und „Sichern hängt“ (Story 028, AC-77, beide Fälle ganz): Das Fenster
## schreibt die Zielzeit über die [JournalFrist]. Fall 1: ohne Antwort rechnet der Kern nichts und geht nach
## `journal_frist_ms` nach Pausiert. Fall 2: bestätigt; nach Schließen und Neuladen ohne neuen Platz endet
## das Fenster an derselben Zielzeit, und der gesicherte Hauptwert ist gleich.
extends GdUnitTestSuite

const T: int = 100000

var _a: FensterAufbau
var _status: KernStatus
var _zustand: KernZustand
var _frist: JournalFrist
var _frist_ms: int


func before_test() -> void:
	_a = FensterAufbau.bauen(T)
	_status = KernStatus.new()
	_zustand = KernZustand.new(_status)
	_zustand.geladen()
	_zustand.uhr_erreicht()
	_frist_ms = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)[&"journal_frist_ms"]
	_frist = JournalFrist.new(_frist_ms, _zustand, null, _a.speicher)
	_a.fenster.frist_anbinden(_frist)
	_a.zwischenstand.frist_anbinden(_frist)
	_a.besuch.oeffnen_feststellen(T)


func _min() -> int:
	return _a.b[&"fenster_min_s"]


func test_ac77_fall1_zielzeit_ohne_antwort_rechnet_nicht_und_pausiert_nach_der_frist() -> void:
	# Arrange
	assert_bool(_a.zwischenstand.senden(FensterAufbau.kommando(true), T).angenommen).is_true()
	_a.speicher.modus_setzen(FakeSpeicher.Aufruf.KLEIN, FakeSpeicher.Modus.NIE_ANTWORTEN)
	_frist.zeit_setzen(0)
	# Act
	assert_bool(_a.fenster.oeffnen(T + _min())).is_true()
	# Assert: Warten ohne Rechnen, nach der Frist Pausiert mit „Sichern hängt“, nie eine Meldung an den Nachweis
	assert_bool(_frist.offen()).is_true()
	_a.zwischenstand.rechnen_bis(T + _min() + 10)
	assert_int(_a.verlauf.spielzeit.sekunden()).is_equal(T)
	_frist.zeit_setzen(_frist_ms + 1)
	_a.zwischenstand.rechnen_bis(T + _min() + 20)
	assert_int(_a.verlauf.spielzeit.sekunden()).is_equal(T)
	assert_str(String(_zustand.zustand())).is_equal("pausiert")
	assert_str(String(_status.grund)).is_equal("sichern_haengt")
	assert_bool(_a.nachweis.aufrufe.any(func(s: String) -> bool: return s.begins_with("zielzeit"))).is_false()


func test_ac77_fall1_gegenprobe_mit_antwort_meldet_die_zielzeit_und_bleibt_in_live() -> void:
	assert_bool(_a.zwischenstand.senden(FensterAufbau.kommando(true), T).angenommen).is_true()
	_frist.zeit_setzen(0)
	assert_bool(_a.fenster.oeffnen(T + _min())).is_true()
	assert_bool(_frist.offen()).is_false()
	_a.zwischenstand.rechnen_bis(T + _min() + 10)
	assert_int(_a.verlauf.spielzeit.sekunden()).is_equal(T + _min() + 10)
	assert_str(String(_zustand.zustand())).is_equal("live")
	assert_bool(_a.nachweis.aufrufe.has("zielzeit:%d" % (T + _min()))).is_true()


func test_ac77_fall2_neuladen_ohne_neuen_platz_endet_das_fenster_an_derselben_zielzeit_mit_gleichem_hauptwert() -> void:
	# Arrange: Lauf ohne Neuladen. X1 bei T, ein Kommando vor der Zielzeit, Öffnen an der Zielzeit
	var platz: KernFork = KernFork.erzeugen(&"platz", KernFork.KEIN_ERSATZ, _a.verlauf)
	var ziel: int = T + _min()
	assert_bool(_a.zwischenstand.senden(FensterAufbau.kommando(true), T).angenommen).is_true()
	_a.zwischenstand.rechnen_bis(ziel - 1)
	assert_bool(_a.zwischenstand.senden(FensterAufbau.kommando(false), ziel - 1).angenommen).is_true()
	_frist.zeit_setzen(0)
	assert_bool(_a.fenster.oeffnen(ziel)).is_true()
	assert_bool(_a.zwischenstand.rechnen_bis(ziel + 50)).is_true()
	var erwartet: int = _a.nachweis.fensterende_wert
	assert_int(erwartet).is_equal(11)
	assert_array(_a.nachweis.aufrufe).contains(["fensterende:%d:-1" % ziel])
	# Act: Schließen und Neuladen ohne neuen Platz: Platz plus Journal, Zielzeit aus dem kleinen Eintrag
	var n: FensterAufbau = FensterAufbau.bauen_auf(platz.als_verlauf(), platz.kommandos as KommandoDienst, _a.speicher)
	var eintraege: Array[JournalWiedergabe.Eintrag] = [
		JournalWiedergabe.Eintrag.aus_kommando(0, 1, _a.verlauf.log.eintrag(0)),
		JournalWiedergabe.Eintrag.aus_kommando(1, 1, _a.verlauf.log.eintrag(1))]
	assert_int(n.zwischenstand.wiedergeben(eintraege, 0, 1)).is_equal(2)
	n.fenster.zielzeit_uebernehmen(_a.speicher.klein_wert(Fenster.SCHLUESSEL_ZIELZEIT))
	n.zwischenstand.rechnen_bis(ziel + 50)
	# Assert: gleiche Zielzeit, gleicher Hauptwert
	assert_bool(n.nachweis.aufrufe.has("zielzeit:%d" % ziel)).is_true()
	assert_array(n.nachweis.aufrufe).contains(["fensterende:%d:-1" % ziel])
	assert_int(n.nachweis.fensterende_wert).is_equal(erwartet)
