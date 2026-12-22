## Zeitraffer Story 008: Besuchsgrenze `gesehen_bis_s`, `neu_ab_s` und Kassenstände (GDD Regel 18a, F7, AC-38;
## TR-zeitraffer-007). Echte Zustandsmaschine mit echter Regeldatei; Kern, Uhr und Lesesicht Wirtschaft sind Doubles.
## „Sichern“ ist [method LogbuchQuelle.wert_lesen], wie beim Platzschreiben.
extends GdUnitTestSuite

const KernDouble = preload("res://tests/unit/zeitraffer/doubles/zr_zustand_kern_double.gd")
const WirtschaftDouble = preload("res://tests/unit/zeitraffer/doubles/bg_wirtschaft_double.gd")
const Z := ZeitrafferZustand.Zustand

const PFAD: String = "res://assets/data/darstellung/zeitraffer_regeln.json"
## `besuch_pause_s` aus `assets/data/regeldaten/kern_klasse_b.json` (Kern, Klasse B).
const BESUCH_PAUSE_S: int = 300
## `zuletzt_aktiv` = T und Spielzeit des geladenen Stands (Fixture-Wanduhrsekunde).
const T_S: int = 1_800_000_000
## Abwesenheit mit Lauf (AC-1-Grenzwert); Zielzeit Z = T_S + ABW_S.
const ABW_S: int = 7200
## Abwesenheit unter `lauf_min_s`: Öffnen ohne Lauf.
const ABW_KURZ_S: int = BESUCH_PAUSE_S
## `gesehen_bis_s` = G des geladenen Abschnitts.
const G_S: int = T_S - 3600
## `neu_ab_s` des geladenen Abschnitts (vor G).
const NEU_AB_ALT_S: int = T_S - 90_000
## `kasse_gesehen` des geladenen Abschnitts.
const KASSE_G: int = 1_250_000
## `kasse_neu_ab` des geladenen Abschnitts.
const KASSE_NEU_AB_ALT: int = 900_000
## Kasse von Besitzer 1 bei der Rückkehr-Ansicht.
const KASSE_Z: int = 1_400_000
## Kasse von Besitzer 1 beim Sichern in Ruhe.
const KASSE_SICHERN: int = -75_000


class Aufbau:
	extends RefCounted
	var kern: Variant
	var uhr: FakeUhr
	var maschine: ZeitrafferZustand
	var quelle: LogbuchQuelle
	var wirtschaft: Variant
	var grenze: Besuchsgrenze


func _regeln() -> ZeitrafferRegeln:
	var r: ZeitrafferRegeln = ZeitrafferRegeln.aus_text(FileAccess.get_file_as_string(PFAD), BESUCH_PAUSE_S)
	assert_object(r).is_not_null()
	return r


# Abschnitt mit G, altem neu_ab und beiden Kassenständen.
func _quelle_mit_grenze() -> LogbuchQuelle:
	var q: LogbuchQuelle = auto_free(LogbuchQuelle.new())
	q.laden(q.leer())
	q.zeiten_setzen(G_S, NEU_AB_ALT_S)
	q.kasse_gesehen_setzen(KASSE_G)
	q.kasse_neu_ab_setzen(KASSE_NEU_AB_ALT)
	return q


func _aufbau(quelle: LogbuchQuelle, kern_zustand: StringName = &"live") -> Aufbau:
	var a: Aufbau = auto_free(Aufbau.new())
	a.kern = auto_free(KernDouble.new(kern_zustand))
	a.kern.spielzeit_s = T_S
	a.kern.zuletzt_aktiv_s = T_S
	a.kern.besuch_pause_s = BESUCH_PAUSE_S
	a.uhr = auto_free(FakeUhr.new(T_S))
	a.maschine = auto_free(ZeitrafferZustand.new(a.kern, a.uhr, _regeln()))
	a.quelle = quelle
	a.wirtschaft = auto_free(WirtschaftDouble.new())
	a.wirtschaft.kasse = KASSE_G
	a.grenze = auto_free(Besuchsgrenze.new(quelle, a.maschine, a.wirtschaft.leser()))
	return a


# Ein Bild: Snapshot einmal lesen, erst die Grenze, dann die Maschine.
func _bild(a: Aufbau) -> void:
	var s: Snapshot = a.kern.snapshot()
	a.grenze.bild(s)
	a.maschine.bild(s)


# Tab wird zur Uhrsekunde [param uhr_s] sichtbar, danach ein Bild.
func _sichtbar(a: Aufbau, uhr_s: int) -> void:
	a.uhr.setzen(uhr_s)
	a.kern.sichtbar_werden(uhr_s)
	_bild(a)


# Öffnen mit Lauf bis Zielzeit T_S + ABW_S.
func _in_lauf(a: Aufbau) -> void:
	_sichtbar(a, T_S + ABW_S)
	assert_int(a.maschine.zustand()).is_equal(Z.LAUF)


# Lauf bis zur Rückkehr-Ansicht; der Kern steht danach auf der Zielzeit, die Kasse auf KASSE_Z.
func _bis_rueckkehr(a: Aufbau) -> void:
	_in_lauf(a)
	a.maschine.ereignis(ZeitrafferZustand.E_ENDE)
	a.kern.spielzeit_s = T_S + ABW_S
	a.wirtschaft.kasse = KASSE_Z
	_bild(a)
	a.maschine.ereignis(ZeitrafferZustand.E_FOLGE_ENDET)
	assert_int(a.maschine.zustand()).is_equal(Z.RUECKKEHR)


func _sichern(a: Aufbau) -> void:
	a.quelle.wert_lesen()


# --- AC-38: Öffnen ---

func test_oeffnen_neu_ab_wird_gesehen_bis_vor_dem_oeffnen() -> void:
	# Arrange
	var a: Aufbau = _aufbau(_quelle_mit_grenze())
	# Act
	_in_lauf(a)
	# Assert: neu_ab_s = G, gesehen_bis_s unverändert
	assert_int(a.grenze.neu_ab_s()).is_equal(G_S)
	assert_int(a.quelle.neu_ab_s()).is_equal(G_S)
	assert_int(a.quelle.gesehen_bis_s()).is_equal(G_S)


func test_oeffnen_kasse_neu_ab_wird_kasse_gesehen_vor_dem_oeffnen() -> void:
	# Arrange
	var a: Aufbau = _aufbau(_quelle_mit_grenze())
	# Act
	_in_lauf(a)
	# Assert
	assert_bool(a.grenze.kasse_neu_ab_fehlt()).is_false()
	assert_int(a.grenze.kasse_neu_ab() as int).is_equal(KASSE_G)
	assert_int(a.quelle.kasse_gesehen()).is_equal(KASSE_G)


func test_oeffnen_ohne_lauf_setzt_neu_ab_ebenso() -> void:
	# Arrange: Abwesenheit unter lauf_min_s, Kern Live -> Einsetzen
	var a: Aufbau = _aufbau(_quelle_mit_grenze())
	# Act
	_sichtbar(a, T_S + ABW_KURZ_S)
	# Assert
	assert_int(a.maschine.zustand()).is_equal(Z.EINSETZEN)
	assert_int(a.grenze.neu_ab_s()).is_equal(G_S)
	assert_int(a.grenze.kasse_neu_ab() as int).is_equal(KASSE_G)


func test_zweiter_besuch_kasse_neu_ab_ist_kasse_gesehen_des_ersten() -> void:
	# Arrange: erster Besuch bis zur Rückkehr-Ansicht, schließen, in Ruhe sichern
	var a: Aufbau = _aufbau(_quelle_mit_grenze())
	_bis_rueckkehr(a)
	a.maschine.ereignis(ZeitrafferZustand.E_SCHLIESSEN)
	var spaeter_s: int = T_S + ABW_S + 600
	a.kern.spielzeit_s = spaeter_s
	a.wirtschaft.kasse = KASSE_SICHERN
	_bild(a)
	_sichern(a)
	# Act: zweites Öffnen nach langer Pause
	a.kern.spielzeit_s = spaeter_s
	_sichtbar(a, spaeter_s + ABW_S)
	# Assert
	assert_int(a.maschine.zustand()).is_equal(Z.LAUF)
	assert_int(a.grenze.neu_ab_s()).is_equal(spaeter_s)
	assert_int(a.grenze.kasse_neu_ab() as int).is_equal(KASSE_SICHERN)


# --- AC-38: Rückkehr-Ansicht ---

func test_rueckkehr_ansicht_gesehen_bis_wird_zielzeit() -> void:
	# Arrange
	var a: Aufbau = _aufbau(_quelle_mit_grenze())
	# Act
	_bis_rueckkehr(a)
	# Assert: gesehen_bis_s = Z, neu_ab_s bleibt G
	assert_int(a.quelle.gesehen_bis_s()).is_equal(T_S + ABW_S)
	assert_int(a.grenze.neu_ab_s()).is_equal(G_S)


func test_rueckkehr_ansicht_kasse_gesehen_wird_kasse_von_besitzer_1() -> void:
	# Arrange
	var a: Aufbau = _aufbau(_quelle_mit_grenze())
	# Act
	_bis_rueckkehr(a)
	# Assert: kasse_gesehen = kasse in diesem Moment; kasse_neu_ab bleibt
	assert_int(a.quelle.kasse_gesehen()).is_equal(KASSE_Z)
	assert_int(a.grenze.kasse_neu_ab() as int).is_equal(KASSE_G)


func test_ohne_halbblatt_ende_der_einsetz_folge_setzt_gesehen_bis() -> void:
	# Arrange: Öffnen ohne Lauf -> Einsetzen
	var a: Aufbau = _aufbau(_quelle_mit_grenze())
	_sichtbar(a, T_S + ABW_KURZ_S)
	a.wirtschaft.kasse = KASSE_Z
	# Act
	var gesetzt: bool = a.grenze.rueckkehr_ansicht_erschienen()
	# Assert
	assert_bool(gesetzt).is_true()
	assert_int(a.quelle.gesehen_bis_s()).is_equal(T_S + ABW_KURZ_S)
	assert_int(a.quelle.kasse_gesehen()).is_equal(KASSE_Z)


func test_rueckkehr_ansicht_erschienen_ausserhalb_einsetzen_ohne_wirkung() -> void:
	# Arrange: im Lauf
	var a: Aufbau = _aufbau(_quelle_mit_grenze())
	_in_lauf(a)
	# Act
	var gesetzt: bool = a.grenze.rueckkehr_ansicht_erschienen()
	# Assert
	assert_bool(gesetzt).is_false()
	assert_int(a.quelle.gesehen_bis_s()).is_equal(G_S)


func test_rueckkehr_ansicht_zweimal_im_besuch_setzt_nur_einmal() -> void:
	# Arrange
	var a: Aufbau = _aufbau(_quelle_mit_grenze())
	_bis_rueckkehr(a)
	a.wirtschaft.kasse = KASSE_SICHERN
	# Act
	var gesetzt: bool = a.grenze.rueckkehr_ansicht_erschienen()
	# Assert
	assert_bool(gesetzt).is_false()
	assert_int(a.quelle.kasse_gesehen()).is_equal(KASSE_Z)


# --- AC-38: Sichern ---

func test_sichern_in_ruhe_gesehen_bis_wird_aktuelle_spielzeit() -> void:
	# Arrange: Rückkehr, schließen, Spielzeit läuft weiter
	var a: Aufbau = _aufbau(_quelle_mit_grenze())
	_bis_rueckkehr(a)
	a.maschine.ereignis(ZeitrafferZustand.E_SCHLIESSEN)
	a.kern.spielzeit_s = T_S + ABW_S + 900
	a.wirtschaft.kasse = KASSE_SICHERN
	_bild(a)
	# Act
	_sichern(a)
	# Assert: gesehen_bis_s und kasse_gesehen rücken vor, neu_ab_s bleibt
	assert_int(a.maschine.zustand()).is_equal(Z.RUHE)
	assert_int(a.quelle.gesehen_bis_s()).is_equal(T_S + ABW_S + 900)
	assert_int(a.quelle.kasse_gesehen()).is_equal(KASSE_SICHERN)
	assert_int(a.grenze.neu_ab_s()).is_equal(G_S)


func test_sichern_in_ruhe_steht_im_gesicherten_wert() -> void:
	# Arrange
	var a: Aufbau = _aufbau(_quelle_mit_grenze())
	_bis_rueckkehr(a)
	a.maschine.ereignis(ZeitrafferZustand.E_SCHLIESSEN)
	a.kern.spielzeit_s = T_S + ABW_S + 900
	_bild(a)
	# Act
	var wert: PackedByteArray = a.quelle.wert_lesen() as PackedByteArray
	# Assert: der abgegebene Block trägt schon den neuen Wert (Byte 0..7)
	assert_int(wert.decode_s64(0)).is_equal(T_S + ABW_S + 900)


func test_sichern_im_logbuch_gesehen_bis_wird_aktuelle_spielzeit() -> void:
	# Arrange: Rückkehr, hochziehen zum Logbuch
	var a: Aufbau = _aufbau(_quelle_mit_grenze())
	_bis_rueckkehr(a)
	a.maschine.ereignis(ZeitrafferZustand.E_HOCHZIEHEN)
	a.kern.spielzeit_s = T_S + ABW_S + 60
	a.wirtschaft.kasse = KASSE_SICHERN
	_bild(a)
	# Act
	_sichern(a)
	# Assert
	assert_int(a.maschine.zustand()).is_equal(Z.LOGBUCH)
	assert_int(a.quelle.gesehen_bis_s()).is_equal(T_S + ABW_S + 60)
	assert_int(a.quelle.kasse_gesehen()).is_equal(KASSE_SICHERN)


func test_sichern_in_rueckkehr_bleibt_still() -> void:
	# Arrange
	var a: Aufbau = _aufbau(_quelle_mit_grenze())
	_bis_rueckkehr(a)
	a.kern.spielzeit_s = T_S + ABW_S + 60
	a.wirtschaft.kasse = KASSE_SICHERN
	_bild(a)
	# Act
	_sichern(a)
	# Assert
	assert_int(a.quelle.gesehen_bis_s()).is_equal(T_S + ABW_S)
	assert_int(a.quelle.kasse_gesehen()).is_equal(KASSE_Z)


func test_sichern_waehrend_oeffnen_in_laden_wartet_bleibt_still() -> void:
	# Arrange: Kern steht in Laden, Öffnen wartet
	var a: Aufbau = _aufbau(_quelle_mit_grenze(), &"laden")
	_sichtbar(a, T_S + ABW_S)
	assert_bool(a.maschine.oeffnen_wartet()).is_true()
	# Act
	_sichern(a)
	# Assert
	assert_int(a.quelle.gesehen_bis_s()).is_equal(G_S)
	assert_int(a.quelle.kasse_gesehen()).is_equal(KASSE_G)


func test_sichern_nach_laden_vor_dem_ersten_bild_nimmt_nicht_den_snapshot_aus_laden() -> void:
	# Arrange: Bild in Laden ohne Öffnen (leere Welt, Spielzeit 0), dann endet Laden und der Kern sichert im selben Bild
	var a: Aufbau = _aufbau(_quelle_mit_grenze(), &"laden")
	a.kern.spielzeit_s = 0
	a.wirtschaft.kasse = 0
	_bild(a)
	a.kern.zustand_setzen(&"live")
	a.kern.spielzeit_s = T_S
	# Act
	_sichern(a)
	# Assert: die geladenen Werte bleiben
	assert_int(a.quelle.gesehen_bis_s()).is_equal(G_S)
	assert_int(a.quelle.kasse_gesehen()).is_equal(KASSE_G)


func test_ohne_abschnitt_bild_in_laden_t0_ist_die_geladene_spielzeit() -> void:
	# Arrange: leerer Abschnitt, ein Bild in Laden mit Spielzeit 0
	var q: LogbuchQuelle = auto_free(LogbuchQuelle.new())
	q.laden(q.leer())
	var a: Aufbau = _aufbau(q, &"laden")
	a.kern.spielzeit_s = 0
	_bild(a)
	a.kern.zustand_setzen(&"live")
	a.kern.spielzeit_s = T_S
	# Act
	_bild(a)
	# Assert
	assert_int(a.grenze.neu_ab_s()).is_equal(T_S)


# --- AC-38: Lauf ändert gesehen_bis_s nicht ---

func test_lauf_sichern_in_lauf_warten_einsetzen_gesehen_bis_unveraendert() -> void:
	# Arrange
	var a: Aufbau = _aufbau(_quelle_mit_grenze())
	_in_lauf(a)
	a.wirtschaft.kasse = KASSE_SICHERN
	# Act: Sichern in Lauf, Warten und Einsetzen
	a.kern.spielzeit_s = T_S + 100
	_bild(a)
	_sichern(a)
	a.maschine.ereignis(ZeitrafferZustand.E_SCHEIBE_FEHLT)
	assert_int(a.maschine.zustand()).is_equal(Z.WARTEN)
	_sichern(a)
	a.maschine.ereignis(ZeitrafferZustand.E_SCHEIBE_FERTIG)
	a.maschine.ereignis(ZeitrafferZustand.E_ENDE)
	assert_int(a.maschine.zustand()).is_equal(Z.EINSETZEN)
	_sichern(a)
	# Assert
	assert_int(a.quelle.gesehen_bis_s()).is_equal(G_S)
	assert_int(a.quelle.kasse_gesehen()).is_equal(KASSE_G)


func test_aufholen_sichern_gesehen_bis_unveraendert() -> void:
	# Arrange: Kern holt nach, Tipp im Lauf -> Aufholen
	var a: Aufbau = _aufbau(_quelle_mit_grenze(), &"nachholen")
	_in_lauf(a)
	a.maschine.tipp()
	assert_int(a.maschine.zustand()).is_equal(Z.AUFHOLEN)
	a.wirtschaft.kasse = KASSE_SICHERN
	_bild(a)
	# Act
	_sichern(a)
	# Assert
	assert_int(a.quelle.gesehen_bis_s()).is_equal(G_S)
	assert_int(a.quelle.kasse_gesehen()).is_equal(KASSE_G)


func test_abgebrochener_besuch_neues_oeffnen_im_lauf_gesehen_bis_unveraendert() -> void:
	# Arrange: Lauf, Tab versteckt über besuch_pause_s
	var a: Aufbau = _aufbau(_quelle_mit_grenze())
	_in_lauf(a)
	a.wirtschaft.kasse = KASSE_SICHERN
	# Act: neues Öffnen beendet den alten Lauf ohne Rückkehr-Ansicht
	_sichtbar(a, T_S + ABW_S + BESUCH_PAUSE_S + ABW_S)
	# Assert
	assert_int(a.maschine.zustand()).is_equal(Z.LAUF)
	assert_int(a.quelle.gesehen_bis_s()).is_equal(G_S)
	assert_int(a.grenze.neu_ab_s()).is_equal(G_S)
	assert_int(a.quelle.kasse_gesehen()).is_equal(KASSE_G)
	assert_int(a.grenze.kasse_neu_ab() as int).is_equal(KASSE_G)


# --- AC-38: Spielstand ohne Abschnitt `logbuch` ---

func test_ohne_abschnitt_zeiten_gelten_t0_und_kassen_fehlen() -> void:
	# Arrange: leerer Abschnitt (Platz ohne Schlüssel)
	var q: LogbuchQuelle = auto_free(LogbuchQuelle.new())
	q.laden(q.leer())
	var a: Aufbau = _aufbau(q)
	# Act
	_in_lauf(a)
	# Assert: t0 = Spielzeit des geladenen Stands
	assert_int(a.grenze.gesehen_bis_s()).is_equal(T_S)
	assert_int(a.grenze.neu_ab_s()).is_equal(T_S)
	assert_bool(a.quelle.kasse_gesehen_fehlt()).is_true()
	assert_bool(a.grenze.kasse_neu_ab_fehlt()).is_true()
	assert_that(a.grenze.kasse_neu_ab()).is_null()


func test_ohne_abschnitt_rueckkehr_setzt_kasse_gesehen_kasse_neu_ab_fehlt_weiter() -> void:
	# Arrange
	var q: LogbuchQuelle = auto_free(LogbuchQuelle.new())
	q.laden(q.leer())
	var a: Aufbau = _aufbau(q)
	# Act
	_bis_rueckkehr(a)
	# Assert
	assert_int(a.quelle.gesehen_bis_s()).is_equal(T_S + ABW_S)
	assert_int(a.grenze.neu_ab_s()).is_equal(T_S)
	assert_int(a.quelle.kasse_gesehen()).is_equal(KASSE_Z)
	assert_bool(a.grenze.kasse_neu_ab_fehlt()).is_true()


# --- Lesung und Randfälle ---

func test_kasse_neu_ab_null_ist_unterscheidbar_von_fehlend() -> void:
	# Arrange: kasse_gesehen = 0 (Grenzwert)
	var q: LogbuchQuelle = _quelle_mit_grenze()
	q.kasse_gesehen_setzen(0)
	var a: Aufbau = _aufbau(q)
	# Act
	_in_lauf(a)
	# Assert
	assert_bool(a.grenze.kasse_neu_ab_fehlt()).is_false()
	assert_that(a.grenze.kasse_neu_ab()).is_equal(0)


func test_kasse_nicht_lesbar_gesehen_bis_rueckt_vor_kasse_gesehen_bleibt() -> void:
	# Arrange: Lesesicht ohne Konto für Besitzer 1
	var a: Aufbau = _aufbau(_quelle_mit_grenze())
	_in_lauf(a)
	a.maschine.ereignis(ZeitrafferZustand.E_ENDE)
	a.wirtschaft.hat_konto = false
	# Act
	a.maschine.ereignis(ZeitrafferZustand.E_FOLGE_ENDET)
	# Assert
	assert_int(a.quelle.gesehen_bis_s()).is_equal(T_S + ABW_S)
	assert_int(a.quelle.kasse_gesehen()).is_equal(KASSE_G)


func test_ohne_abschnitt_vor_jedem_oeffnen_lesung_ist_t0() -> void:
	# Arrange: leerer Abschnitt, geladen ohne Öffnen (Rückkehr unter besuch_pause_s)
	var q: LogbuchQuelle = auto_free(LogbuchQuelle.new())
	q.laden(q.leer())
	var a: Aufbau = _aufbau(q)
	# Act
	_sichtbar(a, T_S + BESUCH_PAUSE_S - 1)
	# Assert
	assert_int(a.maschine.zustand()).is_equal(Z.RUHE)
	assert_int(a.grenze.neu_ab_s()).is_equal(T_S)
	assert_int(a.grenze.gesehen_bis_s()).is_equal(T_S)


func test_ohne_abschnitt_ohne_oeffnen_sichern_in_ruhe_neu_ab_ist_t0() -> void:
	# Arrange: leerer Abschnitt, kein Öffnen, Spielzeit läuft weiter
	var q: LogbuchQuelle = auto_free(LogbuchQuelle.new())
	q.laden(q.leer())
	var a: Aufbau = _aufbau(q)
	_sichtbar(a, T_S + BESUCH_PAUSE_S - 1)
	a.kern.spielzeit_s = T_S + 120
	a.wirtschaft.kasse = KASSE_SICHERN
	_bild(a)
	# Act
	_sichern(a)
	# Assert
	assert_bool(q.zeiten_fehlen()).is_false()
	assert_int(q.neu_ab_s()).is_equal(T_S)
	assert_int(q.gesehen_bis_s()).is_equal(T_S + 120)
	assert_int(q.kasse_gesehen()).is_equal(KASSE_SICHERN)
	assert_bool(q.kasse_neu_ab_fehlt()).is_true()


func test_oeffnen_setzt_kennzeichen_verworfen_zurueck() -> void:
	# Arrange: im letzten Besuch fiel eine Zeile
	var q: LogbuchQuelle = _quelle_mit_grenze()
	q.verworfen_setzen(true)
	var a: Aufbau = _aufbau(q)
	# Act
	_in_lauf(a)
	# Assert: zusammen mit neu_ab_s := gesehen_bis_s
	assert_bool(q.verworfen()).is_false()
	assert_int(q.neu_ab_s()).is_equal(G_S)


func test_ohne_oeffnen_kennzeichen_verworfen_bleibt() -> void:
	# Arrange
	var q: LogbuchQuelle = _quelle_mit_grenze()
	q.verworfen_setzen(true)
	var a: Aufbau = _aufbau(q)
	# Act: Rückkehr unter besuch_pause_s, dann Sichern in Ruhe
	_sichtbar(a, T_S + BESUCH_PAUSE_S - 1)
	_sichern(a)
	# Assert
	assert_bool(q.verworfen()).is_true()


# simulationskern/073: Ohne injizierten Leser liest die Grenze die Kasse über Snapshot.sicht(&"wirtschaft").
func test_ohne_leser_liest_die_grenze_die_kasse_aus_snapshot_sicht() -> void:
	# Arrange
	var quelle: LogbuchQuelle = _quelle_mit_grenze()
	var maschine: ZeitrafferZustand = auto_free(ZeitrafferZustand.new(
			auto_free(KernDouble.new(&"live")), auto_free(FakeUhr.new(T_S)), _regeln()))
	var grenze: Besuchsgrenze = auto_free(Besuchsgrenze.new(quelle, maschine))
	var wirtschaft: RefCounted = auto_free(WirtschaftDouble.new())
	wirtschaft.kasse = KASSE_Z
	var s: Snapshot = Snapshot.new()
	s.spielzeit_s = T_S
	s.sicht_ablegen(Besuchsgrenze.SICHT_WIRTSCHAFT, wirtschaft.lesen(s))
	# Act: Sichern in RUHE übernimmt kasse_gesehen aus der Sicht des Snapshots
	grenze.bild(s)
	quelle.wert_lesen()
	# Assert
	assert_int(quelle.kasse_gesehen()).is_equal(KASSE_Z)


func test_ohne_leser_und_ohne_angemeldete_sicht_bleibt_kasse_gesehen() -> void:
	# Arrange
	var quelle: LogbuchQuelle = _quelle_mit_grenze()
	var maschine: ZeitrafferZustand = auto_free(ZeitrafferZustand.new(
			auto_free(KernDouble.new(&"live")), auto_free(FakeUhr.new(T_S)), _regeln()))
	var grenze: Besuchsgrenze = auto_free(Besuchsgrenze.new(quelle, maschine))
	var s: Snapshot = Snapshot.new()
	s.spielzeit_s = T_S
	# Act
	grenze.bild(s)
	quelle.wert_lesen()
	# Assert
	assert_int(quelle.kasse_gesehen()).is_equal(KASSE_G)
