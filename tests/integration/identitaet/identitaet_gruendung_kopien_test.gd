## Prüft die Gründung der Reederei-Identität am echten Kern (Reederei-Identität Story 005; GDD Regeln 1, 6, 8, 9,
## AC-6 Identitätsteil, AC-7, AC-22 zweiter Teil; ADR-0005 §1, §2; ADR-0001 Entscheidungen 4 und 7):
## `identitaet` legt seinen Abschnitt als Erstes an, der Abschnitt geht in die Prüfsumme ein und bleibt in
## Zwischenstand, Prognose-Fork und Kontrollverlauf bytegleich. Fachsysteme außer Identität sind Testsysteme.
extends GdUnitTestSuite

const SPIELER: int = KommandoDienst.BESITZER_SPIELER
const TAG_S: int = 86400
const TAGE: int = 7
const WELT_SEED: int = 20261219
const APOSTROPH_TYPOGRAFISCH: int = 0x2019
const APOSTROPH_GERADE: int = 0x27


## Testsystem, das beim Anlegen festhält, ob Identität schon angelegt war und welchen Namen sie trug.
class Spion extends TestSystemBasis:
	var identitaet: Identitaet
	var identitaet_war_angelegt: bool = false
	var name_bei_anlage: String = ""
	var anlagen: int = 0

	func _init(schluessel_: StringName, haus: Identitaet) -> void:
		super._init(schluessel_)
		identitaet = haus

	func startzustand_anlegen(_gruendung: Gruendung, _lesesichten: LesesichtRegister) -> void:
		anlagen += 1
		identitaet_war_angelegt = identitaet.ist_angelegt()
		name_bei_anlage = identitaet.name


## Ein gegründeter Kern mit seinen Teilen.
class Aufbau extends RefCounted:
	var sz: SzFabrik.SzAufbau
	var kern: Kern
	var haus: Identitaet
	var spione: Array[Spion] = []


func _haus(hafen: int = 1) -> Identitaet:
	var haefen: Array[int] = [1, 2, 3]
	var p: IdentitaetRegeldaten.Pruefung = IdentitaetRegeldaten.pruefen(hafen, haefen, [&"minze"] as Array[StringName])
	assert_bool(p.ok()).is_true()
	return Identitaet.new(p.regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()), _tabellen())

# Die Unicode-Tabellen der Namenslänge (ADR-0011); Identität misst damit beim Laden.
func _tabellen() -> UnicodeTabellen:
	var p: UnicodeTabellen.Pruefung = UnicodeTabellen.aus_text(
			FileAccess.get_file_as_string("res://assets/data/text/unicode_namen.json"))
	assert_bool(p.ok()).is_true()
	return p.tabellen



func _gruendung(name_: String, farbe: StringName = &"violett") -> Gruendung:
	var g: Gruendung = Gruendung.new()
	g.name = name_
	g.hausfarbe = farbe
	g.welt_seed = WELT_SEED
	return g


# Baut und gründet einen Kern; `investitionen` und `liniennetz` sind Spione, `wirtschaft` nimmt Kommandos an.
func _gruenden(name_: String = "Nordlicht", hafen: int = 1) -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.haus = _haus(hafen)
	a.sz = SzFabrik.sz_bauen()
	a.kern = Kern.new(a.sz.uhr, a.sz.scheibe, a.sz.speicher, a.sz.regeln, null, KernEinstellungen.new())
	var klasse_b: Dictionary = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)
	a.kern.rueckstand_max_setzen(klasse_b[&"live_rueckstand_max_s"] as int)
	a.kern.nachhol_sicherung_setzen(klasse_b[&"nachhol_sicherung_s"] as int)
	a.kern.ereignisse_je_sekunde_setzen(7000)
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	var kb: Dictionary = (daten["klasse_b"] as Dictionary).duplicate()
	kb["puffer_max"] = "65536"
	kb["ereignisse_pro_tag"] = "86400"
	assert_bool(a.kern.klasse_b_uebernehmen(kb)).is_true()
	a.kern.ereignis_tabellen_setzen({}, {})
	var ka: Dictionary = daten["klasse_a"] as Dictionary
	a.kern.kontroll_grenzen_setzen(Ganzzahl.lesen(ka["zwischenstand_max"]).wert,
			Ganzzahl.lesen(ka["kontroll_versuche_max"]).wert)
	var vorgaben: Dictionary = {
		&"identitaet": a.haus,
		&"wirtschaft": TestSystemKommandos.new(&"wirtschaft"),
		a.sz.termine.schluessel(): a.sz.termine,
	}
	for schluessel: StringName in [&"liniennetz", &"investitionen"]:
		var spion: Spion = Spion.new(schluessel, a.haus)
		a.spione.append(spion)
		vorgaben[schluessel] = spion
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		a.kern.modul_registrieren(system)
	assert_bool(a.kern.starten()).is_true()
	assert_int(a.kern.welt_gruenden(_gruendung(name_))).is_greater_equal(0)
	return a


func _bytes_von(system: Fachsystem) -> PackedByteArray:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	s.schluessel = system.schluessel()
	s.version = system.version()
	system.abschnitt_schreiben(s)
	var e: WertbaumKodierer.Ergebnis = s.kodieren()
	assert_bool(e.ok).is_true()
	return e.bytes


func _im_fork(fork: KernFork) -> Fachsystem:
	for system: Fachsystem in fork.systeme():
		if system.schluessel() == Identitaet.SCHLUESSEL:
			return system
	fail("Identität im Fork fehlt")
	return null


# Prüfsumme über die Abschnitte der Fachsysteme; `kern` (E, Warteschlange) und `log` wachsen mit dem Eingriff.
func _summe(a: Aufbau) -> String:
	var module: Array[AbschnittSchreiber] = []
	for s: AbschnittSchreiber in a.kern.abschnitte_schreiben():
		if Kern.SYSTEMORDNUNG.has(s.schluessel):
			module.append(s)
	assert_int(module.size()).is_equal(Kern.SYSTEMORDNUNG.size())
	var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(module)
	assert_bool(e.ok).is_true()
	return e.als_text()


func _eingriff() -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = TestSystemKommandos.ART_B
	k.besitzer = SPIELER
	k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	return k


# AC-1: Abschnitt bei +0, vor jedem anderen System angelegt.
func test_ac1_abschnitt_entsteht_bei_der_gruendung_vor_allen_anderen_systemen() -> void:
	var a: Aufbau = _gruenden()

	assert_str(String(Kern.SYSTEMORDNUNG[0])).is_equal("identitaet")
	for spion: Spion in a.spione:
		assert_int(spion.anlagen).is_equal(1)
		assert_bool(spion.identitaet_war_angelegt).is_true()
		assert_str(spion.name_bei_anlage).is_equal("Nordlicht")
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	a.haus.abschnitt_schreiben(schreiber)
	assert_int(a.haus.version()).is_equal(1)
	assert_array(schreiber.werte()).is_equal(["Nordlicht", "violett", 1])


# AC-1: Die Lesesicht kennt nur Besitzer 1; sie nimmt keinen Besitzer entgegen.
func test_ac1_lesesicht_kennt_keine_identitaet_fuer_besitzer_2() -> void:
	var a: Aufbau = _gruenden()

	for methode: Dictionary in a.haus.api().get_method_list():
		if methode["name"] == "identitaet_lesen":
			assert_int((methode["args"] as Array).size()).is_equal(0)
	var sicht: IdentitaetLesesicht = a.haus.api().identitaet_lesen()
	assert_str(sicht.name).is_equal("Nordlicht")
	assert_int(sicht.heimathafen).is_equal(1)


# AC-2: Der Abschnitt geht in die Prüfsumme ein.
func test_ac2_namensaenderung_aendert_die_pruefsumme() -> void:
	var a: Aufbau = _gruenden()
	var vorher: String = _summe(a)

	a.haus.name = "Anders"

	assert_str(_summe(a)).is_not_equal(vorher)
	a.haus.name = "Nordlicht"
	assert_str(_summe(a)).is_equal(vorher)


# AC-2: Nach 7 Spieltagen mit Eingriffen ist der Abschnitt in Zwischenstand, Fork und Kontrollverlauf bytegleich.
func test_ac2_abschnitt_bleibt_in_zwischenstand_fork_und_kontrollverlauf_bytegleich() -> void:
	# Arrange
	var a: Aufbau = _gruenden()
	var bei_null: PackedByteArray = _bytes_von(a.haus)
	assert_bool(a.kern.zwischenstand_ablauf().senden(_eingriff(), a.sz.uhr.jetzt_s()).angenommen).is_true()
	assert_int(a.kern.kontroll_verwaltung().zwischenstand_anzahl()).is_equal(1)

	# Act: Zwischenstand aus der Verwaltung, Prognose-Fork und Kontrollverlauf über 7 Spieltage.
	var zwischenstand: KernFork = a.kern.kontroll_verwaltung()._zwischenstaende[0].fork as KernFork
	var prognose: KernFork = a.kern.fork(&"prognose", KernFork.KEIN_ERSATZ)
	assert_object(prognose).is_not_null()
	assert_bool(prognose.kommandos.kommando_senden(_eingriff()).angenommen).is_true()
	prognose.bis(prognose.spielzeit_s() + TAGE * TAG_S)
	var kontroll_fork: KernFork = a.kern.fork(&"kontrolle", KernFork.KEIN_ERSATZ)
	var kontrolle: Kontrollverlauf = Kontrollverlauf.new(kontroll_fork, a.kern._log, 1, null)
	var halt: HaltMarke = HaltMarke.new()
	halt.t_s = kontroll_fork.spielzeit_s() + TAGE * TAG_S
	assert_bool(kontrolle.rechnen(halt)).is_true()

	# Assert
	assert_bool(_bytes_von(_im_fork(zwischenstand)) == bei_null).is_true()
	assert_bool(_bytes_von(_im_fork(prognose)) == bei_null).is_true()
	assert_bool(_bytes_von(_im_fork(kontrolle.fork())) == bei_null).is_true()
	assert_bool(_bytes_von(a.haus) == bei_null).is_true()
	assert_int(prognose.spielzeit_s() - a.kern.spielzeit_s()).is_greater_equal(TAGE * TAG_S - 1)


# AC-2: Kein Kommando im Log berührt den Abschnitt; Identität besitzt keine Kommandoart.
func test_ac2_identitaet_besitzt_keine_kommandoart_und_lehnt_jedes_kommando_ab() -> void:
	var a: Aufbau = _gruenden()
	var k: Kommando = Kommando.new()
	k.art = &"name_setzen"
	k.besitzer = SPIELER

	assert_array(a.haus.kommandoarten()).is_empty()
	assert_bool(a.haus.kommando_pruefen(k).angenommen).is_false()
	assert_array(a.haus.ereignisarten()).is_empty()


# AC-3: Eine Welt behält ihren Heimathafen, wenn die Regeldaten später einen anderen nennen.
func test_ac3_geladene_welt_behaelt_heimathafen_unter_neuer_regeldaten_version() -> void:
	# Arrange: gegründet unter spieler_heimathafen 1.
	var alt: Aufbau = _gruenden("Nordlicht", 1)
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	alt.haus.abschnitt_schreiben(schreiber)

	# Act: geladen in ein System, dessen Regeldaten spieler_heimathafen 3 nennen.
	var neu: Identitaet = _haus(3)
	var ok: bool = neu.abschnitt_lesen(AbschnittLeser.new(schreiber.werte()), Identitaet.VERSION)

	# Assert
	assert_bool(ok).is_true()
	assert_int(neu.heimathafen).is_equal(1)
	assert_int(neu.api().identitaet_lesen().heimathafen).is_equal(1)


# AC-3: Eine neue Welt unter der neuen Version bekommt den neuen Hafen.
func test_ac3_neue_welt_unter_neuer_regeldaten_version_hat_den_neuen_heimathafen() -> void:
	var a: Aufbau = _gruenden("Nordlicht", 3)

	assert_int(a.haus.heimathafen).is_equal(3)
	assert_int(a.haus.api().identitaet_lesen().heimathafen).is_equal(3)


# AC-4: Der Name bleibt, wie eingegeben; U+2019 wird nicht zu U+0027.
func test_ac4_typografischer_apostroph_bleibt_in_abschnitt_und_lesesicht_erhalten() -> void:
	var eingabe: String = "Nordlicht" + String.chr(APOSTROPH_TYPOGRAFISCH) + "s"

	var a: Aufbau = _gruenden(eingabe)

	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	a.haus.abschnitt_schreiben(schreiber)
	var im_abschnitt: String = schreiber.werte()[0] as String
	var in_sicht: String = a.haus.api().identitaet_lesen().name
	for text: String in [a.haus.name, im_abschnitt, in_sicht]:
		assert_str(text).is_equal(eingabe)
		assert_bool(text.contains(String.chr(APOSTROPH_TYPOGRAFISCH))).is_true()
		assert_bool(text.contains(String.chr(APOSTROPH_GERADE))).is_false()
