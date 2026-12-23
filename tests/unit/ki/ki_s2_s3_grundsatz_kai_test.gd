## S2 Grundsatz und S3 Kai der KI-Prüfleiter (Story ki/010, AC-18 bis AC-20; Regel 5 S2/S3, Regel 7, Formel „Ruhezeit der
## Grundsätze“). Unit-Test ohne Kern und Dateizugriff; `grundsatz_seit` in der Wirkung des Zugs prüft der Hüllentest unten.
extends GdUnitTestSuite

const Bau := preload("res://tests/support/ki/ki_leiter_bau.gd")
const Doubles := preload("res://tests/support/ki/ki_lese_doubles.gd")
const KiWeltKlasse := preload("res://tests/fixtures/ki-reederei/ki_welt.gd")

const KI: int = 2
const T_W: int = 1_794_096_000
const KAI: Array[int] = [0]
const UMSTIEG: Array[int] = [1]
const KAI_UMSTIEG: Array[int] = [0, 1]


func _grundsatz(fach: StringName, wahl: StringName) -> Dictionary:
	return {Engpass.NUTZ_FACH: String(fach), Engpass.NUTZ_WAHL: String(wahl)}


# Prüft ein `grundsatz_setzen(fach, wahl)` gegen die Nutzdaten-Schlüssel von Engpass.
func _pruefe_grundsatz(k: Kommando, fach: StringName, wahl: StringName) -> void:
	assert_object(k).is_not_null()
	assert_str(String(k.art)).is_equal(String(Engpass.ART_GRUNDSATZ_SETZEN))
	assert_str(String(k.nutzdaten[Engpass.NUTZ_FACH])).is_equal(String(fach))
	assert_str(String(k.nutzdaten[Engpass.NUTZ_WAHL])).is_equal(String(wahl))
	assert_int(k.besitzer).is_equal(KI)
	assert_int(k.eingriff_id).is_equal(0)


func test_nutzdaten_vertraege_gleich_den_fremden_systemen() -> void:
	assert_str(String(KiPruefleiter.ART_KAI_KAUFEN)).is_equal(String(Investitionen.ART_KAI_KAUFEN))
	assert_str(KiPruefleiter.NUTZ_ZAHL).is_equal(Investitionen.NUTZ_ZAHL)
	assert_str(KiPruefleiter.NUTZ_HAFEN).is_equal(Investitionen.NUTZ_HAFEN)
	assert_str(KiPruefleiter.NUTZ_KAUFPREIS).is_equal(Investitionen.NUTZ_KAUFPREIS)
	assert_str(String(KiPruefleiter.ART_TAKT_SETZEN)).is_equal(String(Liniennetz.ART_TAKT_SETZEN))
	assert_str(KiPruefleiter.NUTZ_LINIE).is_equal(Liniennetz.NUTZ_LINIE)
	assert_str(KiPruefleiter.NUTZ_STUFE).is_equal(Liniennetz.NUTZ_STUFE)
	assert_str(String(KiPruefleiter.ART_GRUNDSATZ_SETZEN)).is_equal(String(Engpass.ART_GRUNDSATZ_SETZEN))
	assert_str(KiPruefleiter.NUTZ_FACH).is_equal(Engpass.NUTZ_FACH)
	assert_str(KiPruefleiter.NUTZ_WAHL).is_equal(Engpass.NUTZ_WAHL)
	assert_int(KiLage.GRUND_KAI).is_equal(EngpassBesitzerSicht.Grund.KAI)
	assert_int(KiLage.GRUND_UMSTIEG).is_equal(EngpassBesitzerSicht.Grund.UMSTIEG)
	assert_int(KiLage.LAGE_IM_TAKT).is_equal(LageUrteil.Lage.IM_TAKT)
	var wahlen: Array[StringName] = EngpassZustand.BEI_STAU_WAHLEN
	assert_array(wahlen).contains([KiPruefleiter.WAHL_VOLL_LADEN, KiPruefleiter.WAHL_KURZ_LADEN])
	assert_array(EngpassZustand.BEIM_LADEN_WAHLEN).contains([KiPruefleiter.WAHL_AELTESTE, KiPruefleiter.WAHL_DIREKT])


# --- AC-18: Kai-Engpass an 5, kais 1, kasse 4 599 999 ---

func _lage_ac18(kasse: int, bei_stau: StringName, seit: int) -> KiLage:
	var l: KiLage = Bau.lage(kasse)
	Bau.engpass(l, 5, KAI, 500, 1)
	l.grundsatz_bei_stau = bei_stau
	l.seit_bei_stau = seit
	return l


func test_ac18_zug_3600_s3_nicht_gedeckt_s2_setzt_kurz_laden() -> void:
	var port: Bau.PortDouble = Bau.PortDouble.new()
	var k: Kommando = Bau.leiter(port).laufen(_lage_ac18(4_599_999, &"voll_laden", 0), T_W + 3600)
	_pruefe_grundsatz(k, &"bei_stau", &"kurz_laden")
	assert_int(port.geprueft.size()).is_equal(1)


func test_ac18_zug_7200_s2_greift_nicht_s8_kredit_fuer_s3() -> void:
	var port: Bau.PortDouble = Bau.PortDouble.new()
	var k: Kommando = Bau.leiter(port).laufen(_lage_ac18(4_599_999, &"kurz_laden", T_W + 3600), T_W + 7200)
	assert_str(String(k.art)).is_equal("kredit_aufnehmen")
	assert_dict(k.nutzdaten).is_equal({KiPruefleiter.NUTZ_BETRAG: 1})
	# Kein `kommando_pruefen` für einen Grundsatz, S3 (nicht gedeckt) und S7 prüfen nichts: nur der Kredit.
	assert_int(port.geprueft.size()).is_equal(1)
	assert_str(String(port.geprueft[0].art)).is_equal("kredit_aufnehmen")


func test_ac18_zug_10800_s3_kai_kaufen_5_2() -> void:
	var port: Bau.PortDouble = Bau.PortDouble.new()
	var l: KiLage = _lage_ac18(4_600_000, &"kurz_laden", T_W + 3600)
	var k: Kommando = Bau.leiter(port).laufen(l, T_W + 10_800)
	assert_str(String(k.art)).is_equal(String(Investitionen.ART_KAI_KAUFEN))
	assert_dict(k.nutzdaten).is_equal(Investitionen.kai_nutzdaten(5, 2, Bau.KAI_PREIS))
	assert_int(k.besitzer).is_equal(KI)
	assert_int(k.eingriff_id).is_equal(0)
	# Die Kasse nach dem Kauf: 4 600 000 - 3 000 000 = 1 600 000 (die Buchung selbst gehört Investitionen).
	assert_int(l.kasse - Bau.KAI_PREIS).is_equal(1_600_000)


func test_s3_ruft_vorpruefen_vor_kommando_pruefen() -> void:
	var protokoll: Array[StringName] = []
	var leiter: KiPruefleiter = Bau.leiter(Bau.PortDouble.new())
	leiter.beobachter = func(name: StringName, _a: Array) -> void: protokoll.append(name)
	leiter.laufen(_lage_ac18(4_600_000, &"kurz_laden", T_W), T_W + 10_800)
	assert_array(protokoll).is_equal([&"kauf_vorpruefen", &"kommando_pruefen"])


func test_s3_vorpruefung_lehnt_ab_kein_kommando_pruefen() -> void:
	var port: Bau.PortDouble = Bau.PortDouble.new()
	var r: Doubles.Register = Doubles.Register.new()
	var sicht: Bau.VorpruefSicht = Bau.VorpruefSicht.new()
	sicht.antwort = InvestitionenLesesicht.GRUND_HAFEN_NICHT_ERSCHLOSSEN
	r.sichten = {&"investitionen": sicht}
	var leiter: KiPruefleiter = KiPruefleiter.new(Bau.welt(), Bau.regeldaten(), r, port)
	leiter.kaisregel_setzen(4)
	assert_object(leiter.laufen(_lage_ac18(4_600_000, &"kurz_laden", T_W), T_W + 10_800)).is_null()
	assert_int(port.geprueft.size()).is_equal(0)


func test_s3_ohne_s2_wenn_s3_loesen_kann() -> void:
	# Kasse reicht: S2 setzt nichts (S3 löst den Engpass), S3 kauft.
	var k: Kommando = Bau.leiter(Bau.PortDouble.new()).laufen(_lage_ac18(10_000_000, &"voll_laden", 0), T_W + 3600)
	assert_str(String(k.art)).is_equal(String(Investitionen.ART_KAI_KAUFEN))


func test_s3_schwerster_engpass_dann_kleinere_hafenkennung() -> void:
	var l: KiLage = Bau.lage(20_000_000)
	Bau.engpass(l, 7, KAI, 400, 2)
	Bau.engpass(l, 6, KAI, 400, 1)
	Bau.engpass(l, 8, KAI, 300, 1)
	var k: Kommando = Bau.leiter(Bau.PortDouble.new()).laufen(l, T_W + 3600)
	assert_int(k.nutzdaten[KiPruefleiter.NUTZ_HAFEN] as int).is_equal(6)
	assert_int(k.nutzdaten[KiPruefleiter.NUTZ_ZAHL] as int).is_equal(2)
	l = Bau.lage(20_000_000)
	Bau.engpass(l, 7, KAI, 500, 2)
	Bau.engpass(l, 6, KAI, 400, 1)
	k = Bau.leiter(Bau.PortDouble.new()).laufen(l, T_W + 3600)
	assert_int(k.nutzdaten[KiPruefleiter.NUTZ_HAFEN] as int).is_equal(7)
	assert_int(k.nutzdaten[KiPruefleiter.NUTZ_ZAHL] as int).is_equal(3)


func test_s3_nur_umstieg_engpass_kein_kai_kauf() -> void:
	var l: KiLage = Bau.lage(20_000_000)
	Bau.engpass(l, 5, UMSTIEG, 500, 1)
	var k: Kommando = Bau.leiter(Bau.PortDouble.new()).laufen(l, T_W + 3600)
	_pruefe_grundsatz(k, &"beim_laden", &"direkt")


func test_s3_kais_max_erreicht_ueberspringt_den_hafen() -> void:
	var l: KiLage = Bau.lage(20_000_000)
	Bau.engpass(l, 5, KAI, 500, 4)
	Bau.engpass(l, 6, KAI, 300, 1)
	l.grundsatz_bei_stau = &"kurz_laden"
	var k: Kommando = Bau.leiter(Bau.PortDouble.new()).laufen(l, T_W + 3600)
	assert_int(k.nutzdaten[KiPruefleiter.NUTZ_HAFEN] as int).is_equal(6)


func test_s3_kassenmangel_vorgemerkt_fuer_s8() -> void:
	var leiter: KiPruefleiter = Bau.leiter(Bau.PortDouble.new())
	leiter.laufen(_lage_ac18(4_599_999, &"kurz_laden", T_W), T_W + 7200)
	assert_int(leiter.kassenmangel_bedarf).is_equal(Bau.KAI_PREIS + Bau.RESERVE_1K)
	assert_str(String(leiter.erster_kassenmangel.art)).is_equal(String(Investitionen.ART_KAI_KAUFEN))


func test_s3_ohne_konto_ruhe() -> void:
	var l: KiLage = _lage_ac18(10_000_000, &"voll_laden", 0)
	l.hat_konto = false
	assert_object(Bau.leiter(Bau.PortDouble.new()).laufen(l, T_W + 3600)).is_null()


func test_s3_kais_unbekannt_fehlaufruf_und_ruhe() -> void:
	var l: KiLage = Bau.lage(10_000_000)
	Bau.engpass(l, 5, KAI, 500, 1)
	l.kais.erase(5)
	var meldungen: Array[StringName] = []
	var leiter: KiPruefleiter = Bau.leiter(Bau.PortDouble.new())
	leiter.fehler = func(art: StringName, _s: int) -> void: meldungen.append(art)
	assert_object(leiter.laufen(l, T_W + 3600)).is_null()
	# Der Fehlaufruf fällt je Zug genau einmal (nur S3 meldet, nicht S2).
	assert_array(meldungen).is_equal([KiPruefleiter.FEHLER_KAIS])


func test_s3_ohne_kais_max_greift_nie() -> void:
	var leiter: KiPruefleiter = Bau.leiter(Bau.PortDouble.new(), 0)
	assert_object(leiter.laufen(_lage_ac18(50_000_000, &"voll_laden", 0), T_W + 3600)).is_null()


# --- AC-19: kais 4 (kais_max), Kai- und Umstieg-Engpass ---

func _lage_ac19(bei_stau: StringName, beim_laden: StringName) -> KiLage:
	var l: KiLage = Bau.lage(50_000_000)
	Bau.engpass(l, 5, KAI_UMSTIEG, 600, 4)
	l.grundsatz_bei_stau = bei_stau
	l.grundsatz_beim_laden = beim_laden
	l.seit_bei_stau = T_W + 3600
	return l


func test_ac19_zug_3600_bei_stau_kurz_laden() -> void:
	_pruefe_grundsatz(Bau.leiter(Bau.PortDouble.new()).laufen(_lage_ac19(&"voll_laden", &"aelteste"), T_W + 3600),
			&"bei_stau", &"kurz_laden")


func test_ac19_zug_7200_beim_laden_direkt_nie_zwei_faecher() -> void:
	var port: Bau.PortDouble = Bau.PortDouble.new()
	var k: Kommando = Bau.leiter(port).laufen(_lage_ac19(&"kurz_laden", &"aelteste"), T_W + 7200)
	_pruefe_grundsatz(k, &"beim_laden", &"direkt")
	assert_int(port.geprueft.size()).is_equal(1)
	# Je Zug höchstens ein Fach: beide Ziele offen, nur Bei Stau.
	port = Bau.PortDouble.new()
	_pruefe_grundsatz(Bau.leiter(port).laufen(_lage_ac19(&"voll_laden", &"aelteste"), T_W + 3600), &"bei_stau", &"kurz_laden")
	assert_int(port.geprueft.size()).is_equal(1)


func test_ac19_acht_tage_nie_am_kai() -> void:
	var l: KiLage = _lage_ac19(&"voll_laden", &"aelteste")
	var leiter: KiPruefleiter = Bau.leiter(Bau.PortDouble.new())
	var faecher: Array[String] = []
	for zug: int in range(1, 8 * 24 + 1):
		var zeit: int = T_W + zug * 3600
		var k: Kommando = leiter.laufen(l, zeit)
		if k == null or k.art != Engpass.ART_GRUNDSATZ_SETZEN:
			continue
		var fach: String = String(k.nutzdaten[Engpass.NUTZ_FACH])
		faecher.append(fach)
		if fach == "bei_stau":
			l.grundsatz_bei_stau = k.nutzdaten[Engpass.NUTZ_WAHL]
			l.seit_bei_stau = zeit
		else:
			l.grundsatz_beim_laden = k.nutzdaten[Engpass.NUTZ_WAHL]
			l.seit_beim_laden = zeit
	assert_array(faecher).is_equal(["bei_stau", "beim_laden"])
	assert_array(faecher).not_contains(["am_kai"])


# --- AC-20: Rücknahme nach ki_ruhe_s ---

func _lage_ruhe() -> KiLage:
	var l: KiLage = Bau.lage(50_000_000)
	l.grundsatz_bei_stau = &"kurz_laden"
	l.seit_bei_stau = T_W + 25_200
	return l


func test_ac20_kai_engpass_noch_da_setzt_kurz_laden_bei_25200() -> void:
	var l: KiLage = Bau.lage(50_000_000)
	Bau.engpass(l, 5, KAI, 500, 4)
	_pruefe_grundsatz(Bau.leiter(Bau.PortDouble.new()).laufen(l, T_W + 25_200), &"bei_stau", &"kurz_laden")


func test_ac20_zuege_57600_bis_108000_nehmen_nicht_zurueck() -> void:
	var leiter: KiPruefleiter = Bau.leiter(Bau.PortDouble.new())
	for zeit: int in range(57_600, 108_001, 3600):
		assert_object(leiter.laufen(_lage_ruhe(), T_W + zeit)).is_null()


func test_ac20_zug_111600_nimmt_zurueck_voll_laden() -> void:
	_pruefe_grundsatz(Bau.leiter(Bau.PortDouble.new()).laufen(_lage_ruhe(), T_W + 111_600), &"bei_stau", &"voll_laden")


func test_ac20_grenze_86399_nicht_86400_ja() -> void:
	var leiter: KiPruefleiter = Bau.leiter(Bau.PortDouble.new())
	assert_object(leiter.laufen(_lage_ruhe(), T_W + 25_200 + 86_399)).is_null()
	assert_object(leiter.laufen(_lage_ruhe(), T_W + 25_200 + 86_400)).is_not_null()


func test_s2_rueckkehr_nur_ohne_ursache() -> void:
	var l: KiLage = _lage_ruhe()
	Bau.engpass(l, 5, KAI, 500, 4)
	assert_object(Bau.leiter(Bau.PortDouble.new()).laufen(l, T_W + 200_000)).is_null()


func test_s2_beim_laden_rueckkehr_aelteste_nach_ruhe() -> void:
	var l: KiLage = Bau.lage(50_000_000)
	l.grundsatz_beim_laden = &"direkt"
	l.seit_beim_laden = T_W + 7200
	var leiter: KiPruefleiter = Bau.leiter(Bau.PortDouble.new())
	assert_object(leiter.laufen(l, T_W + 7200 + 86_399)).is_null()
	_pruefe_grundsatz(leiter.laufen(l, T_W + 7200 + 86_400), &"beim_laden", &"aelteste")


func test_s2_schon_auf_zielwahl_greift_nicht() -> void:
	var l: KiLage = _lage_ac19(&"kurz_laden", &"direkt")
	var port: Bau.PortDouble = Bau.PortDouble.new()
	assert_object(Bau.leiter(port).laufen(l, T_W + 9000)).is_null()
	assert_int(port.geprueft.size()).is_equal(0)


func test_s2_port_lehnt_ab_ruhe() -> void:
	var port: Bau.PortDouble = Bau.PortDouble.new()
	port.annehmen = false
	assert_object(Bau.leiter(port).laufen(_lage_ac19(&"voll_laden", &"aelteste"), T_W + 3600)).is_null()


func test_s2_ist_kein_kauf_ohne_vorpruefung() -> void:
	var protokoll: Array[StringName] = []
	var leiter: KiPruefleiter = Bau.leiter(Bau.PortDouble.new())
	leiter.beobachter = func(name: StringName, _a: Array) -> void: protokoll.append(name)
	leiter.laufen(_lage_ac19(&"voll_laden", &"aelteste"), T_W + 3600)
	assert_array(protokoll).is_equal([&"kommando_pruefen"])


# --- grundsatz_seit in der Wirkung des Zugs (Hülle) ---

func _huelle(port: Bau.PortDouble) -> KiReederei:
	var ki: KiReederei = KiReederei.new([KI] as Array[int], Bau.regeldaten(), Bau.welt())
	var fassade: Doubles.EngpassFassade = Doubles.EngpassFassade.new()
	var sicht: EngpassBesitzerSicht = EngpassBesitzerSicht.new()
	sicht.am_kai = &"zuerst_da"
	sicht.beim_laden = &"aelteste"
	sicht.bei_stau = &"voll_laden"
	var e: EngpassBesitzerSicht.Eintrag = EngpassBesitzerSicht.Eintrag.new()
	e.hafen = 5
	e.schwere_pm = 500
	e.gruende = [EngpassBesitzerSicht.Grund.KAI] as Array[EngpassBesitzerSicht.Grund]
	sicht.engpaesse = [e] as Array[EngpassBesitzerSicht.Eintrag]
	sicht.gesamtzahl = 1
	fassade.sicht = sicht
	fassade.kais_je_hafen = {5: 4}
	var r: Doubles.Register = Doubles.Register.new()
	r.sichten = {&"engpass": fassade}
	ki.kaisregel_setzen(4)
	ki.kommando_port_setzen(port)
	ki.startzustand_anlegen(null, r)
	return ki


func _zug(ki: KiReederei, zeit: int) -> void:
	var ereignis: Ereignis = Ereignis.new()
	ereignis.zeit = zeit
	ereignis.art = KiReederei.EREIGNIS_ZUG
	ereignis.quelle = Kennungen.konto_quelle(KI)
	ki.ereignis_behandeln(ereignis)


func test_huelle_schreibt_grundsatz_seit_im_zug_des_kommandos() -> void:
	var port: Bau.PortDouble = Bau.PortDouble.new()
	var ki: KiReederei = _huelle(port)
	_zug(ki, T_W + 25_200)
	assert_int(ki.grundsatz_seit(KI, KiReederei.FACH_BEI_STAU)).is_equal(1_794_121_200)
	assert_int(ki.grundsatz_seit(KI, KiReederei.FACH_BEIM_LADEN)).is_equal(0)
	# Zwei Prüfungen im Double: die der Leiter und die des Sendens (das Double prüft beim Senden erneut).
	assert_int(port.geprueft.size()).is_equal(2)
	assert_int(ki.fehlerzaehler()).is_equal(0)


func test_huelle_abgelehntes_kommando_aendert_grundsatz_seit_nicht() -> void:
	var port: Bau.PortDouble = Bau.PortDouble.new()
	port.annehmen = false
	var ki: KiReederei = _huelle(port)
	_zug(ki, T_W + 25_200)
	assert_int(ki.grundsatz_seit(KI, KiReederei.FACH_BEI_STAU)).is_equal(0)


func test_huelle_kopie_traegt_kais_max() -> void:
	var ki: KiReederei = _huelle(Bau.PortDouble.new())
	var kopie: KiReederei = ki.kopieren() as KiReederei
	kopie.kommando_port_setzen(Bau.PortDouble.new())
	kopie.nach_laden_ableiten(Doubles.Register.new())
	assert_object(kopie).is_not_null()


func test_huelle_kopie_und_abschnitt_behalten_grundsatz_seit() -> void:
	var ki: KiReederei = _huelle(Bau.PortDouble.new())
	_zug(ki, T_W + 25_200)
	var erwartet: int = 1_794_121_200
	var kopie: KiReederei = ki.kopieren() as KiReederei
	assert_int(kopie.grundsatz_seit(KI, KiReederei.FACH_BEI_STAU)).is_equal(erwartet)
	assert_int(kopie.grundsatz_seit(KI, KiReederei.FACH_BEIM_LADEN)).is_equal(0)
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	ki.abschnitt_schreiben(schreiber)
	assert_array(schreiber.werte()).is_equal([1, KI, 0, erwartet])
	var geladen: KiReederei = KiReederei.new([KI] as Array[int])
	assert_bool(geladen.abschnitt_lesen(AbschnittLeser.new(schreiber.werte()), KiReederei.VERSION)).is_true()
	assert_int(geladen.grundsatz_seit(KI, KiReederei.FACH_BEI_STAU)).is_equal(erwartet)
	assert_int(geladen.grundsatz_seit(KI, KiReederei.FACH_BEIM_LADEN)).is_equal(0)


# --- KEIN_PREIS: fail-closed ---

func test_kein_preis_konstante_gleich_investitionen() -> void:
	assert_int(KiLage.KEIN_PREIS).is_equal(InvestitionenLesesicht.KEIN_PREIS)


func test_frisches_lagebild_hat_kein_kai_und_kein_linienpreis() -> void:
	var l: KiLage = KiLage.new()
	assert_int(l.preis_kai).is_equal(KiLage.KEIN_PREIS)
	assert_int(l.preis_linie).is_equal(KiLage.KEIN_PREIS)


func test_kein_kai_preis_s2_nicht_unloesbar_s3_und_alle_kaeufe_ruhe() -> void:
	# Kasse viel zu klein, kais < kais_max: mit Preis wäre S2 `kurz_laden`; ohne Preis bleibt alles in Ruhe.
	var l: KiLage = _lage_ac18(1_000, &"voll_laden", 0)
	l.preis_kai = KiLage.KEIN_PREIS
	var port: Bau.PortDouble = Bau.PortDouble.new()
	var leiter: KiPruefleiter = Bau.leiter(port)
	assert_object(leiter.laufen(l, T_W + 3600)).is_null()
	assert_int(port.geprueft.size()).is_equal(0)
	assert_object(leiter.erster_kassenmangel).is_null()


func test_kein_kai_preis_kais_max_erreicht_s2_greift_trotzdem() -> void:
	var l: KiLage = Bau.lage(1_000)
	Bau.engpass(l, 5, KAI, 500, 4)
	l.preis_kai = KiLage.KEIN_PREIS
	_pruefe_grundsatz(Bau.leiter(Bau.PortDouble.new()).laufen(l, T_W + 3600), &"bei_stau", &"kurz_laden")


func test_kein_linienpreis_s6_ruhe() -> void:
	var l: KiLage = Bau.lage(100_000_000)
	l.preis_linie = KiLage.KEIN_PREIS
	l.welt_ladung = {7: {5: 200}}
	var port: Bau.PortDouble = Bau.PortDouble.new()
	assert_object(Bau.leiter(port).laufen(l, T_W + 3600)).is_null()
	assert_int(port.geprueft.size()).is_equal(0)


func test_kein_schiffspreis_s4_ruhe() -> void:
	var l: KiLage = Bau.lage(100_000_000)
	l.linien[0].schiffe_bedarf = 2
	l.schiffe[0].linie = KiLage.KEINE_LINIE
	l.schiffe.clear()
	l.preis_schiff = {Bau.KUESTE: KiLage.KEIN_PREIS, Bau.HOCHSEE: KiLage.KEIN_PREIS}
	var port: Bau.PortDouble = Bau.PortDouble.new()
	assert_object(Bau.leiter(port).laufen(l, T_W + 3600)).is_null()
	assert_int(port.geprueft.size()).is_equal(0)
