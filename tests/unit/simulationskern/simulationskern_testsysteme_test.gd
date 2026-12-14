## Prüft die gemeinsamen Testsysteme (Story 011, ADR-0005 §1, ADR-0008 §3): TestSystemTermine,
## TestSystemKommandos, KiStub und die Fabrik testsysteme_alle(). Die Testsysteme sind konkrete
## Ableitungen von Fachsystem, nie mock().
extends GdUnitTestSuite

const ZEITEN: Array[int] = [30, 10, 20]
const ART_ZUG: StringName = &"test_zug"


## Sammelt die gesendeten Kommandos; nimmt jedes an.
class SammelPort extends KommandoPort:
	var gesendet: Array[Kommando] = []

	func kommando_pruefen(_kommando: Kommando) -> PruefErgebnis:
		var ergebnis: PruefErgebnis = PruefErgebnis.new()
		ergebnis.angenommen = true
		return ergebnis

	func kommando_senden(kommando: Kommando) -> PruefErgebnis:
		gesendet.append(kommando)
		return kommando_pruefen(kommando)


func _ereignis(art: StringName, zeit: int) -> Ereignis:
	var ereignis: Ereignis = Ereignis.new()
	ereignis.art = art
	ereignis.zeit = zeit
	return ereignis


func _kommando(art: StringName) -> Kommando:
	var kommando: Kommando = Kommando.new()
	kommando.art = art
	return kommando


# --- AC 1: TestSystemTermine ---

func test_termine_plant_ereignisse_bei_vorgegebenen_zeiten() -> void:
	var system: TestSystemTermine = TestSystemTermine.new(&"ereignisse", ART_ZUG, ZEITEN)

	var geplant: Array[Ereignis] = system.geplante_ereignisse()

	assert_int(geplant.size()).is_equal(3)
	for i: int in 3:
		assert_int(geplant[i].zeit).is_equal(ZEITEN[i])
		assert_str(String(geplant[i].art)).is_equal(String(ART_ZUG))
		assert_int(geplant[i].nummer).is_equal(i)
	assert_array(system.ereignisarten()).is_equal([ART_ZUG])


func test_termine_behandeln_zaehlt_und_merkt_ereignisse() -> void:
	var system: TestSystemTermine = TestSystemTermine.new(&"ereignisse", ART_ZUG, ZEITEN)

	system.ereignis_behandeln(_ereignis(ART_ZUG, 10))
	system.ereignis_behandeln(_ereignis(ART_ZUG, 20))

	assert_int(system.behandelt.size()).is_equal(2)
	assert_int(system.behandelt[1].zeit).is_equal(20)


func test_termine_abschnitt_schluessel_version_und_rundlauf_ueber_wertbaum() -> void:
	var system: TestSystemTermine = TestSystemTermine.new(&"ereignisse", ART_ZUG, ZEITEN, 4)
	system.ereignis_behandeln(_ereignis(ART_ZUG, 10))
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	schreiber.schluessel = system.schluessel()
	schreiber.version = system.version()
	system.abschnitt_schreiben(schreiber)
	var kodiert: WertbaumKodierer.Ergebnis = schreiber.kodieren()

	var leer: TestSystemTermine = TestSystemTermine.new(&"ereignisse", ART_ZUG, [], 4)
	var gelesen: bool = leer.abschnitt_lesen(AbschnittLeser.new(schreiber.werte()), 4)

	assert_bool(kodiert.ok).is_true()
	assert_str(String(schreiber.schluessel)).is_equal("ereignisse")
	assert_int(schreiber.version).is_equal(4)
	assert_bool(gelesen).is_true()
	assert_int(leer.geplante_ereignisse().size()).is_equal(3)
	assert_int(leer.behandelt_anzahl).is_equal(1)


func test_termine_lesen_scheitert_bei_fremder_version_und_kaputtem_abschnitt() -> void:
	var system: TestSystemTermine = TestSystemTermine.new(&"ereignisse", ART_ZUG, ZEITEN, 2)
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	system.abschnitt_schreiben(schreiber)

	var zu_neu: bool = system.abschnitt_lesen(AbschnittLeser.new(schreiber.werte()), 3)
	var kaputt: bool = system.abschnitt_lesen(AbschnittLeser.new([&"x"]), 2)

	assert_bool(zu_neu).is_false()
	assert_bool(kaputt).is_false()


func test_termine_kopie_ist_tief_und_unabhaengig() -> void:
	var system: TestSystemTermine = TestSystemTermine.new(&"ereignisse", ART_ZUG, ZEITEN)
	var kopie: TestSystemTermine = system.kopieren() as TestSystemTermine

	kopie.ereignis_behandeln(_ereignis(ART_ZUG, 10))

	assert_object(kopie).is_not_null()
	assert_int(system.behandelt_anzahl).is_equal(0)
	assert_int(kopie.behandelt_anzahl).is_equal(1)
	assert_int(kopie.geplante_ereignisse().size()).is_equal(3)


# --- AC 2: TestSystemKommandos ---

func test_kommandos_lehnt_a_mit_grund_ab() -> void:
	var system: TestSystemKommandos = TestSystemKommandos.new(&"investitionen")

	var ergebnis: PruefErgebnis = system.kommando_pruefen(_kommando(TestSystemKommandos.ART_A))

	assert_bool(ergebnis.angenommen).is_false()
	assert_str(String(ergebnis.grund)).is_equal(String(TestSystemKommandos.GRUND_ABGELEHNT))


func test_kommandos_nimmt_b_an_und_liefert_wirkung() -> void:
	var system: TestSystemKommandos = TestSystemKommandos.new(&"investitionen", 250)
	var kommando: Kommando = _kommando(TestSystemKommandos.ART_B)

	var ergebnis: PruefErgebnis = system.kommando_pruefen(kommando)
	var wirkung: Wirkung = system.kommando_anwenden(kommando)

	assert_bool(ergebnis.angenommen).is_true()
	assert_int(wirkung.betrag).is_equal(250)
	assert_int(system.angewendet_anzahl).is_equal(1)


func test_kommandos_anwenden_von_a_ist_wirkungslos_und_unbekannte_art_wird_abgelehnt() -> void:
	var system: TestSystemKommandos = TestSystemKommandos.new(&"investitionen")

	var wirkung: Wirkung = system.kommando_anwenden(_kommando(TestSystemKommandos.ART_A))
	var fremd: PruefErgebnis = system.kommando_pruefen(_kommando(&"unbekannt"))

	assert_int(wirkung.betrag).is_equal(0)
	assert_int(system.angewendet_anzahl).is_equal(0)
	assert_bool(fremd.angenommen).is_false()
	assert_str(String(fremd.grund)).is_equal(String(TestSystemKommandos.GRUND_UNBEKANNT))


func test_kommandos_besitzt_beide_kommandoarten_und_schreibt_zaehler_in_den_abschnitt() -> void:
	var system: TestSystemKommandos = TestSystemKommandos.new(&"investitionen")
	system.kommando_anwenden(_kommando(TestSystemKommandos.ART_B))
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()

	system.abschnitt_schreiben(schreiber)
	var kopie: TestSystemKommandos = system.kopieren() as TestSystemKommandos
	var neu: TestSystemKommandos = TestSystemKommandos.new(&"investitionen")
	var gelesen: bool = neu.abschnitt_lesen(AbschnittLeser.new(schreiber.werte()), system.version())

	assert_array(system.kommandoarten()).is_equal(
		[TestSystemKommandos.ART_A, TestSystemKommandos.ART_B])
	assert_bool(gelesen).is_true()
	assert_int(neu.angewendet_anzahl).is_equal(1)
	assert_int(kopie.angewendet_anzahl).is_equal(1)


# --- AC 3: KiStub ---

func test_ki_stub_sendet_hoechstens_ein_kommando_je_zug_mit_eingriff_null() -> void:
	var port: SammelPort = SammelPort.new()
	var ki: KiStub = KiStub.new(port)

	ki.ereignis_behandeln(_ereignis(KiStub.ART_ZUG, 100))
	ki.ereignis_behandeln(_ereignis(KiStub.ART_ZUG, 200))

	assert_int(port.gesendet.size()).is_equal(2)
	for kommando: Kommando in port.gesendet:
		assert_int(kommando.eingriff_id).is_equal(0)
		assert_str(String(kommando.art)).is_equal(String(KiStub.ART_STANDARD))
	assert_int(port.gesendet[1].zeitstempel).is_equal(200)
	assert_int(port.gesendet[0].besitzer).is_equal(KiStub.BESITZER)


func test_ki_stub_ignoriert_fremde_ereignisarten() -> void:
	var port: SammelPort = SammelPort.new()
	var ki: KiStub = KiStub.new(port)

	ki.ereignis_behandeln(_ereignis(&"anderes", 5))

	assert_array(port.gesendet).is_empty()


func test_ki_stub_reagiert_auf_eingriff_nur_wenn_eingestellt() -> void:
	var gleichgueltig_port: SammelPort = SammelPort.new()
	var gleichgueltig: KiStub = KiStub.new(gleichgueltig_port)
	var reagierend_port: SammelPort = SammelPort.new()
	var reagierend: KiStub = KiStub.new(reagierend_port)
	reagierend.reagiert_auf_eingriff = true

	gleichgueltig.eingriff_melden(7)
	reagierend.eingriff_melden(7)
	gleichgueltig.ereignis_behandeln(_ereignis(KiStub.ART_ZUG, 100))
	reagierend.ereignis_behandeln(_ereignis(KiStub.ART_ZUG, 100))
	reagierend.ereignis_behandeln(_ereignis(KiStub.ART_ZUG, 200))

	assert_str(String(gleichgueltig_port.gesendet[0].art)).is_equal(String(KiStub.ART_STANDARD))
	assert_str(String(reagierend_port.gesendet[0].art)).is_equal(String(KiStub.ART_REAKTION))
	assert_int(reagierend_port.gesendet[0].eingriff_id).is_equal(0)
	# Die Reaktion gilt für genau einen Zug.
	assert_str(String(reagierend_port.gesendet[1].art)).is_equal(String(KiStub.ART_STANDARD))


func test_ki_stub_belegt_stelle_ki_und_kopie_teilt_den_port() -> void:
	var port: SammelPort = SammelPort.new()
	var ki: KiStub = KiStub.new(port)
	ki.reagiert_auf_eingriff = true
	ki.eingriff_melden(1)

	var kopie: KiStub = ki.kopieren() as KiStub
	kopie.ereignis_behandeln(_ereignis(KiStub.ART_ZUG, 9))

	assert_str(String(ki.schluessel())).is_equal("ki")
	assert_array(ki.ereignisarten()).is_equal([KiStub.ART_ZUG])
	assert_str(String(port.gesendet[0].art)).is_equal(String(KiStub.ART_REAKTION))


# --- AC 4: Anmeldung über Kern.modul_registrieren, Leerstubs ---

func test_fabrik_liefert_neun_stellen_in_systemordnung_mit_leerstubs() -> void:
	var systeme: Array[Fachsystem] = TestsystemeFabrik.testsysteme_alle()

	assert_int(systeme.size()).is_equal(9)
	for i: int in 9:
		assert_str(String(systeme[i].schluessel())).is_equal(String(Kern.SYSTEMORDNUNG[i]))
		assert_int(systeme[i].fehlerzaehler()).is_equal(0)


func test_fabrik_ersetzt_stellen_durch_vorgegebene_systeme() -> void:
	var termine: TestSystemTermine = TestSystemTermine.new(&"ereignisse", ART_ZUG, ZEITEN)
	var kommandos: TestSystemKommandos = TestSystemKommandos.new(&"investitionen")
	var ki: KiStub = KiStub.new(SammelPort.new())

	var systeme: Array[Fachsystem] = TestsystemeFabrik.testsysteme_alle(
		{&"ereignisse": termine, &"investitionen": kommandos, &"ki": ki})

	assert_object(systeme[8]).is_same(termine)
	assert_object(systeme[6]).is_same(kommandos)
	assert_object(systeme[7]).is_same(ki)
	assert_bool(systeme[0] is TestSystemBasis).is_true()


func test_alle_testsysteme_starten_im_kern_in_systemordnung() -> void:
	var termine: TestSystemTermine = TestSystemTermine.new(&"ereignisse", ART_ZUG, ZEITEN)
	var systeme: Array[Fachsystem] = TestsystemeFabrik.testsysteme_alle(
		{&"ereignisse": termine, &"investitionen": TestSystemKommandos.new(&"investitionen"),
		&"ki": KiStub.new(SammelPort.new())})
	var kern: Kern = Kern.new(FakeUhr.new(), FakeScheibe.new(), FakeSpeicher.new(), Regeldaten.new(), null, KernEinstellungen.new())
	# Umgekehrte Reihenfolge: die Ordnung entscheidet, nicht die Anmeldung.
	for i: int in range(systeme.size() - 1, -1, -1):
		kern.modul_registrieren(systeme[i])

	var gestartet: bool = kern.starten()
	var abschnitte: Array[AbschnittSchreiber] = kern.abschnitte_schreiben()

	assert_bool(gestartet).is_true()
	assert_str(kern.startfehler()).is_empty()
	# Vorn steht der Abschnitt `kern` (Story spielstand/044).
	assert_int(abschnitte.size()).is_equal(10)
	for i: int in 9:
		assert_str(String(abschnitte[i + 1].schluessel)).is_equal(String(Kern.SYSTEMORDNUNG[i]))
		assert_bool(abschnitte[i + 1].kodieren().ok).is_true()


func test_fabrik_systeme_lassen_sich_ohne_ueberschreibung_im_kern_anmelden() -> void:
	var kern: Kern = Kern.new(FakeUhr.new(), FakeScheibe.new(), FakeSpeicher.new(), Regeldaten.new(), null, KernEinstellungen.new())
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle():
		kern.modul_registrieren(system)

	assert_bool(kern.starten()).is_true()


# --- Fehlerzähler (ADR-0008 §4) ---

func test_fehlerzaehler_ist_einstellbar_bei_jedem_testsystem() -> void:
	var termine: TestSystemTermine = TestSystemTermine.new(&"ereignisse", ART_ZUG, ZEITEN)
	var kommandos: TestSystemKommandos = TestSystemKommandos.new(&"investitionen")
	var ki: KiStub = KiStub.new(SammelPort.new())
	var stub: Fachsystem = TestsystemeFabrik.testsysteme_alle()[0]

	termine.fehler_setzen(2)
	kommandos.fehler_setzen(1)
	ki.fehler_setzen(3)
	(stub as TestSystemBasis).fehler_setzen(4)

	assert_int(termine.fehlerzaehler()).is_equal(2)
	assert_int(kommandos.fehlerzaehler()).is_equal(1)
	assert_int(ki.fehlerzaehler()).is_equal(3)
	assert_int(stub.fehlerzaehler()).is_equal(4)
