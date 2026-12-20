## Prüft Budget und Rangfolge der Prognose im Planer (Prognose Story 012; GDD Regel 11, AC-29, AC-46, AC-52; Kern Regel 25,
## ADR-0006 §1, ADR-0001 Entscheidung 3). Nur Zählungen und Fakes: keine Wanduhr, kein echter Kern, keine Datei.
extends GdUnitTestSuite

const SCHEIBE_US: int = 8667
const FRAME_US: int = 16667
const KONTROLL_ANTEIL: int = 25
const SCHEIBEN: int = 60
## Kosten eines Ereignisses der Doubles; ihr Rechner endet erst danach (Ereignisrand), `c_max_us` ist dieser Wert.
const EREIGNIS_US: int = 500
const C_MAX_US: int = 500


## Zeichnet Aufrufe in ein gemeinsames Protokoll auf und rechnet in Ereignissen zu [constant EREIGNIS_US]: Er endet an einem
## Ereignisrand und überschreitet das Budget damit um weniger als ein Ereignis.
class Zaehler extends RechenPlaner.PrognoseRechner:
	var name: StringName = &""
	var protokoll: Array[StringName] = []
	var arbeit: bool = true
	var angezeigt: bool = true
	## Budgets, mit denen der Rechner aufgerufen wurde.
	var budgets: Array[int] = []
	## Roher Verbrauch je Aufruf (vor der Begrenzung durch den Planer).
	var roh_verbrauch: Array[int] = []
	var verworfen: bool = false

	func _init(name_: StringName, protokoll_: Array[StringName]) -> void:
		name = name_
		protokoll = protokoll_

	func hat_arbeit() -> bool:
		return arbeit and not verworfen

	func erstanzeige() -> bool:
		return angezeigt

	func verwerfen() -> void:
		verworfen = true

	func rechnen(budget_us: int) -> int:
		protokoll.append(name)
		budgets.append(budget_us)
		var verbraucht: int = 0
		while verbraucht < budget_us:
			verbraucht += EREIGNIS_US
		roh_verbrauch.append(verbraucht)
		return verbraucht

	func summe() -> int:
		var s: int = 0
		for b: int in budgets:
			s += b
		return s


func _planer(scheibe: FakeScheibe = null) -> RechenPlaner:
	return RechenPlaner.new(scheibe if scheibe != null else FakeScheibe.new(SCHEIBE_US), KONTROLL_ANTEIL)


# --- AC-1 ---------------------------------------------------------------------------------------------------------------

func test_abschluesse_aelteste_id_zuerst_dann_der_sichtbare_lauf() -> void:
	var folge: Array[StringName] = []
	var lauf: Zaehler = Zaehler.new(&"lauf", folge)
	var a5: Sparsam = Sparsam.new(&"abschluss_5", folge, 1000)
	var a7: Sparsam = Sparsam.new(&"abschluss_7", folge, 1000)
	var verbund: PrognoseRechnerVerbund = PrognoseRechnerVerbund.new(lauf)
	# Absichtlich in umgekehrter Reihenfolge angemeldet: die Eingriffs-ID entscheidet, nicht die Anmeldung.
	verbund.abschluss_setzen(7, a7)
	verbund.abschluss_setzen(5, a5)
	var planer: RechenPlaner = _planer()
	planer.prognose_setzen(verbund)
	planer.durchlauf(KernZustand.LIVE, true)
	assert_array(folge).is_equal([&"abschluss_5", &"abschluss_7", &"lauf"] as Array[StringName])
	# Die Scheibe von 8 667 µs wird nie überboten: jeder bekommt, was der vorige übrig lässt.
	assert_int(a5.budgets[0]).is_equal(SCHEIBE_US)
	assert_int(a7.budgets[0]).is_equal(SCHEIBE_US - 1000)
	assert_int(lauf.budgets[0]).is_equal(SCHEIBE_US - 2000)


func test_ein_abschluss_der_wenig_braucht_laesst_den_rest_dem_naechsten() -> void:
	var folge: Array[StringName] = []
	var lauf: Zaehler = Zaehler.new(&"lauf", folge)
	var a5: Sparsam = Sparsam.new(&"abschluss_5", folge, 1000)
	var a7: Zaehler = Zaehler.new(&"abschluss_7", folge)
	var verbund: PrognoseRechnerVerbund = PrognoseRechnerVerbund.new(lauf)
	verbund.abschluss_setzen(5, a5)
	verbund.abschluss_setzen(7, a7)
	verbund.rechnen(SCHEIBE_US)
	assert_array(folge).is_equal([&"abschluss_5", &"abschluss_7"] as Array[StringName])
	assert_int(a5.budgets[0]).is_equal(SCHEIBE_US)
	assert_int(a7.budgets[0]).is_equal(SCHEIBE_US - 1000)


func test_ein_abschluss_der_das_budget_verbraucht_laesst_dem_lauf_nichts() -> void:
	var folge: Array[StringName] = []
	var lauf: Zaehler = Zaehler.new(&"lauf", folge)
	var a5: Zaehler = Zaehler.new(&"abschluss_5", folge)
	var verbund: PrognoseRechnerVerbund = PrognoseRechnerVerbund.new(lauf)
	verbund.abschluss_setzen(5, a5)
	verbund.rechnen(SCHEIBE_US)
	assert_array(folge).is_equal([&"abschluss_5"] as Array[StringName])


func test_ausserhalb_von_live_und_ohne_budget_rechnet_die_prognose_nicht() -> void:
	var folge: Array[StringName] = []
	var lauf: Zaehler = Zaehler.new(&"lauf", folge)
	var a5: Zaehler = Zaehler.new(&"abschluss_5", folge)
	var verbund: PrognoseRechnerVerbund = PrognoseRechnerVerbund.new(lauf)
	verbund.abschluss_setzen(5, a5)
	var planer: RechenPlaner = _planer()
	planer.prognose_setzen(verbund)
	# Nachholen und Budget 0 teilen der Prognose nichts zu.
	planer.durchlauf(KernZustand.NACHHOLEN, true)
	assert_array(folge).is_empty()
	var leer: RechenPlaner = _planer(FakeScheibe.new(0))
	leer.prognose_setzen(verbund)
	leer.durchlauf(KernZustand.LIVE, true)
	assert_array(folge).is_empty()


func test_abschluss_ohne_arbeit_wird_uebersprungen_und_bei_gleicher_id_ersetzt() -> void:
	var folge: Array[StringName] = []
	var lauf: Zaehler = Zaehler.new(&"lauf", folge)
	var fertig: Zaehler = Zaehler.new(&"abschluss_5", folge)
	fertig.arbeit = false
	var a7: Sparsam = Sparsam.new(&"abschluss_7", folge, 100)
	var verbund: PrognoseRechnerVerbund = PrognoseRechnerVerbund.new(lauf)
	verbund.abschluss_setzen(5, fertig)
	verbund.abschluss_setzen(7, a7)
	verbund.rechnen(SCHEIBE_US)
	assert_array(folge).is_equal([&"abschluss_7", &"lauf"] as Array[StringName])
	var neu: Sparsam = Sparsam.new(&"abschluss_7_neu", folge, 100)
	verbund.abschluss_setzen(7, neu)
	assert_int(verbund.abschluss_zahl()).is_equal(2)
	verbund.abschluss_entfernen(5)
	assert_int(verbund.abschluss_zahl()).is_equal(1)
	assert_array(verbund.abschluss_ids()).is_equal([7] as Array[int])


func test_verwerfen_trifft_lauf_und_alle_abschluesse() -> void:
	var folge: Array[StringName] = []
	var lauf: Zaehler = Zaehler.new(&"lauf", folge)
	var a5: Zaehler = Zaehler.new(&"abschluss_5", folge)
	var verbund: PrognoseRechnerVerbund = PrognoseRechnerVerbund.new(lauf)
	verbund.abschluss_setzen(5, a5)
	var planer: RechenPlaner = _planer()
	planer.prognose_setzen(verbund)
	planer.durchlauf(KernZustand.NACHHOLEN, true)
	assert_bool(lauf.verworfen).is_true()
	assert_bool(a5.verworfen).is_true()
	assert_bool(verbund.hat_arbeit()).is_false()


# --- Erstanzeige ---------------------------------------------------------------------------------------------------------

func test_erstanzeige_je_lauf_neuer_lauf_hat_wieder_das_ganze_restbudget() -> void:
	var folge: Array[StringName] = []
	var lauf: Zaehler = Zaehler.new(&"lauf", folge)
	var verbund: PrognoseRechnerVerbund = PrognoseRechnerVerbund.new(lauf)
	lauf.angezeigt = true
	assert_bool(verbund.erstanzeige()).is_true()
	# Nach einem Neustart steht der Lauf wieder vor seiner ersten Stufe: Der Verbund meldet das weiter.
	lauf.angezeigt = false
	assert_bool(verbund.erstanzeige()).is_false()


func test_erstanzeige_nur_abschluesse_ohne_arbeit_im_lauf_gilt_sofort() -> void:
	var folge: Array[StringName] = []
	var lauf: Zaehler = Zaehler.new(&"lauf", folge)
	lauf.arbeit = false
	lauf.angezeigt = false
	var a5: Zaehler = Zaehler.new(&"abschluss_5", folge)
	var verbund: PrognoseRechnerVerbund = PrognoseRechnerVerbund.new(lauf)
	assert_bool(verbund.erstanzeige()).is_false()
	verbund.abschluss_setzen(5, a5)
	assert_bool(verbund.erstanzeige()).is_true()
	assert_bool(verbund.hat_arbeit()).is_true()


func test_laeuft_ein_lauf_vor_seiner_ersten_stufe_zaehlt_ein_abschluss_nicht_als_erstanzeige() -> void:
	var folge: Array[StringName] = []
	var lauf: Zaehler = Zaehler.new(&"lauf", folge)
	lauf.angezeigt = false
	var verbund: PrognoseRechnerVerbund = PrognoseRechnerVerbund.new(lauf)
	verbund.abschluss_setzen(5, Zaehler.new(&"abschluss_5", folge))
	assert_bool(verbund.erstanzeige()).is_false()


# --- AC-2 ---------------------------------------------------------------------------------------------------------------

func test_kontrolle_vor_der_ersten_stufe_nichts_danach_mindestens_der_anteil() -> void:
	var folge: Array[StringName] = []
	var lauf: Zaehler = Zaehler.new(&"lauf", folge)
	var kontrolle: Zaehler = Zaehler.new(&"kontrolle", folge)
	var planer: RechenPlaner = _planer()
	planer.prognose_setzen(PrognoseRechnerVerbund.new(lauf))
	planer.kontrolle_setzen(kontrolle)
	lauf.angezeigt = false
	for i: int in SCHEIBEN:
		planer.durchlauf(KernZustand.LIVE, true)
	assert_int(kontrolle.summe()).is_equal(0)
	assert_int(lauf.summe()).is_equal(SCHEIBEN * SCHEIBE_US)
	lauf.angezeigt = true
	kontrolle.budgets.clear()
	lauf.budgets.clear()
	for i: int in SCHEIBEN:
		planer.durchlauf(KernZustand.LIVE, true)
	# 25 % von 8 667 µs, aufgerundet je Scheibe: mindestens 2 167 µs; zusammen mindestens 25 % des Restbudgets.
	assert_bool(kontrolle.summe() * 100 >= KONTROLL_ANTEIL * SCHEIBEN * SCHEIBE_US).is_true()
	assert_int(kontrolle.summe() + lauf.summe()).is_equal(SCHEIBEN * SCHEIBE_US)


func test_ohne_offenen_kontrollauftrag_bekommt_die_prognose_das_ganze_restbudget() -> void:
	var folge: Array[StringName] = []
	var lauf: Zaehler = Zaehler.new(&"lauf", folge)
	var kontrolle: Zaehler = Zaehler.new(&"kontrolle", folge)
	kontrolle.arbeit = false
	var planer: RechenPlaner = _planer()
	planer.prognose_setzen(PrognoseRechnerVerbund.new(lauf))
	planer.kontrolle_setzen(kontrolle)
	for i: int in SCHEIBEN:
		planer.durchlauf(KernZustand.LIVE, true)
	assert_int(lauf.summe()).is_equal(SCHEIBEN * SCHEIBE_US)
	assert_int(kontrolle.budgets.size()).is_equal(0)


func test_nur_abschluesse_ohne_sichtbaren_lauf_der_mindestanteil_gilt_sofort() -> void:
	var folge: Array[StringName] = []
	var lauf: Zaehler = Zaehler.new(&"lauf", folge)
	lauf.arbeit = false
	lauf.angezeigt = false
	var a5: Zaehler = Zaehler.new(&"abschluss_5", folge)
	var kontrolle: Zaehler = Zaehler.new(&"kontrolle", folge)
	var verbund: PrognoseRechnerVerbund = PrognoseRechnerVerbund.new(lauf)
	verbund.abschluss_setzen(5, a5)
	var planer: RechenPlaner = _planer()
	planer.prognose_setzen(verbund)
	planer.kontrolle_setzen(kontrolle)
	for i: int in SCHEIBEN:
		planer.durchlauf(KernZustand.LIVE, true)
	assert_bool(kontrolle.summe() * 100 >= KONTROLL_ANTEIL * SCHEIBEN * SCHEIBE_US).is_true()
	assert_bool(a5.summe() > 0).is_true()
	assert_array(folge.slice(0, 2)).is_equal([&"abschluss_5", &"kontrolle"] as Array[StringName])


func test_kein_rechner_ueberschreitet_sein_budget_um_mehr_als_c_max() -> void:
	var folge: Array[StringName] = []
	var lauf: Zaehler = Zaehler.new(&"lauf", folge)
	var a5: Zaehler = Zaehler.new(&"abschluss_5", folge)
	var kontrolle: Zaehler = Zaehler.new(&"kontrolle", folge)
	var verbund: PrognoseRechnerVerbund = PrognoseRechnerVerbund.new(lauf)
	verbund.abschluss_setzen(5, a5)
	var planer: RechenPlaner = _planer()
	planer.prognose_setzen(verbund)
	planer.kontrolle_setzen(kontrolle)
	for i: int in SCHEIBEN:
		planer.durchlauf(KernZustand.LIVE, true)
	for z: Zaehler in [lauf, a5, kontrolle]:
		for i: int in z.budgets.size():
			assert_bool(z.roh_verbrauch[i] <= z.budgets[i] + C_MAX_US).is_true()
			assert_bool(z.roh_verbrauch[i] % EREIGNIS_US == 0).is_true()


# --- AC-3 ---------------------------------------------------------------------------------------------------------------

func test_rangfolge_live_kodieren_prognose_kontrolle_und_prognose_hoechstens_budget_minus_kodieranteil() -> void:
	var folge: Array[StringName] = []
	var live: Sparsam = Sparsam.new(&"live", folge, 1000)
	var kodierer: Zaehler = Zaehler.new(&"kodieren", folge)
	var lauf: Zaehler = Zaehler.new(&"lauf", folge)
	var kontrolle: Zaehler = Zaehler.new(&"kontrolle", folge)
	var planer: RechenPlaner = _planer()
	planer.live_setzen(live)
	planer.kodierer_setzen(kodierer, 20)
	planer.prognose_setzen(PrognoseRechnerVerbund.new(lauf))
	planer.kontrolle_setzen(kontrolle)
	planer.durchlauf(KernZustand.LIVE, true)
	assert_array(folge).is_equal([&"live", &"kodieren", &"lauf", &"kontrolle"] as Array[StringName])
	var kodier_us: int = SCHEIBE_US * 20 / 100
	# Der Hauptverlauf rechnet mit dem Rest; der Kodierer erhält seinen Anteil.
	assert_int(live.budgets[0]).is_equal(SCHEIBE_US - kodier_us)
	assert_int(kodierer.budgets[0]).is_equal(kodier_us)
	# Die Prognose erhält höchstens das Budget abzüglich des zurückbehaltenen Anteils.
	assert_bool(lauf.budgets[0] <= SCHEIBE_US - kodier_us).is_true()
	assert_int(lauf.budgets[0] + kontrolle.budgets[0]).is_equal(SCHEIBE_US - 1000 - kodier_us)


func test_ohne_arbeit_im_kodierer_rechnet_die_prognose_wie_zuvor() -> void:
	var folge: Array[StringName] = []
	var kodierer: Zaehler = Zaehler.new(&"kodieren", folge)
	kodierer.arbeit = false
	var lauf: Zaehler = Zaehler.new(&"lauf", folge)
	var planer: RechenPlaner = _planer()
	planer.kodierer_setzen(kodierer, 20)
	planer.prognose_setzen(PrognoseRechnerVerbund.new(lauf))
	planer.durchlauf(KernZustand.LIVE, true)
	assert_array(folge).is_equal([&"lauf"] as Array[StringName])
	assert_int(lauf.budgets[0]).is_equal(SCHEIBE_US)


# --- AC-4 ---------------------------------------------------------------------------------------------------------------

func test_lauf_rechenzeit_platzhalter_gdd_ac_46() -> void:
	assert_int(PrognoseLaufRechenzeit.lauf_us(3, 3600, 10000, 11574)).is_equal(206664)
	assert_int(PrognoseLaufRechenzeit.bilder(206664, SCHEIBE_US)).is_equal(24)
	assert_int(PrognoseLaufRechenzeit.lauf_wand_us(3, 3600, 10000, 11574, SCHEIBE_US, FRAME_US)).is_equal(24 * FRAME_US)
	assert_int(PrognoseLaufRechenzeit.lauf_us(3, 172800, 10000, 11574)).is_equal(8039948)
	assert_int(PrognoseLaufRechenzeit.bilder(8039948, SCHEIBE_US)).is_equal(928)


func test_lauf_rechenzeit_spike_werte_gdd_ac_46() -> void:
	assert_int(PrognoseLaufRechenzeit.lauf_us(3, 3600, 561, 2407)).is_equal(36904)
	assert_int(PrognoseLaufRechenzeit.bilder(36904, SCHEIBE_US)).is_equal(5)
	assert_int(PrognoseLaufRechenzeit.lauf_us(3, 172800, 561, 2407)).is_equal(1665964)
	assert_int(PrognoseLaufRechenzeit.bilder(1665964, SCHEIBE_US)).is_equal(193)
	assert_int(PrognoseLaufRechenzeit.lauf_wand_us(3, 172800, 561, 2407, SCHEIBE_US, FRAME_US)).is_equal(193 * FRAME_US)


func test_lauf_rechenzeit_rundet_halbe_weg_von_null_nicht_ab() -> void:
	# 172 800 · 2 407 / 1 000 = 415 929,6 rundet auf 415 930 (Abschneiden gäbe 1 665 960 statt 1 665 964).
	assert_int(PrognoseLaufRechenzeit.lauf_us(1, 172800, 0, 2407)).is_equal(2 * 415930)


func test_lauf_rechenzeit_ungueltige_eingaben_geben_null_statt_negativ() -> void:
	assert_int(PrognoseLaufRechenzeit.lauf_us(0, 3600, 10000, 11574)).is_equal(0)
	assert_int(PrognoseLaufRechenzeit.bilder(100, 0)).is_equal(0)
	assert_int(PrognoseLaufRechenzeit.bilder(0, SCHEIBE_US)).is_equal(0)


## Verbraucht höchstens [member verbrauch_us] je Aufruf.
class Sparsam extends Zaehler:
	var verbrauch_us: int = 0

	func _init(name_: StringName, protokoll_: Array[StringName], verbrauch_us_: int) -> void:
		super(name_, protokoll_)
		verbrauch_us = verbrauch_us_

	func rechnen(budget_us: int) -> int:
		protokoll.append(name)
		budgets.append(budget_us)
		roh_verbrauch.append(verbrauch_us)
		return verbrauch_us
