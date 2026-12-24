## Startladung und Vorlauf der neuen Welt (Investitionen Story 018, GDD Regel 15, Formel `vorlauf_s`; AC-23 letzter Fall,
## AC-38, AC-39; TR-investitionen-009). Der Startzustand läuft an den Doubles des Gerüsts und am echten Kern mit den
## ausgelieferten Regeldaten (`IN0-Start`: `startladung_teu` 120).
extends GdUnitTestSuite

const Szenario := preload("res://tests/support/investitionen/in_szenario.gd")
const IdentitaetSpion := preload("res://tests/support/investitionen/in_identitaet_spion.gd")

const SPIELER: int = 1
const KI: int = 2
const MENGE: int = 120
const VORLAUF_HAMBURG_S: int = 9750
const STARTKAPITAL: int = 10_000_000
const ERLOES: int = 630_000
## 00:00 Weltzeit.
const TAG_0_S: int = 1_794_096_000
const MAX_BILDER: int = 100_000


class Aufbau:
	extends RefCounted
	var huelle: Investitionen
	var geruest: Szenario.Geruest
	var gruendung: Gruendung
	var zaehler: Fehlerzaehler
	var register: LesesichtRegister
	var befund: LadeBefund


## Hülle an den Doubles mit den Regeldaten von [param pfad] und `startladung_teu` = [param teu].
func _aufbau(pfad: String, teu: int, hafen: int = 1) -> Aufbau:
	var b: Dictionary = JSON.parse_string(Szenario.buendel_text(pfad)) as Dictionary
	var abschnitt: Dictionary = b["investitionen"] as Dictionary
	abschnitt["startladung_teu"] = str(teu)
	abschnitt.erase("abdruck")
	abschnitt["abdruck"] = Abdruck.rechnen(abschnitt)
	var a: Aufbau = Aufbau.new()
	a.befund = RegeldatenLader.new().laden(JSON.stringify(b), "", "", "")
	assert_bool(a.befund.ist_gueltig()).is_true()
	a.huelle = Investitionen.new([SPIELER, KI] as Array[int], a.befund.investitionen_regeldaten, a.befund.regeln.welt, {KI: 5})
	a.geruest = Szenario.geruest_bauen()
	a.geruest.verdrahten(a.huelle)
	a.zaehler = Fehlerzaehler.new()
	var fehler: FehlerPort = FehlerPort.new(a.zaehler)
	a.huelle.fehler_port_setzen(fehler)
	a.gruendung = Gruendung.new()
	a.gruendung.binden(Besitz.new(), fehler)
	var systeme: Array[Fachsystem] = [a.huelle, IdentitaetSpion.new(hafen)]
	a.register = LesesichtRegister.new(null, systeme)
	return a


## `vorlauf_s` wie im Host: Fahrzeit nach der Formel von Schiffe und Reisen.
func _vorlauf(befund: LadeBefund, hafen: int) -> int:
	return Investitionen.vorlauf_s(befund.regeln.welt, hafen, SchiffeFormeln.reise_quelle(befund.schiffe_regeldaten))


# AC-38: je Besitzer erst die Ladung, dann die Zuteilung mit genau diesem Posten.
func test_ac38_jedes_startschiff_bekommt_den_posten_seiner_startladung() -> void:
	var a: Aufbau = _aufbau(Szenario.PFAD_IN_WELT, MENGE)
	a.huelle.startzustand_anlegen(a.gruendung, a.register)
	var p: Szenario.AufrufprotokollKlasse = a.geruest.protokoll
	assert_array(p.argumente_von(&"startladung", 0)).is_equal([SPIELER, 1, 2, MENGE])
	assert_array(p.argumente_von(&"startladung", 1)).is_equal([KI, 5, 6, MENGE])
	for i: int in 2:
		var zuteilung: Array = p.argumente_von(&"startzuteilung_setzen", i)
		assert_int(zuteilung.size()).is_equal(4)
		assert_object(zuteilung[3]).is_same(a.geruest.fracht.posten[i])
	assert_array(p.namen()).is_equal([&"linie_anlegen", &"schiff_anlegen", &"startladung", &"startzuteilung_setzen",
			&"linie_anlegen", &"schiff_anlegen", &"startladung", &"startzuteilung_setzen"])
	assert_int(a.zaehler.wert).is_equal(0)


func test_ohne_menge_fragt_investitionen_keine_ladung_an() -> void:
	var a: Aufbau = _aufbau(Szenario.PFAD_IN_WELT, 0)
	a.huelle.startzustand_anlegen(a.gruendung, a.register)
	assert_int(a.geruest.protokoll.anzahl(&"startladung")).is_equal(0)
	assert_int(a.geruest.protokoll.argumente_von(&"startzuteilung_setzen", 0).size()).is_equal(3)
	assert_int(a.zaehler.wert).is_equal(0)


# AC-23, letzter Fall: ohne Startlinie weder Ladung noch Vorlauf.
func test_ac23_solo_region_ohne_ladung_und_ohne_vorlauf() -> void:
	var a: Aufbau = _aufbau(Szenario.PFAD_IN_SOLO, MENGE)
	a.huelle.startzustand_anlegen(a.gruendung, a.register)
	var von_1: Array = a.geruest.protokoll.aufrufe.filter(func(x: Variant) -> bool:
			return x.name in [&"startladung", &"startzuteilung_setzen"] and x.argumente[0] == SPIELER)
	assert_array(von_1).is_empty()
	assert_int(_vorlauf(a.befund, 1)).is_equal(0)
	assert_int(a.zaehler.wert).is_equal(0)


# Die Funktion nimmt denselben Rückfall und dieselbe Wahl des zweiten Hafens wie der Startzustand.
func test_vorlauf_folgt_dem_heimathafen(pfad: String, hafen: int, erwartet_s: int, _test_parameters := [
		[Szenario.PFAD_IN_WELT, 1, 9750], [Szenario.PFAD_IN_WELT, 3, 15_000], [Szenario.PFAD_IN_WELT, 0, 9750],
		[Szenario.PFAD_IN_WELT, 99, 0], [Szenario.PFAD_IN_GLEICH_90, 1, 13_500]]) -> void:
	assert_int(_vorlauf(_aufbau(pfad, 0).befund, hafen)).is_equal(erwartet_s)


# Für jeden Hafen als Heimathafen: Der Vorlauf ist die Fahrzeit der Linie, die der Startzustand wirklich anlegt.
func test_der_vorlauf_ist_die_fahrzeit_der_startlinie_an_jedem_heimathafen() -> void:
	for h: int in range(1, 13):
		var a: Aufbau = _aufbau(Szenario.PFAD_IN_WELT, 0, h)
		a.huelle.startzustand_anlegen(a.gruendung, a.register)
		var linie: Array = a.geruest.protokoll.argumente_von(&"linie_anlegen", 0)[2]
		var welt: WeltLeser = a.befund.regeln.welt
		var fahrzeit: int = SchiffeFormeln.reise_quelle(a.befund.schiffe_regeldaten).call(
				welt.distanz(linie[0], linie[1]), welt.feld(WeltLeser.ART_KLASSE, 1, &"geschwindigkeit"))
		assert_int(linie[0] as int).is_equal(h)
		assert_int(_vorlauf(a.befund, h)).is_equal(fahrzeit)


func test_ohne_welt_oder_fahrzeit_ist_der_vorlauf_null() -> void:
	var befund: LadeBefund = _aufbau(Szenario.PFAD_IN_WELT, 0).befund
	assert_int(Investitionen.vorlauf_s(null, 1, SchiffeFormeln.reise_quelle(befund.schiffe_regeldaten))).is_equal(0)
	assert_int(Investitionen.vorlauf_s(befund.regeln.welt, 1, SchiffeFormeln.reise_quelle(null))).is_equal(0)


# --- Echter Kern ---

func _gegruendet(uhr_s: int, vorlauf_s: int) -> EchterKernAufbau:
	var e: EchterKernAufbau = EchterKernAufbau.bauen(uhr_s)
	assert_array(e.startfehler).is_empty()
	# Die Plätze bestätigen erst nach dem Eingriff in das Aufkommen: Der Vorlauf rechnet schon ohne neue Ladung.
	e.speicher.modus_einmal(FakeSpeicher.Aufruf.ANLEGEN, FakeSpeicher.Modus.VERSPAETET)
	assert_bool(e.gruenden(vorlauf_s)).is_true()
	for h: int in e.befund.regeln.welt.haefen():
		(e.system(&"fracht") as Fracht).zustand().aufkommen_setzen(h, 0)
	return e


func _bis_live(e: EchterKernAufbau) -> void:
	e.speicher.ausliefern()
	var bilder: int = 0
	while e.kern.zustand() != KernZustand.LIVE and bilder < MAX_BILDER:
		e.kern.bild()
		bilder += 1
	assert_str(String(e.kern.zustand())).is_equal(String(KernZustand.LIVE))


func _schiff(e: EchterKernAufbau, besitzer: int) -> Schiff:
	for s: Schiff in (e.system(&"schiffe") as SchiffeSystem).zustand().schiffe():
		if s.besitzer == besitzer:
			return s
	return null


func _konto(e: EchterKernAufbau, besitzer: int) -> Konto:
	return (e.system(&"wirtschaft") as Wirtschaft).konto(besitzer)


# AC-38 am echten Kern, vor der ersten Scheibe.
func test_ac38_echter_kern_beide_startschiffe_fahren_beladen() -> void:
	var e: EchterKernAufbau = _gegruendet(TAG_0_S, 0)
	for b: int in [SPIELER, KI]:
		var s: Schiff = _schiff(e, b)
		assert_int(s.zustand).is_equal(SchiffZustand.Wert.FAEHRT)
		assert_int(s.t_start).is_equal(TAG_0_S)
		assert_int(s.posten.size()).is_equal(1)
		assert_int(s.posten[0].menge_teu).is_equal(MENGE)
		assert_int(_konto(e, b).kasse).is_equal(STARTKAPITAL)
		assert_int(_konto(e, b).periode.erloese).is_equal(0)
	assert_int(_schiff(e, SPIELER).posten[0].ausstieg_hafen).is_equal(2)
	assert_int(_schiff(e, KI).posten[0].ausstieg_hafen).is_equal(6)
	assert_int(e.kern.log_laenge()).is_equal(0)
	assert_int(e.kern.fehler_wert()).is_equal(0)


# AC-39: Tabelle des GDD; `hauptbuch` sind die Erlöse aller abgeschlossenen Perioden und der laufenden.
func test_ac39_nach_live_liegt_das_startschiff_am_kai_und_hat_verdient(uhr_s: int, kasse: int, erloese: int,
		_test_parameters := [[TAG_0_S + 77_880, 10_000_000, 630_000], [TAG_0_S + 22_800, 9_920_833, 630_000],
		[TAG_0_S + 21_600, 10_539_722, 0]]) -> void:
	var vorlauf_s: int = _vorlauf(EchterKernAufbau.bauen(uhr_s).befund, 1)
	assert_int(vorlauf_s).is_equal(VORLAUF_HAMBURG_S)
	var e: EchterKernAufbau = _gegruendet(uhr_s, vorlauf_s)
	_bis_live(e)

	assert_int(e.kern.spielzeit_s()).is_equal(uhr_s)
	var s: Schiff = _schiff(e, SPIELER)
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.AM_KAI)
	assert_int(s.hafen).is_equal(2)
	assert_int(s.t_start).is_equal(uhr_s - VORLAUF_HAMBURG_S)
	assert_int(s.t_ankunft).is_equal(uhr_s)
	var k: Konto = _konto(e, SPIELER)
	assert_int(k.kasse).is_equal(kasse)
	assert_int(k.periode.erloese).is_equal(erloese)
	assert_int(_hauptbuch_erloese(k)).is_equal(ERLOES)
	assert_int(e.kern.fehler_wert()).is_equal(0)


# Alle Erlöszeilen des Hauptbuchs, abgeschlossene und laufende Periode.
func _hauptbuch_erloese(k: Konto) -> int:
	var summe: int = 0
	for z: HauptbuchZeile in k.hauptbuch:
		if z.art == HauptbuchZeile.Art.ERLOES:
			summe += z.betrag
	return summe
