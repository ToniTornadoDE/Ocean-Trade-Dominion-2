## Fabrik des Standardszenarios SZ (Story 012; GDD simulationskern, Einleitung der Acceptance
## Criteria; ADR-0008 §2 und §3). SZ ist: fester Welt-Seed, Regeldaten R1, festes Kommando-Log,
## Fake-Uhr-Zeitleiste, Fake-Scheibe, Fake-Speicher, Testsysteme und KI-Stub.
##
## Alle Werte stehen in [code]tests/fixtures/simulationskern/[/code] als JSON-Text; Zahlen sind
## Strings und laufen durch [method Ganzzahl.lesen] (ADR-0004 §2). Jeder Aufruf baut alles neu;
## es gibt keinen geteilten Zustand zwischen zwei Aufbauten.
##
## OFFEN: Die Regeldaten R1 sind ein von Hand geschriebener Satz derselben Form wie das Ergebnis
## des Laders (Epic weltdaten); [method regeldaten_lesen] ersetzt ihn, sobald der Lader echte
## Regeldaten liefert. Der Kern hat noch keine Kommando-Schnittstelle nach außen: der KI-Stub
## sendet an einen sammelnden Port ([member SzAufbau.ki_port]).
class_name SzFabrik
extends RefCounted

## Ordner der Fixtures.
const FIXTURE_ORDNER: String = "res://tests/fixtures/simulationskern/"
## Regeldaten R1 (Standard).
const REGELDATEN_R1: String = "regeldaten_r1.json"
## Regeldaten R2: R1 mit geänderter Phase.
const REGELDATEN_R2: String = "regeldaten_r2.json"
## Klasse-B-Datei mit geänderten Werten.
const VORGABEN_GEAENDERT: String = "vorgaben_geaendert.json"
## Klasse-B-Datei der Kern-Tests (Standardwerte).
const KERN_REGELN: String = "kern_regeln.json"
const _SEED: String = "sz_seed.json"
const _LOG: String = "sz_kommando_log.json"
const _ZEITLEISTE: String = "sz_zeitleiste.json"


## Nimmt die Kommandos des KI-Stubs an und sammelt sie.
class SammelPort extends KommandoPort:
	## Gesendete Kommandos in Reihenfolge.
	var gesendet: Array[Kommando] = []

	func kommando_pruefen(_kommando: Kommando) -> PruefErgebnis:
		var ergebnis: PruefErgebnis = PruefErgebnis.new()
		ergebnis.angenommen = true
		return ergebnis

	func kommando_senden(kommando: Kommando) -> PruefErgebnis:
		gesendet.append(kommando)
		return kommando_pruefen(kommando)


## Ein gebautes Szenario SZ. Der Kern ist noch nicht gestartet ([method Kern.starten]).
class SzAufbau extends RefCounted:
	var kern: Kern
	var uhr: FakeUhr
	var scheibe: FakeScheibe
	var speicher: FakeSpeicher
	var regeln: Regeldaten
	var ki: KiStub
	var ki_port: SammelPort
	## System `ereignisse` mit den Terminen der Zeitleiste.
	var termine: TestSystemTermine
	## Welt-Seed aus der Fixture (0 bis 2^32 - 1).
	var welt_seed: int = 0
	## Ereignisart (StringName) -> Phase (int) aus den Regeldaten.
	var phasen: Dictionary = {}
	## Festes Kommando-Log, in Dateireihenfolge; frische Objekte je Aufbau.
	var kommandos: Array[Kommando] = []
	## Sprünge der Fake-Uhr in Sekunden, in Dateireihenfolge.
	var uhr_schritte_s: Array[int] = []

	## Wendet die ersten [param anzahl] Uhrschritte auf die Fake-Uhr an (zusätzlich zum Stand).
	func uhr_schritt_anwenden(anzahl: int) -> void:
		for i: int in mini(anzahl, uhr_schritte_s.size()):
			uhr.vorwaerts(uhr_schritte_s[i])


## Baut SZ. [param regeldaten_datei] wählt R1 (Standard) oder R2, [param klasse_b_datei] die
## Klasse-B-Werte, die das Testgerüst über die vorläufigen Setter an den Kern gibt (ADR-0001,
## Nachtrag Klasse-B-Werte): [code]live_rueckstand_max_s[/code] und [code]uhr_plausibel_s[/code],
## soweit die Datei sie enthält.
static func sz_bauen(regeldaten_datei: String = REGELDATEN_R1, klasse_b_datei: String = KERN_REGELN) -> SzAufbau:
	var aufbau: SzAufbau = SzAufbau.new()
	var zeit: Dictionary = _json(_ZEITLEISTE)
	aufbau.welt_seed = _zahl(_json(_SEED).get("welt_seed"))
	_regeldaten_in(aufbau, _json(regeldaten_datei))
	aufbau.uhr = FakeUhr.new(_zahl(zeit.get("uhr_start_s")))
	for roh: Variant in zeit.get("uhr_schritte_s", []) as Array:
		aufbau.uhr_schritte_s.append(_zahl(roh))
	aufbau.scheibe = FakeScheibe.new()
	aufbau.speicher = FakeSpeicher.new()
	aufbau.ki_port = SammelPort.new()
	aufbau.ki = KiStub.new(aufbau.ki_port)
	var termine: Dictionary = zeit.get("ereignisse", {}) as Dictionary
	var zeiten: Array[int] = []
	for roh: Variant in termine.get("zeiten_s", []) as Array:
		zeiten.append(_zahl(roh))
	aufbau.termine = TestSystemTermine.new(StringName(termine.get("schluessel", "ereignisse")),
			StringName(termine.get("art", "test_zug")), zeiten)
	aufbau.kommandos = kommandos_lesen()
	aufbau.kern = Kern.new(aufbau.uhr, aufbau.scheibe, aufbau.speicher, aufbau.regeln, null,
			KernEinstellungen.new())
	var klasse_b: Dictionary = klasse_b_lesen(klasse_b_datei)
	if klasse_b.has(&"live_rueckstand_max_s"):
		aufbau.kern.rueckstand_max_setzen(klasse_b[&"live_rueckstand_max_s"] as int)
	if klasse_b.has(&"uhr_plausibel_s"):
		aufbau.kern.uhr_plausibel_setzen(klasse_b[&"uhr_plausibel_s"] as int)
	var vorgaben: Dictionary = {aufbau.termine.schluessel(): aufbau.termine, aufbau.ki.schluessel(): aufbau.ki}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		aufbau.kern.modul_registrieren(system)
	return aufbau


## Liest das feste Kommando-Log als frische [Kommando]-Objekte.
static func kommandos_lesen() -> Array[Kommando]:
	var ergebnis: Array[Kommando] = []
	for roh: Variant in _json(_LOG).get("kommandos", []) as Array:
		var eintrag: Dictionary = roh as Dictionary
		var kommando: Kommando = Kommando.new()
		kommando.zeitstempel = _zahl(eintrag.get("zeitstempel_s"))
		kommando.besitzer = _zahl(eintrag.get("besitzer"))
		kommando.art = StringName(eintrag.get("art", ""))
		kommando.eingriff_id = _zahl(eintrag.get("eingriff_id"))
		kommando.nutzdaten = (eintrag.get("nutzdaten", {}) as Dictionary).duplicate(true)
		ergebnis.append(kommando)
	return ergebnis


## Liest den Block `klasse_b` einer Klasse-B-Datei: Name (StringName) -> Ganzzahl.
static func klasse_b_lesen(datei: String) -> Dictionary:
	var ergebnis: Dictionary = {}
	var block: Dictionary = _json(datei).get("klasse_b", {}) as Dictionary
	for name: String in block.keys():
		ergebnis[StringName(name)] = _zahl(block[name])
	return ergebnis


static func _regeldaten_in(aufbau: SzAufbau, daten: Dictionary) -> void:
	var phasen: Dictionary = daten.get("ereignisphasen", {}) as Dictionary
	for name: String in phasen.keys():
		if name != "quelle":
			aufbau.phasen[StringName(name)] = _zahl(phasen[name])
	aufbau.regeln = Regeldaten.new(_zahl(daten.get("regeldaten_version")),
			WeltLeser.aus_abschnitt(daten.get("welt", {}) as Dictionary), aufbau.phasen)


static func _json(datei: String) -> Dictionary:
	var text: String = FileAccess.get_file_as_string(FIXTURE_ORDNER + datei)
	assert(not text.is_empty(), "Fixture fehlt: " + datei)
	var geparst: Variant = JSON.parse_string(text)
	assert(typeof(geparst) == TYPE_DICTIONARY, "Fixture kein Objekt: " + datei)
	return geparst as Dictionary


static func _zahl(roh: Variant) -> int:
	var ergebnis: GanzzahlErgebnis = Ganzzahl.lesen(roh)
	assert(ergebnis.ok, "Zahl kein String nach Grammatik: " + str(roh))
	return ergebnis.wert
