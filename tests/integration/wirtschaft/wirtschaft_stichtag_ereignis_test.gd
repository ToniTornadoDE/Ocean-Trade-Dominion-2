## Prüft das Ereignis `stichtag` von Wirtschaft im Ereignislauf (Story 017, GDD Regel 9;
## AC-20, AC-22, AC-23). Der echte [EreignisLauf] reiht den Folgeplan ein und ordnet nach
## Zeit, Phase und Quelle. Die Messung zu TR-wirtschaft-004 trägt `wirtschaft/029`.
extends GdUnitTestSuite

const T_W: int = WirtschaftSzenario.T_W
## Phase von `stichtag` aus den ausgelieferten Regeldaten (ADR-0005 §5: 50); `before` füllt sie.
var _phase_stichtag: int = -1


## Wirtschaft, die die Quellen der behandelten Stichtage in Laufreihenfolge festhält.
class ProtokollWirtschaft extends Wirtschaft:
	var reihenfolge: Array[int] = []

	func ereignis_behandeln(ereignis: Ereignis) -> void:
		reihenfolge.append(ereignis.quelle)
		super.ereignis_behandeln(ereignis)


func before() -> void:
	var befund: LadeBefund = EreignisseAufbau.regeln_befund()
	assert_bool(befund.ist_gueltig()).is_true()
	var phasen: Dictionary = befund.regeln.ereignisphasen()
	assert_bool(phasen.has(Wirtschaft.EREIGNIS_STICHTAG)).is_true()
	_phase_stichtag = phasen[Wirtschaft.EREIGNIS_STICHTAG]


# Baut Wirtschaft für Besitzer 1 und 2 mit Flotten (1: 1 Schiff, 2: 2 Schiffe) zum Start `start_s`.
func _wirtschaft(start_s: int, schiffe_1: int = 1, schiffe_2: int = 2) -> ProtokollWirtschaft:
	var flotte: SrLesesichtDouble = SrLesesichtDouble.new()
	if schiffe_1 > 0:
		flotte.flotte_setzen(1, 1, schiffe_1)
	if schiffe_2 > 0:
		flotte.flotte_setzen(2, 1, schiffe_2)
	var besitzer: Array[int] = [1, 2]
	var w: ProtokollWirtschaft = ProtokollWirtschaft.new(KernEinstellungen.new(),
			RegeldatenWa0.regeldaten(), WeltdatenW1.new(), flotte, besitzer)
	w.fehler_port_setzen(FehlerPort.new())
	var zeit: WirtschaftSzenario.ZeitRegister = WirtschaftSzenario.ZeitRegister.new()
	zeit.sekunde = start_s
	w.startzustand_anlegen(Gruendung.new(), zeit)
	return w


# Ereignislauf mit Wirtschaft; die Stichtage reiht der Test in der Reihenfolge `anlage` (Quellen) ein.
func _lauf(w: Wirtschaft, start_s: int, anlage: Array[int] = [], max_je_sekunde: int = 100) -> EreignisLauf:
	var systeme: Array[Fachsystem] = [w]
	var lauf: EreignisLauf = EreignisLauf.new(EreignisWarteschlange.new(), Spielzeit.new(start_s),
			Fehlerzaehler.new(), systeme, max_je_sekunde)
	lauf.phasen_setzen({Wirtschaft.EREIGNIS_STICHTAG: _phase_stichtag})
	lauf.folgeplan_setzen([Wirtschaft.SCHLUESSEL])
	var geplant: Array[Ereignis] = w.geplante_ereignisse()
	if not anlage.is_empty():
		geplant.sort_custom(func(a: Ereignis, b: Ereignis) -> bool:
			return anlage.find(a.quelle) < anlage.find(b.quelle))
	for e: Ereignis in geplant:
		lauf.ereignis_planen(e, _phase_stichtag)
	return lauf


# AC-20: Der Stichtag +64 800 läuft als Ereignis und rechnet alle sechs Schritte des GDD-Szenarios.
func test_ac20_stichtag_ereignis_rechnet_alle_schritte_und_plant_den_naechsten() -> void:
	var w: ProtokollWirtschaft = _wirtschaft(T_W + 21_600, 1, 0)
	var k: Konto = w.konto(1)
	var seams: WirtschaftSeams = WirtschaftSeams.new(true)
	seams.kasse_setzen(k, 13_600_000)
	seams.schuld_setzen(k, 3_600_000)
	w.fracht_abgeliefert(1, 1, 3, 6)
	w.fracht_abgeliefert(1, 1, 2, 152)
	var marken: Array[Kaufmarke] = [Kaufmarke.neu(Wirtschaft.klassen_schluessel(1), T_W + 21_600)]
	seams.kaufmarken_setzen(k, marken)
	assert_int(w.naechster_stichtag_s()).is_equal(T_W + 64_800)
	var lauf: EreignisLauf = _lauf(w, T_W + 21_600)

	assert_int(lauf.bis(T_W + 64_799)).is_equal(0)
	assert_int(k.kasse).is_equal(13_600_000)
	assert_int(lauf.bis(T_W + 64_800)).is_equal(2)

	assert_int(k.zeile_suchen(41_532, HauptbuchZeile.Art.ERLOES).betrag).is_equal(1_166_000)
	assert_int(k.zeile_suchen(41_532, HauptbuchZeile.Art.ERLOES).teu).is_equal(158)
	assert_int(k.zeile_suchen(41_532, HauptbuchZeile.Art.BETRIEB).betrag).is_equal(400_000)
	assert_int(k.zeile_suchen(41_532, HauptbuchZeile.Art.ZINS).betrag).is_equal(36_000)
	assert_int(k.zeile_suchen(41_532, HauptbuchZeile.Art.TILGUNG).betrag).is_equal(229_800)
	assert_int(k.hauptbuch.size()).is_equal(4)
	assert_int(k.kasse).is_equal(14_100_200)
	assert_int(k.schuld).is_equal(3_370_200)
	assert_int(k.periode.erloese).is_equal(0)
	assert_int(k.periode.beginn_s).is_equal(T_W + 64_800)
	assert_int(w.naechster_stichtag_s()).is_equal(T_W + 108_000)
	# Je Konto (hier 2) genau ein Termin im Kalender: der nächste steht in der Warteschlange, keiner doppelt.
	assert_int(w.geplante_ereignisse().size()).is_equal(2)
	assert_int(lauf.bis(T_W + 107_999)).is_equal(0)
	assert_int(lauf.bis(T_W + 108_000)).is_equal(2)
	assert_int(k.periode.beginn_s).is_equal(T_W + 108_000)


# AC-22: Die Anlagereihenfolge 1, 2 und 2, 1 ändert weder Laufreihenfolge noch Kontowerte.
func test_ac22_stichtage_laufen_nach_aufsteigender_quelle_unabhaengig_von_der_anlage() -> void:
	var q1: int = Kennungen.konto_quelle(1)
	var q2: int = Kennungen.konto_quelle(2)
	var stand: Array[Array] = []
	for anlage: Array[int] in [[q1, q2] as Array[int], [q2, q1] as Array[int]]:
		var w: ProtokollWirtschaft = _wirtschaft(T_W)
		w.fracht_abgeliefert(1, 1, 3, 10)
		w.fracht_abgeliefert(2, 1, 2, 30)
		var lauf: EreignisLauf = _lauf(w, T_W, anlage)

		assert_int(lauf.bis(T_W + 21_600)).is_equal(2)

		assert_array(w.reihenfolge).is_equal([q1, q2])
		var werte: Array = []
		for besitzer: int in [1, 2]:
			var k: Konto = w.konto(besitzer)
			werte.append([k.kasse, k.schuld, k.periode.nummer, k.stichtag_s,
					k.zeile_suchen(41_531, HauptbuchZeile.Art.ERLOES).betrag,
					k.zeile_suchen(41_531, HauptbuchZeile.Art.BETRIEB).betrag])
		stand.append(werte)
	assert_array(stand[0]).is_equal(stand[1])
	assert_bool((stand[0][0] as Array)[4] != (stand[0][1] as Array)[4]).is_true()


# AC-23: Ein Konto, das bei +30 000 mit 1 K angelegt wird, bucht erst zum Stichtag +64 800.
func test_ac23_spaet_angelegtes_konto_bucht_erst_zum_stichtag_und_nur_fuer_seine_zeit() -> void:
	var w: ProtokollWirtschaft = _wirtschaft(T_W + 30_000, 1, 0)
	var k: Konto = w.konto(1)
	assert_int(k.stichtag_s).is_equal(T_W + 64_800)
	var lauf: EreignisLauf = _lauf(w, T_W + 30_000)

	assert_int(lauf.bis(T_W + 64_799)).is_equal(0)
	assert_int(k.hauptbuch.size()).is_equal(0)
	assert_int(lauf.bis(T_W + 64_800)).is_equal(2)

	assert_int(k.zeile_suchen(41_532, HauptbuchZeile.Art.BETRIEB).betrag).is_equal(322_222)
	assert_int(k.periode.nummer).is_equal(41_533)
	assert_array(w.reihenfolge).is_equal([k.quelle, w.konto(2).quelle])
	assert_int(w.konto(2).periode.nummer).is_equal(41_533)
	# Das Konto 1 startet mit dem Startkapital; Betrieb 322 222 mindert es, ein Erlös fehlt.
	assert_int(k.kasse).is_equal(RegeldatenWa0.regeldaten().startkapital - 322_222)


# Fehlaufrufe: ein `stichtag` ohne Konto meldet E und ändert nichts.
func test_stichtag_ohne_konto_meldet_fehler_und_aendert_nichts() -> void:
	var port: FehlerPort = FehlerPort.new()
	var w: Wirtschaft = WirtschaftSzenario.wirtschaft_bauen(port, 0, T_W)
	var ereignis: Ereignis = Ereignis.new()
	ereignis.art = Wirtschaft.EREIGNIS_STICHTAG
	ereignis.quelle = Kennungen.konto_quelle(2)
	ereignis.zeit = T_W + 21_600

	w.ereignis_behandeln(ereignis)

	assert_int(port.wert()).is_equal(1)
	assert_str(port.erste_art()).is_equal(Wirtschaft.FEHLER_STICHTAG_OHNE_KONTO)
	assert_int(port.erster_schluessel()).is_equal(ereignis.quelle)
	assert_int(w.konto(1).hauptbuch.size()).is_equal(0)
	assert_int(w.naechster_stichtag_s()).is_equal(T_W + 21_600)


# Ein veraltetes `stichtag` (Zeit vor `stichtag_s` des Kontos) rechnet nichts und meldet nichts:
# das GDD verlangt dafür keinen Fehler; der Termin des Kontos bleibt bestehen. Ein späteres (vom Kern
# verschobenes) `stichtag` rechnet dagegen, siehe die Tests zur Verschiebung.
func test_stichtag_mit_veralteter_zeit_rechnet_nicht_und_bleibt_still() -> void:
	var port: FehlerPort = FehlerPort.new()
	var w: Wirtschaft = WirtschaftSzenario.wirtschaft_bauen(port, 1, T_W)
	var k: Konto = w.konto(1)
	var kasse_vorher: int = k.kasse
	for zeit: int in [T_W + 21_600 - 1, T_W]:
		var ereignis: Ereignis = Ereignis.new()
		ereignis.art = Wirtschaft.EREIGNIS_STICHTAG
		ereignis.quelle = k.quelle
		ereignis.zeit = zeit

		w.ereignis_behandeln(ereignis)

	assert_int(k.hauptbuch.size()).is_equal(0)
	assert_int(k.kasse).is_equal(kasse_vorher)
	assert_int(k.stichtag_s).is_equal(T_W + 21_600)
	assert_int(k.periode.beginn_s).is_equal(T_W)
	assert_int(port.wert()).is_equal(0)
	# Das Ereignis zur richtigen Zeit rechnet danach genau einmal.
	var richtig: Ereignis = Ereignis.new()
	richtig.art = Wirtschaft.EREIGNIS_STICHTAG
	richtig.quelle = k.quelle
	richtig.zeit = T_W + 21_600
	w.ereignis_behandeln(richtig)
	w.ereignis_behandeln(richtig)
	assert_int(k.zeile_suchen(41_531, HauptbuchZeile.Art.BETRIEB).betrag).is_greater(0)
	assert_int(k.stichtag_s).is_equal(T_W + 64_800)
	assert_int(k.hauptbuch.size()).is_equal(1)


# Fehler: Der Kern verschiebt einen Stichtag wegen `ereignisse_je_sekunde_max` um eine Sekunde. Das
# verschobene Ereignis (zeit = stichtag_s + 1) rechnet; das Konto verliert den Stichtag nicht.
func test_verschobener_stichtag_rechnet_und_plant_den_naechsten() -> void:
	var port: FehlerPort = FehlerPort.new()
	var w: Wirtschaft = WirtschaftSzenario.wirtschaft_bauen(port, 1, T_W)
	var k: Konto = w.konto(1)
	var ereignis: Ereignis = Ereignis.new()
	ereignis.art = Wirtschaft.EREIGNIS_STICHTAG
	ereignis.quelle = k.quelle
	ereignis.zeit = T_W + 21_600 + 1

	w.ereignis_behandeln(ereignis)

	assert_int(k.hauptbuch.size()).is_greater(0)
	assert_int(k.stichtag_s).is_equal(T_W + 64_800)
	assert_int(k.periode.beginn_s).is_equal(T_W + 21_601)
	assert_int(k.periode.nummer).is_equal(41_532)
	assert_int(port.wert()).is_equal(0)


# Fehler im echten Lauf: Bei Grenze 1 läuft nur ein Stichtag in der Sekunde, der andere rückt auf +1.
# Beide Konten rechnen genau einmal, jedes hat einen nächsten Stichtag, der Zeitschutz der Flotte
# (Sekunde gleich Laufzeit) schlägt nicht an.
func test_lauf_mit_grenze_1_rechnet_den_verschobenen_stichtag_und_plant_weiter() -> void:
	var w: ProtokollWirtschaft = _wirtschaft(T_W)
	var lauf: EreignisLauf = _lauf(w, T_W, [], 1)

	assert_int(lauf.bis(T_W + 21_600)).is_equal(1)
	assert_int(lauf.bis(T_W + 21_601)).is_equal(1)

	for besitzer: int in [1, 2]:
		var k: Konto = w.konto(besitzer)
		assert_int(k.stichtag_s).is_equal(T_W + 64_800)
		assert_int(k.zeile_suchen(41_531, HauptbuchZeile.Art.BETRIEB).betrag).is_greater(0)
		assert_int(k.hauptbuch.size()).is_equal(1)
	assert_int(w.konto(1).periode.beginn_s).is_equal(T_W + 21_600)
	assert_int(w.konto(2).periode.beginn_s).is_equal(T_W + 21_601)
	assert_int(w.geplante_ereignisse().size()).is_equal(2)
	# Der nächste Stichtag beider Konten läuft wieder (keine Lücke).
	assert_int(lauf.bis(T_W + 64_800 + 1)).is_greater(0)
	assert_int(w.konto(1).stichtag_s).is_equal(T_W + 108_000)
	assert_int(w.konto(2).stichtag_s).is_equal(T_W + 108_000)


# Zeitschutz der Flotte (wirtschaft/027): Ohne Flotten-Quelle liest Wirtschaft die Lesesicht des Registers.
# Beim verschobenen Stichtag steht die Laufzeit des Registers auf der verschobenen Sekunde; der Schutz
# schlägt nicht an und meldet keinen Fehlaufruf.
func test_verschobener_stichtag_loest_den_zeitschutz_der_flotte_nicht_aus() -> void:
	var port: FehlerPort = FehlerPort.new()
	var besitzer: Array[int] = [1]
	var w: Wirtschaft = Wirtschaft.new(KernEinstellungen.new(), RegeldatenWa0.regeldaten(),
			WeltdatenW1.new(), null, besitzer)
	w.fehler_port_setzen(port)
	var zeit: WirtschaftSzenario.ZeitRegister = WirtschaftSzenario.ZeitRegister.new()
	zeit.sekunde = T_W
	w.startzustand_anlegen(Gruendung.new(), zeit)
	zeit.sekunde = T_W + 21_600 + 1
	var ereignis: Ereignis = Ereignis.new()
	ereignis.art = Wirtschaft.EREIGNIS_STICHTAG
	ereignis.quelle = w.konto(1).quelle
	ereignis.zeit = T_W + 21_600 + 1

	w.ereignis_behandeln(ereignis)

	assert_int(w.konto(1).stichtag_s).is_equal(T_W + 64_800)
	assert_int(port.wert()).is_equal(0)
