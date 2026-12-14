## Nachweis-Vorlauf und Fensterende (Story 040): AC-82 (Vorlauf im Nachholen am [RechenPlaner]) und AC-70
## (Hauptwert an t0 + fenster_max_s). Die Wanduhr ist eine [FakeScheibe]: Ein Kontrollverlauf kostet
## je Halt-Meldung [constant VERLAUF_US], gezählt statt gemessen. Der Hauptverlauf rechnet als Zählrechner
## [constant S_JE_US] Spielsekunden je angebotener Mikrosekunde; die Verdrahtung in den Kern gehört zu 050.
extends GdUnitTestSuite

const T: int = 100000
const BUDGET_US: int = 1000
const VORLAUF_ANTEIL: int = 50
const KONTINGENT_US: int = 2000
const VERLAUF_US: int = 200
const NACHHOLEN_S: int = 100000
const S_JE_US: int = 1
const FENSTER_ENDE_B_S: int = 1000

var _a: FensterAufbau
var _wand: FakeScheibe
var _messung: FakeScheibe
var _planer: RechenPlaner
var _vorlauf: NachweisVorlauf
var _haupt: HauptRechner
var _spaeter: int
var _fenster_b: Array[KontrollAuftrag] = []


## Hauptverlauf im Nachholen: rechnet [constant S_JE_US] Sekunden je Mikrosekunde bis zur Zielzeit und
## setzt die Halte des zweiten Fensters, sobald seine Zielzeit erreicht ist.
class HauptRechner extends RechenPlaner.Rechner:
	var verlauf: KernFork.Verlauf
	var ziel_s: int = 0
	var halte: Array[KontrollAuftrag] = []
	var halt_s: int = 0

	func hat_arbeit() -> bool:
		return verlauf.spielzeit.sekunden() < ziel_s

	func rechnen(budget_us: int) -> int:
		var neu: int = mini(ziel_s, verlauf.spielzeit.sekunden() + budget_us * S_JE_US)
		verlauf.lauf.bis(neu)
		if neu >= halt_s:
			for auftrag: KontrollAuftrag in halte:
				if auftrag.halt == null:
					auftrag.halt = HaltMarke.new()
					auftrag.halt.t_s = halt_s
		return budget_us


func before_test() -> void:
	_a = FensterAufbau.bauen(T)
	_wand = FakeScheibe.new(BUDGET_US, 0, 0)
	_messung = FakeScheibe.new(BUDGET_US, 0, VERLAUF_US)
	_a.nachweis.kontrolle_hook = func() -> void: _messung.ereignis_melden(1)


# Zwei Besuche mit je einem Eingriff: zwei Zwischenstände, Fenster A endet mit dem Eingriff von B.
# Je Fenster drei Aufträge (Eingriffe 1 und 2, dazu der Verlauf ohne alle); die von A sind sofort fällig,
# die von B werden es, sobald der Hauptverlauf FENSTER_ENDE_B_S nach Beginn von B erreicht.
func _aufbauen(kontingent_us: int) -> void:
	_a.besuch.oeffnen_feststellen(T)
	assert_bool(_a.zwischenstand.senden(FensterAufbau.kommando(true), T).angenommen).is_true()
	_spaeter = T + _a.b[&"besuch_pause_s"]
	_a.zwischenstand.rechnen_bis(_spaeter)
	assert_bool(_a.besuch.oeffnen_feststellen(_spaeter)).is_true()
	assert_bool(_a.zwischenstand.senden(FensterAufbau.kommando(true), _spaeter).angenommen).is_true()
	_haupt = HauptRechner.new()
	_haupt.verlauf = _a.verlauf
	_haupt.ziel_s = _spaeter + NACHHOLEN_S
	_haupt.halt_s = _spaeter + FENSTER_ENDE_B_S
	for t_z: int in [T, _spaeter]:
		for eingriff: int in [1, 2, Kennungen.KEIN_EINGRIFF]:
			var auftrag: KontrollAuftrag = KontrollAuftrag.new()
			auftrag.t_z = t_z
			auftrag.eingriff_id = eingriff
			if t_z == T:
				auftrag.halt = HaltMarke.new()
				auftrag.halt.t_s = _spaeter
			else:
				_haupt.halte.append(auftrag)
			_a.verwaltung.auftrag_ablegen(auftrag)
	_planer = RechenPlaner.new(_wand, 25)
	_planer.live_setzen(_haupt)
	_vorlauf = NachweisVorlauf.new(_a.verwaltung, _a.verlauf.log, _messung, kontingent_us)
	_vorlauf.oeffnen()
	_planer.vorlauf_setzen(_vorlauf, VORLAUF_ANTEIL)


# Nachholen bis zum Übergang nach Live; gibt die Zahl der Durchläufe zurück.
func _nachholen() -> int:
	var durchlaeufe: int = 0
	while _haupt.hat_arbeit():
		_planer.durchlauf(KernZustand.NACHHOLEN, true)
		durchlaeufe += 1
		assert_int(durchlaeufe).is_less(10000)
	return durchlaeufe


func _summe() -> int:
	return KernFork.erzeugen(&"summe", KernFork.KEIN_ERSATZ, _a.verlauf).zustand_pruefsumme()


# Lauf ohne Vorlauf: Kontingent 0.
func _lauf_ohne_vorlauf() -> Dictionary:
	var ohne: FensterAufbau = FensterAufbau.bauen(T)
	var vorher: FensterAufbau = _a
	_a = ohne
	_a.nachweis.kontrolle_hook = func() -> void: _messung.ereignis_melden(1)
	_aufbauen(0)
	var n: int = _nachholen()
	var ergebnis: Dictionary = {"n": n, "summe": _summe(), "halte": _a.nachweis.halt_aufrufe.size()}
	_a = vorher
	return ergebnis


# AC-82: alle sechs Ergebnisse stehen beim Übergang bereit, Live kommt höchstens um das Kontingent plus
# einen Durchlauf später, und die Prüfsumme des Hauptverlaufs gleicht dem Lauf ohne Vorlauf.
func test_ac82_alle_sechs_ergebnisse_beim_uebergang_und_live_hoechstens_kontingent_plus_durchlauf_spaeter() -> void:
	var ohne: Dictionary = _lauf_ohne_vorlauf()
	_a = FensterAufbau.bauen(T)
	_a.nachweis.kontrolle_hook = func() -> void: _messung.ereignis_melden(1)
	_aufbauen(KONTINGENT_US)
	assert_int(6 * VERLAUF_US).is_less(KONTINGENT_US)
	var n: int = _nachholen()
	assert_int(_a.nachweis.halt_aufrufe.size()).is_equal(6)
	assert_int(_vorlauf.fertige()).is_equal(6)
	assert_bool(_vorlauf.hat_arbeit()).is_false()
	assert_int((n - int(ohne["n"])) * BUDGET_US).is_less_equal(KONTINGENT_US + BUDGET_US)
	assert_int(_summe()).is_equal(int(ohne["summe"]))
	assert_int(_vorlauf.verbraucht_us()).is_equal(6 * VERLAUF_US)


# AC-82: Je Durchlauf bekommt der Vorlauf höchstens den Anteil des Budgets; der Hauptverlauf erhält den Rest.
func test_ac82_vorlauf_erhaelt_je_durchlauf_hoechstens_den_anteil() -> void:
	_aufbauen(KONTINGENT_US)
	var vorher_s: int = _a.verlauf.spielzeit.sekunden()
	_planer.durchlauf(KernZustand.NACHHOLEN, true)
	# Drei Verläufe rechnen (200, 400, 600 us; der dritte beginnt unter 500), der Planer begrenzt auf 500.
	assert_int(_a.verlauf.spielzeit.sekunden() - vorher_s).is_equal((BUDGET_US - BUDGET_US * VORLAUF_ANTEIL / 100) * S_JE_US)


# AC-82: Das Kontingent deckelt den Vorlauf je Öffnen; danach erhält der Hauptverlauf das ganze Budget.
func test_ac82_kontingent_deckelt_den_vorlauf_und_gibt_das_ganze_budget_zurueck() -> void:
	_aufbauen(300)
	_planer.durchlauf(KernZustand.NACHHOLEN, true)
	assert_int(_vorlauf.fertige()).is_equal(2)
	assert_bool(_vorlauf.hat_arbeit()).is_false()
	var vorher_s: int = _a.verlauf.spielzeit.sekunden()
	_planer.durchlauf(KernZustand.NACHHOLEN, true)
	assert_int(_a.verlauf.spielzeit.sekunden() - vorher_s).is_equal(BUDGET_US * S_JE_US)
	assert_int(_vorlauf.fertige()).is_equal(2)


# Gegenprobe: nachweis_vorlauf_us = 0 schaltet den Vorlauf ab: kein Ergebnis beim Übergang, gleiche Prüfsumme.
func test_ac82_kontingent_null_schaltet_den_vorlauf_ab_und_die_pruefsumme_bleibt() -> void:
	var mit: Dictionary = {}
	_aufbauen(KONTINGENT_US)
	var n_mit: int = _nachholen()
	mit = {"n": n_mit, "summe": _summe()}
	_a = FensterAufbau.bauen(T)
	_a.nachweis.kontrolle_hook = func() -> void: _messung.ereignis_melden(1)
	_aufbauen(0)
	var n: int = _nachholen()
	assert_int(_a.nachweis.halt_aufrufe.size()).is_equal(0)
	assert_int(n).is_equal(NACHHOLEN_S / (BUDGET_US * S_JE_US))
	assert_int(_summe()).is_equal(int(mit["summe"]))


# Bei gedrosselt ruht der Vorlauf: kein Verlauf, das ganze Budget geht an den Hauptverlauf.
func test_vorlauf_ruht_bei_gedrosselt() -> void:
	_aufbauen(KONTINGENT_US)
	_wand.gedrosselt_setzen(true)
	_planer.durchlauf(KernZustand.NACHHOLEN, true)
	assert_int(_vorlauf.fertige()).is_equal(0)
	assert_int(_a.nachweis.halt_aufrufe.size()).is_equal(0)


# In Live rechnet der Vorlauf nicht (vorlauf_anteil gilt nur im Nachholen).
func test_vorlauf_rechnet_nur_im_nachholen() -> void:
	_aufbauen(KONTINGENT_US)
	_planer.durchlauf(KernZustand.LIVE, true)
	assert_int(_vorlauf.fertige()).is_equal(0)


# AC-70: Der Hauptwert wird an t0 + fenster_max_s gesichert, nachdem alle Ereignisse und Kommandos dieser
# Sekunde gelaufen sind; das Öffnen ändert ihn nicht; eine danach geänderte Klasse-B-Datei verschiebt die Grenze nicht.
func test_ac70_hauptwert_an_t0_plus_fenster_max_nach_den_kommandos_der_sekunde() -> void:
	var max_s: int = _a.b[&"fenster_max_s"]
	_a.besuch.oeffnen_feststellen(T)
	assert_bool(_a.zwischenstand.senden(FensterAufbau.kommando(true), T).angenommen).is_true()
	var grenze: int = T + max_s
	var wert_vor: int = _a.wert()
	# Ein Kommando kurz vor der Grenze gehört noch zum gesicherten Hauptwert.
	_a.zwischenstand.rechnen_bis(grenze - 1)
	assert_bool(_a.zwischenstand.senden(FensterAufbau.kommando(false), grenze - 1).angenommen).is_true()
	_a.nachweis.aufrufe.clear()
	# Klasse-B-Datei ändert sich nach dem Anlegen: neuer Ablauf mit anderem Wert, gleiches Fenster.
	_a.zwischenstand = ZwischenstandAblauf.new(_a.verlauf, _a.dienst, _a.verwaltung, _a.nachweis,
			LesesichtRegister.new(), _a.besuch, _a.fenster, 100)
	var neun_tage_s: int = 9 * 86400
	var wert_oeffnen: int = _a.wert()
	assert_bool(_a.zwischenstand.rechnen_bis(T + neun_tage_s)).is_true()
	assert_array(_a.nachweis.aufrufe).contains_exactly(["fensterende:%d:-1" % grenze])
	assert_int(_a.nachweis.fensterende_wert).is_equal(wert_vor + 1)
	assert_int(_a.nachweis.fensterende_wert).is_equal(wert_oeffnen)
	assert_int(_a.fenster.t_ende()).is_equal(grenze)
	assert_int(_a.verlauf.spielzeit.sekunden()).is_equal(T + neun_tage_s)
