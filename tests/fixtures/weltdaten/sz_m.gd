## Fixture `SZ_M` (GDD weltdaten, Acceptance Criteria, Fixtures): das Standardszenario [SzFabrik] (Seed, Fake-Uhr,
## Fake-Speicher) mit den Regeldaten einer Variante aus [RegeldatenVarianten] und zwei Testsystemen:
## [LeserTest] legt bei jedem Ereignis den aktuellen Wert von d(1,2) in seinen Zustand, [KennungTest] hält
## Hafen 4. Der Kern wird mit den Regeldaten der Variante gebaut; der Stand trägt die Version, aus der er stammt.
class_name SzM
extends RefCounted

## Stelle der Systemordnung für [LeserTest].
const SCHLUESSEL_LESER: StringName = &"liniennetz"
## Stelle der Systemordnung für [KennungTest].
const SCHLUESSEL_KENNUNG: StringName = &"schiffe"
## Spielzeit des gespeicherten Standes in Sekunden.
const STAND_ZEIT_S: int = 30
## Zeiten der Ereignisse, die der Stand noch wartend hält.
const WARTENDE_ZEITEN_S: Array[int] = [40, 50]
## Abwesenheit zwischen Speichern und Laden in Sekunden.
const ABWESENHEIT_S: int = 60
const _KERN_REGELN: String = "res://tests/fixtures/simulationskern/kern_regeln.json"


## Legt bei jedem Ereignis [constant ART] den aktuellen Wert von d(1,2) ab. Abschnitt: die Liste der Werte.
class LeserTest extends TestSystemBasis:
	## Ereignisart des Systems.
	const ART: StringName = &"leser_zug"
	## Abgelegte Werte von d(1,2) in Reihenfolge.
	var werte: Array[int] = []
	var _regeln: Regeldaten

	func _init(schluessel_: StringName, regeln: Regeldaten, version_: int = 1) -> void:
		super._init(schluessel_, version_)
		_regeln = regeln

	func ereignisarten() -> Array[StringName]:
		return [ART]

	func ereignis_behandeln(_ereignis: Ereignis) -> void:
		werte.append(_regeln.welt.distanz(1, 2))

	func abschnitt_schreiben(schreiber: AbschnittSchreiber) -> void:
		schreiber.liste(werte)

	func abschnitt_lesen(leser: AbschnittLeser, version_: int) -> bool:
		if version_ > _version:
			return false
		var roh: Array = leser.liste()
		if not leser.ok() or not leser.am_ende():
			return false
		var gelesen: Array[int] = []
		for wert: Variant in roh:
			if typeof(wert) != TYPE_INT:
				return false
			gelesen.append(wert as int)
		werte = gelesen
		return true

	func kopieren() -> Fachsystem:
		var kopie: LeserTest = LeserTest.new(_schluessel, _regeln, _version)
		kopie.werte = werte.duplicate()
		kopie._fehler = _fehler
		return kopie


## Hält einen Hafen in seinem Zustand. Der Abschnitt ist nur lesbar, wenn die Regeldaten den Hafen kennen;
## sonst scheitert das Laden des Standes (GDD weltdaten, AC-25 und AC-26).
class KennungTest extends TestSystemBasis:
	## Hafen, den das System hält.
	var hafen: int = 4
	var _regeln: Regeldaten

	func _init(schluessel_: StringName, regeln: Regeldaten, version_: int = 1) -> void:
		super._init(schluessel_, version_)
		_regeln = regeln

	## Kennt die Welt den gehaltenen Hafen?
	func gueltig() -> bool:
		return _regeln.welt.hat_kennung(WeltLeser.ART_HAFEN, hafen)

	func abschnitt_schreiben(schreiber: AbschnittSchreiber) -> void:
		schreiber.ganzzahl(hafen)

	func abschnitt_lesen(leser: AbschnittLeser, version_: int) -> bool:
		if version_ > _version:
			return false
		var gelesen: int = leser.ganzzahl()
		if not leser.ok() or not leser.am_ende():
			return false
		if not _regeln.welt.hat_kennung(WeltLeser.ART_HAFEN, gelesen):
			return false
		hafen = gelesen
		return true

	func kopieren() -> Fachsystem:
		var kopie: KennungTest = KennungTest.new(_schluessel, _regeln, _version)
		kopie.hafen = hafen
		kopie._fehler = _fehler
		return kopie


## Ein gebautes `SZ_M`. Der Kern ist gestartet.
class Aufbau extends RefCounted:
	var kern: Kern
	var sz: SzFabrik.SzAufbau
	var regeln: Regeldaten
	var leser: LeserTest
	var kennung: KennungTest
	var nachweis: TestNachweis
	var darstellung: Darstellung


## Baut `SZ_M` mit den Regeldaten [param variante]. [param darstellung_roh] ist der Text der Darstellungsdaten;
## sie gehen nicht an den Kern.
static func bauen(variante: StringName, darstellung_roh: String = "") -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.regeln = RegeldatenVarianten.regeldaten(variante)
	a.darstellung = Darstellung.aus_text(darstellung_roh if not darstellung_roh.is_empty()
			else RegeldatenVarianten.darstellung_roh(), a.regeln.welt)
	a.sz = SzFabrik.sz_bauen(SzFabrik.REGELDATEN_R1)
	a.nachweis = TestNachweis.new()
	a.leser = LeserTest.new(SCHLUESSEL_LESER, a.regeln)
	a.kennung = KennungTest.new(SCHLUESSEL_KENNUNG, a.regeln)
	a.kern = Kern.new(a.sz.uhr, a.sz.scheibe, a.sz.speicher, a.regeln, null, KernEinstellungen.new())
	var klasse_b: Dictionary = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)
	a.kern.rueckstand_max_setzen(klasse_b[&"live_rueckstand_max_s"] as int)
	a.kern.nachhol_sicherung_setzen(klasse_b[&"nachhol_sicherung_s"] as int)
	a.kern.ereignisse_je_sekunde_setzen(7000)
	var roh: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(_KERN_REGELN)) as Dictionary
	assert(a.kern.klasse_b_uebernehmen(roh["klasse_b"] as Dictionary), "Klasse B abgelehnt")
	a.kern.kontroll_grenzen_setzen(2, 3)
	a.kern.nachweis_anmelden(a.nachweis)
	var vorgaben: Dictionary = {a.sz.termine.schluessel(): a.sz.termine, a.sz.ki.schluessel(): a.sz.ki,
			SCHLUESSEL_LESER: a.leser, SCHLUESSEL_KENNUNG: a.kennung}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		a.kern.modul_registrieren(system)
	assert(a.kern.startfehler().is_empty(), "Startfehler: " + a.kern.startfehler())
	assert(a.kern.starten(), "Kern startet nicht")
	return a


## Der gespeicherte Stand aus `R1_M`: Spielzeit [constant STAND_ZEIT_S], die beiden Ereignisse bei 10 und 20 sind
## gelaufen ([LeserTest] hat zweimal 60 abgelegt), [KennungTest] hält Hafen 4, zwei Ereignisse
## [constant WARTENDE_ZEITEN_S] warten. Die Abschnitte schreibt der Aufbau aus `R1_M`, nicht der des Ziels.
static func stand_aus_r1_m(ziel: Aufbau) -> LadeStand:
	var r1: Regeldaten = RegeldatenVarianten.regeldaten(RegeldatenVarianten.R1_M)
	var leser: LeserTest = LeserTest.new(SCHLUESSEL_LESER, r1)
	for i: int in 2:
		leser.ereignis_behandeln(Ereignis.new())
	var kennung: KennungTest = KennungTest.new(SCHLUESSEL_KENNUNG, r1)
	var stand: LadeStand = LadeStand.new()
	for modul: Fachsystem in ziel.kern.module_in_ordnung():
		var quelle: Fachsystem = modul
		if modul.schluessel() == SCHLUESSEL_LESER:
			quelle = leser
		elif modul.schluessel() == SCHLUESSEL_KENNUNG:
			quelle = kennung
		var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
		schreiber.schluessel = quelle.schluessel()
		schreiber.version = quelle.version()
		quelle.abschnitt_schreiben(schreiber)
		stand.abschnitte[String(quelle.schluessel())] = LadeStand.Abschnitt.new(schreiber.version, schreiber.werte())
	stand.kopf.spielzeit_s = STAND_ZEIT_S
	stand.kopf.regeldaten_version = RegeldatenVarianten.version(RegeldatenVarianten.R1_M)
	stand.kopf.journal_basis = 1
	var schlange: EreignisWarteschlange = EreignisWarteschlange.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	for i: int in WARTENDE_ZEITEN_S.size():
		var e: Ereignis = Ereignis.new()
		e.art = LeserTest.ART
		e.zeit = WARTENDE_ZEITEN_S[i]
		e.nummer = i
		assert(schlange.planen(e, RegeldatenVarianten.PHASE_LESER, fehler), "Ereignis nicht planbar")
	stand.schlange = schlange
	return stand


## Schreibt einen Platz, lässt die Abwesenheit vergehen und startet das Laden mit [param stand]. Gibt zurück,
## ob der Kern das Laden angenommen hat.
static func laden(a: Aufbau, stand: LadeStand) -> bool:
	a.sz.speicher.platz_schreiben({"x": [1]}, PlatzKopf.new())
	a.sz.uhr.vorwaerts(ABWESENHEIT_S)
	return a.kern.laden_starten(func() -> LadeStand: return stand)


## Legt einen offenen Kontrollauftrag samt Zwischenstand in die Verwaltung des Kerns (wie ein Lauf unter `R1_M`).
static func zwischenstand_anlegen(a: Aufbau) -> void:
	var v: KernFork.Verlauf = KernFork.Verlauf.new()
	v.systeme = [KiStub.new(null)]
	v.schlange = EreignisWarteschlange.new()
	v.spielzeit = Spielzeit.new(STAND_ZEIT_S)
	v.fehler = Fehlerzaehler.new()
	v.besitz = Besitz.new()
	v.log = KommandoLog.new()
	v.zufall = ZufallZustand.new()
	v.lauf = EreignisLauf.new(v.schlange, v.spielzeit, v.fehler, v.systeme, 100)
	var verwaltung: KontrollVerwaltung = a.kern.kontroll_verwaltung()
	verwaltung.zwischenstand_anlegen(KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ, v), 0)
	var auftrag: KontrollAuftrag = KontrollAuftrag.new()
	auftrag.t_z = STAND_ZEIT_S
	auftrag.eingriff_id = 5
	verwaltung.auftrag_ablegen(auftrag)
