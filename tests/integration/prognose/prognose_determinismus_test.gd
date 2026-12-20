## Prognose Story 019: Determinismus mit echtem Kern (GDD prognose.md AC-11, AC-12; Regel 4). Kern, Wirtschaft, Fracht und
## Schiffe sind echt ([EchterKernAufbau], Fixture mit einer Spieler-Linie); die Messung läuft über die echte
## [PrognoseWirtschaftQuelle] im Fork. Zwei getrennte Kerne bekommen dieselbe Vorgeschichte und denselben Lauf.
extends GdUnitTestSuite

const EINSTELLUNGEN: GDScript = preload("res://tests/fixtures/prognose/prognose_einstellungen_fixture.gd")
const SPIELER: int = 1
## Takt-Stufen der Kandidaten 2 und 3; Kandidat 1 setzt die Schiffszahl der Fixture-Linie (1 Schiff) auf 0 und wirkt
## damit über den Betrieb auf `delta`.
const TAKT_STUFEN: Array[int] = [2, 3]
const KANDIDATEN_ANZAHL: int = 3
## Fünf Messpunkte in Sekunden ab Start (vor und nach den Ablieferungen der Fixture-Linie).
const MESSPUNKTE_S: Array[int] = [3600, 40000, 57000, 58000, 60000]
const MESSPUNKTE_ANZAHL: int = 5
const BILDER_MAX: int = 20000
## Reservierte Ereignisart des Ersatz-Seeds (GDD prognose.md, `P0`: `ART_PROGNOSE_SEED` 65535).
const ART_PROGNOSE_SEED: int = 65535

var _uhr_us: int = 0


func before_test() -> void:
	_uhr_us = 0


func _messen_us() -> int:
	_uhr_us += 1000
	return _uhr_us


func _fabrik(fork: KernFork) -> PrognoseWertQuelle:
	return PrognoseWirtschaftQuelle.new(fork)


# Baut einen gegründeten, bestückten Kern, der 10 s gelaufen ist, mit verdrahteter Prognose.
func _aufbauen() -> EchterKernAufbau:
	var a: EchterKernAufbau = EchterKernAufbau.bauen()
	assert_array(a.startfehler).is_empty()
	assert_bool(a.gruenden()).is_true()
	a.bestuecken()
	a.live(10, 1)
	EINSTELLUNGEN.verdrahten(a.kern.prognose as Prognose, MESSPUNKTE_S.duplicate(), _fabrik, _messen_us)
	return a


func _kandidaten() -> Array[Kommando]:
	var k: Array[Kommando] = []
	for i: int in KANDIDATEN_ANZAHL:
		var kommando: Kommando = Kommando.new()
		kommando.besitzer = SPIELER
		if i == 0:
			kommando.art = SchiffeSystem.ART_SCHIFFSZAHL_SETZEN
			kommando.nutzdaten[SchiffeSystem.NUTZ_LINIE] = EchterKernAufbau.LINIE
			kommando.nutzdaten[SchiffeSystem.NUTZ_SOLL] = 0
		else:
			kommando.art = Liniennetz.ART_TAKT_SETZEN
			kommando.nutzdaten[Liniennetz.NUTZ_LINIE] = EchterKernAufbau.LINIE
			kommando.nutzdaten[Liniennetz.NUTZ_STUFE] = TAKT_STUFEN[i - 1]
		k.append(kommando)
	return k


# Öffnet die Oberfläche: Anforderung mit 3 Kandidaten, im nächsten Bild als Lauf angelegt.
func _oeffnen(a: EchterKernAufbau) -> Prognose.Lauf:
	var p: Prognose = a.kern.prognose as Prognose
	p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")
	a.kern.bild()
	assert_bool(p.juengster_lauf() != null).is_true()
	return p.juengster_lauf()


# Bilder, bis der jüngste Lauf alle Messpunkte erreicht hat.
func _bis_horizont(a: EchterKernAufbau) -> void:
	var p: Prognose = a.kern.prognose as Prognose
	var n: int = 0
	while p.juengster_lauf().erreicht < MESSPUNKTE_ANZAHL and n < BILDER_MAX:
		a.kern.bild()
		n += 1
	assert_int(p.juengster_lauf().erreicht).is_equal(MESSPUNKTE_ANZAHL)


# Ergebnis eines Laufs als Vergleichswert: Startsekunde, Seed, delta und stufe_idx je Kandidat, lohnt_ab der Lesesicht.
func _ergebnis(a: EchterKernAufbau) -> Dictionary:
	var p: Prognose = a.kern.prognose as Prognose
	var lauf: Prognose.Lauf = p.juengster_lauf()
	var sicht: PrognoseLesesicht = p.lesesicht() as PrognoseLesesicht
	var lohnt: Array = []
	for k: PrognoseLesesicht.Kandidat in sicht.kandidaten:
		lohnt.append([k.stufe_idx, k.lohnt_ab_da, k.lohnt_ab_idx, String(k.lohnt_ab_schluessel)])
	return {
		&"start_s": lauf.start_s,
		&"seed": lauf.seed,
		&"deltas": lauf.deltas.duplicate(true),
		&"stufen": lauf.stufen.duplicate(true),
		&"lesesicht": lohnt,
	}


# AC-1 (GDD AC-11): Gleicher Stand, gleiche Startsekunde, gleiche Log-Länge: bitgleiche Ergebnisse an allen 5 Messpunkten.
func test_gleicher_stand_ergibt_bitgleiche_messpunkte() -> void:
	var erste: EchterKernAufbau = _aufbauen()
	var zweite: EchterKernAufbau = _aufbauen()
	assert_int(zweite.kern.spielzeit_s()).is_equal(erste.kern.spielzeit_s())
	assert_int(zweite.kern.log_laenge()).is_equal(erste.kern.log_laenge())
	assert_str(zweite.summe()).is_equal(erste.summe())
	_oeffnen(erste)
	_bis_horizont(erste)
	var a: Dictionary = _ergebnis(erste)
	_uhr_us = 0
	_oeffnen(zweite)
	_bis_horizont(zweite)
	var b: Dictionary = _ergebnis(zweite)
	assert_int(b[&"start_s"] as int).is_equal(a[&"start_s"])
	assert_int(b[&"seed"] as int).is_equal(a[&"seed"])
	assert_int(a[&"seed"] as int).is_not_equal(0)
	assert_int((a[&"deltas"] as Array).size()).is_equal(KANDIDATEN_ANZAHL)
	# Die Prüfung ist nicht leer: Der Schiffsverkauf wirkt am letzten Messpunkt auf `delta` und auf `stufe_idx`.
	assert_int((a[&"deltas"][0] as Array)[MESSPUNKTE_ANZAHL - 1] as int).is_not_equal(0)
	assert_int((a[&"stufen"][0] as Array)[MESSPUNKTE_ANZAHL - 1] as int).is_not_equal(0)
	for i: int in KANDIDATEN_ANZAHL:
		assert_int((a[&"deltas"][i] as Array).size()).is_equal(MESSPUNKTE_ANZAHL)
		assert_array(b[&"deltas"][i]).is_equal(a[&"deltas"][i])
		assert_array(b[&"stufen"][i]).is_equal(a[&"stufen"][i])
	# Je Kandidat: stufe_idx, lohnt_ab_da, lohnt_ab_idx, lohnt_ab_schluessel der Lesesicht.
	assert_int((a[&"lesesicht"] as Array).size()).is_equal(KANDIDATEN_ANZAHL)
	assert_array(b[&"lesesicht"]).is_equal(a[&"lesesicht"])


# AC-1: Der Lauf trägt den Seed der zweistufigen GDD-Formel (Regel 4), hier unabhängig von `KernFork.prognose_seed` neu gerechnet:
# erst Welt-Seed mit der oberen und der unteren Hälfte der Startsekunde, dann das Ergebnis mit der Log-Länge.
func test_lauf_traegt_den_seed_der_zweistufigen_formel() -> void:
	var a: EchterKernAufbau = _aufbauen()
	var welt_seed: int = a.kern.welt_seed()
	var start_s: int = a.kern.spielzeit_s()
	var log_laenge: int = a.kern.log_laenge()
	var stufe_1: int = Zufall.zufall_wert(welt_seed, start_s >> 32, ART_PROGNOSE_SEED, start_s & 0xFFFFFFFF)
	var erwartet: int = Zufall.zufall_wert(stufe_1, 0, ART_PROGNOSE_SEED, log_laenge)
	var lauf: Prognose.Lauf = _oeffnen(a)
	assert_int(lauf.start_s).is_equal(start_s)
	assert_int(lauf.seed).is_equal(erwartet)
	assert_int(lauf.seed).is_not_equal(welt_seed)
	# Alle Forks des Laufs ziehen mit diesem Seed, keiner mit dem Welt-Seed (Regel 4).
	assert_int(lauf.fork.seed_wirksam()).is_equal(erwartet)
	for fork: KernFork in lauf.kandidaten_forks:
		assert_int(fork.seed_wirksam()).is_equal(erwartet)


# AC-1 (GDD AC-9): Jede Eingabe der Formel zählt: nur die Log-Länge, nur die Startsekunde und nur deren obere Hälfte ändern den Seed.
func test_seed_haengt_von_log_laenge_und_beiden_haelften_der_startsekunde_ab() -> void:
	var welt: int = 123456789
	var basis: int = KernFork.prognose_seed(welt, 1794096000, 42)
	assert_int(KernFork.prognose_seed(welt, 1794096000, 42)).is_equal(basis)
	assert_int(KernFork.prognose_seed(welt, 1794096000, 43)).is_not_equal(basis)
	assert_int(KernFork.prognose_seed(welt, 1794096001, 42)).is_not_equal(basis)
	assert_int(KernFork.prognose_seed(welt, 5, 42)).is_not_equal(KernFork.prognose_seed(welt, (1 << 32) + 5, 42))


# AC-2 (GDD AC-12): Schließen und 1 s später Wiederöffnen: Startsekunde um 1 höher, anderer Seed.
func test_wiederoeffnen_nach_einer_sekunde_ergibt_neue_startsekunde_und_anderen_seed() -> void:
	var a: EchterKernAufbau = _aufbauen()
	var p: Prognose = a.kern.prognose as Prognose
	var erster: Prognose.Lauf = _oeffnen(a)
	var start_1: int = erster.start_s
	var seed_1: int = erster.seed
	var log_1: int = a.kern.log_laenge()
	erster = null
	p.lauf_verwerfen(&"schliessen")
	assert_array(p.laeufe()).is_empty()
	a.live(1, 1)
	var zweiter: Prognose.Lauf = _oeffnen(a)
	assert_int(zweiter.start_s).is_equal(start_1 + 1)
	assert_int(a.kern.log_laenge()).is_equal(log_1)
	assert_int(zweiter.seed).is_not_equal(seed_1)
	assert_int(zweiter.nummer).is_greater(1)
	assert_int(zweiter.deltas.size()).is_equal(KANDIDATEN_ANZAHL)


# AC-2: Ohne Zeitablauf (gleiche Sekunde, gleiche Log-Länge) ergibt das Wiederöffnen denselben Seed; die Nummer steigt trotzdem.
func test_wiederoeffnen_in_derselben_sekunde_behaelt_den_seed() -> void:
	var a: EchterKernAufbau = _aufbauen()
	var p: Prognose = a.kern.prognose as Prognose
	var seed_1: int = _oeffnen(a).seed
	var nummer_1: int = p.juengster_lauf().nummer
	p.lauf_verwerfen(&"schliessen")
	var zweiter: Prognose.Lauf = _oeffnen(a)
	assert_int(zweiter.seed).is_equal(seed_1)
	assert_int(zweiter.nummer).is_greater(nummer_1)
