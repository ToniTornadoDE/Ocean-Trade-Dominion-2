## Versuchsmarke je Auftrag (ADR-0015 Lücke 4, Regeln 3 und 4, Nachtrag 2026-12-23): Jeder Auftrag hat seinen eigenen Zähler.
## Ein Neustart heißt hier: neue [KontrollVerwaltung] am selben [FakeSpeicher], der Platz kennt die Aufträge nicht, und die
## Wiedergabe legt sie neu an.
extends GdUnitTestSuite

const T: int = 100
const SEED: int = 4242
const ART_AKTION: StringName = &"test_aktion"
const SCHLUESSEL_WIRTSCHAFT: StringName = &"wirtschaft"
const VERSUCHE_MAX: int = 3


## Testsystem: jede Aktion ist gültig und erhöht den Zustandswert um 1.
class Aktor extends TestSystemBasis:
	func _init() -> void:
		super._init(SCHLUESSEL_WIRTSCHAFT)

	func kommandoarten() -> Array[StringName]:
		return [ART_AKTION]

	func kommando_anwenden(_kommando: Kommando) -> Wirkung:
		zustandswert += 1
		return Wirkung.new()

	func kopieren() -> Fachsystem:
		var kopie: Aktor = Aktor.new()
		kopie.zustandswert = zustandswert
		return kopie


var _v: KernFork.Verlauf
var _dienst: KommandoDienst
var _ki: KiStub
var _nachweis: TestNachweis
var _speicher: FakeSpeicher
var _verwaltung: KontrollVerwaltung
var _log: KommandoLog


func before_test() -> void:
	_nachweis = TestNachweis.new()
	_speicher = FakeSpeicher.new()
	_verwaltung = KontrollVerwaltung.new(2, VERSUCHE_MAX, _nachweis, _speicher)
	_verlauf_bauen()


func _verlauf_bauen() -> void:
	_v = KernFork.Verlauf.new()
	_ki = KiStub.new(null)
	_v.systeme = [Aktor.new(), _ki]
	_v.schlange = EreignisWarteschlange.new()
	_v.spielzeit = Spielzeit.new(T)
	_v.fehler = Fehlerzaehler.new()
	_v.besitz = Besitz.new()
	_v.log = KommandoLog.new()
	_v.zufall = ZufallZustand.new()
	_v.welt_seed = SEED
	_v.lauf = EreignisLauf.new(_v.schlange, _v.spielzeit, _v.fehler, _v.systeme, 100)
	_dienst = KommandoDienst.new(_v.systeme, _v.lauf, _v.spielzeit, _v.besitz, _v.log, _v.fehler)
	_ki.port_setzen(_dienst)
	_log = _v.log


func _marken(saetze: Array) -> Array[PackedInt64Array]:
	var aus: Array[PackedInt64Array] = []
	for satz: Array in saetze:
		aus.append(PackedInt64Array(satz))
	return aus


# Zwischenstand bei T und je Eingriffs-ID ein fälliger Auftrag.
func _auftraege_anlegen(ids: Array) -> void:
	_verwaltung.zwischenstand_anlegen(KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ, _v), _log.groesse())
	for id: int in ids:
		var auftrag: KontrollAuftrag = KontrollAuftrag.new()
		auftrag.t_z = T
		auftrag.eingriff_id = id
		auftrag.kommando_art = ART_AKTION
		auftrag.halt = HaltMarke.new()
		auftrag.halt.t_s = T + 50
		_verwaltung.auftrag_ablegen(auftrag)


func _neustart(ids: Array) -> void:
	_verwaltung.trennen()
	_verwaltung = KontrollVerwaltung.new(2, VERSUCHE_MAX, _nachweis, _speicher)
	_verwaltung.verwaltung_laden({}, {}, _speicher.kontroll_marken())
	_auftraege_anlegen(ids)
	_verwaltung.marken_ohne_auftrag_verwerfen()


# Startet den nächsten Versuch in Rechenfolge; liefert "id:versuch", leer, wenn nichts mehr offen ist.
func _naechster_versuch() -> String:
	while not _verwaltung.offene_in_reihenfolge().is_empty():
		var a: KontrollAuftrag = _verwaltung.offene_in_reihenfolge()[0]
		if _verwaltung.versuch_starten(a.t_z, a.eingriff_id, _log) != null:
			return "%d:%d" % [a.eingriff_id, a.versuche]
	return ""


# Der Fehler aus dem Entwurf: Früher begann Auftrag 1 nach dem Absturz von Auftrag 2 wieder bei 0, ohne Ende.
func test_zwei_abstuerzende_auftraege_enden_beide_nach_drei_versuchen() -> void:
	_auftraege_anlegen([1, 2])
	var folge: Array[String] = []
	for _start: int in 20:
		var versuch: String = _naechster_versuch()
		if versuch.is_empty():
			break
		folge.append(versuch)
		_neustart([1, 2])
	assert_array(folge).is_equal(["1:1", "1:2", "1:3", "2:1", "2:2", "2:3"])
	for id: int in [1, 2]:
		var a: KontrollAuftrag = _verwaltung.auftrag_finden(T, id)
		assert_str(String(a.status)).is_equal(String(KontrollVerwaltung.STATUS_NICHT_ERMITTELT))
		assert_int(a.versuche).is_equal(VERSUCHE_MAX)


# Auftrag 1 ist gesund und wird nach jedem Absturz von Auftrag 2 neu gerechnet. Das zählt nicht gegen ihn.
func test_gesunder_auftrag_wird_neben_einem_abstuerzenden_immer_fertig() -> void:
	_auftraege_anlegen([1, 2])
	for n: int in range(1, VERSUCHE_MAX + 1):
		assert_str(_naechster_versuch()).is_equal("1:1")
		_verwaltung.versuch_beendet(T, 1)
		assert_str(_naechster_versuch()).is_equal("2:%d" % n)
		assert_array(_speicher.kontroll_marken()).is_equal(_marken([[T, 2, n]]))
		_neustart([1, 2])
	assert_str(_naechster_versuch()).is_equal("1:1")
	_verwaltung.versuch_beendet(T, 1)
	assert_str(_naechster_versuch()).is_empty()
	assert_str(String(_verwaltung.auftrag_finden(T, 1).status)).is_equal(String(KontrollVerwaltung.STATUS_FERTIG))
	assert_str(String(_verwaltung.auftrag_finden(T, 2).status)).is_equal(String(KontrollVerwaltung.STATUS_NICHT_ERMITTELT))


# Rechenfolge: nach Eingriffs-ID, der Verlauf ohne alle (0) zuletzt; der erschöpfte Auftrag bleibt in der Liste.
func test_liste_steht_in_rechenfolge_und_behaelt_erschoepfte() -> void:
	_verwaltung.verwaltung_laden({}, {}, _marken([[T, 0, 1], [T, 2, 1], [T, 1, VERSUCHE_MAX]]))
	_auftraege_anlegen([0, 2, 1])
	_verwaltung.marken_ohne_auftrag_verwerfen()
	assert_str(_naechster_versuch()).is_equal("2:2")
	assert_array(_speicher.kontroll_marken()).is_equal(_marken([[T, 1, VERSUCHE_MAX], [T, 2, 2], [T, 0, 1]]))


# Ist der Datensatz des Fensters gelöscht (Regel 6), fällt auch der erschöpfte Auftrag aus der Liste.
func test_erschoepfter_faellt_mit_dem_datensatz_aus_der_liste() -> void:
	_verwaltung.verwaltung_laden({}, {}, _marken([[T, 1, VERSUCHE_MAX]]))
	_auftraege_anlegen([1])
	_verwaltung.halte_setzen(T, T + 50, -1)
	assert_str(_naechster_versuch()).is_empty()
	for _platz: int in KontrollVerwaltung.PLAETZE:
		_verwaltung.platz_begonnen()
		_verwaltung.platz_beantwortet(true)
	var spaeter: KontrollAuftrag = KontrollAuftrag.new()
	spaeter.t_z = T + 10
	spaeter.eingriff_id = 5
	spaeter.halt = HaltMarke.new()
	spaeter.halt.t_s = T + 60
	_v.lauf.bis(T + 10)
	_verwaltung.zwischenstand_anlegen(KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ, _v), _log.groesse())
	_verwaltung.auftrag_ablegen(spaeter)
	assert_str(_naechster_versuch()).is_equal("5:1")
	assert_array(_speicher.kontroll_marken()).is_equal(_marken([[T + 10, 5, 1]]))


# Kein Auftrag hat den Satz bis zum Ende der Wiedergabe übernommen: Er verfällt und gilt auch später nicht.
func test_nicht_uebernommener_satz_verfaellt_nach_der_wiedergabe() -> void:
	_verwaltung.verwaltung_laden({}, {}, _marken([[T, 1, 2], [T, 9, 2]]))
	_auftraege_anlegen([1])
	_verwaltung.marken_ohne_auftrag_verwerfen()
	_auftraege_anlegen([9])
	assert_int(_verwaltung.auftrag_finden(T, 1).versuche).is_equal(2)
	assert_int(_verwaltung.auftrag_finden(T, 9).versuche).is_equal(0)
	assert_str(_naechster_versuch()).is_equal("1:3")
	assert_array(_speicher.kontroll_marken()).is_equal(_marken([[T, 1, 3]]))


# Vor dem Ende der Wiedergabe hält die Verwaltung den Satz und schreibt ihn mit, damit ein Absturz ihn nicht verliert.
func test_satz_ohne_auftrag_bleibt_bis_zum_ende_der_wiedergabe_in_der_liste() -> void:
	_verwaltung.verwaltung_laden({}, {}, _marken([[T, 1, 1], [T, 9, 2]]))
	_auftraege_anlegen([1])
	assert_str(_naechster_versuch()).is_equal("1:2")
	assert_array(_speicher.kontroll_marken()).is_equal(_marken([[T, 1, 2], [T, 9, 2]]))


# Es steht höchstens ein Schreibvorgang aus, auch für einen anderen Auftrag und auch, wenn der erste inzwischen endete.
func test_hoechstens_ein_schreibvorgang_steht_aus() -> void:
	_speicher.modus_einmal(FakeSpeicher.Aufruf.MARKE, FakeSpeicher.Modus.VERSPAETET)
	_auftraege_anlegen([1, 2])
	assert_object(_verwaltung.versuch_starten(T, 1, _log)).is_null()
	assert_object(_verwaltung.versuch_starten(T, 2, _log)).is_null()
	assert_int(_speicher.aufrufe(FakeSpeicher.Aufruf.MARKE)).is_equal(1)
	assert_int(_speicher.ausliefern()).is_equal(1)
	assert_int(_verwaltung.auftrag_finden(T, 1).versuche).is_equal(1)
	assert_int(_verwaltung.auftrag_finden(T, 2).versuche).is_equal(0)
	assert_object(_verwaltung.versuch_starten(T, 2, _log)).is_not_null()
	assert_array(_speicher.kontroll_marken()).is_equal(_marken([[T, 1, 1], [T, 2, 1]]))


# ADR-0015 Regel 3 „Ein fertiger Auftrag steht nicht darin“: Der Tab schließt nach jedem fertigen Vergleich, bevor ein Platz
# bestätigt ist. Kein Versuch stürzt ab, also endet der Auftrag auch nach mehr Neustarts als Versuchen nie als erschöpft.
func test_fertiger_auftrag_ohne_platz_zaehlt_nach_dem_neuladen_nicht_weiter() -> void:
	_auftraege_anlegen([1])
	for _start: int in VERSUCHE_MAX + 2:
		assert_str(_naechster_versuch()).is_equal("1:1")
		_verwaltung.versuch_beendet(T, 1)
		assert_array(_speicher.kontroll_marken()).is_empty()
		_neustart([1])


# Der andere Auftrag behält seinen Zähler, wenn der fertige ausgetragen wird.
func test_austragen_laesst_die_zaehler_der_anderen_stehen() -> void:
	_verwaltung.verwaltung_laden({}, {}, _marken([[T, 2, 2]]))
	_auftraege_anlegen([1, 2])
	assert_str(_naechster_versuch()).is_equal("1:1")
	_verwaltung.versuch_beendet(T, 1)
	assert_array(_speicher.kontroll_marken()).is_equal(_marken([[T, 2, 2]]))


# Steht beim Ende des Versuchs noch ein Schreibvorgang aus, folgt das Austragen nach dessen Antwort.
func test_austragen_wartet_auf_den_ausstehenden_schreibvorgang() -> void:
	_auftraege_anlegen([1, 2])
	assert_str(_naechster_versuch()).is_equal("1:1")
	_speicher.modus_einmal(FakeSpeicher.Aufruf.MARKE, FakeSpeicher.Modus.VERSPAETET)
	assert_object(_verwaltung.versuch_starten(T, 2, _log)).is_null()
	_verwaltung.versuch_beendet(T, 1)
	assert_int(_speicher.aufrufe(FakeSpeicher.Aufruf.MARKE)).is_equal(2)
	_speicher.ausliefern()
	assert_int(_speicher.aufrufe(FakeSpeicher.Aufruf.MARKE)).is_equal(3)
	assert_array(_speicher.kontroll_marken()).is_equal(_marken([[T, 2, 1]]))
	assert_object(_verwaltung.versuch_starten(T, 2, _log)).is_not_null()


# Solange das Austragen unbeantwortet ist, beginnt kein Versuch; danach zählt der nächste genau einmal.
func test_versuch_wartet_auf_das_austragen() -> void:
	_auftraege_anlegen([1, 2])
	assert_str(_naechster_versuch()).is_equal("1:1")
	_speicher.modus_einmal(FakeSpeicher.Aufruf.MARKE, FakeSpeicher.Modus.VERSPAETET)
	_verwaltung.versuch_beendet(T, 1)
	assert_object(_verwaltung.versuch_starten(T, 2, _log)).is_null()
	_speicher.ausliefern()
	assert_object(_verwaltung.versuch_starten(T, 2, _log)).is_not_null()
	assert_array(_speicher.kontroll_marken()).is_equal(_marken([[T, 2, 1]]))


# Scheitert das Austragen, schreibt der nächste Versuch die Liste ohne den fertigen Auftrag; nichts bleibt hängen.
func test_gescheitertes_austragen_blockiert_den_naechsten_versuch_nicht() -> void:
	_auftraege_anlegen([1, 2])
	assert_str(_naechster_versuch()).is_equal("1:1")
	_speicher.modus_einmal(FakeSpeicher.Aufruf.MARKE, FakeSpeicher.Modus.SCHEITERN)
	_verwaltung.versuch_beendet(T, 1)
	assert_array(_speicher.kontroll_marken()).is_equal(_marken([[T, 1, 1]]))
	assert_str(_naechster_versuch()).is_equal("2:1")
	assert_array(_speicher.kontroll_marken()).is_equal(_marken([[T, 2, 1]]))
