## Headless-Teil der Messung "Platzschreiben und Kodierdauer" (Spielstand Story 040, AC-42, TR-spielstand-015,
## TR-spielstand-006; ADR-0002 §10, ADR-0008 §7). Der echte Kern mit den produktiven Fachsystemen ([HostSysteme],
## [HostStart]) schreibt 100 Plätze über den Produktionsweg [SpeicherBruecke] -> [PlatzSchreiber] -> [FakeAdapter];
## zwei Reedereien fahren je eine Linie mit [constant FLOTTE] Schiffen (Aufbau wie
## `tests/integration/liniennetz/liniennetz_nachhol_budget_test.gd`).
##
## Auslöser je Platz ist der öffentliche Weg [method Kern.sichtbarkeit_setzen] mit false (Verstecken, Regel 7), wie
## im Sicherungspunkt-Test. Gemessen werden je Platz:
## - `platz_bytes`: Größe des Blocks, den der [PlatzSchreiber] an den Adapter gibt (echtes [PlatzFormat]).
## - Kodierdauer am Ereignisrand: Wanduhr vom Aufruf bis zur Übergabe an den Adapter (Abschnitte der Fachsysteme,
##   Log, [PlatzVersionen], [method PlatzFormat.bauen]) und bis zur Rückkehr des ganzen synchronen Aufrufs.
## Die Schreibdauer in IndexedDB und `k_schreiben` sind headless nicht messbar (der FakeAdapter hat keine echte Zeit).
##
## Die Abnahme gehört dem Zielgerät (iPhone, Safari, Messbau): Headless-Zeiten sind nur Regressionshinweise
## (ADR-0008 §7). Der Test prüft darum Zählung und Bytes, nie eine Zeit. Die Zeile `MESSUNG` (print) füllt den
## Messbericht `production/qa/evidence/spielstand-messung-platzschreiben.md`. Keine Änderung an `src/`.
extends GdUnitTestSuite

const DATEN: String = "res://assets/data/"
const UHR_START_S: int = 1_700_000_000
const WELT_SEED: int = 20261219
const HEIMATHAFEN: int = 1
const KLASSE_K: int = 1
const EREIGNISSE_JE_SEKUNDE: int = 7000
## Zahl der Platzschreiben (AC-42).
const PLAETZE: int = 100
## Spielzeit zwischen zwei Plätzen (Verstecken, Zeigen, Nachholen), damit sich der Zustand ändert.
const ABSTAND_S: int = 60
const PLATZ_FRIST_MS: int = 5000
## Schiffe je Reederei (Besitzer 1 Spieler, 2 KI), je auf einer eigenen Linie.
const FLOTTE: int = 60
const BESITZER: Array[int] = [1, 2]
const HAEFEN: Array[int] = [1, 2, 3]
const BILDER_MAX: int = 5_000_000


## Wanduhr als Scheibenuhr (nur Messung; Budget wie im Liniennetz-Budgettest).
class WanduhrScheibe extends ScheibenPort:
	func budget_us() -> int:
		return 8667

	func messen_us() -> int:
		return Time.get_ticks_usec()

	func gedrosselt() -> bool:
		return false


## FakeAdapter, der für jeden Schreibauftrag in den Store `plaetze` Zeitpunkt der Übergabe und Größe festhält.
class MessenderAdapter extends FakeAdapter:
	var platz_groessen: Array[int] = []
	var platz_uebergabe_us: Array[int] = []

	func schreiben(auftrag_id: int, store: StringName, schluessel: PackedByteArray,
			daten: PackedByteArray, generation: int) -> void:
		if store == AdapterFormat.STORE_PLAETZE:
			platz_uebergabe_us.append(Time.get_ticks_usec())
			platz_groessen.append(daten.size())
		super.schreiben(auftrag_id, store, schluessel, daten, generation)


## Ein Aufbau mit Kern, Uhr, Brücke und messendem Adapter.
class Lauf extends RefCounted:
	var kern: Kern = null
	var uhr: FakeUhr = null
	var adapter: MessenderAdapter = null
	var bruecke: SpeicherBruecke = null
	var startfehler: Array[StringName] = []
	var gruendung_antworten: Array[StringName] = []
	var platz_antworten: Array[StringName] = []


func _system(l: Lauf, schluessel: StringName) -> Fachsystem:
	for s: Fachsystem in l.kern.module_in_ordnung():
		if s.schluessel() == schluessel:
			return s
	return null


func _abarbeiten(l: Lauf) -> int:
	var n: int = 0
	while l.kern.arbeit_offen() and n < BILDER_MAX:
		l.kern.bild()
		n += 1
	return n


func _bauen() -> Lauf:
	var l: Lauf = Lauf.new()
	var befund: LadeBefund = RegeldatenLader.new().laden(
			FileAccess.get_file_as_string(DATEN + "regeldaten/regeldaten.json"),
			FileAccess.get_file_as_string(DATEN + "stellschrauben/vorgaben.json"),
			FileAccess.get_file_as_string(DATEN + "stellschrauben/stellschrauben.json"),
			FileAccess.get_file_as_string(DATEN + "darstellung/weltkarte.json"))
	assert_bool(befund.ist_gueltig()).is_true()
	var einstellungen: KernEinstellungen = KernEinstellungen.new()
	einstellungen.einfrieren()
	l.uhr = FakeUhr.new(UHR_START_S)
	l.adapter = MessenderAdapter.new()
	var spielstand: Spielstand = Spielstand.new()
	# Der Schreiber muss vor der Brücke stehen, denn sie verbindet sein Signal im Konstruktor.
	spielstand.platz_schreiber_bauen(l.adapter, l.uhr, PLATZ_FRIST_MS, 1,
			SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG)
	var gruendung: SpielstandGruendung = SpielstandGruendung.new(spielstand, l.adapter, l.uhr, PLATZ_FRIST_MS,
			SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG)
	l.bruecke = SpeicherBruecke.new(spielstand, gruendung, func() -> Array[Fachsystem]:
		return l.kern.module_in_ordnung())
	l.bruecke.welt_angelegt.connect(func(_id: int, antwort: StringName) -> void:
		l.gruendung_antworten.append(antwort))
	l.kern = Kern.new(l.uhr, WanduhrScheibe.new(), l.bruecke, befund.regeln, null, einstellungen)
	l.kern.ereignisse_je_sekunde_setzen(EREIGNISSE_JE_SEKUNDE)
	assert_bool(l.kern.klasse_b_uebernehmen(Fracht30Lauf.klasse_b_lesen())).is_true()
	var e: Host.Ergebnis = Host.Ergebnis.new()
	e.kern = l.kern
	e.befund = befund
	var senke: Callable = func(art: StringName) -> void: l.startfehler.append(art)
	HostStart.starten(e, HostSysteme.bauen(befund, einstellungen, UnicodeFixture.tabellen()), befund.regeln.welt, senke)
	assert_array(l.startfehler).is_empty()
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = HEIMATHAFEN
	g.welt_seed = WELT_SEED
	assert_int(l.kern.welt_gruenden(g)).is_greater_equal(0)
	l.adapter.vorruecken(10000)
	_abarbeiten(l)
	assert_array(l.gruendung_antworten).is_equal([&"ok"])
	# Nach der bestätigten Gründung gehört ein neuer Platzschreiber dem Spielstand (Generation und Nummern der Gründung).
	spielstand.platz_schreiber().geschrieben.connect(func(_id: int, antwort: StringName) -> void:
		l.platz_antworten.append(antwort))
	_flotten_anlegen(l)
	return l


func _flotten_anlegen(l: Lauf) -> void:
	var schiffe: SchiffeSystem = _system(l, &"schiffe") as SchiffeSystem
	for besitzer: int in BESITZER:
		(_system(l, &"liniennetz") as Liniennetz).zustand().setzen(Linie.new(besitzer, besitzer, HAEFEN, 1))
		(_system(l, &"fracht") as Fracht).api().linie_angelegt(besitzer)
		for n: int in range(1, FLOTTE + 1):
			schiffe.api().schiff_anlegen(besitzer * 8388608 + n, besitzer, HEIMATHAFEN, KLASSE_K)
		schiffe.schiffszahl_teilwirkung(besitzer, besitzer, FLOTTE)
	_abarbeiten(l)


static func _median(werte: Array[int]) -> float:
	var s: Array[int] = werte.duplicate()
	s.sort()
	var n: int = s.size()
	if n == 0:
		return 0.0
	if n % 2 == 1:
		return float(s[n / 2])
	return (s[n / 2 - 1] + s[n / 2]) / 2.0


static func _maximum(werte: Array[int]) -> int:
	var m: int = 0
	for w: int in werte:
		m = maxi(m, w)
	return m


static func _minimum(werte: Array[int]) -> int:
	var m: int = werte[0] if not werte.is_empty() else 0
	for w: int in werte:
		m = mini(m, w)
	return m


# AC-42 (headless): 100 Platzschreiben über den Produktionsweg mit echten Systemen; jeder Platz wird bestätigt.
# Berichtet platz_bytes und die Kodierdauer am Ereignisrand; geprüft werden Zählung und Bytes, keine Zeit.
func test_ac42_hundert_platzschreiben_echte_systeme_berichtet_bytes_und_kodierdauer() -> void:
	var l: Lauf = _bauen()
	assert_str(String(l.kern.zustand())).is_equal(String(KernZustand.LIVE))
	var vor_groessen: int = l.adapter.platz_groessen.size()
	var vor_antworten: int = l.platz_antworten.size()
	var kodieren_us: Array[int] = []
	var aufruf_us: Array[int] = []
	for i: int in PLAETZE:
		var uebergaben_vorher: int = l.adapter.platz_uebergabe_us.size()
		var t0: int = Time.get_ticks_usec()
		l.kern.sichtbarkeit_setzen(false)
		var t1: int = Time.get_ticks_usec()
		assert_int(l.adapter.platz_uebergabe_us.size()).is_equal(uebergaben_vorher + 1)
		kodieren_us.append(l.adapter.platz_uebergabe_us[uebergaben_vorher] - t0)
		aufruf_us.append(t1 - t0)
		l.adapter.vorruecken(1)
		l.kern.sichtbarkeit_setzen(true)
		l.uhr.vorwaerts(ABSTAND_S)
		l.kern.zeit_pruefen()
		_abarbeiten(l)
	var groessen: Array[int] = l.adapter.platz_groessen.slice(vor_groessen)
	var antworten: Array[StringName] = l.platz_antworten.slice(vor_antworten)
	var bestaetigt: int = antworten.count(&"ok")
	print("MESSUNG spielstand platzschreiben: plaetze=%d bestaetigt=%d platz_bytes_min=%d platz_bytes_median=%.1f platz_bytes_max=%d kodieren_median_us=%.1f kodieren_max_us=%d aufruf_median_us=%.1f aufruf_max_us=%d" % [
			groessen.size(), bestaetigt, _minimum(groessen), _median(groessen), _maximum(groessen),
			_median(kodieren_us), _maximum(kodieren_us), _median(aufruf_us), _maximum(aufruf_us)])
	assert_int(groessen.size()).is_equal(PLAETZE)
	assert_int(bestaetigt).is_equal(PLAETZE)
	assert_int(_minimum(groessen)).is_greater(0)
	assert_str(String(l.kern.zustand())).is_equal(String(KernZustand.LIVE))
	assert_int(l.kern.fehler_wert()).is_equal(0)
	assert_int(l.kern.t_platz_ok_s()).is_greater(0)
	# Der letzte Platz liegt als gültiger Block im Speicher.
	var a: PackedByteArray = l.adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer())
	var b: PackedByteArray = l.adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, "B".to_utf8_buffer())
	assert_bool(a.size() == groessen[PLAETZE - 1] or b.size() == groessen[PLAETZE - 1]).is_true()
	assert_object(LadePipeline.platz_pruefen(&"A", a)).is_not_null()
	assert_object(LadePipeline.platz_pruefen(&"B", b)).is_not_null()


# Gegenprobe: Ohne Verstecken entsteht nach der Gründung kein weiterer Platz; die Zählung trennt die Auslöser.
func test_ohne_verstecken_kein_weiterer_platz() -> void:
	var l: Lauf = _bauen()
	var vorher: int = l.adapter.platz_groessen.size()
	l.uhr.vorwaerts(ABSTAND_S)
	l.kern.zeit_pruefen()
	_abarbeiten(l)
	assert_int(l.adapter.platz_groessen.size() - vorher).is_equal(0)
