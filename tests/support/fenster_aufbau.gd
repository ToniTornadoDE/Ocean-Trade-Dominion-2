## Aufbau für die Tests von Besuch, Fenster und Zwischenstand (Stories 037 und 038): ein Hauptverlauf mit
## einem Zählsystem, echtem [KommandoDienst], [KontrollVerwaltung], [Besuch], [Fenster] und [Zwischenstand].
## Die Klasse-B-Werte kommen aus `kern_regeln.json`.
class_name FensterAufbau
extends RefCounted

const ART_EINGRIFF: StringName = &"test_eingriff"
const ART_NORMAL: StringName = &"test_normal"
const SEED: int = 4242


## Zählsystem: Eingriff addiert 10, normales Kommando 1.
class Zaehler extends TestSystemBasis:
	func _init() -> void:
		super._init(&"wirtschaft")

	func kommandoarten() -> Array[StringName]:
		return [ART_EINGRIFF, ART_NORMAL]

	func kommando_pruefen(_kommando: Kommando) -> PruefErgebnis:
		var ergebnis: PruefErgebnis = PruefErgebnis.new()
		ergebnis.angenommen = true
		return ergebnis

	func kommando_anwenden(kommando: Kommando) -> Wirkung:
		zustandswert += 10 if kommando.art == ART_EINGRIFF else 1
		return Wirkung.new()

	func kopieren() -> Fachsystem:
		var kopie: Zaehler = Zaehler.new()
		kopie.zustandswert = zustandswert
		return kopie


## Zeichnet die Aufrufe des Kerns auf; [member wert_lesen] liefert bei jedem Aufruf den Wert des Hauptverlaufs.
class Aufzeichnung extends TestNachweis:
	var aufrufe: Array[String] = []
	var werte: Array[int] = []
	var wert_lesen: Callable = Callable()
	var grenze: int = -1
	## Wert des Hauptverlaufs beim letzten Aufruf von fensterende_erreicht.
	var fensterende_wert: int = -1
	## Wird bei jedem Halt-Aufruf eines Kontrollverlaufs gerufen (Story 040: Rechenzeit des Verlaufs zählen).
	var kontrolle_hook: Callable = Callable()

	func kontrolle_am_halt(t_z: int, ohne_eingriff: int, t_ende: int, sichten: LesesichtRegister) -> void:
		super.kontrolle_am_halt(t_z, ohne_eingriff, t_ende, sichten)
		if kontrolle_hook.is_valid():
			kontrolle_hook.call()

	func _wert() -> int:
		return wert_lesen.call() if wert_lesen.is_valid() else 0

	func naechste_grenze_s() -> int:
		aufrufe.append("grenze")
		return grenze

	func fensterende_erreicht(t_ende: int, vor_log_index: int, _sichten: LesesichtRegister) -> void:
		aufrufe.append("fensterende:%d:%d" % [t_ende, vor_log_index])
		fensterende_wert = _wert()
		werte.append(fensterende_wert)

	func zielzeit_bestaetigt(t_ziel: int) -> void:
		aufrufe.append("zielzeit:%d" % t_ziel)

	func zwischenstand_angelegt(t_z: int, eingriff_log_index: int, _sichten: LesesichtRegister) -> void:
		aufrufe.append("zwischenstand:%d:%d" % [t_z, eingriff_log_index])
		werte.append(_wert())

	func kommando_angenommen(_kommando: Kommando, log_index: int, zeit: int, _wirkung: Wirkung, _sichten: LesesichtRegister) -> Array[KontrollAuftrag]:
		aufrufe.append("kommando:%d:%d" % [log_index, zeit])
		return []


var verlauf: KernFork.Verlauf
var dienst: KommandoDienst
var speicher: FakeSpeicher
var nachweis: Aufzeichnung
var verwaltung: KontrollVerwaltung
var besuch: Besuch
var fenster: Fenster
var zwischenstand: ZwischenstandAblauf
var b: Dictionary = {}


## Baut einen frischen Hauptverlauf mit Spielzeit [param start_s].
static func bauen(start_s: int, geteilter_speicher: FakeSpeicher = null) -> FensterAufbau:
	var v: KernFork.Verlauf = KernFork.Verlauf.new()
	v.systeme = [Zaehler.new()]
	v.schlange = EreignisWarteschlange.new()
	v.spielzeit = Spielzeit.new(start_s)
	v.fehler = Fehlerzaehler.new()
	v.besitz = Besitz.new()
	v.log = KommandoLog.new()
	v.zufall = ZufallZustand.new()
	v.welt_seed = SEED
	v.lauf = EreignisLauf.new(v.schlange, v.spielzeit, v.fehler, v.systeme, 100)
	var d: KommandoDienst = KommandoDienst.new(v.systeme, v.lauf, v.spielzeit, v.besitz, v.log, v.fehler)
	return bauen_auf(v, d, geteilter_speicher)


## Baut den Aufbau auf einem vorhandenen Verlauf, zum Beispiel dem eines geladenen Platzes.
static func bauen_auf(v: KernFork.Verlauf, d: KommandoDienst, geteilter_speicher: FakeSpeicher = null) -> FensterAufbau:
	var a: FensterAufbau = FensterAufbau.new()
	a.b = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)
	a.verlauf = v
	a.dienst = d
	a.speicher = geteilter_speicher if geteilter_speicher != null else FakeSpeicher.new()
	a.nachweis = Aufzeichnung.new()
	a.nachweis.wert_lesen = func() -> int: return (v.systeme[0] as TestSystemBasis).zustandswert
	a.verwaltung = KontrollVerwaltung.new(2, 3, a.nachweis)
	a.besuch = Besuch.new(a.speicher, a.b[&"besuch_pause_s"], a.b[&"zuletzt_aktiv_takt_s"])
	a.fenster = Fenster.new(a.speicher, a.nachweis, a.b[&"fenster_min_s"])
	a.zwischenstand = ZwischenstandAblauf.new(v, d, a.verwaltung, a.nachweis, LesesichtRegister.new(), a.besuch,
			a.fenster, a.b[&"fenster_max_s"])
	return a


## Ein Spielerkommando; [param eingriff] true fordert eine Eingriffs-ID an.
static func kommando(eingriff: bool) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = ART_EINGRIFF if eingriff else ART_NORMAL
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	if eingriff:
		k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	return k


## Wert des Zählsystems im Hauptverlauf.
func wert() -> int:
	return (verlauf.systeme[0] as TestSystemBasis).zustandswert
