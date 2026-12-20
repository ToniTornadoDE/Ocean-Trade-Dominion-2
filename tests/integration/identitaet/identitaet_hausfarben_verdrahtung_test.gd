## Prüft die Verdrahtung des `HausfarbenLeser` am echten Spielstart (Reederei-Identität Story 004, AC-1, AC-4;
## ADR-0004 §4, ADR-0005 §1, ADR-0001 Entscheidung 4): [HostSysteme] baut ihn als Konstruktor-Abhängigkeit in
## `identitaet` und in kein anderes System; der Fork erhält ihn über die Kopie. Lesen ändert die Prüfsumme nicht.
extends GdUnitTestSuite

const DATEN: String = "res://assets/data/"
const HAUSFARBEN_JSON: String = '{"hausfarben": {"blau": "#3060C0"}}'


func _aufbau(leser: HausfarbenLeser) -> EchterKernAufbau:
	var a: EchterKernAufbau = EchterKernAufbau.new()
	a.befund = RegeldatenLader.new().laden(
			FileAccess.get_file_as_string(DATEN + "regeldaten/regeldaten.json"),
			FileAccess.get_file_as_string(DATEN + "stellschrauben/vorgaben.json"),
			FileAccess.get_file_as_string(DATEN + "stellschrauben/stellschrauben.json"),
			FileAccess.get_file_as_string(DATEN + "darstellung/weltkarte.json"))
	assert_bool(a.befund.ist_gueltig()).is_true()
	var einstellungen: KernEinstellungen = KernEinstellungen.new()
	einstellungen.einfrieren()
	a.uhr = FakeUhr.new(EchterKernAufbau.UHR_START_S)
	a.speicher = FakeSpeicher.new()
	a.kern = Kern.new(a.uhr, FakeScheibe.new(), a.speicher, a.befund.regeln, leser, einstellungen)
	a.kern.ereignisse_je_sekunde_setzen(EchterKernAufbau.EREIGNISSE_JE_SEKUNDE)
	assert_bool(a.kern.klasse_b_uebernehmen(Fracht30Lauf.klasse_b_lesen())).is_true()
	var e: Host.Ergebnis = Host.Ergebnis.new()
	e.kern = a.kern
	e.befund = a.befund
	a.ergebnis = e
	var senke: Callable = func(art: StringName) -> void: a.startfehler.append(art)
	HostStart.starten(e, HostSysteme.bauen(a.befund, einstellungen, UnicodeFixture.tabellen(), leser),
			a.befund.regeln.welt, senke)
	assert_array(a.startfehler).is_empty()
	assert_bool(a.gruenden()).is_true()
	return a


func _identitaet(systeme: Array[Fachsystem]) -> Identitaet:
	for system: Fachsystem in systeme:
		if system.schluessel() == Identitaet.SCHLUESSEL:
			return system as Identitaet
	fail("Identität fehlt")
	return null


func _summe(kern: Kern) -> String:
	var module: Array[AbschnittSchreiber] = []
	for s: AbschnittSchreiber in kern.abschnitte_schreiben():
		if Kern.SYSTEMORDNUNG.has(s.schluessel):
			module.append(s)
	var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(module)
	assert_bool(e.ok).is_true()
	return e.als_text()


# AC-1, AC-4: Hex über den Spielstart, Prüfsumme vor und nach dem Lesen und dem Schreibversuch gleich.
func test_host_systeme_geben_den_leser_nur_an_identitaet_und_lesen_aendert_die_summe_nicht() -> void:
	var protokoll: Array[Verstoss] = []
	var leser: HausfarbenLeser = HausfarbenLeser.aus_text(HAUSFARBEN_JSON, protokoll)
	var a: EchterKernAufbau = _aufbau(leser)
	var haus: Identitaet = _identitaet(a.kern.module_in_ordnung())
	assert_object(haus.hausfarben_leser()).is_same(leser)
	for system: Fachsystem in a.kern.module_in_ordnung():
		if system != haus:
			assert_bool(system.has_method(&"hausfarben_leser")).is_false()
	var vorher: String = _summe(a.kern)
	var sicht: IdentitaetLesesicht = haus.api().identitaet_lesen()
	assert_str(sicht.hausfarbe_hex).is_equal("#3060C0")
	sicht.hausfarbe_hex = "#000000"
	sicht.name = "Anders"
	assert_str(_summe(a.kern)).is_equal(vorher)


# AC-4: im Fork kommt der Leser nur über die Kopie.
func test_fork_teilt_den_leser_ueber_die_kopie() -> void:
	var protokoll: Array[Verstoss] = []
	var leser: HausfarbenLeser = HausfarbenLeser.aus_text(HAUSFARBEN_JSON, protokoll)
	var a: EchterKernAufbau = _aufbau(leser)
	var fork: KernFork = a.kern.fork(&"prognose", KernFork.KEIN_ERSATZ)
	var kopie: Identitaet = _identitaet(fork.systeme())
	assert_object(kopie.hausfarben_leser()).is_same(leser)
	assert_str(kopie.api().identitaet_lesen().hausfarbe_hex).is_equal("#3060C0")
	assert_int(fork.fehler_wert()).is_equal(0)


# Ohne Leser (Datei fehlt) liest der Spielstart Minze, ohne Fehler.
func test_spielstart_ohne_leser_liest_minze() -> void:
	var a: EchterKernAufbau = _aufbau(null)
	var haus: Identitaet = _identitaet(a.kern.module_in_ordnung())
	assert_str(haus.api().identitaet_lesen().hausfarbe_hex).is_equal(Identitaet.HAUSFARBE_RUECKFALL_HEX)
