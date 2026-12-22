## Live folgt der Uhr: Randfälle am echten [Kern] mit den produktiven Fachsystemen (GDD simulationskern Zustandstabelle
## „Live“, Regeln 1 bis 3, 10 und 24, Edge Cases „Uhr“ und „Bestätigung eines Journal-Eintrags bleibt aus“, AC-24, AC-78).
## Alle Tests treiben den Kern nur über [method Kern.bild], wie der Host, und rufen [method Kern.zeit_pruefen] nie selbst;
## [method EchterKernAufbau.live] tut das und wird hier nur für den Vergleichslauf über Nachholen benutzt.
## Den Weg über den echten Host belegt `tests/integration/host/host_live_uhr_test.gd`.
extends GdUnitTestSuite

const FIXTURE: GDScript = preload("res://tests/fixtures/prognose/prognose_einstellungen_fixture.gd")
## `live_rueckstand_max_s` und `journal_frist_ms` der Klasse-B-Fixture; [method before_test] prüft den ersten Wert.
const RUECKSTAND_MAX_S: int = 5
const TAG_S: int = 86_400
const PLAUSIBEL_S: int = 1000
const MAX_BILDER: int = 100_000
const ZEITRAFFER_US: int = 1_000_000
const FRIST_ABGELAUFEN_MS: int = 1_000_000

var _a: EchterKernAufbau


func before_test() -> void:
	_a = _aufbau()
	assert_int(_a.kern._rueckstand_max_s).is_equal(RUECKSTAND_MAX_S)


func _aufbau() -> EchterKernAufbau:
	var a: EchterKernAufbau = EchterKernAufbau.bauen()
	assert_array(a.startfehler).is_empty()
	assert_bool(a.gruenden()).is_true()
	a.abarbeiten()
	a.bestuecken()
	assert_str(String(a.kern.zustand())).is_equal(String(KernZustand.LIVE))
	return a


# Bilder wie der Host: mindestens eins, dann bis keine Arbeit mehr offen ist.
func _bilder(a: EchterKernAufbau) -> int:
	var n: int = 0
	while n == 0 or (a.kern.arbeit_offen() and n < MAX_BILDER):
		a.kern.bild()
		n += 1
	assert_int(n).is_less(MAX_BILDER)
	return n


func _sekunden(a: EchterKernAufbau, anzahl: int) -> void:
	for _i: int in anzahl:
		a.uhr.vorwaerts(1)
		_bilder(a)


func _live_auf_uhr(a: EchterKernAufbau) -> void:
	assert_str(String(a.kern.zustand())).is_equal(String(KernZustand.LIVE))
	assert_int(a.kern.spielzeit_s()).is_equal(a.uhr.jetzt_s())


# Die Klasse-B-Fixture trägt keinen Puffer; mit ihm baut der Kern den Ereignisstrom, an dem der Zeitraffer hängt.
func _strom_anmelden(a: EchterKernAufbau) -> Ereignisstrom:
	var block: Dictionary = Fracht30Lauf.klasse_b_lesen()
	block["puffer_max"] = "65536"
	block["ereignisse_pro_tag"] = "26000"
	assert_bool(a.kern.klasse_b_uebernehmen(block)).is_true()
	var strom: Ereignisstrom = a.kern.ereignisstrom() as Ereignisstrom
	assert_bool(strom.abonnieren(ZEITRAFFER_US)).is_true()
	return strom


func _kredit() -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = Wirtschaft.KOMMANDO_KREDIT_AUFNEHMEN
	k.besitzer = EchterKernAufbau.BESITZER
	k.nutzdaten = {Wirtschaft.NUTZ_BETRAG: 1000}
	return k


# --- Determinismus (Regel 10) ---

func test_zwei_tage_live_je_sekunde_gleiche_pruefsumme_wie_nachholen_in_einem_sprung() -> void:
	# Arrange
	var nachholen: EchterKernAufbau = _aufbau()

	# Act
	_sekunden(_a, 2 * TAG_S)
	nachholen.live(2 * TAG_S, 2 * TAG_S)

	# Assert
	_live_auf_uhr(_a)
	assert_int(nachholen.kern.spielzeit_s()).is_equal(_a.kern.spielzeit_s())
	assert_str(_a.summe()).is_equal(nachholen.summe())
	assert_str(str(_a.kern._log.als_wertbaum())).is_equal(str(nachholen.kern._log.als_wertbaum()))
	assert_int(_a.kern.fehler_wert()).is_equal(0)
	# Es liefen Ereignisse: der Zustand ist nicht der des Starts.
	assert_str(_a.summe()).is_not_equal(_aufbau().summe())


# --- Uhr ---

func test_uhr_wird_in_live_je_bild_genau_einmal_gelesen() -> void:
	var vorher: int = _a.uhr.aufrufe()
	_a.kern.bild()
	_a.kern.bild()
	assert_int(_a.uhr.aufrufe() - vorher).is_equal(2)


func test_uhr_hinter_der_spielzeit_spielzeit_steht_ohne_offene_arbeit_und_laeuft_danach_weiter() -> void:
	# Arrange
	_sekunden(_a, 10)
	var t: int = _a.kern.spielzeit_s()

	# Act
	_a.uhr.rueckwaerts(4)
	_a.kern.bild()

	# Assert
	assert_int(_a.kern.spielzeit_s()).is_equal(t)
	assert_bool(_a.kern.arbeit_offen()).is_false()
	assert_str(String(_a.kern.zustand())).is_equal(String(KernZustand.LIVE))
	_sekunden(_a, 4)
	assert_int(_a.kern.spielzeit_s()).is_equal(t)
	_sekunden(_a, 1)
	assert_int(_a.kern.spielzeit_s()).is_equal(t + 1)


func test_ungueltige_uhr_haelt_an_und_gueltige_uhr_setzt_live_fort() -> void:
	# Arrange
	_sekunden(_a, 3)
	var t: int = _a.kern.spielzeit_s()

	# Act: ungültig
	_a.uhr.setzen(-1)
	_a.kern.bild()

	# Assert
	assert_int(_a.kern.spielzeit_s()).is_equal(t)
	assert_bool(_a.kern.rechnet()).is_false()
	assert_str(String(_a.kern.kern_status().grund)).is_equal("ungueltige_geraeteuhr")
	assert_bool(_a.kern.arbeit_offen()).is_false()

	# Act: wieder gültig; niemand ruft zeit_pruefen
	_a.uhr.setzen(t + 1)
	_bilder(_a)

	# Assert
	_live_auf_uhr(_a)
	assert_str(String(_a.kern.kern_status().grund)).is_empty()


func test_unplausible_uhr_fragt_zurueck_und_ja_holt_nach() -> void:
	# Arrange
	_a.kern.uhr_plausibel_setzen(PLAUSIBEL_S)
	var t: int = _a.kern.spielzeit_s()

	# Act
	_a.uhr.vorwaerts(PLAUSIBEL_S + 1)
	_a.kern.bild()

	# Assert: Laden mit Rückfrage, nichts gerechnet, kein voller Takt.
	assert_str(String(_a.kern.zustand())).is_equal(String(KernZustand.LADEN))
	assert_bool(_a.kern.uhr_rueckfrage_offen()).is_true()
	assert_int(_a.kern.spielzeit_s()).is_equal(t)
	assert_bool(_a.kern.arbeit_offen()).is_false()

	# „Ja“ holt nach, danach folgt Live wieder der Uhr.
	assert_bool(_a.kern.uhr_rueckfrage_beantworten(true)).is_true()
	_bilder(_a)
	_live_auf_uhr(_a)
	_sekunden(_a, 2)
	_live_auf_uhr(_a)


# --- Rückstand und t_lauf (Regel 24) ---

# Der Abnehmer hält das Rechnen an seiner Grenze; so ist der Zustand nach dem Lesen der Uhr sichtbar.
func test_rueckstand_bis_zur_grenze_bleibt_live_und_darueber_nachholen() -> void:
	# Arrange
	var t: int = _a.kern.spielzeit_s()
	var strom: Ereignisstrom = _strom_anmelden(_a)
	strom.t_lauf_melden(t)

	# Act und Assert: genau die Grenze
	_a.uhr.vorwaerts(RUECKSTAND_MAX_S)
	_a.kern.bild()
	assert_str(String(_a.kern.zustand())).is_equal(String(KernZustand.LIVE))
	assert_int(_a.kern.spielzeit_s()).is_equal(t)

	# Eine Sekunde mehr
	_a.uhr.vorwaerts(1)
	_a.kern.bild()
	assert_str(String(_a.kern.zustand())).is_equal(String(KernZustand.NACHHOLEN))
	assert_int(_a.kern.spielzeit_s()).is_equal(t)

	# Abmelden hebt die Grenze auf: der Kern holt auf und ist wieder Live.
	strom.abmelden()
	_bilder(_a)
	_bilder(_a)
	_live_auf_uhr(_a)


func test_sprung_ueber_die_grenze_holt_nach_und_ist_wieder_live() -> void:
	_a.uhr.vorwaerts(TAG_S)
	_bilder(_a)
	_live_auf_uhr(_a)
	assert_bool(_a.kern.arbeit_offen()).is_false()


# Die Uhr läuft während des Nachholens weiter: Der Rest danach ist kleiner als der vorige, der Kern bleibt in Live.
func test_uhr_laeuft_waehrend_des_nachholens_weiter_und_live_holt_den_rest() -> void:
	_a.uhr.vorwaerts(2 * TAG_S)
	var wechsel: int = 0
	var vorher: StringName = _a.kern.zustand()
	for i: int in 1000:
		if i % 10 == 0:
			_a.uhr.vorwaerts(1)
		_a.kern.bild()
		if vorher == KernZustand.LIVE and _a.kern.zustand() == KernZustand.NACHHOLEN:
			wechsel += 1
		vorher = _a.kern.zustand()
	_bilder(_a)
	_live_auf_uhr(_a)
	assert_int(wechsel).is_between(1, 2)


# Während des Zeitraffers ist der Kern Live: Der Puffer behält die Bemessung der Abwesenheit, ein Rückstand von einer
# Sekunde verkleinert ihn nicht auf einen Platz.
func test_live_sekunden_verkleinern_den_puffer_des_zeitraffers_nicht() -> void:
	# Arrange: angemeldet, einen Tag nachgeholt.
	var strom: Ereignisstrom = _strom_anmelden(_a)
	_a.uhr.vorwaerts(TAG_S)
	for _i: int in MAX_BILDER:
		_a.kern.bild()
		strom.entnehmen(MAX_BILDER)
		if _a.kern.spielzeit_s() == _a.uhr.jetzt_s():
			break
	var kapazitaet: int = strom._kapazitaet
	assert_int(kapazitaet).is_greater(1)

	# Act
	_a.uhr.vorwaerts(1)
	_a.kern.bild()

	# Assert
	assert_int(strom._kapazitaet).is_equal(kapazitaet)
	_live_auf_uhr(_a)


# --- Sichtbarkeit ---

func test_versteckter_tab_liest_keine_uhr_und_rechnet_nicht_sichtbar_holt_nach() -> void:
	# Arrange
	_sekunden(_a, 3)
	var t: int = _a.kern.spielzeit_s()
	_a.kern.sichtbarkeit_setzen(false)
	var gelesen: int = _a.uhr.aufrufe()

	# Act
	for _i: int in 20:
		_a.uhr.vorwaerts(1)
		_a.kern.bild()

	# Assert
	assert_int(_a.uhr.aufrufe()).is_equal(gelesen)
	assert_int(_a.kern.spielzeit_s()).is_equal(t)
	assert_str(String(_a.kern.zustand())).is_equal(String(KernZustand.PAUSIERT))
	assert_bool(_a.kern.arbeit_offen()).is_false()
	_a.kern.sichtbarkeit_setzen(true)
	_bilder(_a)
	_live_auf_uhr(_a)


func test_verstecken_und_zeigen_in_derselben_sekunde_ist_wieder_live() -> void:
	# Arrange
	_sekunden(_a, 3)

	# Act: Die Uhr steht zwischen Verstecken und Zeigen, der Rückstand ist 0.
	_a.kern.sichtbarkeit_setzen(false)
	_a.kern.sichtbarkeit_setzen(true)
	_bilder(_a)

	# Assert
	_live_auf_uhr(_a)
	_sekunden(_a, 3)
	_live_auf_uhr(_a)


func test_zeigen_mit_uhr_hinter_der_spielzeit_ist_wieder_live() -> void:
	# Arrange
	_sekunden(_a, 3)
	var t: int = _a.kern.spielzeit_s()
	_a.kern.sichtbarkeit_setzen(false)

	# Act
	_a.uhr.vorwaerts(-2)
	_a.kern.sichtbarkeit_setzen(true)
	_bilder(_a)

	# Assert
	assert_str(String(_a.kern.zustand())).is_equal(String(KernZustand.LIVE))
	assert_int(_a.kern.spielzeit_s()).is_equal(t)


# Der Zeitraffer hat seine Grenze schon erreicht: Sie hält den Übergang nach Live nicht auf, denn es ist nichts zu rechnen,
# und das Nachholen mit 0 Scheiben verkleinert seinen Puffer nicht.
func test_zeigen_in_derselben_sekunde_mit_zeitraffer_an_der_grenze_ist_live_und_behaelt_den_puffer() -> void:
	# Arrange
	var strom: Ereignisstrom = _strom_anmelden(_a)
	_a.uhr.vorwaerts(TAG_S)
	for _i: int in MAX_BILDER:
		_a.kern.bild()
		strom.entnehmen(MAX_BILDER)
		if _a.kern.spielzeit_s() == _a.uhr.jetzt_s():
			break
	_live_auf_uhr(_a)
	var kapazitaet: int = strom._kapazitaet
	assert_int(kapazitaet).is_greater(1)
	strom.t_lauf_melden(_a.kern.spielzeit_s())

	# Act
	_a.kern.sichtbarkeit_setzen(false)
	_a.kern.sichtbarkeit_setzen(true)
	_a.kern.bild()

	# Assert
	_live_auf_uhr(_a)
	assert_int(strom._kapazitaet).is_equal(kapazitaet)


# --- Journal und Frist ---

func test_verstecken_bei_offenem_journal_und_zeigen_in_derselben_sekunde_ist_nach_der_antwort_live() -> void:
	# Arrange
	_sekunden(_a, 3)
	_a.speicher.modus_setzen(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.VERSPAETET)
	assert_bool(_a.kern.kommando_dienst().kommando_senden(_kredit()).offen).is_true()

	# Act: Das Zeigen verwirft das zurückgehaltene Verstecken; erst danach kommt die Bestätigung.
	_a.kern.sichtbarkeit_setzen(false)
	_a.kern.sichtbarkeit_setzen(true)
	_a.kern.bild()
	assert_str(String(_a.kern.zustand())).is_equal(String(KernZustand.LIVE))
	_a.speicher.ausliefern()
	_bilder(_a)

	# Assert
	_live_auf_uhr(_a)


func test_verstecken_nach_der_journal_antwort_und_zeigen_in_derselben_sekunde_ist_wieder_live() -> void:
	# Arrange
	_sekunden(_a, 3)
	_a.speicher.modus_setzen(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.VERSPAETET)
	assert_bool(_a.kern.kommando_dienst().kommando_senden(_kredit()).offen).is_true()

	# Act: Die Bestätigung kommt im versteckten Tab; das zurückgehaltene Verstecken wirkt dann.
	_a.kern.sichtbarkeit_setzen(false)
	_a.speicher.ausliefern()
	assert_str(String(_a.kern.zustand())).is_equal(String(KernZustand.PAUSIERT))
	_a.kern.sichtbarkeit_setzen(true)
	_bilder(_a)

	# Assert
	_live_auf_uhr(_a)


func test_wartendes_journal_haelt_live_an_und_das_kommando_wirkt_vor_dem_nachholen() -> void:
	# Arrange
	_sekunden(_a, 3)
	var t: int = _a.kern.spielzeit_s()
	_a.speicher.modus_setzen(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.VERSPAETET)
	assert_bool(_a.kern.kommando_dienst().kommando_senden(_kredit()).offen).is_true()

	# Act: Rückstand über der Grenze, während der Eintrag offen ist.
	for _i: int in 2 * RUECKSTAND_MAX_S:
		_a.uhr.vorwaerts(1)
		_a.kern.bild()

	# Assert: Live, steht, kein voller Takt.
	assert_str(String(_a.kern.zustand())).is_equal(String(KernZustand.LIVE))
	assert_int(_a.kern.spielzeit_s()).is_equal(t)
	assert_bool(_a.kern.arbeit_offen()).is_false()
	assert_int(_a.kern.log_laenge()).is_equal(0)

	# Bestätigung: das Kommando steht mit der alten Spielzeit im Log, dann folgt Nachholen.
	_a.speicher.ausliefern()
	assert_int(_a.kern.log_laenge()).is_equal(1)
	assert_int((_a.kern._log.als_wertbaum()[0] as Dictionary)["zeitstempel"]).is_equal(t)
	assert_str(String(_a.kern.zustand())).is_equal(String(KernZustand.NACHHOLEN))
	_bilder(_a)
	_live_auf_uhr(_a)


func test_gescheitertes_journal_gibt_live_wieder_frei() -> void:
	_a.speicher.modus_setzen(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.VERSPAETET)
	assert_bool(_a.kern.kommando_dienst().kommando_senden(_kredit()).offen).is_true()
	_a.uhr.vorwaerts(2)
	_a.kern.bild()
	_a.speicher.ausliefern_mit_fehler(&"gescheitert")
	_bilder(_a)
	_live_auf_uhr(_a)
	assert_int(_a.kern.log_laenge()).is_equal(0)


func test_abgelaufene_frist_bleibt_pausiert_mit_ihrem_grund() -> void:
	# Arrange
	_a.kern.sichtbare_zeit_setzen(0)
	_a.speicher.modus_setzen(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.NIE_ANTWORTEN)
	assert_bool(_a.kern.kommando_dienst().kommando_senden(_kredit()).offen).is_true()
	var t: int = _a.kern.spielzeit_s()

	# Act
	_a.kern.sichtbare_zeit_setzen(FRIST_ABGELAUFEN_MS)
	_a.uhr.vorwaerts(TAG_S)
	_a.kern.bild()

	# Assert
	assert_str(String(_a.kern.zustand())).is_equal(String(KernZustand.PAUSIERT))
	assert_str(String(_a.kern.kern_status().grund)).is_equal(String(KernZustand.GRUND_SICHERN_HAENGT))
	assert_int(_a.kern.spielzeit_s()).is_equal(t)
	assert_bool(_a.kern.arbeit_offen()).is_false()


func test_woanders_geoeffnet_bleibt_pausiert_mit_seinem_grund() -> void:
	# Arrange
	var t: int = _a.kern.spielzeit_s()
	_a.speicher.geschrieben.emit(0, &"woanders_geoeffnet")

	# Act
	_a.uhr.vorwaerts(1)
	_a.kern.bild()

	# Assert
	assert_str(String(_a.kern.zustand())).is_equal(String(KernZustand.PAUSIERT))
	assert_str(String(_a.kern.kern_status().grund)).is_equal("woanders_geoeffnet")
	assert_int(_a.kern.spielzeit_s()).is_equal(t)


# --- Taktung (ADR-0003 §5) ---

# Wird die Uhr ungültig, während eine Live-Scheibe noch Einträge offen hat, rechnet der Kern nicht; dann darf er auch
# keine Arbeit melden, sonst liefe die Schleife ohne Wirkung mit voller Bildrate.
func test_ungueltige_uhr_mitten_in_einer_live_scheibe_meldet_keine_arbeit() -> void:
	# Arrange: ein Budget, das je Bild nur für einen Eintrag reicht.
	(_a.kern._scheiben as FakeScheibe).budget_setzen(1)
	_a.uhr.vorwaerts(1)
	_a.kern.bild()
	assert_bool(_a.kern.arbeit_offen()).is_true()

	# Act
	_a.uhr.setzen(-1)
	_a.kern.bild()

	# Assert
	assert_bool(_a.kern.arbeit_offen()).is_false()
	_a.uhr.setzen(EchterKernAufbau.UHR_START_S + 1)
	_bilder(_a)
	_live_auf_uhr(_a)


func test_fertige_prognose_startet_durch_die_laufende_uhr_nicht_neu() -> void:
	# Arrange
	var p: Prognose = _a.kern.prognose as Prognose
	FIXTURE.verdrahten(p)
	var kandidat: Kommando = Kommando.new()
	kandidat.art = &"takt_setzen"
	kandidat.besitzer = EchterKernAufbau.BESITZER
	p.lauf_anfordern(&"brennpunkt", [kandidat] as Array[Kommando], &"oeffnen")
	_bilder(_a)
	var forks: int = p.forks_angelegt()
	assert_int(forks).is_greater(0)

	# Act: je Sekunde ein Bild muss reichen.
	var offen: int = 0
	for _i: int in 60:
		_a.uhr.vorwaerts(1)
		_a.kern.bild()
		offen += 1 if _a.kern.arbeit_offen() else 0

	# Assert
	assert_int(offen).is_equal(0)
	assert_int(p.forks_angelegt()).is_equal(forks)
	_live_auf_uhr(_a)
