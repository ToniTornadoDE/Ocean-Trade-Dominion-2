## Prognose Story 019: Keine Wirkung nach außen mit echtem Kern (GDD prognose.md AC-39, Regel 15; ADR-0006 §2). Kern und
## Fachsysteme sind echt ([EchterKernAufbau]); Uhr, Scheibe und Speicher sind Fakes. Ein Lauf mit 3 Kandidaten und 2
## Abschlüssen rechnet bis zum Horizont, in einem Fork steigt der Fehlerzähler. Danach sind Log, Journal, Ereignisstrom,
## Eingriffs-Zähler, Fehlerzähler E und Prüfsumme P des Hauptverlaufs gleich wie davor.
extends GdUnitTestSuite

const EINSTELLUNGEN: GDScript = preload("res://tests/fixtures/prognose/prognose_einstellungen_fixture.gd")
const SPIELER: int = 1
const STUFEN: Array[int] = [0, 2, 3]
const MESSPUNKTE_S: Array[int] = [60, 120, 180, 240, 300]
const ZEITRAFFER_US: int = 1000
const RUNDEN_MAX: int = 1000
const PUFFER_MAX: int = 65536
const EREIGNISSE_PRO_TAG: int = 1000

var _uhr_us: int = 0


func before_test() -> void:
	_uhr_us = 0


func after_test() -> void:
	pass


# Zählende Uhr der Prognose: Jeder Aufruf kostet 3 000 µs, sodass ein Bild nur wenige Schritte rechnet.
func _messen_us() -> int:
	_uhr_us += 3000
	return _uhr_us


# Baut einen gegründeten, bestückten Kern mit Ereignisstrom und verdrahteter Prognose.
func _aufbauen() -> EchterKernAufbau:
	var a: EchterKernAufbau = EchterKernAufbau.bauen()
	assert_array(a.startfehler).is_empty()
	# Der Aufbau liefert keinen Ereignisstrom (kein `puffer_max`): Der Test übernimmt Klasse B noch einmal mit Puffer, vor der
	# Gründung (der Strom ist Teil dessen, was die Prognose nicht berühren darf).
	var klasse_b: Dictionary = Fracht30Lauf.klasse_b_lesen()
	klasse_b["puffer_max"] = str(PUFFER_MAX)
	klasse_b["ereignisse_pro_tag"] = str(EREIGNISSE_PRO_TAG)
	var ok: bool = a.kern.klasse_b_uebernehmen(klasse_b)
	assert_str(a.kern.startfehler()).is_empty()
	assert_bool(ok).is_true()
	assert_bool(a.gruenden()).is_true()
	a.bestuecken()
	EINSTELLUNGEN.verdrahten(a.kern.prognose as Prognose, MESSPUNKTE_S.duplicate(), Callable(), _messen_us)
	(a.kern.prognose as Prognose).nachweis_verdrahten(func(_k: Kommando) -> bool: return true)
	assert_bool(a.kern.ereignisstrom().abonnieren(ZEITRAFFER_US)).is_true()
	return a


func _kandidaten() -> Array[Kommando]:
	var k: Array[Kommando] = []
	for stufe: int in STUFEN:
		var kommando: Kommando = Kommando.new()
		kommando.art = Liniennetz.ART_TAKT_SETZEN
		kommando.besitzer = SPIELER
		kommando.nutzdaten[Liniennetz.NUTZ_LINIE] = EchterKernAufbau.LINIE
		kommando.nutzdaten[Liniennetz.NUTZ_STUFE] = stufe
		k.append(kommando)
	return k


# Bilder, bis der jüngste Lauf mindestens einen Messpunkt hat; fordert den Lauf an, wenn weder einer da ist noch einer wartet.
func _bis_messpunkt(a: EchterKernAufbau) -> Prognose.Lauf:
	var p: Prognose = a.kern.prognose as Prognose
	if p.juengster_lauf() == null and not p.anforderungen_offen():
		p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")
	var lauf: Prognose.Lauf = p.juengster_lauf()
	var n: int = 0
	while (lauf == null or lauf.erreicht < 1) and n < 5000:
		a.kern.bild()
		lauf = p.juengster_lauf()
		n += 1
	assert_bool(lauf != null and lauf.erreicht >= 1).is_true()
	return lauf


func _bestaetigen(a: EchterKernAufbau, index: int) -> PruefErgebnis:
	var befehl: Kommando = _kandidaten()[index]
	befehl.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	return a.kern.zwischenstand_ablauf().senden(befehl, a.kern.spielzeit_s())


# Der beobachtbare Zustand des Hauptverlaufs: Inhalt des Logs, Journal, Ereignisstrom, ID-Zähler, E, P und Spielzeit.
func _hauptverlauf(a: EchterKernAufbau) -> Dictionary:
	var strom: Ereignisstrom = a.kern.ereignisstrom() as Ereignisstrom
	var besitz: Besitz = a.kern.besitz()
	var zaehler: Array[int] = [besitz.naechster_eingriff()]
	for bereich: int in [Kennungen.BEREICH_SPIELER, Kennungen.BEREICH_ANDERE]:
		zaehler.append(besitz.naechste_laufnummer(SPIELER, bereich))
	return {
		&"log_laenge": a.kern.log_laenge(),
		&"log_inhalt": str(a.kern._log.als_wertbaum()),
		&"journal": a.speicher.journal_anzahl(),
		&"journal_log_indizes": a.speicher.journal_log_indizes(),
		&"journal_generationen": a.speicher.journal_generationen(),
		&"journal_schreibaufrufe": a.speicher.aufrufe(FakeSpeicher.Aufruf.JOURNAL),
		&"strom": strom.eintraege(),
		&"strom_verworfene": strom.verworfene(),
		&"strom_fehlende": strom.fehlende(),
		&"id_zaehler": zaehler,
		&"fehler": a.kern.fehler_wert(),
		&"summe": a.summe(),
		&"zeit_s": a.kern.spielzeit_s(),
	}


func _gleich(ist: Dictionary, soll: Dictionary, wo: String) -> void:
	for schluessel: StringName in soll:
		assert_that(ist[schluessel]).override_failure_message("%s: %s" % [wo, schluessel]).is_equal(soll[schluessel])


# AC-3 (GDD AC-39): 3 Kandidaten, 2 Abschlüsse, im Fork steigt E; der Hauptverlauf bleibt unverändert, auch gegen einen
# Kern, der die Prognose nie aufrief.
func test_zwei_abschluesse_mit_fork_fehler_aendern_den_hauptverlauf_nicht() -> void:
	var a: EchterKernAufbau = _aufbauen()
	var p: Prognose = a.kern.prognose as Prognose
	# Erster Lauf mit 3 Kandidaten; Kandidat 2 wird bestätigt (Abschluss 1). Die Forks merkt der Test für den Fehler.
	var forks: Array[KernFork] = []
	var lauf: Prognose.Lauf = _bis_messpunkt(a)
	assert_int(lauf.kandidaten.size()).is_equal(3)
	forks.append(lauf.fork)
	forks.append(lauf.kandidaten_forks[1])
	var erster: PruefErgebnis = _bestaetigen(a, 1)
	assert_bool(erster.angenommen).is_true()
	# Der Rest (2 Kandidaten) läuft neu; ein Bild legt die Forks an, Abschluss 1 rechnet noch. Kandidat 3 wird bestätigt.
	a.kern.bild()
	lauf = p.juengster_lauf()
	assert_bool(lauf != null).is_true()
	assert_int(lauf.kandidaten.size()).is_equal(2)
	forks.append(lauf.fork)
	forks.append(lauf.kandidaten_forks[1])
	var zweiter: PruefErgebnis = _bestaetigen(a, 2)
	assert_bool(zweiter.angenommen).is_true()
	lauf = null
	assert_array(p.abschluss_ids()).contains_exactly_in_any_order([erster.eingriff_id, zweiter.eingriff_id])
	# Vorher: Der Snapshot entsteht, bevor ein Fork einen Fehler zählt.
	var vorher: Dictionary = _hauptverlauf(a)
	# Der Vergleichskern bekommt dieselben Kommandos zur selben Spielzeit und ruft die Prognose nie auf.
	var b: EchterKernAufbau = _aufbauen()
	assert_bool(_bestaetigen(b, 1).angenommen).is_true()
	assert_bool(_bestaetigen(b, 2).angenommen).is_true()
	assert_int(b.kern.spielzeit_s()).is_equal(a.kern.spielzeit_s())
	assert_array((b.kern.prognose as Prognose).laeufe()).is_empty()
	assert_int((b.kern.prognose as Prognose).forks_angelegt()).is_equal(0)
	var ohne_prognose: Dictionary = _hauptverlauf(b)
	assert_int(ohne_prognose[&"journal"] as int).is_greater(0)
	assert_int(ohne_prognose[&"log_laenge"] as int).is_greater(0)
	_gleich(vorher, ohne_prognose, "Lauf angelegt gegen ohne Prognose")
	# Der Fehler im Fork: E steigt in zwei Forks der Abschlüsse; der Hauptverlauf zählt ihn nicht.
	for i: int in [0, 3]:
		forks[i].fehler_port().melden(&"fehlaufruf", i + 1)
		assert_int(forks[i].fehler_wert()).is_greater(0)
	_gleich(_hauptverlauf(a), vorher, "nach dem Fork-Fehler")
	# Beide Abschlüsse und der sichtbare Lauf rechnen bis zum Horizont.
	var n: int = 0
	while p.rechner().hat_arbeit() and n < RUNDEN_MAX:
		p.rechner().rechnen(1_000_000_000)
		n += 1
	assert_bool(p.rechner().hat_arbeit()).is_false()
	assert_array(p.abschluss_ids()).is_empty()
	assert_int(p.ablage().eintrag(erster.eingriff_id).erreicht).is_equal(MESSPUNKTE_S.size())
	assert_int(p.ablage().eintrag(zweiter.eingriff_id).erreicht).is_equal(MESSPUNKTE_S.size())
	assert_int(forks[0].fehler_wert()).is_greater(0)
	assert_int(forks[3].fehler_wert()).is_greater(0)
	_gleich(_hauptverlauf(a), vorher, "nach dem Horizont")
	_gleich(_hauptverlauf(a), ohne_prognose, "gegen den Kern ohne Prognose")
	# Auch nach dem Verwerfen des Laufs und dem Freigeben der Forks.
	p.lauf_verwerfen(&"schliessen")
	forks.clear()
	_gleich(_hauptverlauf(a), ohne_prognose, "nach dem Verwerfen")


# Kontrolle: Der Vergleich erkennt eine Änderung, wenn der Hauptverlauf wirklich eine bekommt (E, P).
func test_vergleich_erkennt_eine_aenderung_des_hauptverlaufs() -> void:
	var a: EchterKernAufbau = _aufbauen()
	var vorher: Dictionary = _hauptverlauf(a)
	a.kern.fehler_melden(&"fehlaufruf", 1)
	var nachher: Dictionary = _hauptverlauf(a)
	assert_int(nachher[&"fehler"] as int).is_greater(vorher[&"fehler"] as int)
	assert_str(nachher[&"summe"] as String).is_not_equal(vorher[&"summe"] as String)
	# Ein bestätigter Eingriff ändert Log, Journal und Eingriffs-Zähler.
	var c: EchterKernAufbau = _aufbauen()
	var davor: Dictionary = _hauptverlauf(c)
	assert_bool(_bestaetigen(c, 1).angenommen).is_true()
	var danach: Dictionary = _hauptverlauf(c)
	assert_int(danach[&"log_laenge"] as int).is_greater(davor[&"log_laenge"] as int)
	assert_str(danach[&"log_inhalt"] as String).is_not_equal(davor[&"log_inhalt"] as String)
	assert_int(danach[&"journal"] as int).is_greater(davor[&"journal"] as int)
	assert_array(danach[&"id_zaehler"]).is_not_equal(davor[&"id_zaehler"])


# Der sichtbare Lauf bis zum Horizont ändert den Hauptverlauf nicht (Vergleich mit dem Kern ohne Lauf).
func test_sichtbarer_lauf_bis_zum_horizont_aendert_den_hauptverlauf_nicht() -> void:
	var a: EchterKernAufbau = _aufbauen()
	var b: EchterKernAufbau = _aufbauen()
	var ohne_lauf: Dictionary = _hauptverlauf(b)
	var lauf: Prognose.Lauf = _bis_messpunkt(a)
	var n: int = 0
	while lauf.erreicht < MESSPUNKTE_S.size() and n < RUNDEN_MAX:
		(a.kern.prognose as Prognose).rechner().rechnen(1_000_000_000)
		n += 1
	assert_int(lauf.erreicht).is_equal(MESSPUNKTE_S.size())
	_gleich(_hauptverlauf(a), ohne_lauf, "sichtbarer Lauf gegen ohne Prognose")
