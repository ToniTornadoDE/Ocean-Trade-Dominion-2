## Zeitraffer Story 018: Ring der Logbuch-Zusammenfassungen im Kern und Hook `logbuch_werte` (ADR-0007 §3a, ADR-0005 §7,
## ADR-0001 Entscheidung 4; TR-zeitraffer-008; Simulationskern AC-31 Teil AC-B1). Integrationstest: echter [Kern], SZ aus
## [SzFabrik], echte [Wirtschaft] für den Saldo; Regeldaten und Fixtures aus Dateien.
extends GdUnitTestSuite

const WERTE: int = LogbuchZusammenfassungen.WERTE_JE_EINTRAG
const ZEITRAFFER_US: int = 2000000
const ABWESENHEIT_S: int = 3600
const TAG_S: int = 86400
const ART_PLANEN: StringName = &"ereignis_planen"
const ART_BEGINN: StringName = &"ereignis_beginn"
const ART_ENDE: StringName = &"ereignis_ende"
const ART_ANKUNFT: StringName = &"ankunft"
## Nummern der Tabellen (Klasse A, hier vom Test gesetzt wie in ki_ereignisstrom_test). Auch die ausgeschlossenen Arten
## haben eine, damit nur der Filter des Rings sie ausschließt und nicht eine fehlende Nummer.
const ID_ZUG: int = 7
const ID_ANKUNFT: int = 12
const ID_STICHTAG: int = 20
const ID_PLANEN: int = 40
const ID_BEGINN: int = 41
const ID_ENDE: int = 42
const NR_REGION: int = 11
const NR_LINIE: int = 12
const NR_KREDIT: int = 13
## Abstand der Ereignisse des Testhauses in s und ihre Zahl im SZ-Lauf (innerhalb von ABWESENHEIT_S).
const HAUS_ABSTAND_S: int = 300
const HAUS_ANZAHL: int = 9
## Wert 5 der Ereignisse des Testhauses (Wert 4 ist die Nummer).
const HAUS_WERT5: int = 77
const KI: int = 2
## Erster Stichtag nach der Gründung (+21 600, wie wirtschaft_nachholen_101_tage_test).
const STICHTAG_S: int = 21_600
const BILDER_MAX: int = 100_000


## Besitzt die drei Ereignisarten aus §3a Punkt 3 und plant sie reihum mit Wert 4 = Nummer, Wert 5 = [constant HAUS_WERT5].
class LogbuchHaus extends TestSystemBasis:
	var zeiten: Array[int] = []
	var behandelt: int = 0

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

	func ereignis_behandeln(_ereignis: Ereignis) -> void:
		behandelt += 1

	func kopieren() -> Fachsystem:
		var kopie: LogbuchHaus = LogbuchHaus.new(_schluessel, zeiten)
		kopie.behandelt = behandelt
		return kopie


## Besitzt die Kommandos `linie_kaufen` und `region_erschliessen` und nimmt jedes an.
class KaufHaus extends TestSystemBasis:
	func kommandoarten() -> Array[StringName]:
		return [&"linie_kaufen", &"region_erschliessen"]


## Wirtschaft, die den Saldo jedes Stichtags von Besitzer 1 festhält.
class SaldoWirtschaft extends Wirtschaft:
	var salden: Array[int] = []

	func stichtag_rechnen(k: Konto, t_e: int) -> StichtagErgebnis:
		var ergebnis: StichtagErgebnis = super.stichtag_rechnen(k, t_e)
		if ergebnis != null and k.besitzer == 1:
			salden.append(ergebnis.saldo)
		return ergebnis


var _sz: SzFabrik.SzAufbau
var _kern: Kern
var _haus: LogbuchHaus


func _phasen() -> Dictionary:
	var befund: LadeBefund = EreignisseAufbau.regeln_befund()
	assert_bool(befund.ist_gueltig()).is_true()
	return befund.regeln.ereignisphasen()


func _tabellen(kern: Kern) -> void:
	kern.ereignis_tabellen_setzen(
			{&"test_zug": ID_ZUG, ART_ANKUNFT: ID_ANKUNFT, Wirtschaft.EREIGNIS_STICHTAG: ID_STICHTAG,
			ART_PLANEN: ID_PLANEN, ART_BEGINN: ID_BEGINN, ART_ENDE: ID_ENDE},
			{&"region_erschliessen": NR_REGION, &"linie_kaufen": NR_LINIE, &"kredit_aufnehmen": NR_KREDIT})


# --- SZ-Aufbau (AC-B1, R-2) ---

# Baut SZ am echten Kern wie simulationskern_kern_fork_strom_test, dazu das [LogbuchHaus] an der Stelle `engpass`.
# [param ueberschreiben] ersetzt Klasse-B-Werte; [param mit_puffer] setzt `puffer_max` (sonst gibt es keinen Strom).
func _sz_bauen(ueberschreiben: Dictionary = {}, mit_puffer: bool = true) -> void:
	_sz = SzFabrik.sz_bauen()
	_kern = Kern.new(_sz.uhr, _sz.scheibe, _sz.speicher, _sz.regeln, null, KernEinstellungen.new())
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	var b: Dictionary = (daten["klasse_b"] as Dictionary).duplicate()
	if mit_puffer:
		b["puffer_max"] = "65536"
		b["ereignisse_pro_tag"] = str(TAG_S)
	b.merge(ueberschreiben, true)
	assert_bool(_kern.klasse_b_uebernehmen(b)).is_true()
	var a: Dictionary = daten["klasse_a"] as Dictionary
	_kern.kontroll_grenzen_setzen(Ganzzahl.lesen(a["zwischenstand_max"]).wert,
			Ganzzahl.lesen(a["kontroll_versuche_max"]).wert)
	_kern.ereignisse_je_sekunde_setzen(7000)
	_kern.welt_seed_setzen(_sz.welt_seed)
	_tabellen(_kern)
	var zeiten: Array[int] = []
	for i: int in HAUS_ANZAHL:
		zeiten.append(_sz.uhr.jetzt_s() + (i + 1) * HAUS_ABSTAND_S)
	_haus = LogbuchHaus.new(&"engpass", zeiten)
	var vorgaben: Dictionary = {_sz.termine.schluessel(): _sz.termine, &"engpass": _haus,
			&"wirtschaft": TestSystemKommandos.new(&"wirtschaft", 77)}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		_kern.modul_registrieren(system)
	assert_bool(_kern.starten()).is_true()
	_kern.stand_uebernehmen(_sz.uhr.jetzt_s())
	_kern.zeit_pruefen()
	var phasen: Dictionary = _phasen()
	for ereignis: Ereignis in _sz.termine.geplante_ereignisse():
		assert_bool(_kern.warteschlange().planen(ereignis, _sz.phasen[&"test_zug"] as int,
				_kern.fehler_port().zaehler())).is_true()
	for ereignis: Ereignis in _haus.geplante_ereignisse():
		assert_bool(_kern.warteschlange().planen(ereignis, phasen[ereignis.art] as int,
				_kern.fehler_port().zaehler())).is_true()


func _summe() -> int:
	var ergebnis: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(_kern.abschnitte_schreiben())
	assert_bool(ergebnis.ok).is_true()
	return ergebnis.wert


# Rechnet nach ABWESENHEIT_S bis Live. [param zeitraffer_us] > 0 meldet einen Abnehmer an, der nach jedem Bild
# entnimmt; 0 ist Überspringen; -1 lässt den Strom unberührt (auch ohne Strom).
func _nachholen_bis_live(zeitraffer_us: int) -> void:
	var strom: EreignisstromPort = _kern.ereignisstrom()
	if zeitraffer_us >= 0:
		assert_object(strom).is_not_null()
		strom.abonnieren(zeitraffer_us)
	_sz.uhr.vorwaerts(ABWESENHEIT_S)
	_kern.zeit_pruefen()
	var n: int = 0
	while _kern.zustand() == KernZustand.NACHHOLEN and n < 1000:
		_kern.bild()
		if zeitraffer_us > 0:
			(strom as Ereignisstrom).entnehmen(100)
		n += 1
	assert_str(String(_kern.zustand())).is_equal(String(KernZustand.LIVE))


# Ring über die Lesesicht des Hauptverlaufs: [Einträge, Ende, verworfen].
func _ring() -> Array:
	var port: LesesichtPort = _kern.lesesicht_port()
	return [port.zusammenfassungen_lesen(0, 100000), port.zusammenfassungen_ende(), port.zusammenfassungen_verworfen()]


# Erwartete Einträge des Testhauses ab Nummer [param ab] (Laufreihenfolge, Wert 4 = Nummer).
func _haus_eintraege(ab: int = 0) -> PackedInt64Array:
	var ids: Array[int] = [ID_PLANEN, ID_BEGINN, ID_ENDE]
	var erwartet: PackedInt64Array = PackedInt64Array()
	for i: int in range(ab, HAUS_ANZAHL):
		erwartet.append_array(PackedInt64Array([_haus.zeiten[i], ids[i % 3], 0, 0, i, HAUS_WERT5]))
	return erwartet


# AC-B1: Zuschauen (Abnehmer, der entnimmt), Überspringen und ein Lauf ganz ohne Strom ergeben dieselben Zusammenfassungen.
func test_acb1_abnehmer_ueberspringen_und_ohne_strom_geben_gleiche_zusammenfassungen() -> void:
	# Arrange / Act: drei Läufe von SZ
	_sz_bauen()
	_nachholen_bis_live(ZEITRAFFER_US)
	var zuschauen: Array = _ring()
	_sz_bauen()
	_nachholen_bis_live(0)
	var ueberspringen: Array = _ring()
	_sz_bauen({}, false)
	assert_object(_kern.ereignisstrom()).is_null()
	_nachholen_bis_live(-1)
	var ohne_strom: Array = _ring()

	# Assert: nicht leer, und alle drei gleich
	assert_int(zuschauen[1] as int).is_equal(HAUS_ANZAHL)
	assert_array(zuschauen[0]).is_equal(_haus_eintraege())
	assert_array(ueberspringen).is_equal(zuschauen)
	assert_array(ohne_strom).is_equal(zuschauen)


# AC-B1 mit vollem Ring: auch Ende und verworfen sind bei Zuschauen und Überspringen gleich.
func test_acb1_voller_ring_gibt_gleiches_verworfen_bei_abnehmer_und_ueberspringen() -> void:
	# Arrange / Act
	_sz_bauen({"zusammenfassungen_max": "4"})
	_nachholen_bis_live(ZEITRAFFER_US)
	var zuschauen: Array = _ring()
	_sz_bauen({"zusammenfassungen_max": "4"})
	_nachholen_bis_live(0)
	var ueberspringen: Array = _ring()

	# Assert
	assert_int(zuschauen[2] as int).is_equal(HAUS_ANZAHL - 4)
	assert_array(ueberspringen).is_equal(zuschauen)


# R-2: Mehr Einträge als zusammenfassungen_max ohne Lesen: die ältesten fallen, verworfen zählt sie, Folgenummern bleiben.
func test_r2_ueberlauf_verwirft_die_aeltesten_und_zaehlt_sie() -> void:
	# Arrange
	var max_n: int = 3
	_sz_bauen({"zusammenfassungen_max": str(max_n)})

	# Act
	_nachholen_bis_live(0)

	# Assert
	var port: LesesichtPort = _kern.lesesicht_port()
	assert_int(port.zusammenfassungen_ende()).is_equal(HAUS_ANZAHL)
	assert_int(port.zusammenfassungen_verworfen()).is_equal(HAUS_ANZAHL - max_n)
	assert_array(port.zusammenfassungen_lesen(0, 100)).is_equal(_haus_eintraege(HAUS_ANZAHL - max_n))
	# Lesen löscht nichts: ein zweites Lesen liefert dasselbe; ab der Folgenummer 7 nur die letzten beiden.
	assert_array(port.zusammenfassungen_lesen(0, 100)).is_equal(_haus_eintraege(HAUS_ANZAHL - max_n))
	assert_array(port.zusammenfassungen_lesen(HAUS_ANZAHL - 2, 100)).is_equal(_haus_eintraege(HAUS_ANZAHL - 2))
	assert_int(port.zusammenfassungen_lesen(HAUS_ANZAHL, 100).size()).is_equal(0)


func test_r2_zusammenfassungen_max_unter_eins_ist_ein_startfehler() -> void:
	# Arrange
	var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	var kern: Kern = Kern.new(sz.uhr, sz.scheibe, sz.speicher, sz.regeln, null, KernEinstellungen.new())
	var b: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary)["klasse_b"] as Dictionary
	b["zusammenfassungen_max"] = "0"

	# Act / Assert
	assert_bool(kern.klasse_b_uebernehmen(b)).is_false()
	assert_int(kern.logbuch_zusammenfassungen().kapazitaet()).is_equal(LogbuchZusammenfassungen.KAPAZITAET_STANDARD)


func test_r2_ohne_zusammenfassungen_max_gilt_der_startwert() -> void:
	# Arrange
	var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	var kern: Kern = Kern.new(sz.uhr, sz.scheibe, sz.speicher, sz.regeln, null, KernEinstellungen.new())
	var b: Dictionary = ((JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary)["klasse_b"] as Dictionary).duplicate()
	b.erase("zusammenfassungen_max")

	# Act / Assert
	assert_bool(kern.klasse_b_uebernehmen(b)).is_true()
	assert_int(kern.logbuch_zusammenfassungen().kapazitaet()).is_equal(LogbuchZusammenfassungen.KAPAZITAET_STANDARD)


# R-2: Ein Fork über dieselbe Spanne liefert leer und 0 und schreibt nicht in den Ring des Hauptverlaufs.
func test_r2_fork_liefert_leer_und_null_und_laesst_den_ring_unberuehrt() -> void:
	# Arrange
	_sz_bauen()
	var fork: KernFork = _kern.fork(&"prognose", 0)
	assert_object(fork).is_not_null()

	# Act
	fork.bis(fork.spielzeit_s() + ABWESENHEIT_S)

	# Assert: der Fork hat die Ereignisse gerechnet, aber keinen Ring
	var haus_im_fork: LogbuchHaus = null
	for system: Fachsystem in fork.systeme():
		if system is LogbuchHaus:
			haus_im_fork = system as LogbuchHaus
	assert_int(haus_im_fork.behandelt).is_equal(HAUS_ANZAHL)
	assert_int(fork.lesesichten.zusammenfassungen_lesen(0, 100).size()).is_equal(0)
	assert_int(fork.lesesichten.zusammenfassungen_ende()).is_equal(0)
	assert_int(fork.lesesichten.zusammenfassungen_verworfen()).is_equal(0)
	assert_int(_kern.lesesicht_port().zusammenfassungen_ende()).is_equal(0)


# R-2: Die Prüfsumme des Hauptverlaufs ist mit und ohne Ring gleich.
func test_r2_pruefsumme_mit_und_ohne_ring_gleich() -> void:
	# Arrange / Act: mit Ring
	_sz_bauen()
	_nachholen_bis_live(0)
	var mit_ring: int = _summe()
	assert_int(_kern.logbuch_zusammenfassungen().ende()).is_equal(HAUS_ANZAHL)
	# ohne Ring: der Lauf des Hauptverlaufs füllt nichts
	_sz_bauen()
	_kern._lauf.zusammenfassungen_setzen(null)
	_nachholen_bis_live(0)
	var ohne_ring: int = _summe()

	# Assert
	assert_int(_kern.logbuch_zusammenfassungen().ende()).is_equal(0)
	assert_int(_haus.behandelt).is_equal(HAUS_ANZAHL)
	assert_int(ohne_ring).is_equal(mit_ring)


# --- Aufbau mit echter Wirtschaft (R-1, Gründung) ---

class WaAufbau extends RefCounted:
	var uhr: FakeUhr
	var kern: Kern
	var wirtschaft: SaldoWirtschaft
	var haus: LogbuchHaus


func _wa_bauen() -> WaAufbau:
	var a: WaAufbau = WaAufbau.new()
	var t_w: int = WirtschaftSzenario.T_W
	a.uhr = FakeUhr.new(t_w)
	var klasse_b: Dictionary = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)
	var alle: Dictionary = _phasen()
	var phasen: Dictionary = {FaDouble.ART: FaDouble.PHASE}
	for art: StringName in [Wirtschaft.EREIGNIS_STICHTAG, ART_PLANEN, ART_BEGINN, ART_ENDE, ART_ANKUNFT]:
		phasen[art] = alle[art]
	a.kern = Kern.new(a.uhr, FakeScheibe.new(), FakeSpeicher.new(), Regeldaten.new(1, null, phasen),
			null, KernEinstellungen.new())
	a.kern.rueckstand_max_setzen(klasse_b[&"live_rueckstand_max_s"] as int)
	a.kern.uhr_plausibel_setzen(klasse_b[&"uhr_plausibel_s"] as int)
	a.kern.ereignisse_je_sekunde_setzen(7000)
	_tabellen(a.kern)
	for schluessel: StringName in [&"fracht", Wirtschaft.SCHLUESSEL, &"ereignisse", &"schiffe"]:
		a.kern.ereignisplan_anmelden(schluessel)
	var flotte: SrLesesichtDouble = SrLesesichtDouble.new()
	flotte.flotte_setzen(1, 1, 1)
	flotte.flotte_setzen(KI, 1, 1)
	var besitzer: Array[int] = [1, KI]
	a.wirtschaft = SaldoWirtschaft.new(KernEinstellungen.new(), RegeldatenWa0.regeldaten(), WeltdatenW1.new(),
			flotte, besitzer)
	var fa: FaDouble = FaDouble.new(FaDouble.stuendlich(t_w + 3600, 3), 1, 1, 2, 20)
	var w: Wirtschaft = a.wirtschaft
	fa.empfaenger = func(b: int, h: int, z: int, m: int) -> void: w.fracht_abgeliefert(b, h, z, m)
	a.haus = LogbuchHaus.new(&"ereignisse", [t_w + 100, t_w + 200, t_w + 300] as Array[int])
	var ankunft: TestSystemTermine = TestSystemTermine.new(&"schiffe", ART_ANKUNFT, [t_w + 500] as Array[int])
	var vorgaben: Dictionary = {&"fracht": fa, Wirtschaft.SCHLUESSEL: a.wirtschaft, &"ereignisse": a.haus,
			&"schiffe": ankunft, &"investitionen": KaufHaus.new(&"investitionen")}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		a.kern.modul_registrieren(system)
	assert_bool(a.kern.starten()).is_true()
	assert_int(a.kern.welt_gruenden(_gruendung())).is_greater_equal(0)
	assert_int(a.kern.spielzeit_s()).is_equal(t_w)
	return a


func _gruendung() -> Gruendung:
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = 1
	g.welt_seed = 20261221
	return g


# Fährt die Uhr bis T_W + [param offset_s] und rechnet, bis der Kern keine Arbeit mehr hat.
func _fahren(a: WaAufbau, offset_s: int) -> void:
	a.uhr.vorwaerts(WirtschaftSzenario.T_W + offset_s - a.uhr.jetzt_s())
	a.kern.zeit_pruefen()
	var n: int = 0
	while a.kern.arbeit_offen() and n < BILDER_MAX:
		a.kern.bild()
		n += 1
	assert_int(a.kern.spielzeit_s()).is_equal(WirtschaftSzenario.T_W + offset_s)


func _kommando(art: StringName, besitzer: int, nutzdaten: Dictionary = {}) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = art
	k.besitzer = besitzer
	k.nutzdaten = nutzdaten
	return k


# R-1: Stichtag des Spielers mit Saldo, Ereignis mit Ankündigung, Beginn und Ende, KI-Kauf; Kredit, Spielerkommando,
# Ankunft und Stichtag der KI fehlen.
func test_r1_ring_enthaelt_genau_die_logbuch_arten_und_den_saldo_der_periode() -> void:
	# Arrange
	var a: WaAufbau = _wa_bauen()
	var t_w: int = WirtschaftSzenario.T_W
	_fahren(a, 400)
	var dienst: KommandoDienst = a.kern.kommando_dienst()
	assert_bool(dienst.kommando_senden(_kommando(&"linie_kaufen", 1, {&"haefen": [1, 2]})).angenommen).is_true()
	assert_bool(dienst.kommando_senden(_kommando(&"linie_kaufen", KI, {&"haefen": [5, 7]})).angenommen).is_true()
	assert_bool(dienst.kommando_senden(_kommando(Wirtschaft.KOMMANDO_KREDIT_AUFNEHMEN, KI,
			{Wirtschaft.NUTZ_BETRAG: 1000})).angenommen).is_true()

	# Act
	_fahren(a, STICHTAG_S)

	# Assert: Kredit lief, beide Stichtage liefen, der Saldo des Spielers ist nicht 0
	assert_int(a.wirtschaft.konto(KI).schuld).is_greater(0)
	assert_int(a.wirtschaft.konto(KI).periode.beginn_s).is_equal(t_w + STICHTAG_S)
	assert_int(a.wirtschaft.salden.size()).is_equal(1)
	var saldo: int = a.wirtschaft.salden[0]
	assert_int(saldo).is_not_equal(0)
	var konto_quelle: int = a.wirtschaft.konto(1).quelle
	var log: KommandoLog = a.kern.get(&"_log") as KommandoLog
	var ki_linie: Kommando = null
	for i: int in log.groesse():
		var k: Kommando = log.eintrag(i)
		if k.besitzer == KI and k.art == &"linie_kaufen":
			ki_linie = k
	assert_object(ki_linie).is_not_null()
	var neue: Array = ki_linie.nutzdaten.get(KommandoDienst.NUTZ_NEUE_QUELLEN, []) as Array
	var linie_quelle: int = int(neue[0]) if not neue.is_empty() else 0
	var erwartet: PackedInt64Array = PackedInt64Array()
	erwartet.append_array(PackedInt64Array([t_w + 100, ID_PLANEN, 0, 0, 0, HAUS_WERT5]))
	erwartet.append_array(PackedInt64Array([t_w + 200, ID_BEGINN, 0, 0, 1, HAUS_WERT5]))
	erwartet.append_array(PackedInt64Array([t_w + 300, ID_ENDE, 0, 0, 2, HAUS_WERT5]))
	erwartet.append_array(PackedInt64Array([t_w + 400, Ereignisstrom.KOMMANDO_VERSATZ + NR_LINIE, linie_quelle, KI, 5, 7]))
	erwartet.append_array(PackedInt64Array([t_w + STICHTAG_S, ID_STICHTAG, konto_quelle, 1, saldo, 0]))
	var port: LesesichtPort = a.kern.lesesicht_port()
	assert_array(port.zusammenfassungen_lesen(0, 100)).is_equal(erwartet)
	assert_int(port.zusammenfassungen_ende()).is_equal(5)
	assert_int(port.zusammenfassungen_verworfen()).is_equal(0)


# R-1: Der Hook liest nur: Prüfsumme und Fehlerzähler sind nach dem Aufruf gleich.
func test_r1_hook_logbuch_werte_aendert_keinen_zustand() -> void:
	# Arrange
	var a: WaAufbau = _wa_bauen()
	_fahren(a, STICHTAG_S)
	var stichtag: Ereignis = Ereignis.new()
	stichtag.art = Wirtschaft.EREIGNIS_STICHTAG
	stichtag.zeit = WirtschaftSzenario.T_W + STICHTAG_S
	stichtag.quelle = a.wirtschaft.konto(1).quelle
	var vorher: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(a.kern.abschnitte_schreiben())
	var e_vorher: int = a.kern.fehler_wert()

	# Act
	var werte: PackedInt64Array = a.wirtschaft.logbuch_werte(stichtag)

	# Assert
	assert_array(werte).is_equal(PackedInt64Array([a.wirtschaft.salden[0], 0]))
	assert_int(Pruefsumme.ueber_abschnitte(a.kern.abschnitte_schreiben()).wert).is_equal(vorher.wert)
	assert_int(a.kern.fehler_wert()).is_equal(e_vorher)
	stichtag.zeit -= 1
	assert_int(a.wirtschaft.logbuch_werte(stichtag).size()).is_equal(0)


# R-2: Eine Gründung leert den Ring; Ende und verworfen beginnen bei 0.
func test_r2_gruendung_leert_den_ring() -> void:
	# Arrange
	var a: WaAufbau = _wa_bauen()
	_fahren(a, 400)
	assert_int(a.kern.lesesicht_port().zusammenfassungen_ende()).is_equal(3)

	# Act
	assert_int(a.kern.welt_gruenden(_gruendung())).is_greater_equal(0)

	# Assert (vor dem nächsten Bild: danach liefen die neu geplanten Ereignisse der neuen Welt)
	var port: LesesichtPort = a.kern.lesesicht_port()
	assert_int(port.zusammenfassungen_ende()).is_equal(0)
	assert_int(port.zusammenfassungen_verworfen()).is_equal(0)
	assert_int(port.zusammenfassungen_lesen(0, 100).size()).is_equal(0)
