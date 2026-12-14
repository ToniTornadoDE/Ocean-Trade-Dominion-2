## Prüft das Kommando `kredit_aufnehmen` von Wirtschaft (Story 011, GDD AC-17, AC-28).
extends GdUnitTestSuite

const T_JETZT: int = 10_800


## LesesichtRegister mit einstellbarer Weltsekunde.
class ZeitRegister extends LesesichtRegister:
	var sekunde: int = 0

	func laufzeit_s() -> int:
		return sekunde


## Baut Wirtschaft mit Besitzer 1 und 2; `k_schiffe` Schiffe der Klasse 1 (K) gehören Besitzer 1.
func _wirtschaft(port: FehlerPort, k_schiffe: int) -> Wirtschaft:
	var besitzer: Array[int] = [1, 2]
	var flotte: SrLesesichtDouble = SrLesesichtDouble.new()
	if k_schiffe > 0:
		flotte.flotte_setzen(1, 1, k_schiffe)
	var w: Wirtschaft = Wirtschaft.new(KernEinstellungen.new(), RegeldatenWa0.regeldaten(),
			WeltdatenW1.new(), flotte, besitzer)
	w.fehler_port_setzen(port)
	var zeit: ZeitRegister = ZeitRegister.new()
	zeit.sekunde = T_JETZT
	w.startzustand_anlegen(Gruendung.new(), zeit)
	return w


func _kommando(betrag: Variant, besitzer: int = 1) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = Wirtschaft.KOMMANDO_KREDIT_AUFNEHMEN
	k.besitzer = besitzer
	k.nutzdaten = {Wirtschaft.NUTZ_BETRAG: betrag}
	return k


# AC-17
func test_pruefkette_nach_tabelle_und_wirkungsfrei() -> void:
	var seams: WirtschaftSeams = WirtschaftSeams.new(true)
	var faelle: Array = [
		[1, 0, 10_000_000, 3_600_000, &"ok"],
		[1, 1_000_000, 10_000_000, 2_600_001, &"rahmen_ueberschritten"],
		[1, 1_000_000, 10_000_000, 2_600_000, &"ok"],
		[1, 0, 10_000_000, 0, &"betrag_ungueltig"],
		[0, 0, 10_000_000, -5, &"betrag_ungueltig"],
		[0, 0, 10_000_000, 1, &"rahmen_ueberschritten"],
	]
	for f: Array in faelle:
		var port: FehlerPort = FehlerPort.new()
		var w: Wirtschaft = _wirtschaft(port, f[0])
		var k: Konto = w.konto(1)
		seams.schuld_setzen(k, f[1])
		seams.kasse_setzen(k, f[2])
		var ergebnis: PruefErgebnis = w.kommando_pruefen(_kommando(f[3]))
		assert_str(String(ergebnis.grund)).is_equal(String(f[4]))
		assert_bool(ergebnis.angenommen).is_equal(f[4] == &"ok")
		assert_int(k.kasse).is_equal(f[2])
		assert_int(k.schuld).is_equal(f[1])
		assert_int(k.hauptbuch.size()).is_equal(0)
		assert_int(k.periode.kredite).is_equal(0)
		assert_int(port.wert()).is_equal(0)


# AC-17: zwei Verstöße, der erste Grund gilt (Betrag ≤ 0 vor Rahmen, kein Konto nach Betrag)
func test_zwei_verstoesse_melden_den_ersten_grund() -> void:
	var w: Wirtschaft = _wirtschaft(FehlerPort.new(), 0)
	assert_str(String(w.kommando_pruefen(_kommando(-5)).grund)).is_equal("betrag_ungueltig")
	assert_str(String(w.kommando_pruefen(_kommando("x")).grund)).is_equal("betrag_ungueltig")
	assert_str(String(w.kommando_pruefen(_kommando(0, 3)).grund)).is_equal("betrag_ungueltig")
	assert_str(String(w.kommando_pruefen(_kommando(5, 3)).grund)).is_equal("kein_konto")


# AC-17
func test_anwenden_bucht_kasse_schuld_und_kreditzeile() -> void:
	var port: FehlerPort = FehlerPort.new()
	var w: Wirtschaft = _wirtschaft(port, 1)
	var wirkung: Wirkung = w.kommando_anwenden(_kommando(3_600_000))
	var k: Konto = w.konto(1)
	assert_int(wirkung.betrag).is_equal(3_600_000)
	assert_int(k.kasse).is_equal(13_600_000)
	assert_int(k.schuld).is_equal(3_600_000)
	assert_int(k.hauptbuch.size()).is_equal(1)
	assert_int(k.hauptbuch[0].art).is_equal(HauptbuchZeile.Art.KREDIT)
	assert_int(k.hauptbuch[0].betrag).is_equal(3_600_000)
	assert_int(k.periode.kredite).is_equal(3_600_000)
	assert_int(port.wert()).is_equal(0)


# AC-17: die Wirkung wiederholt die Prüfung; eine Ablehnung ändert nichts und zählt als Fehlaufruf
func test_anwenden_wiederholt_pruefung_und_aendert_bei_ablehnung_nichts() -> void:
	var port: FehlerPort = FehlerPort.new()
	var w: Wirtschaft = _wirtschaft(port, 1)
	w.kommando_anwenden(_kommando(3_600_001))
	var k: Konto = w.konto(1)
	assert_int(k.kasse).is_equal(10_000_000)
	assert_int(k.schuld).is_equal(0)
	assert_int(k.hauptbuch.size()).is_equal(0)
	assert_int(port.wert()).is_equal(1)


# ADR-0005 §4: abgelehnte KI-Kommandos in der Wirkung zählen nicht in E
func test_anwenden_ki_ablehnung_zaehlt_nicht_in_e() -> void:
	var port: FehlerPort = FehlerPort.new()
	var w: Wirtschaft = _wirtschaft(port, 1)
	w.kommando_anwenden(_kommando(1_000, 2))
	assert_int(port.wert()).is_equal(0)


# Der Rahmen folgt der Flotte der Lesesicht; ein zweites Schiff verdoppelt ihn
func test_rahmen_folgt_der_flotte() -> void:
	var w: Wirtschaft = _wirtschaft(FehlerPort.new(), 2)
	assert_bool(w.kommando_pruefen(_kommando(7_200_000)).angenommen).is_true()
	assert_bool(w.kommando_pruefen(_kommando(7_200_001)).angenommen).is_false()


# AC-28
func test_kredit_im_dispo_haelt_konto_im_dispo_bis_kasse_null() -> void:
	var w: Wirtschaft = _wirtschaft(FehlerPort.new(), 1)
	var seams: WirtschaftSeams = WirtschaftSeams.new(true)
	var k: Konto = w.konto(1)
	seams.kasse_setzen(k, -300_000)

	w.kommando_anwenden(_kommando(200_000))
	assert_int(k.kasse).is_equal(-100_000)
	assert_int(k.zustand()).is_equal(Konto.Zustand.IM_DISPO)

	w.kommando_anwenden(_kommando(100_000))
	assert_int(k.kasse).is_equal(0)
	assert_int(k.zustand()).is_equal(Konto.Zustand.GEDECKT)
	assert_int(k.schuld).is_equal(300_000)
	assert_str(String(w.kauf_pruefen(1, 1))).is_equal("kasse_reicht_nicht")
