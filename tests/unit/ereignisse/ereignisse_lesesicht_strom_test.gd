## Prüft die Lesesicht `ereignisse` und die Einträge im Ereignisstrom (Ereignisse Story 009; GDD AC-20, AC-21 und die
## Lesesicht-Teile von AC-15 und AC-16; Regeln 13 und 14). Die Lesesicht läuft ohne Kern; ein Test läuft über den
## echten Kern und dessen Ereignisstrom. Die meisten Fälle bauen die Sicht über [method Ereignisse.lesesicht_aufbauen];
## ein Fall liest sie über das `LesesichtRegister` (Hook [method Ereignisse.lesesicht], ADR-0005 §3, §8).
extends GdUnitTestSuite

const EV_R0_PFAD: String = "res://tests/fixtures/ereignisse/ev_r0.json"
const REGELDATEN_PFAD: String = "res://assets/data/regeldaten/regeldaten.json"
const KERN_REGELN_PFAD: String = "res://tests/fixtures/simulationskern/kern_regeln.json"
const WELT_SEED: int = 20261214
const PHASEN: Dictionary = {&"ereignis_planen": 3, &"ereignis_beginn": 4, &"ereignis_ende": 4}
const STROM_IDS: Dictionary = {&"ereignis_planen": 901, &"ereignis_beginn": 902, &"ereignis_ende": 903}
const S: int = 1794096000
const W: int = 8388608 + 4194304
const ART_PLANEN: int = 40
const NACHLAUF_S: int = 259200


func _regeln(nachlauf_s: int = NACHLAUF_S) -> EreignisRegeln:
	var ev: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(EV_R0_PFAD)) as Dictionary
	ev["nachlauf_s"] = str(nachlauf_s)
	var welt: Dictionary = AbdruckHelfer.mit_abdruck(WeltMini.daten())
	welt.erase("regeldaten_version")
	var b: Dictionary = {"regeldaten_version": "1", "welt": welt, "ereignisse": AbdruckHelfer.mit_abdruck(ev)}
	var befund: LadeBefund = RegeldatenLader.new().laden(JSON.stringify(b), "", "", "")
	assert_bool(befund.ist_gueltig()).is_true()
	return befund.ereignis_regeln


func _eintrag(kennung: int, hafen: int, zustand: int, beginn: int, dauer: int, faktor: int = 550,
		anlass: StringName = &"hafenstreik") -> EreignisEintrag:
	var e: EreignisEintrag = EreignisEintrag.new()
	e.kennung = kennung
	e.hafen = hafen
	e.anlass = anlass
	e.faktor = faktor
	e.beginn = beginn
	e.dauer = dauer
	e.zustand = zustand
	return e


# Zustand nach AC-10: (W, 5) an Hafen 9 angekündigt, dazu je ein angekündigtes Ereignis an den Häfen 1 bis 3.
func _haus_nach_ac10(regeln: EreignisRegeln) -> Ereignisse:
	var haus: Ereignisse = Ereignisse.new(KernEinstellungen.new(), regeln)
	var z: EreignisseZustand = haus.zustand()
	z.quelle = W
	z.k = 6
	z.naechste_planung = S + 103550
	for i: int in 3:
		z.eintrag_setzen(_eintrag(2 + i, 1 + i, EreignisEintrag.ANGEKUENDIGT, S + 90000, 86400, 1500, &"ernte"))
	z.eintrag_setzen(_eintrag(5, 9, EreignisEintrag.ANGEKUENDIGT, S + 176400, 172800))
	return haus


func _ereignis_von(sicht: EreignisseLesesicht, kennung: int) -> EreignisseLesesicht.EreignisSicht:
	for e: EreignisseLesesicht.EreignisSicht in sicht.ereignisse():
		if e.kennung == kennung:
			return e
	return null


# AC-20: die Werte von (W, 5), je Hafen das Ereignis, alle anderen Häfen leer.
func test_ac20_lesesicht_zeigt_werte_und_je_hafen_das_ereignis() -> void:
	var haus: Ereignisse = _haus_nach_ac10(_regeln())
	var sicht: EreignisseLesesicht = haus.lesesicht_aufbauen(S + 72000)
	var e: EreignisseLesesicht.EreignisSicht = _ereignis_von(sicht, 5)
	assert_object(e).is_not_null()
	assert_int(e.quelle).is_equal(W)
	assert_int(e.hafen).is_equal(9)
	assert_str(e.anlass_key).is_equal("ereignis.anlass.hafenstreik")
	assert_int(e.richtung).is_equal(EreignisseLesesicht.Richtung.FLAUTE)
	assert_str(e.richtung_key).is_equal("ereignis.richtung.flaute")
	assert_int(e.faktor).is_equal(550)
	assert_int(e.beginn).is_equal(S + 176400)
	assert_int(e.ende).is_equal(S + 349200)
	assert_int(e.zustand).is_equal(EreignisEintrag.ANGEKUENDIGT)
	assert_int(sicht.ereignisse().size()).is_equal(4)
	for hafen: int in [1, 2, 3, 9]:
		assert_object(sicht.ereignis_je_hafen(hafen)).is_not_null()
	assert_int(sicht.ereignis_je_hafen(9).kennung).is_equal(5)
	assert_int(sicht.ereignis_je_hafen(2).kennung).is_equal(3)
	for hafen: int in [4, 5, 6, 7, 8, 10, 11, 12, 0, 99]:
		assert_object(sicht.ereignis_je_hafen(hafen)).is_null()
	assert_int(sicht.gueltig_ab_s).is_equal(S + 72000)
	assert_int(sicht.snapshot_id).is_equal(-1)


# AC-20: ein Prognose-Fork, der nach der Planung startet, liefert dieselbe Lesesicht.
func test_ac20_fork_liefert_dieselbe_lesesicht() -> void:
	var haus: Ereignisse = _haus_nach_ac10(_regeln())
	var kopie: Ereignisse = haus.kopieren() as Ereignisse
	var a: EreignisseLesesicht = haus.lesesicht_aufbauen(S + 72000)
	var b: EreignisseLesesicht = kopie.lesesicht_aufbauen(S + 72000)
	assert_str(_text(a)).is_equal(_text(b))
	assert_int(b.ereignisse().size()).is_equal(4)
	kopie.zustand().eintrag(5).zustand = EreignisEintrag.AKTIV
	assert_int(_ereignis_von(haus.lesesicht_aufbauen(S + 72000), 5).zustand).is_equal(EreignisEintrag.ANGEKUENDIGT)


func _text(sicht: EreignisseLesesicht) -> String:
	var teile: PackedStringArray = PackedStringArray()
	for e: EreignisseLesesicht.EreignisSicht in sicht.ereignisse():
		teile.append("%d/%d/%d/%s/%s/%d/%d/%d/%d" % [e.kennung, e.quelle, e.hafen, e.anlass_key, e.richtung_key,
				e.faktor, e.beginn, e.ende, e.zustand])
	return ";".join(teile)


# Regel 13: über 1000 Schub, sonst Flaute; ein fehlender Anlass nennt den Schlüssel der Richtung.
func test_richtung_folgt_dem_faktor_und_fehlender_anlass_nennt_die_richtung() -> void:
	var haus: Ereignisse = Ereignisse.new(KernEinstellungen.new(), _regeln())
	haus.zustand().quelle = W
	haus.zustand().eintrag_setzen(_eintrag(1, 1, EreignisEintrag.AKTIV, S, 100, 1001, &"ernte"))
	haus.zustand().eintrag_setzen(_eintrag(2, 2, EreignisEintrag.AKTIV, S, 100, 1000, &"ernte"))
	haus.zustand().eintrag_setzen(_eintrag(3, 3, EreignisEintrag.AKTIV, S, 100, 3000, &"gibt_es_nicht"))
	haus.zustand().eintrag_setzen(_eintrag(4, 4, EreignisEintrag.AKTIV, S, 100, 250, &"gibt_es_nicht"))
	var sicht: EreignisseLesesicht = haus.lesesicht_aufbauen(S + 1)
	assert_int(_ereignis_von(sicht, 1).richtung).is_equal(EreignisseLesesicht.Richtung.SCHUB)
	assert_int(_ereignis_von(sicht, 2).richtung).is_equal(EreignisseLesesicht.Richtung.FLAUTE)
	assert_str(_ereignis_von(sicht, 1).anlass_key).is_equal("ereignis.anlass.ernte")
	assert_str(_ereignis_von(sicht, 3).anlass_key).is_equal("ereignis.richtung.schub")
	assert_str(_ereignis_von(sicht, 4).anlass_key).is_equal("ereignis.richtung.flaute")


# AC-15 gegen die echte Lesesicht: Beendet mit Dauer 0 steht bis Beginn + nachlauf_s − 1 darin, danach nicht mehr.
func test_ac15_abgelehntes_ereignis_steht_bis_nachlauf_in_der_lesesicht() -> void:
	var haus: Ereignisse = Ereignisse.new(KernEinstellungen.new(), _regeln())
	haus.zustand().quelle = W
	haus.zustand().eintrag_setzen(_eintrag(5, 9, EreignisEintrag.BEENDET, S + 176400, 0))
	assert_object(_ereignis_von(haus.lesesicht_aufbauen(S + 435599), 5)).is_not_null()
	assert_object(_ereignis_von(haus.lesesicht_aufbauen(S + 435600), 5)).is_null()
	assert_object(haus.lesesicht_aufbauen(S + 435599).ereignis_je_hafen(9)).is_null()


# AC-16 gegen die echte Lesesicht: Ende S + 349 200, sichtbar bis S + 608 399, ab S + 608 400 nicht mehr.
func test_ac16_beendetes_ereignis_bleibt_nachlauf_s_sichtbar() -> void:
	var haus: Ereignisse = Ereignisse.new(KernEinstellungen.new(), _regeln())
	haus.zustand().quelle = W
	haus.zustand().eintrag_setzen(_eintrag(5, 9, EreignisEintrag.BEENDET, S + 176400, 172800))
	assert_object(_ereignis_von(haus.lesesicht_aufbauen(S + 349200), 5)).is_not_null()
	assert_object(_ereignis_von(haus.lesesicht_aufbauen(S + 608399), 5)).is_not_null()
	assert_object(_ereignis_von(haus.lesesicht_aufbauen(S + 608400), 5)).is_null()
	assert_int(_ereignis_von(haus.lesesicht_aufbauen(S + 608399), 5).zustand).is_equal(EreignisEintrag.BEENDET)


# AC-16, nachlauf_s 0: ab dem Ende nicht mehr in der Lesesicht; Angekündigte und Aktive bleiben immer.
func test_ac16_nachlauf_null_blendet_beendete_sofort_aus() -> void:
	var haus: Ereignisse = Ereignisse.new(KernEinstellungen.new(), _regeln(0))
	haus.zustand().quelle = W
	haus.zustand().eintrag_setzen(_eintrag(5, 9, EreignisEintrag.BEENDET, S + 176400, 172800))
	haus.zustand().eintrag_setzen(_eintrag(6, 1, EreignisEintrag.AKTIV, S, 10))
	haus.zustand().eintrag_setzen(_eintrag(7, 2, EreignisEintrag.ANGEKUENDIGT, S, 10))
	var sicht: EreignisseLesesicht = haus.lesesicht_aufbauen(S + 349200)
	assert_object(_ereignis_von(sicht, 5)).is_null()
	assert_object(_ereignis_von(sicht, 6)).is_not_null()
	assert_object(_ereignis_von(sicht, 7)).is_not_null()
	assert_object(_ereignis_von(haus.lesesicht_aufbauen(S + 349199), 5)).is_not_null()
	assert_object(sicht.ereignis_je_hafen(9)).is_null()


# Die Sicht trägt Kopien: Eingriffe in ihre Ereignisse ändern weder die Sicht noch den Zustand.
func test_sicht_haelt_kopien_und_keine_zustandsobjekte() -> void:
	var haus: Ereignisse = _haus_nach_ac10(_regeln())
	var sicht: EreignisseLesesicht = haus.lesesicht_aufbauen(S)
	sicht.ereignisse()[0].faktor = 1
	sicht.ereignis_je_hafen(9).faktor = 1
	assert_int(_ereignis_von(sicht, 5).faktor).is_equal(550)
	assert_int(haus.zustand().eintrag(5).faktor).is_equal(550)


# Der Bau liest nur: Zustand, k, nächste Planung und F bleiben gleich.
func test_lesen_aendert_keinen_zustand() -> void:
	var haus: Ereignisse = _haus_nach_ac10(_regeln())
	var vorher: Array = _abschnitt(haus)
	haus.lesesicht_aufbauen(S + 1)
	haus.lesesicht_aufbauen(S + 349200)
	assert_bool(_abschnitt(haus) == vorher).is_true()
	assert_int(haus.fehlerzaehler()).is_equal(0)


func _abschnitt(haus: Ereignisse) -> Array:
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	haus.abschnitt_schreiben(schreiber)
	return schreiber.werte()


# TD-Auflage ereignisse/010: Die Marke KEINE_PLANUNG erscheint nie als Zeitpunkt; die Sicht zeigt keine Planungszeit,
# und der Bau mit der Marke gelingt unverändert.
func test_keine_planung_erscheint_nicht_in_der_lesesicht() -> void:
	var haus: Ereignisse = _haus_nach_ac10(_regeln())
	haus.zustand().naechste_planung = EreignisPlanung.KEINE_PLANUNG
	var sicht: EreignisseLesesicht = haus.lesesicht_aufbauen(S + 72000)
	assert_int(sicht.ereignisse().size()).is_equal(4)
	for e: EreignisseLesesicht.EreignisSicht in sicht.ereignisse():
		assert_bool(e.beginn == EreignisPlanung.KEINE_PLANUNG or e.ende == EreignisPlanung.KEINE_PLANUNG).is_false()
	assert_bool("naechste_planung" in sicht).is_false()


# Ohne Regeln bleibt die Sicht lesbar: kein Nachlauf, der Anlass nennt die Richtung.
func test_ohne_regeln_ist_die_sicht_lesbar() -> void:
	var haus: Ereignisse = Ereignisse.new(KernEinstellungen.new(), null)
	haus.zustand().quelle = W
	haus.zustand().eintrag_setzen(_eintrag(5, 9, EreignisEintrag.ANGEKUENDIGT, S + 10, 10))
	haus.zustand().eintrag_setzen(_eintrag(6, 1, EreignisEintrag.BEENDET, S, 10))
	var sicht: EreignisseLesesicht = haus.lesesicht_aufbauen(S + 20)
	assert_int(sicht.ereignisse().size()).is_equal(1)
	assert_str(_ereignis_von(sicht, 5).anlass_key).is_equal("ereignis.richtung.flaute")


# --- echter Kern: AC-21 ---

class Aufbau extends RefCounted:
	var sz: SzFabrik.SzAufbau
	var kern: Kern
	var haus: Ereignisse
	var fn: EvFnDouble
	var stub: ZwStub = ZwStub.new()
	var start_s: int = 0
	var strom: Array[PackedInt64Array] = []


func _bauen() -> Aufbau:
	var befund: LadeBefund = RegeldatenLader.new().laden(FileAccess.get_file_as_string(REGELDATEN_PFAD), "", "", "")
	assert_bool(befund.ist_gueltig()).is_true()
	var a: Aufbau = Aufbau.new()
	a.sz = SzFabrik.sz_bauen()
	a.haus = Ereignisse.new(KernEinstellungen.new(), befund.ereignis_regeln)
	a.haus.haefen_setzen(FnWelt12.haefen())
	a.fn = EvFnDouble.new()
	a.kern = Kern.new(a.sz.uhr, a.sz.scheibe, a.sz.speicher, Regeldaten.new(1, null, PHASEN), null, KernEinstellungen.new())
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(KERN_REGELN_PFAD)) as Dictionary
	var b: Dictionary = (daten["klasse_b"] as Dictionary).duplicate()
	b["puffer_max"] = "65536"
	b["ereignisse_pro_tag"] = "86400"
	assert_bool(a.kern.klasse_b_uebernehmen(b)).is_true()
	a.kern.ereignisse_je_sekunde_setzen(7000)
	a.kern.ereignis_tabellen_setzen(STROM_IDS, {})
	a.kern.ereignisplan_anmelden(&"ereignisse")
	a.kern.api_anmelden(&"fracht", &"FrachtApi", a.fn)
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle({&"ereignisse": a.haus}):
		a.kern.modul_registrieren(system)
	assert_bool(a.kern.starten()).is_true()
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = 1
	g.welt_seed = WELT_SEED
	a.start_s = a.sz.uhr.jetzt_s()
	assert_int(a.kern.welt_gruenden(g)).is_greater_equal(0)
	return a


func _abholen(a: Aufbau) -> void:
	var werte: PackedInt64Array = a.kern.ereignisstrom().entnehmen(100000)
	var n: int = werte.size() / Ereignisstrom.WERTE_JE_EINTRAG
	for i: int in n:
		a.strom.append(werte.slice(i * Ereignisstrom.WERTE_JE_EINTRAG, (i + 1) * Ereignisstrom.WERTE_JE_EINTRAG))


func _laufen(a: Aufbau, sekunden: int) -> void:
	var rest: int = sekunden
	while rest > 0:
		var schritt: int = mini(rest, 3600)
		a.sz.uhr.vorwaerts(schritt)
		rest -= schritt
		a.kern.zeit_pruefen()
		var n: int = 0
		while a.kern.arbeit_offen() and n < 10000:
			a.kern.bild()
			n += 1
		_abholen(a)


# Einträge der Art [param art] mit Quelle W und Planungsnummer [param k] (Wert 4) in Strom-Reihenfolge.
func _eintraege(a: Aufbau, art: StringName, k: int) -> Array[PackedInt64Array]:
	var treffer: Array[PackedInt64Array] = []
	for e: PackedInt64Array in a.strom:
		if e[1] == STROM_IDS[art] and e[2] == a.haus.zustand().quelle and e[4] == k:
			treffer.append(e)
	return treffer


# AC-21: planen k 5 in S, planen k 6 in S + 103 550, beginn (W, 5) in S + 176 400, ende (W, 5) in S + 349 200, in
# dieser Reihenfolge; für (W, 5) genau ein Beginn und genau ein Ende.
func test_ac21_strom_fuehrt_planen_beginn_und_ende_als_teilfolge() -> void:
	var a: Aufbau = _bauen()
	assert_bool(a.kern.ereignisstrom().abonnieren(1000)).is_true()
	var w: int = a.haus.zustand().quelle
	a.haus.zustand().k = 5
	for i: int in 3:
		a.haus.zustand().eintrag_setzen(_eintrag(2 + i, 1 + i, EreignisEintrag.ANGEKUENDIGT, a.start_s + 900000, 86400))
	a.stub.setzen(w, ART_PLANEN, 40, 2555591991)
	a.stub.setzen(w, ART_PLANEN, 41, 2555591991)
	a.stub.setzen(w, ART_PLANEN, 42, 1234567890)
	a.stub.setzen(w, ART_PLANEN, 43, 3000000000)
	a.stub.setzen(w, ART_PLANEN, 44, 3000000000)
	a.haus.zufall_setzen(a.stub.zufall_wert)
	_laufen(a, 349200)
	# Die erste Planung stammt aus der Gründung (k 0 beim Einreihen); der Test setzt k danach auf 5 wie AC-10. Ihr
	# Strom-Eintrag trägt deshalb Wert 0; maßgeblich sind Art, Quelle und Zeit S.
	var plan5: Array[PackedInt64Array] = _eintraege(a, &"ereignis_planen", 0)
	var plan6: Array[PackedInt64Array] = _eintraege(a, &"ereignis_planen", 6)
	var beginn5: Array[PackedInt64Array] = _eintraege(a, &"ereignis_beginn", 5)
	var ende5: Array[PackedInt64Array] = _eintraege(a, &"ereignis_ende", 5)
	assert_int(plan5.size()).is_equal(1)
	assert_int(plan6.size()).is_equal(1)
	assert_int(beginn5.size()).is_equal(1)
	assert_int(ende5.size()).is_equal(1)
	assert_int(plan5[0][0]).is_equal(a.start_s)
	assert_int(plan6[0][0]).is_equal(a.start_s + 103550)
	assert_int(beginn5[0][0]).is_equal(a.start_s + 176400)
	assert_int(ende5[0][0]).is_equal(a.start_s + 349200)
	var lage: Array[int] = [a.strom.find(plan5[0]), a.strom.find(plan6[0]), a.strom.find(beginn5[0]), a.strom.find(ende5[0])]
	for i: int in 4:
		assert_int(lage[i]).is_greater_equal(0)
	for i: int in 3:
		assert_int(lage[i]).is_less(lage[i + 1])
	assert_int(a.haus.fehlerzaehler()).is_equal(0)
	assert_int(a.kern.ereignisstrom().unbekannte()).is_equal(0)


# ADR-0007 §3, Nachtrag 2026-12-22: Das Register liefert die Lesesicht `ereignisse` zur Laufzeit des Verlaufs; der
# Zeitraffer liest daraus die beim Laden schon aktiven Ereignisse.
func test_register_liefert_die_lesesicht_zur_laufzeit() -> void:
	var haus: Ereignisse = _haus_nach_ac10(_regeln())
	var systeme: Array[Fachsystem] = [haus]
	var register: LesesichtRegister = LesesichtRegister.new(Spielzeit.new(S + 72000), systeme)
	var sicht: EreignisseLesesicht = register.sicht(Ereignisse.SCHLUESSEL) as EreignisseLesesicht
	assert_object(sicht).is_not_null()
	assert_int(sicht.ereignisse().size()).is_equal(haus.lesesicht_aufbauen(S + 72000).ereignisse().size())
	assert_int(sicht.gueltig_ab_s).is_equal(S + 72000)
