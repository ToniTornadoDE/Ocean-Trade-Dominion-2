## Rechenbudget der KI (Story ki/018, AC-44, Verdrahtung von AC-45; TR-ki-009, TR-ki-004). Der echte Kern zählt je Zug die
## Aufrufe `kommando_pruefen` und `kauf_vorpruefen` (Seams `lage_beobachter` und `aufruf_beobachter`) über `KI-Kette`,
## `KI-Lauf`, `IN` und `KI-Voll`; die Kostensonde des Messbaus erfasst die Art `ki_zug`. Der Test prüft Zählungen und
## Zustände, nie eine Zeit: Zeiten der Wanduhr sind nur Hinweise (ADR-0008 §7). Das Gerät (iPhone, Web-Build) ist nicht
## gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen (Open Question 9 bleibt offen).
extends GdUnitTestSuite

const Szenarien := preload("res://tests/fixtures/ki-reederei/ki_szenarien.gd")
const Voll := preload("res://tests/fixtures/ki-reederei/ki_voll.gd")

const ART: StringName = KiReederei.EREIGNIS_ZUG
const KOMMANDO: StringName = &"kommando_pruefen"
const VORPRUEFEN: StringName = &"kauf_vorpruefen"
const PRUEFEN_MAX: int = 8
const VORPRUEFEN_MAX: int = 4


## Zählt je Zug die beiden Aufrufarten; ein Zug beginnt mit dem Lagebild.
class ZugZaehler:
	extends RefCounted
	var zuege: int = 0
	var pruefen: Array[int] = []
	var vor: Array[int] = []

	func anbinden(ki: KiReederei) -> void:
		ki.lage_beobachter = func(_b: int, _lage: KiLage) -> void:
			zuege += 1
			pruefen.append(0)
			vor.append(0)
		ki.aufruf_beobachter = func(_b: int, name: StringName, _a: Array) -> void:
			if name == KOMMANDO:
				pruefen[zuege - 1] += 1
			elif name == VORPRUEFEN:
				vor[zuege - 1] += 1

	func max_pruefen() -> int:
		return pruefen.max() if not pruefen.is_empty() else 0

	func max_vor() -> int:
		return vor.max() if not vor.is_empty() else 0

	func summe_vor() -> int:
		var n: int = 0
		for v: int in vor:
			n += v
		return n


## Register des Laufs, das die Lesezugriffe der KI je Sicht zählt; was eine Sicht beim Bau selbst liest, zählt nicht.
class ZaehlRegister:
	extends LesesichtRegister
	var gelesen: Dictionary[StringName, int] = {}

	func sicht(schluessel: StringName) -> Lesesicht:
		if _im_bau.is_empty():
			gelesen[schluessel] = gelesen.get(schluessel, 0) + 1
		return super.sicht(schluessel)


# Obergrenzen eines Laufs; false, wenn ein Zug darüber liegt.
static func _innerhalb(z: ZugZaehler) -> bool:
	return z.max_pruefen() <= PRUEFEN_MAX and z.max_vor() <= VORPRUEFEN_MAX


func _laufen_zaehlen(s: Szenarien.Szenario, bis_s: int) -> ZugZaehler:
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	assert_array(l.a.startfehler).is_empty()
	var z: ZugZaehler = ZugZaehler.new()
	z.anbinden(l.a.system(&"ki") as KiReederei)
	Szenarien.laufen(l, s, bis_s)
	assert_int((l.a.system(&"ki") as KiReederei).fehlerzaehler()).is_equal(0)
	return z


# Gegenlauf des Zählers: er erkennt einen Zug über der Grenze (sonst belegte "höchstens" nichts).
func test_zaehler_erkennt_ueberschreitung() -> void:
	var z: ZugZaehler = ZugZaehler.new()
	z.pruefen = [3, 9] as Array[int]
	z.vor = [1, 2] as Array[int]
	assert_bool(_innerhalb(z)).is_false()
	z.pruefen = [3, 8] as Array[int]
	z.vor = [1, 5] as Array[int]
	assert_bool(_innerhalb(z)).is_false()
	z.vor = [4, 4] as Array[int]
	assert_bool(_innerhalb(z)).is_true()


# AC-44: KI-Lauf, 8 Tage live: 192 Züge, je Tag genau 24, je Zug in den Grenzen, höchstens ein Zug je Stunde.
func test_ac44_ki_lauf_192_zuege_je_tag_24_und_grenzen() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_lauf()
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	assert_array(l.a.startfehler).is_empty()
	var z: ZugZaehler = ZugZaehler.new()
	z.anbinden(l.a.system(&"ki") as KiReederei)
	var vorher: int = 0
	for tag: int in range(1, 9):
		Szenarien.laufen(l, s, tag * 86_400)
		assert_int(z.zuege - vorher).is_equal(24)
		vorher = z.zuege
	assert_int(z.zuege).is_equal(192)
	assert_bool(_innerhalb(z)).is_true()
	assert_int((l.a.system(&"ki") as KiReederei).fehlerzaehler()).is_equal(0)


# AC-44: je Sekunde höchstens `besitzer_ki` (1) Ereignis: das nächste Ereignis steht 3600 s nach dem Zug, nie früher.
func test_ac44_hoechstens_ein_ereignis_je_sekunde() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_lauf()
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	var ki: KiReederei = l.a.system(&"ki") as KiReederei
	var zeiten: Array[int] = []
	for stunde: int in range(1, 6):
		Szenarien.laufen(l, s, stunde * 3600)
		var liste: Array[Ereignis] = ki.geplante_ereignisse()
		assert_int(liste.size()).is_equal(1)
		zeiten.append(liste[0].zeit)
	for i: int in range(1, zeiten.size()):
		assert_int(zeiten[i] - zeiten[i - 1]).is_equal(3600)


# AC-44: KI-Kette (ein Kauf mit Vorprüfung) und IN (Käufe des Spielers, KI spielt mit): die Grenzen halten, und der Zähler
# zählt wirklich (Gegenlauf: mindestens eine Vorprüfung und eine Prüfung wurden gesehen).
func test_ac44_ki_kette_zaehlt_vorpruefung_und_pruefung() -> void:
	var z: ZugZaehler = _laufen_zaehlen(Szenarien.ki_kette(), 3600)
	assert_bool(_innerhalb(z)).is_true()
	assert_int(z.summe_vor()).is_greater_equal(1)
	assert_int(z.max_pruefen()).is_greater_equal(1)


func test_ac44_in_szenario_grenzen() -> void:
	var s: Szenarien.Szenario = Szenarien.in_szenario()
	var z: ZugZaehler = _laufen_zaehlen(s, s.dauer_s)
	assert_int(z.zuege).is_equal(168)
	assert_bool(_innerhalb(z)).is_true()


# AC-44/AC-45: KI-Voll (12 Linien, 12 Häfen), 8 Tage nachgeholt: 192 Züge, Grenzen je Zug, Sonde zählt 192 `ki_zug`.
func test_ac44_ac45_ki_voll_nachholen_192_zuege_sonde_zaehlt() -> void:
	var l: Szenarien.Lauf = Voll.aufbauen(Voll.szenario(Voll.WanduhrScheibe.new()))
	assert_array(l.a.startfehler).is_empty()
	assert_int(Voll.linien_anzahl(l)).is_equal(Voll.LINIEN)
	var z: ZugZaehler = ZugZaehler.new()
	z.anbinden(l.a.system(&"ki") as KiReederei)
	var sonde: EreignisKostenSonde = l.a.kern.kosten_sonde()
	assert_bool(sonde.aktiv()).is_true()
	assert_int(sonde.anzahl(ART)).is_equal(0)
	Voll.nachholen(l)
	assert_int(z.zuege).is_equal(Voll.ZUEGE_8_TAGE)
	assert_bool(_innerhalb(z)).is_true()
	assert_int(sonde.anzahl(ART)).is_equal(Voll.ZUEGE_8_TAGE)
	assert_int(sonde.maximum_us(ART)).is_less_equal(sonde.summe_us(ART))
	assert_int((l.a.system(&"ki") as KiReederei).fehlerzaehler()).is_equal(0)
	# Hinweis, kein Beleg: Zeit der Wanduhr auf dem Desktop; Zielgerät nicht gemessen.
	print("MESSUNG ki_zug 8 Tage KI-Voll (Headless-Hinweis): zuege=%d summe_us=%d max_us=%d mittel_us=%d durchgefallen=%s arten=%s" % [
			sonde.anzahl(ART), sonde.summe_us(ART), sonde.maximum_us(ART), sonde.mittel_us(ART), sonde.durchgefallen(), sonde.arten()])


# Gegenlauf: ohne Messbau liefert dieselbe Welt keine Sondenwerte.
func test_ac45_ohne_messbau_keine_werte() -> void:
	var s: Szenarien.Szenario = Voll.szenario(null)
	s.messbau = false
	var l: Szenarien.Lauf = Voll.aufbauen(s)
	Voll.nachholen(l, 2 * 86_400)
	var sonde: EreignisKostenSonde = l.a.kern.kosten_sonde()
	assert_bool(sonde.aktiv()).is_false()
	assert_int(sonde.anzahl(ART)).is_equal(0)


func _c_max_us() -> int:
	return (Fracht30Lauf.klasse_b_lesen()["c_max_us"]) as int


# AC-45: Ein künstlich teurer Zug (jeder Zug kostet c_max_us + 1) lässt die Art `ki_zug` durchfallen: Befund, kein Abbruch.
func test_ac45_zug_ueber_c_max_us_faellt_durch() -> void:
	var l: Szenarien.Lauf = Voll.aufbauen(Voll.szenario(Voll.SchrittScheibe.new(_c_max_us() + 1)))
	Voll.nachholen(l, 2 * 86_400)
	var sonde: EreignisKostenSonde = l.a.kern.kosten_sonde()
	assert_int(sonde.anzahl(ART)).is_equal(48)
	assert_array(sonde.durchgefallen()).contains([ART])
	assert_int(sonde.maximum_us(ART)).is_greater(_c_max_us())
	# Der Kern läuft weiter und ändert nichts automatisch (kein Teilen des Zugs): 48 Züge, keine Fehler.
	assert_int((l.a.system(&"ki") as KiReederei).fehlerzaehler()).is_equal(0)


# Gegenlauf: Kostet jeder Zug genau c_max_us, fällt keine Art durch (die Grenze selbst gilt noch).
func test_ac45_zug_genau_c_max_us_faellt_nicht_durch() -> void:
	var l: Szenarien.Lauf = Voll.aufbauen(Voll.szenario(Voll.SchrittScheibe.new(_c_max_us())))
	Voll.nachholen(l, 2 * 86_400)
	var sonde: EreignisKostenSonde = l.a.kern.kosten_sonde()
	assert_int(sonde.anzahl(ART)).is_equal(48)
	assert_array(sonde.durchgefallen()).not_contains([ART])


# TD-006: Ein Zug mit Kauf liest jede Sicht einmal; die Vorprüfung nutzt die Investitionen-Sicht des Lagebilds.
func test_ein_zug_mit_kauf_liest_jede_sicht_einmal() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_kette()
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	assert_array(l.a.startfehler).is_empty()
	var ki: KiReederei = l.a.system(&"ki") as KiReederei
	var z: ZugZaehler = ZugZaehler.new()
	z.anbinden(ki)
	var register: ZaehlRegister = ZaehlRegister.new(l.a.kern._spielzeit, l.a.kern._geordnet)
	ki.nach_laden_ableiten(register)
	Szenarien.laufen(l, s, 3600)
	assert_int(z.zuege).is_equal(1)
	assert_int(z.summe_vor()).is_equal(1)
	assert_int(register.gelesen.size()).is_equal(7)
	for schluessel: StringName in register.gelesen:
		assert_int(register.gelesen[schluessel]).is_equal(1)
