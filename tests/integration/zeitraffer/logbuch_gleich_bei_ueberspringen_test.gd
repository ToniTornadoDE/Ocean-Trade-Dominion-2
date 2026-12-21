## Zeitraffer Story 010: Kern-Zusammenfassungen und gleiches Logbuch bei Zuschauen und Überspringen (ZR AC-13, L-4;
## GDD `zeitraffer-rueckkehr-logbuch.md` Regeln 17 und 18; ADR-0007 §3a Punkte 6, 8, 9; TR-zeitraffer-008).
## Integrationstest: echter [Kern] mit SZ aus [SzFabrik], echter Ring, [ZeitrafferAbnehmer] für Zuschauen und Tipp,
## [LogbuchQuelle] mit [LogbuchHaltung] und [LogbuchUebernahme]. Die Nummern-Tabellen setzt der Test selbst
## (`ereignis_tabellen_setzen` hat im Spiel noch keinen Aufrufer).
extends GdUnitTestSuite

const PFAD_REGELN: String = "res://assets/data/darstellung/zeitraffer_regeln.json"
## `besuch_pause_s` aus `tests/fixtures/simulationskern/kern_regeln.json`.
const BESUCH_PAUSE_S: int = 300
## Fake-Scheibe: jede Zeitmessung rückt 100 µs vor; mit gleichem Budget endet jede Scheibe nach einem Schritt.
const JE_AUFRUF_US: int = 100
const BILD_MS: int = 16
const BILDER_MAX: int = 20000
## SZ über 14 h (AC-13).
const ABWESENHEIT_S: int = 14 * 3600
## Tipp bei 30 % der Abwesenheit (in Prozent).
const TIPP_PROZENT: int = 30
## Sicherpunkt für L-4, zwischen zwei Ereignissen des Testhauses.
const SICHERN_S: int = 25_000
const ART_PLANEN: StringName = &"ereignis_planen"
const ART_BEGINN: StringName = &"ereignis_beginn"
const ART_ENDE: StringName = &"ereignis_ende"
const ID_ZUG: int = 7
const ID_STICHTAG: int = 20
const ID_PLANEN: int = 40
const ID_BEGINN: int = 41
const ID_ENDE: int = 42
const NR_REGION: int = 11
const NR_LINIE: int = 12
## Abstand und Zahl der Ereignisse des Testhauses (alle innerhalb von ABWESENHEIT_S).
const HAUS_ABSTAND_S: int = 3000
const HAUS_ANZAHL: int = 16
const HAUS_WERT5: int = 77


## Besitzt die drei Ereignisarten aus §3a Punkt 3 und plant sie reihum (wie kern_zusammenfassungen_test).
class LogbuchHaus extends TestSystemBasis:
	var zeiten: Array[int] = []

	func _init(schluessel_: StringName, zeiten_: Array[int]) -> void:
		super._init(schluessel_)
		zeiten = zeiten_.duplicate()

	func ereignisarten() -> Array[StringName]:
		return [ART_PLANEN, ART_BEGINN, ART_ENDE]

	func geplante_ereignisse() -> Array[Ereignis]:
		var liste: Array[Ereignis] = []
		for i: int in zeiten.size():
			var e: Ereignis = Ereignis.new()
			e.zeit = zeiten[i]
			e.art = ereignisarten()[i % 3]
			e.nummer = i
			e.werte = PackedInt64Array([i, HAUS_WERT5])
			liste.append(e)
		return liste

	func kopieren() -> Fachsystem:
		return LogbuchHaus.new(_schluessel, zeiten)


var _sz: SzFabrik.SzAufbau
var _kern: Kern
var _regeln: ZeitrafferRegeln
var _start_s: int = 0
var _ms: Array[int] = [0]
var _letzt_s: Array[int] = [0]


func before_test() -> void:
	_ms = [0]
	_letzt_s = [0]
	_regeln = ZeitrafferRegeln.aus_text(FileAccess.get_file_as_string(PFAD_REGELN), BESUCH_PAUSE_S)
	assert_object(_regeln).is_not_null()


func _ereignis_tabelle() -> Dictionary:
	return {&"test_zug": ID_ZUG, Wirtschaft.EREIGNIS_STICHTAG: ID_STICHTAG, ART_PLANEN: ID_PLANEN,
			ART_BEGINN: ID_BEGINN, ART_ENDE: ID_ENDE}


func _kommando_tabelle() -> Dictionary:
	return {&"region_erschliessen": NR_REGION, &"linie_kaufen": NR_LINIE}


# Baut SZ am echten Kern mit Strom, Tabellen und dem Testhaus. [param oeffnen] versteckt den Tab und öffnet nach
# ABWESENHEIT_S (Lauf mit Abnehmer); sonst bleibt die Uhr beim Start.
func _sz_bauen(oeffnen: bool) -> void:
	_sz = SzFabrik.sz_bauen()
	_kern = Kern.new(_sz.uhr, _sz.scheibe, _sz.speicher, _sz.regeln, null, KernEinstellungen.new())
	_kern.nachweis_anmelden(TestNachweis.new())
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	var b: Dictionary = (daten["klasse_b"] as Dictionary).duplicate()
	b["puffer_max"] = "65536"
	b["ereignisse_pro_tag"] = "86400"
	assert_bool(_kern.klasse_b_uebernehmen(b)).is_true()
	_kern.ereignis_tabellen_setzen(_ereignis_tabelle(), _kommando_tabelle())
	var a: Dictionary = daten["klasse_a"] as Dictionary
	_kern.kontroll_grenzen_setzen(Ganzzahl.lesen(a["zwischenstand_max"]).wert,
			Ganzzahl.lesen(a["kontroll_versuche_max"]).wert)
	_start_s = _sz.uhr.jetzt_s()
	var zeiten: Array[int] = []
	for i: int in HAUS_ANZAHL:
		zeiten.append(_start_s + (i + 1) * HAUS_ABSTAND_S)
	var haus: LogbuchHaus = LogbuchHaus.new(&"engpass", zeiten)
	var vorgaben: Dictionary = {_sz.termine.schluessel(): _sz.termine, &"engpass": haus}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		_kern.modul_registrieren(system)
	assert_bool(_kern.starten()).is_true()
	_kern.stand_uebernehmen(_start_s)
	_kern.zeit_pruefen()
	var befund: LadeBefund = EreignisseAufbau.regeln_befund()
	assert_bool(befund.ist_gueltig()).is_true()
	var phasen: Dictionary = befund.regeln.ereignisphasen()
	for ereignis: Ereignis in _sz.termine.geplante_ereignisse():
		assert_bool(_kern.warteschlange().planen(ereignis, _sz.phasen[&"test_zug"] as int,
				Fehlerzaehler.new())).is_true()
	for ereignis: Ereignis in haus.geplante_ereignisse():
		assert_bool(_kern.warteschlange().planen(ereignis, phasen[ereignis.art] as int, Fehlerzaehler.new())).is_true()
	if oeffnen:
		_sz.scheibe.zuwachs_setzen(JE_AUFRUF_US, 0)
		_sz.scheibe.budget_setzen(JE_AUFRUF_US)
		_kern.sichtbarkeit_setzen(false)
		_sz.uhr.vorwaerts(ABWESENHEIT_S)
		_kern.sichtbarkeit_setzen(true)


func _uebernahme(quelle: LogbuchQuelle) -> LogbuchUebernahme:
	var kern: Kern = _kern
	var start: int = _start_s
	return LogbuchUebernahme.new(quelle, LogbuchHaltung.new(quelle, _regeln), _kern.lesesicht_port(),
			_ereignis_tabelle(), _kommando_tabelle(), func() -> int: return kern.spielzeit_s(),
			func() -> int: return start)


func _pruefsumme() -> int:
	var ergebnis: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(_kern.abschnitte_schreiben())
	assert_bool(ergebnis.ok).is_true()
	return ergebnis.wert


# AC-13: ein Lauf über ABWESENHEIT_S mit Abnehmer; [param tippen] tippt bei TIPP_PROZENT. Die Übernahme läuft je Bild
# in beiden Fällen. Rückgabe: {logbuch, summe, zeilen, getippt, gemeldet}.
func _lauf(tippen: bool) -> Dictionary:
	_sz_bauen(true)
	var lesesicht: LesesichtPort = _kern.lesesicht_port()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var zustand: ZeitrafferZustand = ZeitrafferZustand.new(lesesicht, _sz.uhr, _regeln)
	var lauf_uhr: LaufUhr = LaufUhr.new(_regeln, fehler, func() -> int: return _ms[0], func() -> int: return _letzt_s[0])
	var abnehmer: ZeitrafferAbnehmer = ZeitrafferAbnehmer.new(_kern.ereignisstrom(), zustand, lauf_uhr, _regeln, fehler)
	var quelle: LogbuchQuelle = LogbuchQuelle.new()
	var uebernahme: LogbuchUebernahme = _uebernahme(quelle)
	var ziel: int = _sz.uhr.jetzt_s()
	@warning_ignore("integer_division")
	var tipp_s: int = _start_s + ABWESENHEIT_S * TIPP_PROZENT / 100
	var getippt: bool = false
	var gemeldet: int = 0
	var bilder: int = 0
	while bilder < BILDER_MAX:
		if String(_kern.zustand()) == String(KernZustand.LIVE) and (getippt or lauf_uhr.t_lauf() >= ziel):
			break
		var snapshot: Snapshot = lesesicht.snapshot()
		_letzt_s[0] = snapshot.spielzeit_s
		_ms[0] += BILD_MS
		abnehmer.bild(snapshot)
		uebernahme.uebernehmen()
		_kern.bild()
		bilder += 1
		if abnehmer.angemeldet():
			gemeldet += 1
		if tippen and not getippt and snapshot.spielzeit_s >= tipp_s:
			assert_bool(abnehmer.tipp()).is_true()
			getippt = true
	assert_int(bilder).is_less(BILDER_MAX)
	assert_int(_kern.spielzeit_s()).is_equal(ziel)
	return {&"logbuch": quelle.wert_lesen(), &"summe": _pruefsumme(), &"zeilen": quelle.zeilen_anzahl(),
			&"getippt": getippt, &"gemeldet": gemeldet}


# Rechnet bis _start_s + [param offset_s]; [param uebernahme] (oder null) übernimmt vor jedem Kern-Bild.
func _fahren(offset_s: int, uebernahme: LogbuchUebernahme) -> void:
	_sz.uhr.vorwaerts(_start_s + offset_s - _sz.uhr.jetzt_s())
	_kern.zeit_pruefen()
	var n: int = 0
	while _kern.arbeit_offen() and n < BILDER_MAX:
		if uebernahme != null:
			uebernahme.uebernehmen()
		_kern.bild()
		n += 1
	assert_int(_kern.spielzeit_s()).is_equal(_start_s + offset_s)


# L-4: Referenz ohne Sichern und Laden, bis ABWESENHEIT_S, Übernahme je Bild.
func _referenz_logbuch() -> PackedByteArray:
	_sz_bauen(false)
	var quelle: LogbuchQuelle = LogbuchQuelle.new()
	var uebernahme: LogbuchUebernahme = _uebernahme(quelle)
	_fahren(ABWESENHEIT_S, uebernahme)
	var wert: PackedByteArray = quelle.wert_lesen() as PackedByteArray
	assert_int(quelle.zeilen_anzahl()).is_equal(HAUS_ANZAHL)
	return wert


# L-4: Lauf bis SICHERN_S ohne Lesen (alle Einträge offen), dann Sichern über die Abgabe des Abschnitts.
func _bis_sichern_ohne_lesen() -> PackedByteArray:
	_sz_bauen(false)
	var quelle: LogbuchQuelle = LogbuchQuelle.new()
	var uebernahme: LogbuchUebernahme = _uebernahme(quelle)
	_fahren(SICHERN_S, null)
	var offen: int = _kern.lesesicht_port().zusammenfassungen_ende()
	@warning_ignore("integer_division")
	assert_int(offen).is_equal(SICHERN_S / HAUS_ABSTAND_S)
	assert_int(uebernahme.folge()).is_equal(0)
	var gesichert: PackedByteArray = quelle.wert_lesen() as PackedByteArray
	assert_int(quelle.zeilen_anzahl()).is_equal(offen)
	uebernahme.trennen()
	return gesichert


func test_ac13_zuschauen_und_tipp_bei_30_prozent_geben_byte_gleiches_logbuch_und_gleiche_pruefsumme() -> void:
	# Arrange / Act
	var zuschauen: Dictionary = _lauf(false)
	var getippt: Dictionary = _lauf(true)

	# Assert: beide Läufe sind echt verschieden, das Logbuch ist nicht leer und byte-gleich
	assert_bool(getippt[&"getippt"] as bool).is_true()
	assert_int(zuschauen[&"gemeldet"] as int).is_greater(getippt[&"gemeldet"] as int)
	assert_int(zuschauen[&"zeilen"] as int).is_equal(HAUS_ANZAHL)
	assert_array(getippt[&"logbuch"]).is_equal(zuschauen[&"logbuch"])
	assert_int(getippt[&"summe"] as int).is_equal(zuschauen[&"summe"] as int)


func test_ac13_logbuch_geht_nicht_in_die_pruefsumme_des_simulationszustands() -> void:
	# Arrange
	_sz_bauen(false)
	var quelle: LogbuchQuelle = LogbuchQuelle.new()
	var uebernahme: LogbuchUebernahme = _uebernahme(quelle)
	_fahren(SICHERN_S, uebernahme)
	var vorher: int = _pruefsumme()

	# Act: logbuch ändern
	quelle.verworfen_setzen(true)
	quelle.zeilen_setzen([] as Array[LogbuchQuelle.Zeile])

	# Assert
	assert_int(_pruefsumme()).is_equal(vorher)
	for schreiber: AbschnittSchreiber in _kern.abschnitte_schreiben():
		assert_str(String(schreiber.schluessel)).is_not_equal(String(LogbuchQuelle.SCHLUESSEL))


func test_l4_sichern_laden_mit_neuem_ring_gibt_jede_zeile_genau_einmal() -> void:
	# Arrange
	var referenz: PackedByteArray = _referenz_logbuch()
	var gesichert: PackedByteArray = _bis_sichern_ohne_lesen()
	# „Laden“: neuer Kern bis zum Sicherpunkt ohne Ring (der Ring ist nicht Zustand), danach ein leerer Ring ab
	# Folgenummer 0, der nur die Einträge des Nachholens erhält (§3a Punkt 8).
	_sz_bauen(false)
	_kern._lauf.zusammenfassungen_setzen(null)
	_fahren(SICHERN_S, null)
	_kern._lauf.zusammenfassungen_setzen(_kern.logbuch_zusammenfassungen())
	assert_int(_kern.lesesicht_port().zusammenfassungen_ende()).is_equal(0)
	var quelle: LogbuchQuelle = LogbuchQuelle.new()
	var uebernahme: LogbuchUebernahme = _uebernahme(quelle)

	# Act
	quelle.laden(gesichert)
	_fahren(ABWESENHEIT_S, uebernahme)

	var wert: PackedByteArray = quelle.wert_lesen() as PackedByteArray

	# Assert
	assert_int(quelle.zeilen_anzahl()).is_equal(HAUS_ANZAHL)
	assert_array(wert).is_equal(referenz)


func test_l4_sichern_laden_bei_weiterlaufendem_ring_uebernimmt_alte_eintraege_nicht_doppelt() -> void:
	# Arrange
	var referenz: PackedByteArray = _referenz_logbuch()
	var gesichert: PackedByteArray = _bis_sichern_ohne_lesen()
	var quelle: LogbuchQuelle = LogbuchQuelle.new()
	var uebernahme: LogbuchUebernahme = _uebernahme(quelle)

	# Act: Laden bei einem Ring, der die Einträge bis zum Sicherpunkt noch hält, dann Nachholen
	quelle.laden(gesichert)
	assert_int(uebernahme.folge()).is_equal(_kern.lesesicht_port().zusammenfassungen_ende())
	_fahren(ABWESENHEIT_S, uebernahme)

	var wert: PackedByteArray = quelle.wert_lesen() as PackedByteArray

	# Assert
	assert_int(quelle.zeilen_anzahl()).is_equal(HAUS_ANZAHL)
	assert_array(wert).is_equal(referenz)


func test_zeilen_tragen_art_phase_und_werte_aus_den_zusammenfassungen() -> void:
	# Arrange
	_sz_bauen(false)
	var quelle: LogbuchQuelle = LogbuchQuelle.new()
	var uebernahme: LogbuchUebernahme = _uebernahme(quelle)
	_fahren(3 * HAUS_ABSTAND_S, null)

	# Act
	var neu: int = uebernahme.uebernehmen()

	# Assert
	assert_int(neu).is_equal(3)
	var phasen: Array[int] = [LogbuchUebernahme.PHASE_ANGEKUENDIGT, LogbuchUebernahme.PHASE_BEGONNEN,
			LogbuchUebernahme.PHASE_BEENDET]
	for i: int in 3:
		var z: LogbuchQuelle.Zeile = quelle.zeile(i)
		assert_int(z.zeit).is_equal(_start_s + (i + 1) * HAUS_ABSTAND_S)
		assert_int(z.art).is_equal(LogbuchUebernahme.ART_EREIGNIS)
		assert_int(z.a).is_equal(phasen[i])
		assert_int(z.b).is_equal((i << 32) | HAUS_WERT5)
	assert_int(uebernahme.folge()).is_equal(3)
	assert_int(uebernahme.uebernehmen()).is_equal(0)
