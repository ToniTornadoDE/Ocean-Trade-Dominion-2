## Nachweis Story 021: Lesesicht `verdraengt_bei_naechstem_eingriff` und Hinweistext (GDD nachweis.md AC-77, Sonderbaustein
## „Hinweis vor dem Bestätigen“; TR-nachweis-017). Echter Kern, echter Nachweis, echte Fachsysteme ([EchterKernAufbau]);
## die Fenster entstehen durch Eingriffe über den Weg des Hosts ([ZwischenstandAblauf]). Die Spieluhr der Darstellung gibt es
## noch nicht: Der Test reicht eine Uhr als [Callable] und prüft, dass der Hinweis den Beginn des Fensters daran übergibt.
extends GdUnitTestSuite

const SPIELER: int = 1
## Abstand zwischen zwei Eingriffen in Sekunden (über `fenster_min_s` 21 600 und `besuch_pause_s`): Jeder Eingriff öffnet sein eigenes Fenster.
const ABSTAND_S: int = 30_000
const HINWEIS: String = "Damit bleibt der Nachweis ab Mo 18:40 ohne Ergebnis."

var _a: EchterKernAufbau
var _nachweis: Nachweis
var _satz: NachweisSatz
var _beginne: Array[int] = []


func before_test() -> void:
	_a = EchterKernAufbau.bauen()
	assert_array(_a.startfehler).is_empty()
	# Der Aufbau setzt die Grenzen nicht (VORLÄUFIG, kein Leser der Regeldaten): sie kommen aus der Fixture der Kern-Regeln.
	var klasse_a: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string(
			"res://tests/fixtures/simulationskern/kern_regeln.json")) as Dictionary)["klasse_a"] as Dictionary
	_a.kern.kontroll_grenzen_setzen(Ganzzahl.lesen(klasse_a["zwischenstand_max"]).wert,
			Ganzzahl.lesen(klasse_a["kontroll_versuche_max"]).wert)
	_nachweis = Nachweis.new()
	_a.kern.nachweis_anmelden(_nachweis)
	_nachweis.planer_quelle_setzen(_a.kern.kontroll_planer)
	assert_bool(_a.gruenden()).is_true()
	_a.bestuecken()
	_a.abarbeiten()
	_satz = NachweisSatz.aus_text(FileAccess.get_file_as_string("res://assets/data/darstellung/nachweis_texte.json"))
	assert_object(_satz).is_not_null()
	_beginne = []


func after_test() -> void:
	_a = null
	_nachweis = null
	_satz = null


## Ein Eingriff `takt_setzen` mit [param stufe]; er muss angenommen sein. Merkt sich den Beginn seines Fensters.
func _eingriff(stufe: int) -> PruefErgebnis:
	# Ein neues Fenster braucht einen neuen Besuch: Tab verstecken, Uhr vor, Tab zeigen (Öffnen), bis keine Arbeit offen ist.
	_a.kern.sichtbarkeit_setzen(false)
	_a.uhr.vorwaerts(ABSTAND_S)
	_a.kern.sichtbarkeit_setzen(true)
	_a.abarbeiten()
	var k: Kommando = Kommando.new()
	k.art = Liniennetz.ART_TAKT_SETZEN
	k.besitzer = SPIELER
	k.nutzdaten = {Liniennetz.NUTZ_LINIE: EchterKernAufbau.LINIE, Liniennetz.NUTZ_STUFE: stufe,
			KommandoDienst.NUTZ_EINGRIFF: true}
	var t_z: int = _a.kern.spielzeit_s()
	var e: PruefErgebnis = _a.kern.zwischenstand_ablauf().senden(k, t_z)
	assert_str(String(e.grund)).is_equal("")
	assert_bool(e.angenommen).is_true()
	_beginne.append(t_z)
	return e


func _sicht() -> NachweisLesesicht:
	var port: LesesichtPort = _a.kern.lesesicht_port()
	return port.nachweis_lesen(port.snapshot()) as NachweisLesesicht


func _zeit(beginn_s: int) -> String:
	assert_int(beginn_s).is_equal(_beginne[0])
	return "Mo 18:40"


# AC-1 (GDD AC-77): Bei vollem Bestand meldet die Sicht das älteste Fenster; der Hinweis nennt dessen Beginn.
func test_ac1_zwei_fenster_melden_das_aelteste_mit_hinweistext() -> void:
	var max_z: int = _a.kern.kontroll_verwaltung().zwischenstand_max
	for n: int in max_z:
		_eingriff(2 + n)
	var verwaltung: KontrollVerwaltung = _a.kern.kontroll_verwaltung()
	assert_int(verwaltung.zwischenstand_anzahl()).is_equal(max_z)
	var sicht: NachweisLesesicht = _sicht()
	assert_bool(sicht.meldet_verdraengung()).is_true()
	assert_int(sicht.verdraengt_beginn_s).is_equal(_beginne[0])
	assert_int(sicht.verdraengt_beginn_s).is_equal(verwaltung.verdraengt_bei_naechstem_eingriff())
	assert_str(sicht.hinweis(_satz, _zeit)).is_equal(HINWEIS)
	var port: LesesichtPort = _a.kern.lesesicht_port()
	assert_int(port.verdraengt_bei_naechstem_eingriff()).is_equal(_beginne[0])


# AC-2: Mit nur einem offenen Fenster (und ohne Fenster) meldet die Sicht nichts und es gibt keinen Hinweistext.
func test_ac2_ein_fenster_und_kein_fenster_melden_nichts() -> void:
	var leer: NachweisLesesicht = _sicht()
	assert_bool(leer.meldet_verdraengung()).is_false()
	assert_int(leer.verdraengt_beginn_s).is_equal(NachweisLesesicht.KEIN_FENSTER)
	assert_str(leer.hinweis(_satz, _zeit)).is_empty()
	_eingriff(2)
	var sicht: NachweisLesesicht = _sicht()
	assert_int(_a.kern.kontroll_verwaltung().zwischenstand_anzahl()).is_equal(1)
	assert_bool(sicht.meldet_verdraengung()).is_false()
	assert_int(sicht.verdraengt_beginn_s).is_equal(NachweisLesesicht.KEIN_FENSTER)
	assert_str(sicht.hinweis(_satz, _zeit)).is_empty()
	assert_int(_a.kern.lesesicht_port().verdraengt_bei_naechstem_eingriff()).is_equal(-1)


# AC-3: Lesen ändert weder Prüfsumme noch Fehlerzähler noch die Zahl der Zwischenstände; der Hinweis sperrt kein Kommando.
func test_ac3_lesen_ohne_wirkung_und_hinweis_sperrt_nichts() -> void:
	for n: int in _a.kern.kontroll_verwaltung().zwischenstand_max:
		_eingriff(2 + n)
	var summe: String = _a.summe()
	var fehler: int = _a.kern.fehler_wert()
	var anzahl: int = _a.kern.kontroll_verwaltung().zwischenstand_anzahl()
	var log: int = _a.kern.log_laenge()
	for i: int in 3:
		var sicht: NachweisLesesicht = _sicht()
		assert_bool(sicht.meldet_verdraengung()).is_true()
		sicht.hinweis(_satz, _zeit)
		_a.kern.lesesicht_port().verdraengt_bei_naechstem_eingriff()
	assert_str(_a.summe()).is_equal(summe)
	assert_int(_a.kern.fehler_wert()).is_equal(fehler)
	assert_int(_a.kern.kontroll_verwaltung().zwischenstand_anzahl()).is_equal(anzahl)
	assert_int(_a.kern.log_laenge()).is_equal(log)
	# Der Hinweis sperrt nichts: Der nächste Eingriff wird angenommen (er verdrängt dann das älteste Fenster).
	var weiter: PruefErgebnis = _eingriff(2)
	assert_bool(weiter.angenommen).is_true()


# Nach der Verdrängung meldet die Sicht das Fenster nicht mehr; ohne Nachweis liefert der Port nichts.
func test_nach_der_verdraengung_ist_die_meldung_neu_berechnet() -> void:
	for n: int in _a.kern.kontroll_verwaltung().zwischenstand_max:
		_eingriff(2 + n)
	var vorher: int = _sicht().verdraengt_beginn_s
	_eingriff(2)
	var nachher: NachweisLesesicht = _sicht()
	assert_int(vorher).is_equal(_beginne[0])
	assert_int(nachher.verdraengt_beginn_s).is_equal(_beginne[1])


# Der Hinweis ohne Texttabelle oder ohne Uhr bleibt leer statt eines halben Satzes.
func test_hinweis_ohne_uhr_oder_mit_leerem_text_bleibt_leer() -> void:
	for n: int in _a.kern.kontroll_verwaltung().zwischenstand_max:
		_eingriff(2 + n)
	assert_str(_sicht().hinweis(_satz, Callable())).is_empty()
	assert_str(_sicht().hinweis(_satz, func(_t: int) -> String: return "")).is_empty()
	assert_str(_sicht().hinweis(null, _zeit)).is_empty()


func test_standardport_meldet_nichts() -> void:
	assert_int(_a.kern.lesesicht_port().verdraengt_bei_naechstem_eingriff()).is_equal(-1)
