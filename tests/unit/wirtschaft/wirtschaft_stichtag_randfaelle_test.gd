## Prüft die Randfälle des Stichtags von Wirtschaft (Story 018, GDD Regel 9, Zustände und Übergänge;
## AC-21, AC-25, AC-29, AC-32): Stichtagssekunde mit Ablieferung, Kauf und Kredit, Wechsel nach „Im
## Dispo“, linearer Dispo ohne Zinseszins und Konto ohne Schiffe. AC-21 läuft im echten
## [EreignisLauf] mit `FA-Double` (Phase 30), Wirtschaft (Phase 50) und `IN-Double` (Phase 255).
extends GdUnitTestSuite

const T_W: int = WirtschaftSzenario.T_W
const KLASSE: int = 1
## Kaufpreis einer Klasse K aus den Weltdaten W1 (Erwartung der GDD-Rechnung).
const KAUFPREIS_K: int = 7_200_000

## Phase von `stichtag` aus den ausgelieferten Regeldaten (ADR-0005 §5: 50); `before` füllt sie.
var _phase_stichtag: int = -1


## Weltsekunde aus der Spielzeit des Laufs; so legt `kauf_buchen` die Kaufmarke zur Sekunde des Laufs.
class LaufZeit extends LesesichtRegister:
	var spielzeit: Spielzeit

	func _init(zeit: Spielzeit) -> void:
		spielzeit = zeit

	func laufzeit_s() -> int:
		return spielzeit.sekunden()


## LesesichtRegister mit einstellbarer Weltsekunde.
class ZeitRegister extends LesesichtRegister:
	var sekunde: int = 0

	func laufzeit_s() -> int:
		return sekunde


func before() -> void:
	var befund: LadeBefund = EreignisseAufbau.regeln_befund()
	assert_bool(befund.ist_gueltig()).is_true()
	_phase_stichtag = befund.regeln.ereignisphasen()[Wirtschaft.EREIGNIS_STICHTAG]


# Wirtschaft für Besitzer 1 mit [param schiffe] K ab [param start_s]; die Flotte ist das Double.
func _wirtschaft(schiffe: int, start_s: int, port: FehlerPort, flotte: SrLesesichtDouble = null,
		zeit: LesesichtRegister = null) -> Wirtschaft:
	var sr: SrLesesichtDouble = flotte if flotte != null else SrLesesichtDouble.new()
	if flotte == null and schiffe > 0:
		sr.flotte_setzen(1, KLASSE, schiffe)
	var besitzer: Array[int] = [1]
	var w: Wirtschaft = Wirtschaft.new(KernEinstellungen.new(), RegeldatenWa0.regeldaten(),
			WeltdatenW1.new(), sr, besitzer)
	w.fehler_port_setzen(port)
	var register: LesesichtRegister = zeit
	if register == null:
		var z: ZeitRegister = ZeitRegister.new()
		z.sekunde = start_s
		register = z
	w.startzustand_anlegen(Gruendung.new(), register)
	return w


func _kredit(betrag: int, zeitstempel: int = 0) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = Wirtschaft.KOMMANDO_KREDIT_AUFNEHMEN
	k.besitzer = 1
	k.zeitstempel = zeitstempel
	k.nutzdaten = {Wirtschaft.NUTZ_BETRAG: betrag}
	return k


# AC-21: Ablieferung (Phase 30) zählt zur endenden, Kauf und Kredit (Phase 255) zur neuen Periode.
func test_ac21_stichtagssekunde_trennt_ablieferung_von_kauf_und_kredit() -> void:
	var t_s: int = T_W + 21_600
	var port: FehlerPort = FehlerPort.new()
	var flotte: SrLesesichtDouble = SrLesesichtDouble.new()
	flotte.flotte_setzen(1, KLASSE, 1)
	var spielzeit: Spielzeit = Spielzeit.new(T_W)
	var w: Wirtschaft = _wirtschaft(1, T_W, port, flotte, LaufZeit.new(spielzeit))
	var k: Konto = w.konto(1)
	var kasse_anfang: int = k.kasse
	var fa: FaDouble = FaDouble.new([t_s] as Array[int], 1, 1, 2, 10)
	fa.empfaenger = func(b: int, h: int, z: int, m: int) -> void: w.fracht_abgeliefert(b, h, z, m)
	var gesehen: Dictionary = {}
	var inn: InDouble = InDouble.new()
	inn.buchen = func(_kommando: Kommando) -> int:
		gesehen[&"kasse_vor_kauf"] = k.kasse
		gesehen[&"pruefung"] = w.kauf_pruefen(1, KAUFPREIS_K)
		w.kauf_buchen(1, KAUFPREIS_K, Wirtschaft.KAUF_ART_SCHIFF, KLASSE)
		flotte.flotte_ab(1, KLASSE, t_s, 2)
		return KAUFPREIS_K
	var systeme: Array[Fachsystem] = [fa, inn, w]
	var lauf: EreignisLauf = EreignisLauf.new(EreignisWarteschlange.new(), spielzeit,
			Fehlerzaehler.new(), systeme, 100)
	lauf.phasen_setzen({Wirtschaft.EREIGNIS_STICHTAG: _phase_stichtag})
	lauf.folgeplan_setzen([Wirtschaft.SCHLUESSEL])
	for e: Ereignis in fa.geplante_ereignisse():
		assert_bool(lauf.ereignis_planen(e, FaDouble.PHASE)).is_true()
	for e: Ereignis in w.geplante_ereignisse():
		assert_bool(lauf.ereignis_planen(e, _phase_stichtag)).is_true()
	var kauf: Kommando = Kommando.new()
	kauf.art = InDouble.ART
	kauf.besitzer = 1
	kauf.zeitstempel = t_s
	assert_bool(lauf.kommando_einreihen(kauf, 1)).is_true()
	assert_bool(lauf.kommando_einreihen(_kredit(1_000_000, t_s), 2)).is_true()

	# Sekunde +21 600: Ablieferung (30), Stichtag (50), Kauf und Kredit (255).
	assert_int(lauf.bis(t_s)).is_equal(4)

	var ende: HauptbuchZeile = k.zeile_suchen(41_531, HauptbuchZeile.Art.ERLOES)
	assert_int(ende.betrag).is_equal(70_000)
	assert_int(k.zeile_suchen(41_531, HauptbuchZeile.Art.BETRIEB).betrag).is_equal(200_000)
	assert_object(k.zeile_suchen(41_531, HauptbuchZeile.Art.KAUF)).is_null()
	assert_object(k.zeile_suchen(41_531, HauptbuchZeile.Art.KREDIT)).is_null()
	assert_int(gesehen[&"kasse_vor_kauf"] as int).is_equal(9_870_000)
	assert_str(String(gesehen[&"pruefung"] as StringName)).is_equal("ok")
	assert_int(k.kasse).is_equal(3_670_000)
	assert_int(k.schuld).is_equal(1_000_000)
	assert_int(k.kaufmarken.size()).is_equal(1)
	assert_int(k.kaufmarken[0].kaufsekunde).is_equal(t_s)
	assert_int(k.periode.beginn_s).is_equal(t_s)
	assert_int(k.zeile_suchen(41_532, HauptbuchZeile.Art.KAUF).betrag).is_equal(KAUFPREIS_K)
	assert_int(k.zeile_suchen(41_532, HauptbuchZeile.Art.KREDIT).betrag).is_equal(1_000_000)

	# Der Stichtag +64 800 rechnet die neue Periode mit 2 K.
	assert_int(lauf.bis(T_W + 64_800)).is_equal(1)
	assert_int(k.zeile_suchen(41_532, HauptbuchZeile.Art.BETRIEB).betrag).is_equal(800_000)
	assert_int(k.zeile_suchen(41_532, HauptbuchZeile.Art.KAUF).betrag).is_equal(KAUFPREIS_K)
	assert_int(k.zeile_suchen(41_532, HauptbuchZeile.Art.KREDIT).betrag).is_equal(1_000_000)
	assert_array(Buchfuehrung.verstoesse(k, kasse_anfang, 0)).is_empty()
	assert_int(port.wert()).is_equal(0)


# AC-25: Eine Kasse unter null am Stichtag macht das Konto zum Dispo; Käufe sind gesperrt, Schiffe fahren.
func test_ac25_stichtag_ohne_erloese_wechselt_nach_im_dispo_und_sperrt_kaeufe() -> void:
	var port: FehlerPort = FehlerPort.new()
	var flotte: SrLesesichtDouble = SrLesesichtDouble.new()
	flotte.flotte_setzen(1, KLASSE, 1)
	var w: Wirtschaft = _wirtschaft(1, T_W + 21_600, port, flotte)
	var k: Konto = w.konto(1)
	WirtschaftSeams.new(true).kasse_setzen(k, 100_000)
	assert_int(k.zustand()).is_equal(Konto.Zustand.GEDECKT)

	w.stichtag_rechnen(k, T_W + 64_800)

	assert_int(k.kasse).is_equal(-300_000)
	assert_int(k.zustand()).is_equal(Konto.Zustand.IM_DISPO)
	assert_str(String(w.kauf_pruefen(1, 1))).is_equal("kasse_reicht_nicht")
	assert_int(flotte.flotte(1, KLASSE, T_W + 64_800)).is_equal(1)
	assert_int(port.wert()).is_equal(0)


# AC-29: Der Dispo wächst je Periode linear um den Betrieb, ohne Zins, Tilgung, Konkurs oder Stilllegung.
func test_ac29_dispo_waechst_linear_ohne_zins_tilgung_und_stilllegung() -> void:
	var port: FehlerPort = FehlerPort.new()
	var flotte: SrLesesichtDouble = SrLesesichtDouble.new()
	flotte.flotte_setzen(1, KLASSE, 1)
	var w: Wirtschaft = _wirtschaft(1, T_W, port, flotte)
	var k: Konto = w.konto(1)
	WirtschaftSeams.new(true).kasse_setzen(k, 500_000)
	WirtschaftSeams.new(true).schuld_setzen(k, 3_600_000)
	var erwartet: Array[int] = [300_000, -100_000, -500_000, -900_000, -1_300_000]
	var zustaende: Array[Konto.Zustand] = [Konto.Zustand.GEDECKT, Konto.Zustand.IM_DISPO,
			Konto.Zustand.IM_DISPO, Konto.Zustand.IM_DISPO, Konto.Zustand.IM_DISPO]

	for i: int in erwartet.size():
		var stichtag: int = w.naechster_stichtag_s()
		w.stichtag_rechnen(k, stichtag)
		assert_int(k.kasse).is_equal(erwartet[i])
		assert_int(k.zustand()).is_equal(zustaende[i])

	assert_int(w.naechster_stichtag_s()).is_equal(T_W + 237_600)
	assert_int(k.schuld).is_equal(3_600_000)
	for z: HauptbuchZeile in k.hauptbuch:
		assert_bool(z.art == HauptbuchZeile.Art.ZINS or z.art == HauptbuchZeile.Art.TILGUNG).is_false()
	assert_int(flotte.flotte(1, KLASSE, T_W + 194_400)).is_equal(1)
	assert_int(port.wert()).is_equal(0)


# AC-32: Ein Konto ohne Schiffe hat keinen Betrieb, keinen Rahmen und keine Zinsen; Kredit ist abgelehnt.
func test_ac32_konto_ohne_schiffe_hat_nichts_und_kredit_scheitert_am_rahmen() -> void:
	var port: FehlerPort = FehlerPort.new()
	var w: Wirtschaft = _wirtschaft(0, T_W, port)
	var k: Konto = w.konto(1)

	var ergebnis: StichtagErgebnis = w.stichtag_rechnen(k, T_W + 21_600)

	assert_int(ergebnis.betrieb).is_equal(0)
	assert_int(ergebnis.zinsen).is_equal(0)
	assert_object(k.zeile_suchen(41_531, HauptbuchZeile.Art.BETRIEB)).is_null()
	var sicht: WirtschaftLesesicht = w.lesesicht_aufbauen(1)
	assert_int(sicht.rahmen).is_equal(0)
	assert_int(sicht.betrieb_aufgelaufen).is_equal(0)
	var pruefung: PruefErgebnis = w.kommando_pruefen(_kredit(1))
	assert_bool(pruefung.angenommen).is_false()
	assert_str(String(pruefung.grund)).is_equal("rahmen_ueberschritten")
	assert_int(k.schuld).is_equal(0)
