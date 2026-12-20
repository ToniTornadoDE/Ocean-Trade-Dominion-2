## Prognose Story 017, mit echtem Kern: Lauf, Nachreifen, Bestätigen und Abschluss laufen über die echten Schritte; die
## stehende Strichelung folgt der Spielzeit und trägt die Stufe des Laufs am Messpunkt. Der `Audio-Double` bleibt ohne Ton
## (GDD AC-45, Audio-Teil). t_i liefert der Test (Annahmezeit des Kerns), t_ende ist offen.
extends GdUnitTestSuite

const EINSTELLUNGEN: GDScript = preload("res://tests/fixtures/prognose/prognose_einstellungen_fixture.gd")
const AUDIO: GDScript = preload("res://tests/support/fracht/audio_bus_protokoll.gd")
const KARTE: GDScript = preload("res://tests/support/prognose/karte_double.gd")
const MESSPUNKTE_S: Array[int] = [60, 120, 180, 240, 300]
const STUFEN: Array[int] = [0, 2, 3]
## Betrieb je Sekunde je Kandidat: Kandidat 0 verliert 100 je Sekunde (Stufe −2 bei m = 300 und Erlös 300 000).
const RATEN: Array[int] = [100, 0, 0]

var _a: EchterKernAufbau
var _uhr_us: int = 0
var _t_i: int = 0
var _jetzt: int = 0


# Wert-Quelle mit festen Raten je Sekunde: Erlös 1000, Betrieb je Fork (Basis 0, Kandidat i: RATEN[i], im Zeichen von
# Betriebskosten). Die Rate eines Forks wird beim ersten Lesen gemerkt, solange der Lauf ihn noch führt.
class Rate extends PrognoseWertQuelle:
	var fork: KernFork
	var prognose: Prognose
	var gemerkt: Dictionary = {}

	func wert_kumuliert(art: StringName, t: int) -> int:
		if art == PrognoseWertQuelle.ART_ERLOES:
			return 1000 * t
		return (1000 - _betrieb()) * t

	func wert_gueltig(_art: StringName, _t: int) -> bool:
		return true

	func _betrieb() -> int:
		var lauf: Prognose.Lauf = prognose.juengster_lauf()
		if lauf != null and not gemerkt.has(0):
			var i: int = lauf.kandidaten_forks.find(fork)
			gemerkt[0] = RATEN[i] if i >= 0 else 0
		return int(gemerkt.get(0, 0))


class StrichFenster extends PrognoseStrichQuelle:
	var t_i: int = 0
	var jetzt: int = 0
	var id: int = 0

	func spielzeit_s() -> int:
		return jetzt

	func eingriffs_ids() -> Array[int]:
		var l: Array[int] = [id]
		return l

	func annahme_s(_i: int) -> int:
		return t_i


func before_test() -> void:
	_a = EchterKernAufbau.bauen()
	assert_bool(_a.gruenden()).is_true()
	_a.bestuecken()
	_uhr_us = 0
	var fabrik: Callable = func(fork: KernFork) -> PrognoseWertQuelle:
		var q: Rate = Rate.new()
		q.fork = fork
		q.prognose = _p()
		return q
	EINSTELLUNGEN.verdrahten(_p(), MESSPUNKTE_S.duplicate(), fabrik, _messen_us)
	_p().nachweis_verdrahten(func(_k: Kommando) -> bool: return true)


func after_test() -> void:
	_a = null


func _messen_us() -> int:
	_uhr_us += 3000
	return _uhr_us


func _p() -> Prognose:
	return _a.kern.prognose as Prognose


func _kandidaten() -> Array[Kommando]:
	var k: Array[Kommando] = []
	for i: int in 3:
		var kommando: Kommando = Kommando.new()
		kommando.art = Liniennetz.ART_TAKT_SETZEN
		kommando.besitzer = 1
		kommando.nutzdaten[Liniennetz.NUTZ_LINIE] = EchterKernAufbau.LINIE
		kommando.nutzdaten[Liniennetz.NUTZ_STUFE] = STUFEN[i]
		k.append(kommando)
	return k


func test_strichelung_ueber_echten_lauf_und_abschluss_ohne_ton() -> void:
	var audio: RefCounted = AUDIO.new()
	var karte: RefCounted = KARTE.new()
	var fenster: StrichFenster = StrichFenster.new()
	_p().strich_quelle_verdrahten(fenster)
	_p().lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")
	var lauf: Prognose.Lauf = null
	var n: int = 0
	while (lauf == null or lauf.erreicht < 1) and n < 5000:
		_a.kern.bild()
		lauf = _p().juengster_lauf()
		n += 1
	assert_bool(lauf != null and lauf.erreicht >= 1).is_true()
	karte.lesen(_p().lesesicht() as PrognoseLesesicht)
	lauf = null
	var befehl: Kommando = _kandidaten()[0]
	befehl.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	var ergebnis: PruefErgebnis = _a.kern.zwischenstand_ablauf().senden(befehl, _a.kern.spielzeit_s())
	assert_bool(ergebnis.angenommen).is_true()
	var id: int = ergebnis.eingriff_id
	fenster.id = id
	fenster.t_i = _a.kern.spielzeit_s()
	karte.lesen(_p().lesesicht() as PrognoseLesesicht)
	# Abschluss rechnet über die echten Schritte bis zum Horizont.
	n = 0
	while _p().abschluss(id) != null and n < 1000:
		_p().rechner().rechnen(1_000_000_000)
		n += 1
	assert_object(_p().abschluss(id)).is_null()
	var eintrag: PrognoseAblage.Eintrag = _p().ablage().eintrag(id)
	assert_bool(eintrag.vollstaendig).is_true()
	# Kurz nach der Annahme: kein Messpunkt erreichbar (erster bei 60 s). Danach folgt die Stufe des Messpunkts.
	fenster.jetzt = fenster.t_i + 30
	karte.lesen(_p().lesesicht() as PrognoseLesesicht)
	assert_int(karte.stufe(id)).is_equal(0)
	fenster.jetzt = fenster.t_i + 300
	var sicht: PrognoseLesesicht = _p().lesesicht() as PrognoseLesesicht
	karte.lesen(sicht)
	assert_int(karte.stufe(id)).is_equal(eintrag.stufe_idx)
	assert_int(eintrag.stufe_idx).is_equal(-2)
	assert_object(sicht.strich(id)).is_not_null()
	assert_int(sicht.strich(id).stufe_idx).is_not_equal(0)
	assert_array(audio.toene).is_empty()
