## Story engpass/038: Die Wahl des Grundsatzes „Am Kai“ wirkt im echten Host (GDD Engpass Regeln 7 und 8, AC-16).
## Der Host baut alle Systeme; der Test legt nur die Ausgangslage von AC-16 in ihren Zustand: ein belegter Kai, drei
## wartende Schiffe auf zwei Linien mit verschiedenem Takt. Keine Quelle wird gesetzt: `takt_h` und Lösch-Menge müssen
## aus den Lesesichten des Verlaufs kommen, in jeder Kopie aus ihren eigenen (ADR-0005 §3).
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: int = 1_700_000_000
const VERZUG_MS: int = 1000
const VIEWPORT: Vector2i = Vector2i(390, 844)
const MAX_SCHRITTE: int = 60
const SEED_BYTES: PackedByteArray = [1, 2, 3, 4]
const SPIELER: int = KommandoDienst.BESITZER_SPIELER
## Laufnummern der Stammobjekte des Tests, weit hinter denen der Gründung.
const NR_LINIE_WEIT: int = 900001
const NR_LINIE_DICHT: int = 900002
const NR_S1: int = 900011
const NR_S2: int = 900012
const NR_S3: int = 900013
const NR_AM_KAI: int = 900014
## Längster und dichtester Takt der Regeldaten (24 h und 6 h).
const STUFE_WEIT: int = 0
const STUFE_DICHT: int = 3
const FERN_S: int = 1_000_000
## Folgen aus AC-16 je Wahl.
const FOLGEN: Dictionary = {
	&"zuerst_da": [NR_S1, NR_S3, NR_S2],
	&"dichter_takt": [NR_S3, NR_S2, NR_S1],
	&"wenig_arbeit": [NR_S2, NR_S3, NR_S1],
}

var _adapter: FakeAdapter = null
var _uhr_us: int = 0
var _max_fps_vorher: int = 0
var _groesse_vorher: Vector2i = Vector2i.ZERO
var _hafen: int = 0
var _nachbar: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_groesse_vorher = get_tree().root.size
	get_tree().root.size = VIEWPORT
	_adapter = FakeAdapter.new()
	_adapter.ist_app = true
	_uhr_us = 0


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher
	get_tree().root.size = _groesse_vorher


func _hauptszene() -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return UHR_START_S
		e.zufall_quelle = func() -> PackedByteArray: return SEED_BYTES
		e.scheiben_zeit = func() -> int:
			_uhr_us += 1000
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		e.sichtbar_uhr_ms = func() -> int: return 0
		e.tag_quelle = func(_name: StringName) -> bool: return false
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.adapter_fabrik = func() -> SpeicherAdapter: return _adapter
		(e.einstieg_quelle as EinstiegFortschritt).teil1_setzen(true)
	add_child(host)
	return auto_free(host)


# Gründet und rechnet bis Live, dann liegt die Ausgangslage im Hauptverlauf.
func _kern_mit_lage() -> Kern:
	var host: Host = _hauptszene()
	host.start_ergebnis().einstieg.gruendung_blatt_abgeglitten()
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	assert_bool(host.gruendung_bestaetigen("Nordsee Linie", &"blau", 3)).is_true()
	var kern: Kern = host.start_ergebnis().kern
	for _i: int in MAX_SCHRITTE:
		if kern.zustand() == KernZustand.LIVE:
			break
		_adapter.vorruecken(VERZUG_MS)
		await get_tree().process_frame
	assert_str(String(kern.zustand())).is_equal("live")
	_lage_legen(host.start_ergebnis().befund.regeln.welt, _systeme(kern), kern.lesesicht_register().laufzeit_s())
	return kern


func _systeme(kern: Kern) -> Array[Fachsystem]:
	return (kern.get(&"_verlauf") as KernFork.Verlauf).systeme


func _system(systeme: Array[Fachsystem], schluessel: StringName) -> Fachsystem:
	for s: Fachsystem in systeme:
		if s.schluessel() == schluessel:
			return s
	return null


func _q(nummer: int) -> int:
	return Kennungen.quelle_bilden(SPIELER, nummer)


# AC-16: S1 (früheste Anfrage, Takt 24 h, Lösch-Menge 120), S2 (späteste, 6 h, 0), S3 (dazwischen, 6 h, 40). S2 trägt
# Ladung für einen anderen Hafen; sie zählt nicht.
func _lage_legen(welt: WeltLeser, systeme: Array[Fachsystem], jetzt: int) -> void:
	var netz: Liniennetz = _system(systeme, &"liniennetz") as Liniennetz
	var schiffe: SchiffeAbschnitt = (_system(systeme, &"schiffe") as SchiffeSystem).zustand()
	var engpass: Engpass = _system(systeme, &"engpass") as Engpass
	_hafen_waehlen(welt, netz)
	var haefen: Array[int] = [_hafen, _nachbar]
	netz.zustand().setzen(Linie.new(_q(NR_LINIE_WEIT), SPIELER, haefen, STUFE_WEIT))
	netz.zustand().setzen(Linie.new(_q(NR_LINIE_DICHT), SPIELER, haefen, STUFE_DICHT))
	var klasse: StringName = schiffe.schiffe()[0].klasse
	var paar: EngpassZustand.EngpassPaar = EngpassZustand.EngpassPaar.new()
	paar.belegt = 1
	paar.stau_seit = jetzt
	_schiff(schiffe, NR_AM_KAI, NR_LINIE_WEIT, klasse, SchiffZustand.Wert.AM_KAI, jetzt).t_abfahrt = jetzt + FERN_S
	for zeile: Array in [[NR_S1, NR_LINIE_WEIT, 0, 120, _hafen], [NR_S2, NR_LINIE_DICHT, 2, 500, _nachbar],
			[NR_S3, NR_LINIE_DICHT, 1, 40, _hafen]]:
		var s: Schiff = _schiff(schiffe, zeile[0], zeile[1], klasse, SchiffZustand.Wert.WARTET_AUF_KAI, jetzt)
		s.posten.append(Posten.neu(int(zeile[0]), zeile[3], zeile[4]))
		assert_bool(WartezeitZaehler.eintritt(schiffe, SPIELER, jetzt)).is_true()
		paar.warteschlange.append(EngpassZustand.EngpassAnfrage.neu(s.quelle, s.quelle, jetzt - 10 + int(zeile[2])))
	engpass.zustand().paar_setzen(SPIELER, _hafen, paar)


# Ein Hafen ohne Linie des Spielers, mit einem Nachbarn in bekannter Distanz.
func _hafen_waehlen(welt: WeltLeser, netz: Liniennetz) -> void:
	var belegt: Array[int] = []
	for l: Linie in netz.zustand().linien():
		if l.besitzer == SPIELER:
			belegt.append_array(l.haefen)
	for a: int in welt.haefen():
		for b: int in belegt:
			if not belegt.has(a) and welt.hat_distanz(a, b):
				_hafen = a
				_nachbar = b
				return
	fail("kein freier Hafen")


func _schiff(schiffe: SchiffeAbschnitt, nummer: int, linie: int, klasse: StringName, zustand: SchiffZustand.Wert,
		jetzt: int) -> Schiff:
	var s: Schiff = Schiff.new(_q(nummer), SPIELER, klasse, _hafen)
	s.linie = _q(linie)
	s.zustand = zustand
	s.t_start = jetzt
	schiffe.schiff_setzen(s)
	return s


func _grundsatz(wahl: StringName) -> Kommando:
	var k: Kommando = Kommando.new()
	k.besitzer = SPIELER
	k.art = Engpass.ART_GRUNDSATZ_SETZEN
	k.nutzdaten = {Engpass.NUTZ_FACH: "am_kai", Engpass.NUTZ_WAHL: String(wahl)}
	return k


# Folge der nächsten Zuweisungen, wie sie Karte und Oberfläche lesen, als Laufnummern.
func _folge(register: LesesichtRegister) -> Array[int]:
	var aus: Array[int] = []
	for schiff: int in (register.sicht(&"engpass") as EngpassRegisterLesesicht).paar_sicht(SPIELER, _hafen).warteschlange:
		aus.append(Kennungen.laufnummer_von(schiff))
	return aus


# Gibt den Kai dreimal frei und liest, welches Schiff ihn jeweils bekommt.
func _zuweisen(systeme: Array[Fachsystem]) -> Array[int]:
	var schiffe: SchiffeAbschnitt = (_system(systeme, &"schiffe") as SchiffeSystem).zustand()
	var engpass: Engpass = _system(systeme, &"engpass") as Engpass
	var aus: Array[int] = []
	var am_kai: int = NR_AM_KAI
	for _i: int in 3:
		engpass.api().kai_freigeben(_q(am_kai), _hafen)
		schiffe.schiff(_q(am_kai)).zustand = SchiffZustand.Wert.WARTET_AUF_ABFAHRT
		for nummer: int in [NR_S1, NR_S2, NR_S3]:
			if schiffe.schiff(_q(nummer)).zustand == SchiffZustand.Wert.AM_KAI:
				am_kai = nummer
		aus.append(am_kai)
	return aus


# AC-1: Die Wahl des Spielers ordnet die Reede und die Zuweisung nach AC-16, im Hauptverlauf und in der Prognose-Kopie.
func test_wahl_am_kai_ordnet_nach_takt_und_loeschmenge(wahl: StringName,
		_test_parameters := [[&"zuerst_da"], [&"dichter_takt"], [&"wenig_arbeit"]]) -> void:
	var kern: Kern = await _kern_mit_lage()
	var fork: KernFork = kern.fork(&"prognose", 1)
	if wahl != EngpassZustand.AM_KAI_WAHLEN[0]:
		assert_bool(fork.kommandos.kommando_senden(_grundsatz(wahl)).angenommen).is_true()
		fork.bis(fork.spielzeit_s() + 1)
		_system(_systeme(kern), &"engpass").kommando_anwenden(_grundsatz(wahl))
	var fehler: int = kern.fehler_wert()
	assert_array(_folge(fork.register)).is_equal(FOLGEN[wahl])
	assert_array(_folge(kern.lesesicht_register())).is_equal(FOLGEN[wahl])
	assert_int(kern.fehler_wert()).is_equal(fehler)
	assert_array(_zuweisen(fork.systeme())).is_equal(FOLGEN[wahl])
	# Die Zuweisung in der Kopie lässt die Reede des Hauptverlaufs stehen.
	assert_array(_folge(kern.lesesicht_register())).is_equal(FOLGEN[wahl])
	assert_array(_zuweisen(_systeme(kern))).is_equal(FOLGEN[wahl])


# AC-2: Jede Kopie liest Takt und Posten aus ihren eigenen Systemen, der Hauptverlauf aus seinen.
func test_kopie_liest_takt_und_posten_aus_eigenen_systemen(art: StringName,
		_test_parameters := [[&"prognose"], [&"kontrolle"]]) -> void:
	var kern: Kern = await _kern_mit_lage()
	var haupt: Array[Fachsystem] = _systeme(kern)
	for wahl: StringName in [&"dichter_takt", &"wenig_arbeit"]:
		_system(haupt, &"engpass").kommando_anwenden(_grundsatz(wahl))
		var fork: KernFork = kern.fork(&"prognose", 1)
		var vorlage: KernFork = fork
		if art == &"kontrolle":
			fork = KernFork.erzeugen(art, KernFork.KEIN_ERSATZ, vorlage.als_verlauf())
		# In der Kopie fährt die Linie von S1 am dichtesten, und S1 hat nichts zu löschen.
		(_system(fork.systeme(), &"liniennetz") as Liniennetz).zustand().linie(_q(NR_LINIE_WEIT)).takt_stufe = STUFE_DICHT
		(_system(fork.systeme(), &"schiffe") as SchiffeSystem).zustand().schiff(_q(NR_S1)).posten.clear()
		assert_int(_folge(fork.register)[0]).is_equal(NR_S1)
		assert_array(_folge(kern.lesesicht_register())).is_equal(FOLGEN[wahl])
		if art == &"kontrolle":
			assert_array(_folge(vorlage.register)).is_equal(FOLGEN[wahl])
