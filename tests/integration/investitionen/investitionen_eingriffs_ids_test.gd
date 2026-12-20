## Kommandoregistrierung, Eingriffs-IDs und Kontingent `investitionen_nachweis_max` mit echtem Kern (Investitionen Story 011;
## GDD Regeln 1, 7 bis 9, Edge Case "Fenster hat schon `investitionen_nachweis_max` Investitionen"; AC-6, AC-14, AC-15,
## AC-16 Kern-Teil; TR-investitionen-001, TR-investitionen-006). Kern, Wirtschaft, Liniennetz, Schiffe, Engpass und
## Investitionen sind die Produktionsklassen ([EchterKernAufbau]); Uhr, Scheibe und Speicher sind Fakes. Der echte [Nachweis]
## hängt vor der ersten Maschine am Kern, wie es der Host tut; die Kontrollaufträge liest der Test aus der
## [KontrollVerwaltung].
##
## Abweichung von der Wortwahl des GDD: AC-14 und AC-15 nennen die Doubles `LT-Double` und `IN-Welt`; hier laufen sie gegen
## die echten Systeme und die Produktions-Regeldaten (Preise gleich: Linie 2 000 000, Kai 3 000 000, Schiff K 7 200 000,
## Region 3 mit zwei bekannten Regionen 10 800 000, zusammen 23 000 000). "Region 2 erschlossen (Seam, ohne Kauf)" hat keinen
## Seam in [Investitionen]; der Test kauft Region 2 vorab und rechnet die Kaufzeile als Unterschied vor und nach der Folge.
extends GdUnitTestSuite

const SPIELER: int = 1
const KI: int = 2
const KLASSE_K: int = 1
## Kaufpreis Klasse K aus den Weltdaten (`kaufpreis` der Schiffsklasse 1).
const PREIS_SCHIFF_K: int = 7_200_000
const HEIMATHAFEN: int = EchterKernAufbau.HEIMATHAFEN
## Hafen 3 liegt in Region 2 (Weltdaten).
const HAFEN_REGION_2: int = 3
const REGELDATEN_PFAD: String = "res://assets/data/regeldaten/regeldaten.json"
const REGION_2: int = 2
const REGION_3: int = 3
## Ausgangskasse des Falls: Kaufsumme von AC-14 plus 7 000 000 Rest (AC-14: 30 000 000 vor, 7 000 000 nach den Käufen).
const REST_AC14: int = 7_000_000
## Die vier Kaufarten dieses Systems und die Arten, die es nie als Kommando geben darf (Control Manifest, Forbidden).
const KAUFARTEN: Array[StringName] = [&"linie_kaufen", &"kai_kaufen", &"schiff_kaufen", &"region_erschliessen"]
const VERBOTENE_ARTEN: Array[StringName] = [&"schiff_anlegen", &"linie_anlegen", &"kais_setzen", &"schiff_verkaufen",
		&"schiff_umruesten", &"kai_rueckbau", &"kai_zurueckbauen", &"linie_verkaufen", &"verkaufen", &"umruesten"]

var _a: EchterKernAufbau
var _nachweis: Nachweis


## Heimathafen der KI (Besitzer 2) aus dem Abschnitt `ki` der Regeldaten des MVP (ki/003).
func _ki_heimathafen() -> int:
	var befund: LadeBefund = RegeldatenLader.new().laden(FileAccess.get_file_as_string(REGELDATEN_PFAD), "", "", "")
	return befund.ki_regeldaten.heimathaefen()[KI] as int


func before_test() -> void:
	_a = EchterKernAufbau.bauen()
	assert_array(_a.startfehler).is_empty()
	_nachweis = Nachweis.new()
	_a.kern.nachweis_anmelden(_nachweis)
	_nachweis.planer_quelle_setzen(_a.kern.kontroll_planer)
	assert_bool(_a.gruenden()).is_true()
	_a.abarbeiten()


func after_test() -> void:
	_a = null
	_nachweis = null


# --- Hilfen ---

func _wirtschaft() -> Wirtschaft:
	return _a.system(&"wirtschaft") as Wirtschaft


func _huelle() -> Investitionen:
	return _a.system(&"investitionen") as Investitionen


func _kasse_setzen(wert: int) -> void:
	assert_bool(WirtschaftSeams.new(true).kasse_setzen(_wirtschaft().konto(SPIELER), wert)).is_true()


func _kasse() -> int:
	return _wirtschaft().konto(SPIELER).kasse


## Summe aller Kaufzeilen des Hauptbuchs von Besitzer 1 (über alle Perioden).
func _kaufzeilen() -> int:
	var summe: int = 0
	for zeile: HauptbuchZeile in _wirtschaft().konto(SPIELER).hauptbuch:
		if zeile.art == HauptbuchZeile.Art.KAUF:
			summe += zeile.betrag
	return summe


## Sendet [param art] von Besitzer 1 über den Weg des Hosts; [param eingriff] fordert die Eingriffs-ID an.
func _senden(art: StringName, nutzdaten: Dictionary, eingriff: bool) -> PruefErgebnis:
	var k: Kommando = Kommando.new()
	k.art = art
	k.besitzer = SPIELER
	k.nutzdaten = nutzdaten.duplicate()
	if eingriff:
		k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	var e: PruefErgebnis = _a.kern.zwischenstand_ablauf().senden(k, _a.kern.spielzeit_s())
	_a.abarbeiten()
	return e


## Muss angenommen sein, sonst wären die Folgeprüfungen leer wahr.
func _angenommen(e: PruefErgebnis) -> PruefErgebnis:
	assert_str(String(e.grund)).is_equal("")
	assert_bool(e.angenommen).is_true()
	return e


func _kai_nutzdaten(zahl: int) -> Dictionary:
	return Investitionen.kai_nutzdaten(HAFEN_REGION_2, zahl, _huelle().regeldaten().kai_preis())


func _linie_nutzdaten(haefen: Array[int]) -> Dictionary:
	return Investitionen.linie_nutzdaten(haefen, 0, _huelle().regeldaten().linie_preis())


func _region_2_kaufen() -> void:
	_angenommen(_senden(&"region_erschliessen", {Investitionen.NUTZ_REGION: REGION_2}, false))


## Die erste Linie von Besitzer 1 (Startlinie aus der Gründung).
func _startlinie() -> int:
	for linie: Linie in (_a.system(&"liniennetz") as Liniennetz).zustand().linien():
		if linie.besitzer == SPIELER:
			return linie.quelle
	return Kennungen.KEINE_QUELLE


func _kais(hafen: int) -> int:
	return (_a.system(&"engpass") as Engpass).kais_von(SPIELER, hafen)


func _log() -> Array[LogEintrag]:
	return _a.kern.lesesicht_port().log_lesen(0, 100)


func _auftrags_ids() -> Array[int]:
	var ids: Array[int] = []
	for auftrag: KontrollAuftrag in _a.kern.kontroll_verwaltung().offene_in_reihenfolge():
		ids.append(auftrag.eingriff_id)
	return ids


## Kaufsumme von AC-14 aus den Regeldaten: Linie + Kai + Schiff K + Region mit zwei bekannten Regionen (23 000 000).
func _kaufsumme_ac14() -> int:
	var r: InvestitionenRegeldaten = _huelle().regeldaten()
	return r.linie_preis() + r.kai_preis() + PREIS_SCHIFF_K + InvestitionenFormeln.region_preis(r, 2)


## Ausgangskasse von AC-14: Kaufsumme plus Rest (30 000 000).
func _kasse_ausgang() -> int:
	return _kaufsumme_ac14() + REST_AC14


## Kontingente aus der Klasse-B-Datei der Produktion (Text, ADR-0004 §2).
func _klasse_b(name: StringName) -> int:
	return int(Fracht30Lauf.klasse_b_lesen()[String(name)])


## Erlaubte Nutzdaten-Schlüssel der vier Kaufarten samt der Kernschlüssel des Dienstes.
func _erlaubte_schluessel() -> Array[String]:
	return [Investitionen.NUTZ_REGION, Investitionen.NUTZ_HAEFEN, Investitionen.NUTZ_STUFE, Investitionen.NUTZ_KAUFPREIS,
			Investitionen.NUTZ_HAFEN, Investitionen.NUTZ_ZAHL, InvestitionenKauf.NUTZ_KLASSE,
			KommandoDienst.NUTZ_STAMM_NEU, KommandoDienst.NUTZ_NEUE_QUELLEN, KommandoDienst.NUTZ_EINGRIFF,
			ZwischenstandAblauf.NUTZ_MARKE]


# --- AC-6 ---

func test_ac6_registrierung_hat_genau_die_vier_kaufarten_und_linie_aufloesen_nur_bei_liniennetz() -> void:
	var je_art: Dictionary = {}
	for system: Fachsystem in _a.kern.module_in_ordnung():
		for art: StringName in system.kommandoarten():
			var halter: Array = je_art.get(art, [])
			halter.append(system.schluessel())
			je_art[art] = halter
	var eigene: Array[StringName] = _huelle().kommandoarten()
	assert_int(eigene.size()).is_equal(4)
	for art: StringName in KAUFARTEN:
		assert_bool(eigene.has(art)).is_true()
		assert_array(je_art[art]).is_equal([&"investitionen"])
	# `linie_aufloesen` ist bei Liniennetz und Takt registriert, nicht doppelt und nicht bei Investitionen.
	assert_bool(eigene.has(&"linie_aufloesen")).is_false()
	assert_array(je_art[&"linie_aufloesen"]).is_equal([&"liniennetz"])
	for art: StringName in VERBOTENE_ARTEN:
		assert_bool(je_art.has(art)).is_false()
	for art: StringName in je_art:
		assert_int((je_art[art] as Array).size()).is_equal(1)


func test_ac6_angenommener_kauf_hinterlaesst_genau_einen_log_eintrag_mit_der_kaufart() -> void:
	_region_2_kaufen()
	_kasse_setzen(_kasse_ausgang())
	var vorher: int = _a.kern.log_laenge()
	var faelle: Array[Dictionary] = [
		{&"art": &"linie_kaufen", &"nutz": _linie_nutzdaten([HEIMATHAFEN, HAFEN_REGION_2] as Array[int]), &"eingriff": true},
		{&"art": &"kai_kaufen", &"nutz": _kai_nutzdaten(_kais(HAFEN_REGION_2) + 1), &"eingriff": true},
		{&"art": &"schiff_kaufen", &"nutz": InvestitionenKauf.schiff_nutzdaten(HEIMATHAFEN, KLASSE_K), &"eingriff": false},
		{&"art": &"region_erschliessen", &"nutz": {Investitionen.NUTZ_REGION: REGION_3}, &"eingriff": false},
	]
	for n: int in faelle.size():
		var f: Dictionary = faelle[n]
		_angenommen(_senden(f[&"art"] as StringName, f[&"nutz"] as Dictionary, f[&"eingriff"] as bool))
		assert_int(_a.kern.log_laenge()).is_equal(vorher + n + 1)
		assert_str(String(_log()[vorher + n].art)).is_equal(String(f[&"art"]))
	assert_int(_fehler()).is_equal(0)


func test_ac6_ki_kauf_wird_angenommen_und_steht_mit_der_kaufart_im_log() -> void:
	# Besitzer 2 (KI-Reederei) hat ein Konto und den Heimathafen 5 aus der Gründung; das Kommando geht ohne Zwischenstand
	# und ohne Eingriffs-ID direkt durch den Dienst des Kerns.
	assert_object(_wirtschaft().konto(KI)).is_not_null()
	var vorher: int = _a.kern.log_laenge()
	var k: Kommando = Kommando.new()
	k.art = &"schiff_kaufen"
	k.besitzer = KI
	k.nutzdaten = InvestitionenKauf.schiff_nutzdaten(_ki_heimathafen(), KLASSE_K)
	var kasse_vorher: int = _wirtschaft().konto(KI).kasse
	var e: PruefErgebnis = _angenommen(_a.kern.kommando_dienst().kommando_senden(k))
	# Das Kommando wirkt in Phase 255 der Sekunde; die Uhr läuft eine Sekunde weiter.
	_a.live(2, 1)
	assert_int(e.eingriff_id).is_equal(Kennungen.KEIN_EINGRIFF)
	assert_int(_a.kern.log_laenge()).is_equal(vorher + 1)
	var eintrag: LogEintrag = _log()[vorher]
	assert_str(String(eintrag.art)).is_equal("schiff_kaufen")
	assert_int(eintrag.besitzer).is_equal(KI)
	assert_int(_wirtschaft().konto(KI).kasse).is_equal(kasse_vorher - PREIS_SCHIFF_K)
	assert_int(_nachweis.eintraege().size()).is_equal(0)


func _fehler() -> int:
	return _a.kern.fehler_wert()


# --- AC-14 ---

func test_ac14_vier_kaeufe_eingriffs_ids_nur_bei_linie_und_kai() -> void:
	_region_2_kaufen()
	_kasse_setzen(_kasse_ausgang())
	var kauf_vorher: int = _kaufzeilen()
	var zaehler_vorher: int = _a.kern.besitz().naechster_eingriff()
	var linie: PruefErgebnis = _angenommen(_senden(&"linie_kaufen",
			_linie_nutzdaten([HEIMATHAFEN, HAFEN_REGION_2] as Array[int]), true))
	var kai: PruefErgebnis = _angenommen(_senden(&"kai_kaufen", _kai_nutzdaten(_kais(HAFEN_REGION_2) + 1), true))
	var schiff: PruefErgebnis = _angenommen(_senden(&"schiff_kaufen",
			InvestitionenKauf.schiff_nutzdaten(HEIMATHAFEN, KLASSE_K), false))
	var region: PruefErgebnis = _angenommen(_senden(&"region_erschliessen", {Investitionen.NUTZ_REGION: REGION_3}, false))
	assert_int(linie.eingriff_id).is_not_equal(Kennungen.KEIN_EINGRIFF)
	assert_int(kai.eingriff_id).is_not_equal(Kennungen.KEIN_EINGRIFF)
	assert_int(linie.eingriff_id).is_less(kai.eingriff_id)
	assert_int(schiff.eingriff_id).is_equal(Kennungen.KEIN_EINGRIFF)
	assert_int(region.eingriff_id).is_equal(Kennungen.KEIN_EINGRIFF)
	assert_int(_a.kern.besitz().naechster_eingriff()).is_equal(zaehler_vorher + 2)
	assert_int(_kaufzeilen() - kauf_vorher).is_equal(_kaufsumme_ac14())
	assert_int(_kasse()).is_equal(REST_AC14)
	# Das Log trägt die ID bei `linie_kaufen` (a) und `kai_kaufen` (b), sonst 0; Nutzdaten tragen keine ID.
	var log: Array[LogEintrag] = _log()
	var ids: Dictionary = {}
	for eintrag: LogEintrag in log:
		ids[eintrag.art] = eintrag.eingriff_id
		# Die Nutzdaten tragen nur die Schlüssel des Kaufs und die Anforderung `NUTZ_EINGRIFF` (ein Wahrwert), nie die ID.
		for schluessel: Variant in eintrag.nutzdaten.keys():
			assert_bool(_erlaubte_schluessel().has(String(schluessel))).is_true()
		assert_bool(eintrag.nutzdaten.has("eingriff_id")).is_false()
	assert_int(ids[&"linie_kaufen"] as int).is_equal(linie.eingriff_id)
	assert_int(ids[&"kai_kaufen"] as int).is_equal(kai.eingriff_id)
	assert_int(ids[&"schiff_kaufen"] as int).is_equal(Kennungen.KEIN_EINGRIFF)
	assert_int(ids[&"region_erschliessen"] as int).is_equal(Kennungen.KEIN_EINGRIFF)
	# Die neue Linie speichert keine Eingriffs-ID: Quelle und Besitzer sind alles, was sie von der Annahme trägt.
	var neu: Linie = null
	for kandidat: Linie in (_a.system(&"liniennetz") as Liniennetz).zustand().linien():
		if kandidat.besitzer == SPIELER and kandidat.haefen == ([HEIMATHAFEN, HAFEN_REGION_2] as Array[int]):
			neu = kandidat
	assert_object(neu).is_not_null()
	assert_bool(neu.get_property_list().any(func(p: Dictionary) -> bool: return String(p["name"]).contains("eingriff"))).is_false()
	assert_int(_fehler()).is_equal(0)


# --- AC-15 ---

func test_ac15_linie_aufloesen_traegt_eine_id_und_kostet_nichts() -> void:
	var linie: int = _startlinie()
	assert_int(linie).is_not_equal(Kennungen.KEINE_QUELLE)
	var kasse_vorher: int = _kasse()
	var kaufzeilen_vorher: int = _kaufzeilen()
	var zeilen_vorher: int = _wirtschaft().konto(SPIELER).hauptbuch.size()
	var zaehler_vorher: int = _a.kern.besitz().naechster_eingriff()
	var e: PruefErgebnis = _angenommen(_senden(Liniennetz.ART_LINIE_AUFLOESEN, {Liniennetz.NUTZ_LINIE: linie}, true))
	assert_int(e.eingriff_id).is_not_equal(Kennungen.KEIN_EINGRIFF)
	assert_int(_a.kern.besitz().naechster_eingriff()).is_equal(zaehler_vorher + 1)
	var eintrag: LogEintrag = _log()[_log().size() - 1]
	assert_str(String(eintrag.art)).is_equal("linie_aufloesen")
	assert_int(eintrag.eingriff_id).is_equal(e.eingriff_id)
	assert_int(int(eintrag.nutzdaten[Liniennetz.NUTZ_LINIE])).is_equal(linie)
	assert_int(_kasse()).is_equal(kasse_vorher)
	assert_int(_kaufzeilen()).is_equal(kaufzeilen_vorher)
	assert_int(_wirtschaft().konto(SPIELER).hauptbuch.size()).is_equal(zeilen_vorher)
	assert_bool(KontrollPlaner.ist_investition(Liniennetz.ART_LINIE_AUFLOESEN)).is_true()
	assert_int(_fehler()).is_equal(0)


func test_ac15_unbekannte_linie_lautet_linie_unbekannt_und_verbraucht_keine_id() -> void:
	var zaehler_vorher: int = _a.kern.besitz().naechster_eingriff()
	var laenge_vorher: int = _a.kern.log_laenge()
	var e: PruefErgebnis = _senden(Liniennetz.ART_LINIE_AUFLOESEN, {Liniennetz.NUTZ_LINIE: 987_654}, true)
	assert_bool(e.angenommen).is_false()
	assert_str(String(e.grund)).is_equal("linie_unbekannt")
	assert_int(_a.kern.besitz().naechster_eingriff()).is_equal(zaehler_vorher)
	assert_int(_a.kern.log_laenge()).is_equal(laenge_vorher)


# --- AC-16 (Kern-Teil) und Kontingentfall ---

func test_ac16_drei_massnahmen_dann_linie_kai_aufloesen_kontingent_trennt_die_plaetze() -> void:
	var planer: KontrollPlaner = _a.kern.kontroll_planer()
	assert_int(planer.eingriffe_nachweis_max).is_equal(_klasse_b(KontrollPlaner.NAME_EINGRIFFE))
	assert_int(planer.investitionen_nachweis_max).is_equal(_klasse_b(KontrollPlaner.NAME_INVESTITIONEN))
	assert_int(_klasse_b(KontrollPlaner.NAME_EINGRIFFE)).is_equal(3)
	assert_int(_klasse_b(KontrollPlaner.NAME_INVESTITIONEN)).is_equal(2)
	_region_2_kaufen()
	_kasse_setzen(_kasse_ausgang())
	var startlinie: int = _startlinie()
	var massnahmen: Array[int] = []
	for stufe: int in [1, 2, 3]:
		var m: PruefErgebnis = _angenommen(_senden(Liniennetz.ART_TAKT_SETZEN,
				{Liniennetz.NUTZ_LINIE: startlinie, Liniennetz.NUTZ_STUFE: stufe}, true))
		massnahmen.append(m.eingriff_id)
	var linie: PruefErgebnis = _angenommen(_senden(&"linie_kaufen",
			_linie_nutzdaten([HEIMATHAFEN, HAFEN_REGION_2] as Array[int]), true))
	var kai: PruefErgebnis = _angenommen(_senden(&"kai_kaufen", _kai_nutzdaten(_kais(HAFEN_REGION_2) + 1), true))
	var aufloesen: PruefErgebnis = _angenommen(_senden(Liniennetz.ART_LINIE_AUFLOESEN,
			{Liniennetz.NUTZ_LINIE: startlinie}, true))
	for e: PruefErgebnis in [linie, kai, aufloesen]:
		assert_int(e.eingriff_id).is_not_equal(Kennungen.KEIN_EINGRIFF)
	var ids: Array[int] = _auftrags_ids()
	# Alle drei Maßnahmen, Linien- und Kaikauf und der Verlauf ohne alle (ID 0); die dritte Investition hat keinen.
	for id: int in massnahmen:
		assert_bool(ids.has(id)).is_true()
	assert_bool(ids.has(linie.eingriff_id)).is_true()
	assert_bool(ids.has(kai.eingriff_id)).is_true()
	assert_bool(ids.has(Kennungen.KEIN_EINGRIFF)).is_true()
	assert_bool(ids.has(aufloesen.eingriff_id)).is_false()
	assert_int(ids.size()).is_equal(6)
	# Alle drei wirken: Kai gekauft, Startlinie aufgelöst, neue Linie angelegt; kein Kauf wurde gesperrt.
	assert_int(_kais(HAFEN_REGION_2)).is_equal(2)
	assert_int(_nachweis.eintraege().size()).is_equal(6)
	assert_int(_fehler()).is_equal(0)


func test_kontingentfall_dritter_kaikauf_wirkt_ohne_kontrollverlauf() -> void:
	_kasse_setzen(_kasse_ausgang())
	var ausgang: int = _kais(HEIMATHAFEN)
	var ids: Array[int] = []
	for n: int in 3:
		var e: PruefErgebnis = _angenommen(_senden(&"kai_kaufen",
				Investitionen.kai_nutzdaten(HEIMATHAFEN, ausgang + n + 1, _huelle().regeldaten().kai_preis()), true))
		assert_int(e.eingriff_id).is_not_equal(Kennungen.KEIN_EINGRIFF)
		ids.append(e.eingriff_id)
	# Kein Kauf wird gesperrt: alle drei Kais stehen, alle drei sind bezahlt, alle drei tragen eine ID.
	assert_int(_kais(HEIMATHAFEN)).is_equal(ausgang + 3)
	assert_int(_kasse()).is_equal(_kasse_ausgang() - 3 * _huelle().regeldaten().kai_preis())
	assert_int(ids[0]).is_less(ids[1])
	assert_int(ids[1]).is_less(ids[2])
	var auftraege: Array[int] = _auftrags_ids()
	assert_bool(auftraege.has(ids[0])).is_true()
	assert_bool(auftraege.has(ids[1])).is_true()
	assert_bool(auftraege.has(ids[2])).is_false()
	# Ab zwei Plätzen läuft zusätzlich der Verlauf ohne alle.
	assert_bool(auftraege.has(Kennungen.KEIN_EINGRIFF)).is_true()
	assert_int(auftraege.size()).is_equal(3)
	# Der Kaikauf nimmt keiner Maßnahme den Platz: eine Maßnahme danach bekommt ihren Verlauf.
	var takt: PruefErgebnis = _angenommen(_senden(Liniennetz.ART_TAKT_SETZEN,
			{Liniennetz.NUTZ_LINIE: _startlinie(), Liniennetz.NUTZ_STUFE: 1}, true))
	assert_bool(_auftrags_ids().has(takt.eingriff_id)).is_true()
	assert_int(_fehler()).is_equal(0)
