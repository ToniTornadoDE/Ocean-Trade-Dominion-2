## Prüft FakeUhr, FakeScheibe und FakeSichtbarkeit (Story 009, ADR-0008 §3):
## ein Test je Modus, damit ein Fehler im Fake nicht als Kernfehler gelesen wird.
extends GdUnitTestSuite

const GUELTIG_S: int = 1_700_000_000
const SPRUNG_S: int = 60
const ZU_GROSS_S: int = 8589934592 # 2^33
const UNGUELTIG_NEGATIV_S: int = -1
const BUDGET_US: int = 4000
const JE_AUFRUF_US: int = 250
const JE_EREIGNIS_US: int = 40


## Sammelt gemeldete Sichtbarkeitswerte, wie es ein Kern-Empfänger täte.
class Empfaenger extends RefCounted:
	var werte: Array[bool] = []

	func sichtbarkeit_setzen(sichtbar: bool) -> void:
		werte.append(sichtbar)


# --- FakeUhr ---

func test_fake_uhr_gesetzte_sekunde_wird_geliefert() -> void:
	var uhr: FakeUhr = FakeUhr.new(GUELTIG_S)
	assert_int(uhr.jetzt_s()).is_equal(GUELTIG_S)
	assert_int(uhr.jetzt_s()).is_equal(GUELTIG_S)
	assert_int(uhr.aufrufe()).is_equal(2)


func test_fake_uhr_springt_vorwaerts_und_rueckwaerts() -> void:
	var uhr: FakeUhr = FakeUhr.new(GUELTIG_S)
	uhr.vorwaerts(SPRUNG_S)
	assert_int(uhr.jetzt_s()).is_equal(GUELTIG_S + SPRUNG_S)
	uhr.rueckwaerts(2 * SPRUNG_S)
	assert_int(uhr.jetzt_s()).is_equal(GUELTIG_S - SPRUNG_S)


func test_fake_uhr_ungueltige_werte_werden_unveraendert_geliefert() -> void:
	var uhr: FakeUhr = FakeUhr.new()
	uhr.setzen(UNGUELTIG_NEGATIV_S)
	assert_int(uhr.jetzt_s()).is_equal(-1)
	uhr.setzen(ZU_GROSS_S)
	assert_int(uhr.jetzt_s()).is_equal(ZU_GROSS_S)


func test_fake_uhr_ist_uhr_port() -> void:
	var uhr: UhrPort = FakeUhr.new()
	assert_bool(uhr is UhrPort).is_true()


# --- FakeScheibe ---

func test_fake_scheibe_budget_ist_fest() -> void:
	var scheibe: FakeScheibe = FakeScheibe.new(BUDGET_US, JE_AUFRUF_US)
	scheibe.messen_us()
	scheibe.ereignis_melden(3)
	assert_int(scheibe.budget_us()).is_equal(BUDGET_US)


func test_fake_scheibe_zeit_waechst_je_aufruf() -> void:
	var scheibe: FakeScheibe = FakeScheibe.new(BUDGET_US, JE_AUFRUF_US)
	assert_int(scheibe.messen_us()).is_equal(JE_AUFRUF_US)
	assert_int(scheibe.messen_us()).is_equal(2 * JE_AUFRUF_US)


func test_fake_scheibe_zeit_waechst_je_ereignis() -> void:
	var scheibe: FakeScheibe = FakeScheibe.new(BUDGET_US, 0, JE_EREIGNIS_US)
	scheibe.ereignis_melden(7)
	assert_int(scheibe.messen_us()).is_equal(7 * JE_EREIGNIS_US)


func test_fake_scheibe_drosselung_ist_einstellbar() -> void:
	var scheibe: FakeScheibe = FakeScheibe.new()
	assert_bool(scheibe.gedrosselt()).is_false()
	scheibe.gedrosselt_setzen(true)
	assert_bool(scheibe.gedrosselt()).is_true()
	scheibe.gedrosselt_setzen(false)
	assert_bool(scheibe.gedrosselt()).is_false()


func test_fake_scheibe_zwei_laeufe_enden_an_denselben_ereignissen() -> void:
	var a: Array[int] = _ereignisse_bis_budget_aus()
	var b: Array[int] = _ereignisse_bis_budget_aus()
	assert_array(a).is_equal(b)
	# Nach n Ereignissen und n+1 Messungen sind 250*(n+1)+40*n-250 us vergangen: n=13 -> 4020 >= 4000.
	assert_int(a.size()).is_equal(13)


func test_fake_scheibe_zuruecksetzen_beginnt_bei_null() -> void:
	var scheibe: FakeScheibe = FakeScheibe.new(BUDGET_US, JE_AUFRUF_US)
	scheibe.messen_us()
	scheibe.zuruecksetzen()
	assert_int(scheibe.messen_us()).is_equal(JE_AUFRUF_US)


## Verarbeitet Ereignisse, bis die Scheibe ihr Budget verbraucht hat; liefert die Ereignisnummern.
func _ereignisse_bis_budget_aus() -> Array[int]:
	var scheibe: FakeScheibe = FakeScheibe.new(BUDGET_US, JE_AUFRUF_US, JE_EREIGNIS_US)
	var start_us: int = scheibe.messen_us()
	var verarbeitet: Array[int] = []
	while scheibe.messen_us() - start_us < scheibe.budget_us():
		scheibe.ereignis_melden()
		verarbeitet.append(verarbeitet.size() + 1)
	return verarbeitet


# --- FakeSichtbarkeit ---

func test_fake_sichtbarkeit_speist_versteckt_und_sichtbar_ein() -> void:
	var empfaenger: Empfaenger = Empfaenger.new()
	var fake: FakeSichtbarkeit = FakeSichtbarkeit.new(empfaenger.sichtbarkeit_setzen)
	fake.versteckt_melden()
	fake.sichtbar_melden()
	assert_array(empfaenger.werte).is_equal([false, true])
	assert_array(fake.verlauf()).is_equal([false, true])


func test_fake_sichtbarkeit_ohne_empfaenger_merkt_nur_den_verlauf() -> void:
	var fake: FakeSichtbarkeit = FakeSichtbarkeit.new()
	fake.versteckt_melden()
	assert_array(fake.verlauf()).is_equal([false])


func test_fake_sichtbarkeit_binden_ersetzt_den_empfaenger() -> void:
	var erster: Empfaenger = Empfaenger.new()
	var zweiter: Empfaenger = Empfaenger.new()
	var fake: FakeSichtbarkeit = FakeSichtbarkeit.new(erster.sichtbarkeit_setzen)
	fake.binden(zweiter.sichtbarkeit_setzen)
	fake.sichtbar_melden()
	assert_array(erster.werte).is_empty()
	assert_array(zweiter.werte).is_equal([true])
