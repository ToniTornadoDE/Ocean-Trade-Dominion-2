## Kommandoweg der KI im echten Kern (KI Story ki/013, GDD AC-32, AC-33). KI-Kommandos gehen ohne Journal direkt nach der
## Prüfung in den Kern, in Nachholen und Live; Spielerkommandos nur in Live. In einer Sekunde steht der Zug der KI (Phase 60)
## vor dem Spielerkommando (Phase 255) im Log. Integrationstest: Regeldaten-Dateien, echter Kern, Fake-Uhr und Fake-Speicher.
extends GdUnitTestSuite

const Szenarien := preload("res://tests/fixtures/ki-reederei/ki_szenarien.gd")

const KI: int = 2
const SPIELER: int = 1
const PAUSE_AB_S: int = 3000
const UHR_ZIEL_S: int = 10_000


# Alle Log-Einträge des Besitzers [param besitzer] (Kern-Log, kein öffentlicher Zugriff auf das Objekt).
func _log_von(l: Szenarien.Lauf, besitzer: int) -> Array[Kommando]:
	var log: KommandoLog = l.a.kern.get(&"_log") as KommandoLog
	var treffer: Array[Kommando] = []
	for i: int in log.groesse():
		var k: Kommando = log.eintrag(i)
		if k.besitzer == besitzer:
			treffer.append(k)
	return treffer


func _kasse(l: Szenarien.Lauf, besitzer: int) -> int:
	return (l.a.system(&"wirtschaft") as Wirtschaft).konto(besitzer).kasse


func _spieler_kauf_nutzdaten() -> Dictionary:
	return {Investitionen.NUTZ_REGION: 2}


## Baut `KI-Kette` bis +3000, die KI mit dem Port des Kerns.
func _kette_bis_pause() -> Array:
	var s: Szenarien.Szenario = Szenarien.ki_kette()
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	assert_array(l.a.startfehler).is_empty()
	(l.a.system(&"ki") as KiReederei).kommando_port_setzen(l.a.kern.kommando_dienst())
	Szenarien.laufen(l, s, PAUSE_AB_S)
	return [s, l]


# AC-32: Pausiert läuft kein ki_zug, Nachholen nimmt KI-Kommandos an und lehnt Besitzer 1 mit nicht_live ohne Vormerkung ab.
func test_ac32_pause_ohne_zug_nachholen_nimmt_ki_und_lehnt_spieler_ab() -> void:
	var gerueste: Array = _kette_bis_pause()
	var l: Szenarien.Lauf = gerueste[1]
	assert_str(String(l.a.kern.zustand())).is_equal("live")
	assert_int(_log_von(l, KI).size()).is_equal(2) # Double +100, +200; vor +3600 gibt es keinen Zug
	var vor: int = l.a.kern.log_laenge()
	l.a.kern.sichtbarkeit_setzen(false)
	assert_str(String(l.a.kern.zustand())).is_equal("pausiert")
	l.a.uhr.vorwaerts(UHR_ZIEL_S - PAUSE_AB_S)
	l.a.kern.zeit_pruefen()
	l.a.abarbeiten()
	# Pausiert: Spielzeit steht, kein ki_zug, kein neuer Log-Eintrag; beide Seiten bekommen nicht_live.
	assert_int(l.a.kern.spielzeit_s() - l.s0).is_equal(PAUSE_AB_S)
	assert_int(l.a.kern.log_laenge()).is_equal(vor)
	var ki_k: Kommando = Kommando.new()
	ki_k.besitzer = KI
	ki_k.art = &"region_erschliessen"
	ki_k.nutzdaten = {Investitionen.NUTZ_REGION: 5}
	assert_str(String(l.a.kern.kommando_dienst().kommando_pruefen(ki_k).grund)).is_equal("nicht_live")
	# Nachholen: Tab zeigen.
	l.a.kern.sichtbarkeit_setzen(true)
	assert_str(String(l.a.kern.zustand())).is_equal("nachholen")
	var sp: Kommando = Kommando.new()
	sp.besitzer = SPIELER
	sp.art = &"region_erschliessen"
	sp.nutzdaten = _spieler_kauf_nutzdaten()
	var naechster_eingriff: int = l.a.kern.besitz().naechster_eingriff()
	var abgelehnt: PruefErgebnis = l.a.kern.zwischenstand_ablauf().senden(sp, l.a.uhr.jetzt_s())
	assert_bool(abgelehnt.angenommen).is_false()
	assert_str(String(abgelehnt.grund)).is_equal("nicht_live")
	assert_int(l.a.kern.log_laenge()).is_equal(vor)
	assert_int(l.a.kern.besitz().naechster_eingriff()).is_equal(naechster_eingriff)
	assert_int(_log_von(l, SPIELER).size()).is_equal(0)
	# Gegenlauf: KI-Kommando wird im Nachholen angenommen (Prüfung ohne Wirkung).
	assert_bool(l.a.kern.kommando_dienst().kommando_pruefen(ki_k).angenommen).is_true()
	var n: int = 0
	while l.a.kern.zustand() == &"nachholen" and n < 1000:
		l.a.kern.bild()
		n += 1
	l.a.abarbeiten()
	assert_str(String(l.a.kern.zustand())).is_equal("live")
	# Das Nachholen gibt bei +3600 und +7200 dieselben Kommandos wie AC-15 (Art, quelle), je genau eines, Eingriffs-ID 0.
	var kommandos: Array[Kommando] = _log_von(l, KI).filter(func(k: Kommando) -> bool: return k.zeitstempel - l.s0 >= 3600)
	assert_int(kommandos.size()).is_greater_equal(2)
	var erstes: Kommando = kommandos[0]
	assert_int(erstes.zeitstempel - l.s0).is_equal(3600)
	assert_str(String(erstes.art)).is_equal("schiff_kaufen")
	assert_array(erstes.nutzdaten.get(KommandoDienst.NUTZ_NEUE_QUELLEN, [])).is_equal([20_971_522])
	var zweites: Kommando = kommandos[1]
	assert_int(zweites.zeitstempel - l.s0).is_equal(7200)
	assert_str(String(zweites.art)).is_equal("schiffszahl_setzen")
	assert_int(erstes.eingriff_id).is_equal(0)
	assert_int(zweites.eingriff_id).is_equal(0)
	assert_int(_kasse(l, KI)).is_equal(22_800_000)
	# Gegenlauf Live: derselbe Spielerkauf wird jetzt angenommen.
	var live: PruefErgebnis = l.a.kern.zwischenstand_ablauf().senden(sp, l.a.uhr.jetzt_s())
	assert_bool(live.angenommen).is_true()
	assert_int(_log_von(l, SPIELER).size()).is_equal(1)
	assert_int((l.a.system(&"ki") as KiReederei).fehlerzaehler()).is_equal(0)


# AC-32 Gegenprobe: ohne Pause gibt der Lauf bis +7200 dieselben beiden Kommandos (Referenz AC-15).
func test_ac32_lauf_ohne_pause_hat_dieselben_kommandos_bei_3600_und_7200() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_kette()
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	(l.a.system(&"ki") as KiReederei).kommando_port_setzen(l.a.kern.kommando_dienst())
	Szenarien.laufen(l, s, 7200)
	var ki_log: Array[Kommando] = _log_von(l, KI).filter(func(k: Kommando) -> bool: return k.zeitstempel - l.s0 >= 3600)
	assert_int(ki_log.size()).is_equal(2)
	assert_str(String(ki_log[0].art)).is_equal("schiff_kaufen")
	assert_str(String(ki_log[1].art)).is_equal("schiffszahl_setzen")


# AC-33: IN mit echter KI, Sekunde +3600: KI vor Spieler im Log, beide Käufe wirken.
func test_ac33_in_ki_region_2_steht_vor_dem_spielerkauf_und_beide_wirken() -> void:
	var s: Szenarien.Szenario = Szenarien.in_szenario()
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	assert_array(l.a.startfehler).is_empty()
	(l.a.system(&"ki") as KiReederei).kommando_port_setzen(l.a.kern.kommando_dienst())
	Szenarien.laufen(l, s, 3600)
	assert_int(l.spieler_ergebnisse.size()).is_equal(1)
	assert_bool(l.spieler_ergebnisse[0].angenommen).is_true()
	var ki_k: Array[Kommando] = _log_von(l, KI).filter(func(k: Kommando) -> bool: return k.zeitstempel - l.s0 == 3600)
	assert_int(ki_k.size()).is_equal(1)
	assert_str(String(ki_k[0].art)).is_equal("region_erschliessen")
	assert_int(ki_k[0].nutzdaten[Investitionen.NUTZ_REGION] as int).is_equal(2)
	var sp_k: Array[Kommando] = _log_von(l, SPIELER).filter(func(k: Kommando) -> bool: return k.zeitstempel - l.s0 == 3600)
	assert_int(sp_k.size()).is_equal(1)
	assert_str(String(sp_k[0].art)).is_equal("region_erschliessen")
	assert_int(sp_k[0].nutzdaten[Investitionen.NUTZ_REGION] as int).is_equal(2)
	# Reihenfolge: Log-Index der KI kleiner. Position im Log lesen.
	var log: KommandoLog = l.a.kern.get(&"_log") as KommandoLog
	var pos_ki: int = -1
	var pos_sp: int = -1
	for i: int in log.groesse():
		var k: Kommando = log.eintrag(i)
		if k.zeitstempel - l.s0 == 3600 and k.besitzer == KI:
			pos_ki = i
		if k.zeitstempel - l.s0 == 3600 and k.besitzer == SPIELER:
			pos_sp = i
	assert_int(pos_ki).is_greater_equal(0)
	assert_int(pos_ki).is_less(pos_sp)
	# Wirkung: beide haben Region 2, beide Kassen um den Regionspreis kleiner.
	var inv: Investitionen = l.a.system(&"investitionen") as Investitionen
	assert_array(inv.regionen(KI)).contains([2])
	assert_array(inv.regionen(SPIELER)).contains([2])
	assert_int(_kasse(l, KI)).is_equal(4_000_000)
	assert_int(_kasse(l, SPIELER)).is_equal(Szenarien.KASSE_SPIELER_IN - 6_000_000)
	assert_int((l.a.system(&"ki") as KiReederei).fehlerzaehler()).is_equal(0)


# AC-32 (Zustand Laden): Vor der Gründung und im Laden läuft kein ki_zug und es entsteht kein Log-Eintrag; nach der Gründung
# und nach dem Laden eines Standes zieht die KI wieder (Gegenlauf).
func test_ac32_laden_ohne_zug_und_ohne_log_danach_zieht_die_ki() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_kette()
	var l: Szenarien.Lauf = Szenarien.aufbauen(s, false)
	assert_array(l.a.startfehler).is_empty()
	var zuege: Array[int] = []
	var zaehlen: Callable = func(b: int, _lage: KiLage) -> void: zuege.append(b)
	(l.a.system(&"ki") as KiReederei).lage_beobachter = zaehlen
	assert_str(String(l.a.kern.zustand())).is_equal("laden")
	# Die Uhr läuft drei Stunden, ohne dass die Zeit geprüft wird; Bilder allein führen nicht aus Laden heraus.
	l.a.uhr.vorwaerts(3 * 3600)
	l.a.abarbeiten()
	assert_str(String(l.a.kern.zustand())).is_equal("laden")
	assert_int(zuege.size()).is_equal(0)
	assert_int(l.a.kern.log_laenge()).is_equal(0)
	assert_int(l.a.kern.fehler_wert()).is_equal(0)
	# Gegenlauf Gründung: danach läuft der Zug der KI.
	assert_bool(l.a.gruenden()).is_true()
	l.a.abarbeiten()
	l.s0 = l.a.kern.spielzeit_s()
	var stand: LadeStand = l.a.stand_sichern()
	var uhr_s: int = l.a.uhr.jetzt_s()
	Szenarien.laufen(l, s, 2 * 3600)
	assert_int(zuege.size()).is_equal(2)
	assert_int(zuege[0]).is_equal(KI)
	# Gegenlauf Laden: ein neuer Kern steht im Laden, bis der Stand übernommen ist; erst danach zieht die KI.
	var zuege2: Array[int] = []
	var l2: Szenarien.Lauf = Szenarien.aus_stand_laden(s, stand, uhr_s, l.s0)
	assert_array(l2.a.startfehler).is_empty()
	(l2.a.system(&"ki") as KiReederei).lage_beobachter = func(b: int, _lage: KiLage) -> void: zuege2.append(b)
	# Der geladene Kern hat den Stand übernommen und noch keinen Zug gezogen; die Uhr liegt zwei Tage vor dem Stand.
	assert_str(String(l2.a.kern.lade_grund())).is_empty()
	assert_int(zuege2.size()).is_equal(0)
	assert_int(l2.a.kern.log_laenge()).is_equal(0)
	assert_int(l2.a.kern.spielzeit_s() - l.s0).is_equal(0)
	l2.a.uhr.vorwaerts(2 * 86_400)
	l2.a.kern.zeit_pruefen()
	l2.a.abarbeiten()
	assert_str(String(l2.a.kern.zustand())).is_equal("live")
	assert_int(l2.a.kern.spielzeit_s() - l.s0).is_equal(2 * 86_400)
	# Das Nachholen der zwei Tage hat 48 Züge gezogen (Gegenlauf zum Laden ohne Zug).
	assert_int(zuege2.size()).is_equal(48)
	assert_int(l2.a.kern.fehler_wert()).is_equal(0)
