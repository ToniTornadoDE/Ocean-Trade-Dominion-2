## Headless-Regressionshinweis zur Messung Nachholen und Scheibenzeit (Story simulationskern/044, AC-51 und AC-52;
## ADR-0008 §7 und §8). Die Abnahme gehört dem Referenzgerät (iPhone 18 Pro, Safari, Messbau): Headless-Zeiten sind
## nur Regressionshinweise, und Werte unter 10 ms gelten als „nicht gemessen“ (ADR-0008 §7). Dieser Test misst deshalb
## nichts ab, sondern hält zwei Dinge fest: Der echte Kern (kein Testläufer, [EchterKernAufbau]) holt 48 Stunden
## mit den produktiven Fachsystemen und echter Wanduhr nach, und die Rechenzeit liegt unter dem Ziel
## `nachhol_budget_us` (GDD, Tuning Knobs: 2 000 000 µs) mit Nachholtempo über 1. Die Ausgabe der Messwerte
## (print) füllt das Messprotokoll `production/qa/evidence/simulationskern-messung-nachholen.md`.
extends GdUnitTestSuite

const STUNDE_S: int = 3600
const ABWESENHEIT_S: int = 48 * STUNDE_S
## Ziel aus dem GDD (Tuning Knobs, `nachhol_budget_us`); kein Klasse-B-Wert der Datei, sondern das Messziel.
const NACHHOL_BUDGET_US: int = 2_000_000
const BILDER_MAX: int = 1_000_000


## Messwerte eines Nachholens.
class Messung extends RefCounted:
	var wand_us: int = 0
	var bilder: int = 0
	var ereignisse: int = 0
	var bild_max_us: int = 0
	var bild_summe_us: int = 0
	## Bilder mit mindestens einem Ereignis (Rechenscheiben).
	var scheiben: int = 0


func _start() -> EchterKernAufbau:
	var a: EchterKernAufbau = EchterKernAufbau.bauen()
	assert_array(a.startfehler).is_empty()
	assert_bool(a.gruenden()).is_true()
	a.abarbeiten()
	a.bestuecken()
	return a


# Holt [param sekunden] nach und misst die Wanduhr je Bild. Die Uhr des Aufbaus springt, der Kern rechnet in Bildern.
func _nachholen_messen(a: EchterKernAufbau, sekunden: int) -> Messung:
	var m: Messung = Messung.new()
	a.uhr.vorwaerts(sekunden)
	a.kern.zeit_pruefen()
	var gesamt_start: int = Time.get_ticks_usec()
	while a.kern.arbeit_offen() and m.bilder < BILDER_MAX:
		var t0: int = Time.get_ticks_usec()
		a.kern.bild()
		var dauer: int = Time.get_ticks_usec() - t0
		m.bilder += 1
		m.bild_summe_us += dauer
		m.bild_max_us = maxi(m.bild_max_us, dauer)
		var n: int = a.kern.ereignisse_letzte_scheibe()
		m.ereignisse += n
		if n > 0:
			m.scheiben += 1
	m.wand_us = Time.get_ticks_usec() - gesamt_start
	return m


# Nachholtempo als Quotient Spielzeit zu Wanduhr (ganzzahlig, Wanduhr mindestens 1 µs).
func _tempo(sekunden: int, wand_us: int) -> int:
	return sekunden * 1_000_000 / maxi(1, wand_us)


# AC-51 (headless): 48 h Nachholen mit den echten Fachsystemen bleiben unter dem Ziel, Tempo über 1.
func test_ac51_nachholen_48h_echter_kern_unter_budget_mit_tempo_ueber_eins() -> void:
	var a: EchterKernAufbau = _start()
	var start_s: int = a.kern.spielzeit_s()
	var m: Messung = _nachholen_messen(a, ABWESENHEIT_S)
	print("MESSUNG nachholen 48h: wand_us=%d bilder=%d scheiben=%d ereignisse=%d bild_max_us=%d tempo=%d" % [
			m.wand_us, m.bilder, m.scheiben, m.ereignisse, m.bild_max_us, _tempo(ABWESENHEIT_S, m.wand_us)])
	# Guards: Die Messung hat gerechnet (sonst wäre jede Zeit „unter Budget“).
	assert_int(m.bilder).is_greater(0)
	assert_int(m.bilder).is_less(BILDER_MAX)
	assert_int(m.ereignisse).is_greater(0)
	assert_int(m.wand_us).is_greater(0)
	assert_str(String(a.kern.zustand())).is_equal(String(KernZustand.LIVE))
	assert_int(a.kern.fehler_wert()).is_equal(0)
	assert_int(a.kern.spielzeit_s()).is_equal(start_s + ABWESENHEIT_S)
	# Eigentliche Aussage.
	assert_int(m.wand_us).is_less(NACHHOL_BUDGET_US)
	assert_int(_tempo(ABWESENHEIT_S, m.wand_us)).is_greater(1)


# AC-52 (headless, nur Hinweis): Das Nachholen läuft in mehr als einer Scheibe, und die Summe der Bildzeiten
# erklärt die Wanduhr (Messaufbau ohne verlorene Zeit). Einzelne Scheiben unter 10 ms werden nicht als Messwert
# bewertet (ADR-0008 §7); die Grenze `scheiben_budget_us` + `c_max_us` prüft allein die Messung am Gerät.
func test_ac52_nachholen_rechnet_in_scheiben_und_misst_ohne_luecke() -> void:
	var a: EchterKernAufbau = _start()
	var m: Messung = _nachholen_messen(a, ABWESENHEIT_S)
	assert_int(m.scheiben).is_greater(1)
	assert_int(m.bild_max_us).is_greater_equal(0)
	assert_int(m.bild_summe_us).is_less_equal(m.wand_us)
	assert_int(m.bild_summe_us).is_greater(0)


# Gegenprobe: Ohne Abwesenheit gibt es nichts nachzuholen; die Messung meldet dann keine Ereignisse.
# Zeigt, dass die Guards der Messung echte Arbeit von leerem Lauf trennen.
func test_ohne_abwesenheit_rechnet_das_nachholen_nichts() -> void:
	var a: EchterKernAufbau = _start()
	var start_s: int = a.kern.spielzeit_s()
	var m: Messung = _nachholen_messen(a, 0)
	assert_int(m.ereignisse).is_equal(0)
	assert_int(a.kern.spielzeit_s()).is_equal(start_s)
