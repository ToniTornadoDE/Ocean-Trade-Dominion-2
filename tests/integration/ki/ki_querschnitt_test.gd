## Querschnitt der KI-Reederei mit anderen Systemen im echten Kern (KI Story ki/013, GDD AC-24 `IN`-Teil, AC-39, AC-41):
## höchstens ein Kaufkommando je Sekunde und Besitzer, Wirkung jedes KI-Kaufs, KI-Kommandos mit Eingriffs-ID 0 ohne Maßnahme,
## ohne Prognose-Meldung und ohne Nachweis-Eintrag. Integrationstest: Regeldaten-Dateien, echter Kern, Fake-Uhr und Fake-Speicher.
extends GdUnitTestSuite

const Szenarien := preload("res://tests/fixtures/ki-reederei/ki_szenarien.gd")

const KI: int = 2
const SPIELER: int = 1
const TAKT_S: int = 3600
const KAUFARTEN: Array[StringName] = [&"linie_kaufen", &"kai_kaufen", &"schiff_kaufen", &"region_erschliessen"]
## Arten aus S1 (`schiffszahl_setzen`), S2 (`grundsatz_setzen`) und S5 (`takt_setzen`).
const NICHT_KAUF_S1_S2_S5: Array[StringName] = [&"schiffszahl_setzen", &"grundsatz_setzen", &"takt_setzen"]


## Zählt Meldungen des Kerns an die Prognose (Doppel des [PrognosePort], zählt Läufe und angenommene Spielerkommandos).
class ZaehlPrognose:
	extends PrognosePort
	var laeufe: int = 0
	var gemeldet: Array[Kommando] = []

	func lauf_anfordern(_quelle: StringName, _kandidaten: Array[Kommando], _anlass: StringName) -> int:
		laeufe += 1
		return laeufe

	func lauf_verwerfen(_anlass: StringName) -> void:
		return

	func kommando_angenommen(kommando: Kommando) -> void:
		gemeldet.append(kommando)


func _aufbau(s: Szenarien.Szenario) -> Szenarien.Lauf:

	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	assert_array(l.a.startfehler).is_empty()
	(l.a.system(&"ki") as KiReederei).kommando_port_setzen(l.a.kern.kommando_dienst())
	return l


## Alle Log-Einträge als Liste (Kern-Log, kein öffentlicher Zugriff).
func _log(l: Szenarien.Lauf) -> Array[Kommando]:
	var log: KommandoLog = l.a.kern.get(&"_log") as KommandoLog
	var liste: Array[Kommando] = []
	for i: int in log.groesse():
		liste.append(log.eintrag(i))
	return liste


func _kasse(l: Szenarien.Lauf, besitzer: int) -> int:
	return (l.a.system(&"wirtschaft") as Wirtschaft).konto(besitzer).kasse


## Kaufkommandos von Besitzer 2 je Sekunde (Offset): {offset: [Kommando]}.
func _kaeufe_je_sekunde(l: Szenarien.Lauf) -> Dictionary:
	var je: Dictionary = {}
	for k: Kommando in _log(l):
		if k.besitzer == KI and KAUFARTEN.has(k.art):
			var liste: Array = je.get(k.zeitstempel - l.s0, [])
			liste.append(k)
			je[k.zeitstempel - l.s0] = liste
	return je


## Ob der Kauf [param k] gewirkt hat: Region erschlossen, Linie angelegt, Schiff angelegt.
func _hat_gewirkt(l: Szenarien.Lauf, k: Kommando) -> bool:
	var quellen: Array = k.nutzdaten.get(KommandoDienst.NUTZ_NEUE_QUELLEN, [])
	if k.art == &"region_erschliessen":
		return (l.a.system(&"investitionen") as Investitionen).regionen(KI).has(k.nutzdaten[Investitionen.NUTZ_REGION] as int)
	if k.art == &"linie_kaufen":
		return quellen.size() == 1 and (l.a.system(&"liniennetz") as Liniennetz).zustand().linie(quellen[0] as int) != null
	if k.art == &"schiff_kaufen":
		return quellen.size() == 1 and (l.a.system(&"schiffe") as SchiffeSystem).zustand().schiff(quellen[0] as int) != null
	return false


## Prüft je Lauf: je Sekunde höchstens ein Kaufkommando von Besitzer 2, jeder Kauf hat gewirkt, E des Kerns ist 0.
func _kaeufe_pruefen(l: Szenarien.Lauf) -> Dictionary:
	var je: Dictionary = _kaeufe_je_sekunde(l)
	for sekunde: int in je:
		assert_int((je[sekunde] as Array).size()).is_less_equal(1)
		for k: Kommando in (je[sekunde] as Array):
			assert_bool(_hat_gewirkt(l, k)).is_true()
	assert_int(l.a.kern.fehler_wert()).is_equal(0)
	assert_int((l.a.system(&"ki") as KiReederei).fehlerzaehler()).is_equal(0)
	return je


# AC-39 `IN`: genau ein KI-Kauf bei +3600 (Region 2), keiner sonst in 7 Tagen; er hat gewirkt.
func test_ac39_in_hat_genau_einen_ki_kauf_bei_3600_mit_wirkung() -> void:
	var s: Szenarien.Szenario = Szenarien.in_szenario()
	var l: Szenarien.Lauf = _aufbau(s)
	Szenarien.laufen(l, s, s.dauer_s)
	var je: Dictionary = _kaeufe_pruefen(l)
	assert_array(je.keys()).is_equal([3600])
	assert_int((je[3600] as Array).size()).is_equal(1)
	assert_str(String((je[3600] as Array)[0].art)).is_equal("region_erschliessen")
	# Gegenlauf: dasselbe Log trägt die vier Käufe von Besitzer 1; die Prüfung zählt nur Besitzer 2.
	var spieler_kaeufe: int = 0
	for k: Kommando in _log(l):
		if k.besitzer == SPIELER and KAUFARTEN.has(k.art):
			spieler_kaeufe += 1
	assert_int(spieler_kaeufe).is_equal(4)
	assert_int(l.spieler_ergebnisse.size()).is_equal(4)
	for e: PruefErgebnis in l.spieler_ergebnisse:
		assert_str(String(e.grund)).is_equal("")
		assert_bool(e.angenommen).is_true()


# AC-39 `KI-Kette`: drei Käufe bei +3600, +10 800 und +14 400, dazwischen nur Nicht-Käufe.
func test_ac39_kette_hat_drei_kaeufe_mit_nur_nicht_kaeufen_dazwischen() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_kette()
	var l: Szenarien.Lauf = _aufbau(s)
	Szenarien.laufen(l, s, 18_000)
	var je: Dictionary = _kaeufe_pruefen(l)
	var zug_kaeufe: Array[int] = []
	for sekunde: int in je:
		if sekunde >= TAKT_S:
			zug_kaeufe.append(sekunde)
	assert_array(zug_kaeufe).is_equal([3600, 10_800, 14_400])
	var zwischen: Array[StringName] = []
	for k: Kommando in _log(l):
		if k.besitzer == KI and k.zeitstempel - l.s0 > 3600 and k.zeitstempel - l.s0 < 14_400 and not KAUFARTEN.has(k.art):
			zwischen.append(k.art)
	assert_array(zwischen).is_equal([&"schiffszahl_setzen"])


# AC-39 `KI-Lauf`: 8 Tage, je Sekunde höchstens ein Kauf, jeder Kauf wirkt.
func test_ac39_lauf_hat_je_sekunde_hoechstens_einen_ki_kauf_mit_wirkung() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_lauf()
	var l: Szenarien.Lauf = _aufbau(s)
	Szenarien.laufen(l, s, s.dauer_s)
	var je: Dictionary = _kaeufe_pruefen(l)
	var zuege: int = 0
	for k: Kommando in _log(l):
		if k.besitzer == KI:
			zuege += 1
	# Gegenlauf: der Lauf enthält KI-Kommandos (sonst wäre die Prüfung leer wahr).
	assert_int(zuege).is_greater(0)
	assert_int(je.size()).is_less_equal(zuege)


# AC-24 `IN`: Kassenverlauf der KI und 43 Züge im Dispo ohne Kauf und ohne Kredit.
func test_ac24_in_kassenverlauf_und_43_zuege_im_dispo() -> void:
	var s: Szenarien.Szenario = Szenarien.in_szenario()
	var l: Szenarien.Lauf = _aufbau(s)
	var soll: Array[Array] = [[3600, 4_000_000], [21_600, 3_800_000], [410_400, 200_000], [453_600, -200_000]]
	for punkt: Array in soll:
		Szenarien.laufen(l, s, punkt[0] as int)
		assert_int(_kasse(l, KI)).is_equal(punkt[1] as int)
	var vor: int = _log(l).size()
	var zuege: int = 1
	for offset: int in range(453_600 + TAKT_S, 604_800 + 1, TAKT_S):
		zuege += 1
		Szenarien.laufen(l, s, offset)
	assert_int(zuege).is_equal(43)
	var arten: Array[StringName] = []
	for k: Kommando in _log(l).slice(vor):
		if k.besitzer == KI:
			arten.append(k.art)
	for art: StringName in arten:
		assert_bool(NICHT_KAUF_S1_S2_S5.has(art)).is_true()
	assert_bool(arten.has(&"kredit_aufnehmen")).is_false()
	# Gegenlauf: vor dem Dispo hat die KI gekauft (Region 2 bei +3600), die Art-Prüfung trennt also.
	assert_int(_kaeufe_je_sekunde(l).size()).is_equal(1)


# AC-41: fünf Kommandos der KI mit ID 0, keine Maßnahme, keine Prognose-Meldung, kein Nachweis-Eintrag.
func test_ac41_ki_kommandos_sind_keine_massnahmen_und_ohne_prognose_und_nachweis() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_kette()
	# Besitzer 1 braucht Region 2, bevor `linie_kaufen([1, 3], 0)` gilt (Hafen 3 liegt in Region 2).
	s.spieler_kommandos = [
		{"offset": 3000, "art": &"region_erschliessen", "nutzdaten": {Investitionen.NUTZ_REGION: 2}},
		{"offset": 7300, "art": &"linie_kaufen", "nutzdaten": Szenarien.eingriff_nutzdaten(
				Investitionen.linie_nutzdaten([1, 3] as Array[int], 0, Szenarien.PREIS_LINIE_IN))},
	]
	var nachweis: Nachweis = Nachweis.new()
	s.vor_gruendung = func(a: EchterKernAufbau) -> void:
		a.kern.nachweis_anmelden(nachweis)
		nachweis.planer_quelle_setzen(a.kern.kontroll_planer)
		nachweis.stellschrauben_setzen(a.befund.nachweis_stellschrauben)
		var pe: PrognoseEinstellungen = a.befund.prognose_einstellungen
		var pm: Array[int] = [pe.stufe_klein_pm, pe.stufe_mittel_pm, pe.stufe_gross_pm]
		nachweis.schwellen_quelle_setzen(func() -> Array[int]: return pm)
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	assert_array(l.a.startfehler).is_empty()
	(l.a.system(&"ki") as KiReederei).kommando_port_setzen(l.a.kern.kommando_dienst())
	var prognose: ZaehlPrognose = ZaehlPrognose.new()
	l.a.kern.zwischenstand_ablauf().prognose_anbinden(func() -> PrognosePort: return prognose)
	Szenarien.laufen(l, s, 7400)
	# Gegenlauf-Maßnahme von Besitzer 1: takt_setzen auf der Startlinie mit Eingriffs-ID.
	var eigene_linie: int = 0
	for linie: Linie in (l.a.system(&"liniennetz") as Liniennetz).zustand().linien():
		if linie.besitzer == SPIELER:
			eigene_linie = linie.quelle
			break
	assert_int(eigene_linie).is_not_equal(0)
	var massnahme: PruefErgebnis = Szenarien.spieler_senden(l, &"takt_setzen", Szenarien.eingriff_nutzdaten(
			{Liniennetz.NUTZ_LINIE: eigene_linie, Liniennetz.NUTZ_STUFE: 1}))
	assert_str(String(massnahme.grund)).is_equal("")
	# Ein durchgehender Besuch: Ein Öffnen (Kern Regel 17) leerte die Liste der Maßnahmen.
	Szenarien.laufen(l, s, 18_000, Szenarien.SPRUNG_IM_BESUCH_S)
	for e: PruefErgebnis in l.spieler_ergebnisse:
		assert_str(String(e.grund)).is_equal("")
	assert_int(l.spieler_ergebnisse.size()).is_equal(2)
	# Log: alle KI-Kommandos tragen die ID 0, die fünf Zugkommandos stehen bei +3600 bis +18 000.
	var zug: Array[Kommando] = []
	for k: Kommando in _log(l):
		if k.besitzer == KI:
			assert_int(k.eingriff_id).is_equal(0)
			if k.zeitstempel - l.s0 >= TAKT_S:
				zug.append(k)
	assert_int(zug.size()).is_equal(5)
	assert_str(String(zug[1].art)).is_equal("schiffszahl_setzen")
	assert_int(zug[1].nutzdaten[KiPruefleiter.NUTZ_LINIE] as int).is_equal(20_971_520)
	assert_int(zug[1].nutzdaten[KiPruefleiter.NUTZ_SOLL] as int).is_equal(2)
	var linie_kauf: Kommando = null
	for k: Kommando in _log(l):
		if k.besitzer == SPIELER and k.art == &"linie_kaufen":
			linie_kauf = k
	assert_object(linie_kauf).is_not_null()
	assert_int(linie_kauf.eingriff_id).is_not_equal(0)
	# Brennpunkte: nur die Maßnahme von Besitzer 1 steht in der Liste, kein KI-schiffszahl_setzen.
	var massnahmen: Array[LogEintrag] = BrennpunkteBearbeitet.massnahmen_lesen(l.a.kern.lesesicht_port())
	assert_int(massnahmen.size()).is_equal(1)
	assert_int(massnahmen[0].besitzer).is_equal(SPIELER)
	assert_str(String(massnahmen[0].art)).is_equal("takt_setzen")
	assert_int(massnahmen[0].eingriff_id).is_not_equal(0)
	for e: LogEintrag in massnahmen:
		assert_bool(e.besitzer == KI).is_false()
	# Prognose: kein Lauf, keine Meldung eines KI-Kommandos; die Meldung der drei Spielerkommandos zeigt, dass der Weg lebt.
	assert_int(prognose.laeufe).is_equal(0)
	assert_int(prognose.gemeldet.size()).is_equal(3)
	for k: Kommando in prognose.gemeldet:
		assert_int(k.besitzer).is_equal(SPIELER)
	# Nachweis: Einträge nur für Eingriffe von Besitzer 1 (linie_kaufen, takt_setzen).
	var eintraege: Array[NachweisEintrag] = nachweis.eintraege()
	assert_int(eintraege.size()).is_equal(2)
	for e: NachweisEintrag in eintraege:
		assert_int(e.eingriff_id).is_not_equal(0)
	# Direkter Beweis: legt man dem Nachweis jedes KI-Kommando vor, entsteht kein Eintrag und kein Auftrag.
	var log_liste: Array[Kommando] = _log(l)
	for i: int in log_liste.size():
		if log_liste[i].besitzer == KI:
			var auftraege: Array[KontrollAuftrag] = nachweis.kommando_angenommen(log_liste[i], i, log_liste[i].zeitstempel, null, null)
			assert_int(auftraege.size()).is_equal(0)
	assert_int(nachweis.eintraege().size()).is_equal(2)
	assert_int(l.a.kern.fehler_wert()).is_equal(0)
