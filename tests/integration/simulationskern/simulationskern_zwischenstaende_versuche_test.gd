## Zwischenstände, Verdrängung und begrenzte Versuche (Story 036; AC-37, AC-38, Teil von AC-48).
## `zwischenstand_max` und `kontroll_versuche_max` liest der Test als Text aus `kern_regeln.json`.
extends GdUnitTestSuite

const FIXTURE: String = "res://tests/fixtures/simulationskern/kern_regeln.json"
const T: int = 100
const SEED: int = 4242
const PHASE_ZUG: int = 10
const ART_AKTION: StringName = &"test_aktion"
const SCHLUESSEL_WIRTSCHAFT: StringName = &"wirtschaft"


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


var _max_z: int
var _max_v: int
var _v: KernFork.Verlauf
var _dienst: KommandoDienst
var _ki: KiStub
var _nachweis: TestNachweis
var _verwaltung: KontrollVerwaltung


func before_test() -> void:
	var regeln: Dictionary = _regeln()
	_max_z = _ganzzahl(regeln["klasse_a"]["zwischenstand_max"])
	_max_v = _ganzzahl(regeln["klasse_a"]["kontroll_versuche_max"])
	_nachweis = TestNachweis.new()
	_verwaltung = KontrollVerwaltung.new(_max_z, _max_v, _nachweis)
	_verlauf_bauen([T + 5])


func _regeln() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))


func _ganzzahl(roh: Variant) -> int:
	var ergebnis: GanzzahlErgebnis = Ganzzahl.lesen(roh)
	assert_bool(ergebnis.ok).is_true()
	return ergebnis.wert


func _verlauf_bauen(zug_zeiten: Array[int]) -> void:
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
	for i: int in zug_zeiten.size():
		var zug: Ereignis = Ereignis.new()
		zug.zeit = zug_zeiten[i]
		zug.art = KiStub.ART_ZUG
		zug.nummer = i
		assert_bool(_v.lauf.ereignis_planen(zug, PHASE_ZUG)).is_true()


# Zwischenstand-Fork des Hauptverlaufs; die KI-Kopie wird vom Fork-Hook verdrahtet, nicht vom Test.
func _fork() -> KernFork:
	return KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ, _v)


func _eingriff() -> int:
	var k: Kommando = Kommando.new()
	k.art = ART_AKTION
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	var ergebnis: PruefErgebnis = _dienst.kommando_senden(k)
	assert_bool(ergebnis.angenommen).is_true()
	return ergebnis.eingriff_id


func _halt(t_s: int) -> HaltMarke:
	var halt: HaltMarke = HaltMarke.new()
	halt.t_s = t_s
	return halt


func _auftrag(t_z: int, eingriff_id: int, mit_halt: bool = true) -> KontrollAuftrag:
	var auftrag: KontrollAuftrag = KontrollAuftrag.new()
	auftrag.t_z = t_z
	auftrag.eingriff_id = eingriff_id
	auftrag.kommando_art = ART_AKTION
	if mit_halt:
		auftrag.halt = _halt(t_z + 50)
	return auftrag


# Legt einen Zwischenstand zur Zeit [param zeit] an (Hauptverlauf rechnet bis dahin) mit einem Auftrag.
func _fenster(zeit: int, eingriff_id: int) -> KontrollAuftrag:
	_v.lauf.bis(zeit)
	_verwaltung.zwischenstand_anlegen(_fork(), _v.log.groesse())
	var auftrag: KontrollAuftrag = _auftrag(zeit, eingriff_id)
	_verwaltung.auftrag_ablegen(auftrag)
	return auftrag


# Hook: Die KI-Kopie im Fork sendet an den Fork, ohne dass der Test verdrahtet.
func test_fork_hook_ki_kopie_sendet_an_den_port_des_forks() -> void:
	# Arrange
	var fork: KernFork = _fork()
	var haupt_log: int = _v.log.groesse()
	# Act
	fork.bis(T + 10)
	# Assert
	assert_int(fork.log_groesse()).is_equal(1)
	assert_int(_v.log.groesse()).is_equal(haupt_log)


# AC-38: zwei Eingriffe ergeben drei Verläufe, einen je Eingriff plus den ohne alle.
func test_ac38_zwei_eingriffe_ergeben_drei_verlaeufe_in_rechenfolge() -> void:
	# Arrange
	_verwaltung.zwischenstand_anlegen(_fork(), _v.log.groesse())
	var id1: int = _eingriff()
	_v.lauf.bis(T + 10)
	var id2: int = _eingriff()
	_v.lauf.bis(T + 60)
	_verwaltung.auftrag_ablegen(_auftrag(T, Kennungen.KEIN_EINGRIFF))
	_verwaltung.auftrag_ablegen(_auftrag(T, id2))
	_verwaltung.auftrag_ablegen(_auftrag(T, id1))
	# Act
	var reihenfolge: Array[KontrollAuftrag] = _verwaltung.offene_in_reihenfolge()
	for auftrag: KontrollAuftrag in reihenfolge:
		var verlauf: Kontrollverlauf = _verwaltung.versuch_starten(auftrag.t_z, auftrag.eingriff_id, _v.log)
		assert_object(verlauf).is_not_null()
		assert_bool(verlauf.rechnen(auftrag.halt)).is_true()
		_verwaltung.versuch_beendet(auftrag.t_z, auftrag.eingriff_id)
	# Assert
	assert_int(_nachweis.halt_aufrufe.size()).is_equal(3)
	# Story 069 AC-3: je Versuch genau ein kontrolle_gestartet mit Zählerstand 1, vor dem Halt desselben Verlaufs.
	assert_array(_nachweis.gestartet_aufrufe).is_equal([
		{"t_z": T, "ohne_eingriff": id1, "versuch": 1},
		{"t_z": T, "ohne_eingriff": id2, "versuch": 1},
		{"t_z": T, "ohne_eingriff": Kennungen.KEIN_EINGRIFF, "versuch": 1}])
	assert_array(_nachweis.reihenfolge).is_equal([
		&"kontrolle_gestartet", &"kontrolle_am_halt", &"kontrolle_gestartet", &"kontrolle_am_halt",
		&"kontrolle_gestartet", &"kontrolle_am_halt"])
	assert_int(_nachweis.halt_aufrufe[0].ohne_eingriff).is_equal(id1)
	assert_int(_nachweis.halt_aufrufe[1].ohne_eingriff).is_equal(id2)
	assert_int(_nachweis.halt_aufrufe[2].ohne_eingriff).is_equal(Kennungen.KEIN_EINGRIFF)
	for auftrag: KontrollAuftrag in reihenfolge:
		assert_str(auftrag.status).is_equal(KontrollVerwaltung.STATUS_FERTIG)
		assert_int(auftrag.versuche).is_equal(1)


# AC-38: zwischenstand_max + 1 Besuche; nie mehr als zwischenstand_max Zwischenstände, der älteste
# offene Auftrag wird "nicht ermittelt", ein fertiger im selben Fenster behält sein Ergebnis.
func test_ac38_dritter_zwischenstand_verdraengt_aeltesten_offene_werden_nicht_ermittelt() -> void:
	# Arrange
	var aelteste: KontrollAuftrag = _fenster(T, 1)
	var fertig: KontrollAuftrag = _auftrag(T, 2)
	fertig.status = KontrollVerwaltung.STATUS_FERTIG
	_verwaltung.auftrag_ablegen(fertig)
	var jungste: KontrollAuftrag = null
	# Act
	for i: int in range(1, _max_z + 1):
		jungste = _fenster(T + i * 100, 10 + i)
		assert_int(_verwaltung.zwischenstand_anzahl()).is_less_equal(_max_z)
	# Assert
	assert_int(_verwaltung.zwischenstand_anzahl()).is_equal(_max_z)
	assert_array(_verwaltung.zwischenstand_zeiten()).contains_exactly([T + 100, T + 200])
	assert_str(aelteste.status).is_equal(KontrollVerwaltung.STATUS_NICHT_ERMITTELT)
	assert_str(fertig.status).is_equal(KontrollVerwaltung.STATUS_FERTIG)
	assert_str(jungste.status).is_equal(KontrollVerwaltung.STATUS_OFFEN)
	assert_int(_nachweis.nicht_ermittelt_aufrufe.size()).is_equal(1)
	assert_dict(_nachweis.nicht_ermittelt_aufrufe[0]).is_equal(
			{"t_z": T, "ohne_eingriff": 1, "grund": KontrollVerwaltung.GRUND_ZWISCHENSTAND_FEHLT})
	assert_object(_verwaltung.versuch_starten(T, 1, _v.log)).is_null()


# Lesesicht: meldet nichts bei einem Fenster, das betroffene Fenster bei vollem Bestand.
func test_verdraengt_bei_naechstem_eingriff_meldet_aeltestes_fenster_erst_bei_vollem_bestand() -> void:
	# Arrange / Act / Assert
	assert_int(_verwaltung.verdraengt_bei_naechstem_eingriff()).is_equal(-1)
	_fenster(T, 1)
	assert_int(_verwaltung.verdraengt_bei_naechstem_eingriff()).is_equal(-1)
	for i: int in range(1, _max_z):
		_fenster(T + i * 100, 10 + i)
	assert_int(_verwaltung.zwischenstand_anzahl()).is_equal(_max_z)
	assert_int(_verwaltung.verdraengt_bei_naechstem_eingriff()).is_equal(T)
	_verwaltung.versuch_beendet(T, 1)
	assert_int(_verwaltung.verdraengt_bei_naechstem_eingriff()).is_equal(-1)


# AC-37: Abbruch in jedem der kontroll_versuche_max Versuche.
func test_ac37_abbruch_in_jedem_versuch_nicht_ermittelt_und_kein_weiterer_versuch() -> void:
	# Arrange
	var auftrag: KontrollAuftrag = _fenster(T, 1)
	var vorher: int = _verwaltung.abdruck()[2]
	# Act / Assert: vor dem letzten Abbruch bleibt der Auftrag offen und startet ab dem Zwischenstand neu
	for versuch: int in range(1, _max_v + 1):
		var verlauf: Kontrollverlauf = _verwaltung.versuch_starten(T, 1, _v.log)
		assert_object(verlauf).is_not_null()
		assert_int(verlauf.fork().zustand_pruefsumme()).is_equal(vorher)
		assert_int(auftrag.versuche).is_equal(versuch)
		_verwaltung.versuch_abgebrochen(T, 1)
		if versuch < _max_v:
			assert_str(auftrag.status).is_equal(KontrollVerwaltung.STATUS_OFFEN)
	assert_str(auftrag.status).is_equal(KontrollVerwaltung.STATUS_NICHT_ERMITTELT)
	assert_dict(_nachweis.nicht_ermittelt_aufrufe[0]).is_equal(
			{"t_z": T, "ohne_eingriff": 1, "grund": KontrollVerwaltung.GRUND_VERSUCHE_ERSCHOEPFT})
	assert_object(_verwaltung.versuch_starten(T, 1, _v.log)).is_null()
	assert_int(auftrag.versuche).is_equal(_max_v)
	assert_int(_nachweis.nicht_ermittelt_aufrufe.size()).is_equal(1)
	assert_array(_verwaltung.abdruck()).has_size(3)
	# Story 069 AC-3: Zählerstand 1 bis _max_v je Versuch; der abgelehnte letzte Aufruf meldet nichts.
	assert_int(_nachweis.gestartet_aufrufe.size()).is_equal(_max_v)
	for i: int in _max_v:
		assert_dict(_nachweis.gestartet_aufrufe[i]).is_equal({"t_z": T, "ohne_eingriff": 1, "versuch": i + 1})


# AC-37: fehlender Zwischenstand; ein Auftrag ohne Halt startet nicht und zählt keinen Versuch.
func test_ac37_fehlender_zwischenstand_nicht_ermittelt_und_auftrag_ohne_halt_zaehlt_nicht() -> void:
	# Arrange
	var ohne_stand: KontrollAuftrag = _auftrag(T + 500, 7)
	# Act
	_verwaltung.auftrag_ablegen(ohne_stand)
	# Assert
	assert_str(ohne_stand.status).is_equal(KontrollVerwaltung.STATUS_NICHT_ERMITTELT)
	assert_str(_nachweis.nicht_ermittelt_aufrufe[0]["grund"]).is_equal(KontrollVerwaltung.GRUND_ZWISCHENSTAND_FEHLT)
	assert_object(_verwaltung.versuch_starten(T + 500, 7, _v.log)).is_null()
	assert_int(ohne_stand.versuche).is_equal(0)
	var offen: KontrollAuftrag = _auftrag(T, 1, false)
	_verwaltung.zwischenstand_anlegen(_fork(), 0)
	_verwaltung.auftrag_ablegen(offen)
	assert_object(_verwaltung.versuch_starten(T, 1, _v.log)).is_null()
	assert_int(offen.versuche).is_equal(0)
	assert_str(offen.status).is_equal(KontrollVerwaltung.STATUS_OFFEN)
	# Story 069 AC-3: Ohne gezählten Versuch kein kontrolle_gestartet.
	assert_array(_nachweis.gestartet_aufrufe).is_empty()


# Ein Versuch rechnet auf einer Kopie: der Zwischenstand bleibt danach unverändert.
func test_versuch_rechnet_auf_kopie_zwischenstand_bleibt_unberuehrt() -> void:
	# Arrange
	_verwaltung.zwischenstand_anlegen(_fork(), _v.log.groesse())
	var id1: int = _eingriff()
	_v.lauf.bis(T + 60)
	_verwaltung.auftrag_ablegen(_auftrag(T, id1))
	var vorher: Array[int] = _verwaltung.abdruck()
	# Act
	var verlauf: Kontrollverlauf = _verwaltung.versuch_starten(T, id1, _v.log)
	assert_bool(verlauf.rechnen(_halt(T + 50))).is_true()
	# Assert
	assert_int(verlauf.fork().spielzeit_s()).is_equal(T + 50)
	assert_array(_verwaltung.abdruck()).is_equal(vorher)


# AC-48 (Teil der Zwischenstände): Die Verwaltung nimmt nur Klasse-A-Schwellen; eine geänderte
# Klasse-B-Datei ändert den Abdruck nicht, ein geänderter Spielzustand schon (Gegenprobe).
# Die Kern-Ebene (Prüfsumme, Regeldaten-Version) belegt simulationskern/story-032.
func test_ac48_geaenderte_klasse_b_aendert_abdruck_der_zwischenstaende_nicht() -> void:
	# Arrange
	_fenster(T, 1)
	_fenster(T + 100, 2)
	var vorher: Array[int] = _verwaltung.abdruck()
	var geaendert: Dictionary = _regeln()
	for schluessel: String in geaendert["klasse_b"]:
		geaendert["klasse_b"][schluessel] = str(_ganzzahl(geaendert["klasse_b"][schluessel]) + 1)
	# Act: neue Verwaltung nur aus Klasse A der geänderten Datei, gleiche Forks
	var neu: KontrollVerwaltung = KontrollVerwaltung.new(_ganzzahl(geaendert["klasse_a"]["zwischenstand_max"]),
			_ganzzahl(geaendert["klasse_a"]["kontroll_versuche_max"]), _nachweis)
	_v.lauf.bis(T + 100)
	var fork_alt: KernFork = KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ, _v)
	neu.zwischenstand_anlegen(fork_alt, 0)
	# Assert
	assert_int(_ganzzahl(geaendert["klasse_b"]["journal_frist_ms"])).is_not_equal(2000)
	assert_array(_verwaltung.abdruck()).is_equal(vorher)
	assert_int(neu.abdruck()[2]).is_equal(_verwaltung.abdruck()[5])
	_dienst.kommando_senden(_eingriff_kommando())
	var fork_neu: KernFork = _fork()
	assert_int(fork_neu.zustand_pruefsumme()).is_not_equal(fork_alt.zustand_pruefsumme())


func _eingriff_kommando() -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = ART_AKTION
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	return k
