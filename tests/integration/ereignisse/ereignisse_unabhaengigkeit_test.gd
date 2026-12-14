## Ereignisse (klein) Story 014: Unabhängigkeit vom Spieler und Determinismus (GDD AC-17, AC-18; Regeln 10 und 11).
## Echte [Fracht] und echte [Ereignisse] laufen im [EreignisLauf] mit echter Zufallsquelle ([Zufall]) und dem
## echten [Ereignisstrom]. Der Folgeplan des Laufs reiht die Termine ein (wie der Kern). Lauf B trägt die Eingriffe:
## drei Linien an die echte [FrachtApi] und einen aktiven [KiStub] (täglich ein Zug). Liniennetz und Schiffe sind in
## dieser Schicht nicht verdrahtet; Linien und Schiffskäufe stehen über die Fracht-API und den KI-Stub ein
## (Story, Implementation Notes). Der frische Prozess ist ein eigener Headless-Lauf von Godot, der die innere
## Klasse [Lauf] ausführt; verglichen wird über die Ausgabe.
extends GdUnitTestSuite

const REGELDATEN_PFAD: String = "res://assets/data/regeldaten/regeldaten.json"
const SKRIPT_PFAD: String = "res://tests/integration/ereignisse/ereignisse_unabhaengigkeit_test.gd"
const LAUFER_PFAD: String = "user://ereignisse_unabhaengigkeit_laufer.gd"
const T0: int = 1794096000 - (1794096000 % 86400)
const TAGE_14_S: int = 1209600
const WELT_SEED: int = 20261214
const QUELLE_W: int = 4711
const MAX_JE_SEKUNDE: int = 7000
const PHASEN: Dictionary = {&"ereignis_planen": 3, &"ereignis_beginn": 4, &"ereignis_ende": 4,
		&"nachfrage_wandel": 5, &"fracht_entsteht": 10, &"ki_zug": 60}
const STROM_IDS: Dictionary = {&"ereignis_planen": 40, &"ereignis_beginn": 41, &"ereignis_ende": 42}
const LINIEN: Array[int] = [8388608, 8388609, 8388610]


## Register, dessen Laufzeit die Spielzeit des Laufs ist.
class ZeitRegister extends LesesichtRegister:
	var spielzeit: Spielzeit

	func laufzeit_s() -> int:
		return spielzeit.sekunden()


## Hält die Folge (Sekunde, Art, Kennung) der drei Ereignisarten.
class SpyEreignisse extends Ereignisse:
	var folge: Array[String] = []

	func ereignis_behandeln(ereignis: Ereignis) -> void:
		super.ereignis_behandeln(ereignis)
		folge.append("%d/%s/%d" % [ereignis.zeit, ereignis.art, ereignis.nummer])


## Ein Lauf über 14 Tage; Ergebnisse als Text und Listen.
class Lauf extends RefCounted:
	var haus: SpyEreignisse
	var fracht: Fracht
	var ki: KiStub
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var verschoben: int = 0
	var strom_eintraege: Array[int] = []
	var summe: String = ""
	var abschnitt: Array = []

	## [param eingriffe] wahr: drei Linien und aktive KI (Lauf B).
	func rechnen(eingriffe: bool) -> void:
		var zeit: Spielzeit = Spielzeit.new(T0)
		var register: ZeitRegister = ZeitRegister.new()
		register.spielzeit = zeit
		var ziehen: Callable = func(quelle: int, art: int, index: int) -> int:
			return Zufall.zufall_wert(WELT_SEED, quelle, art, index)
		fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
		fracht.zufall_setzen(ziehen)
		fracht.zufall_rein_setzen(ziehen)
		var regionen: Dictionary[int, int] = {}
		for h: int in FnWelt12.haefen():
			regionen[h] = FnWelt12.region(h)
		fracht.regionen_setzen(regionen)
		haus = SpyEreignisse.new(KernEinstellungen.new(), _regeln())
		var angebot: Dictionary = {ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi"): fracht.api()}
		haus.apis_verdrahten(ApiRegister.new(&"ereignisse", angebot))
		haus.haefen_setzen(FnWelt12.haefen())
		haus.zufall_setzen(ziehen)
		haus.zufall_rein_setzen(ziehen)
		ki = KiStub.new(SzFabrik.SammelPort.new())
		var systeme: Array[Fachsystem] = [fracht, ki, haus]
		var schlange: EreignisWarteschlange = EreignisWarteschlange.new()
		var lauf: EreignisLauf = EreignisLauf.new(schlange, zeit, fehler, systeme, MAX_JE_SEKUNDE)
		lauf.phasen_setzen(PHASEN)
		lauf.folgeplan_setzen([&"fracht", &"ereignisse"] as Array[StringName])
		var strom: Ereignisstrom = Ereignisstrom.new(STROM_IDS, {}, 1000000)
		strom.abonnieren(1000)
		lauf.strom_setzen(strom)
		fracht.startzustand_anlegen(Gruendung.new(), register)
		haus.startzustand_anlegen(Gruendung.new(), register)
		haus.zustand().quelle = QUELLE_W
		for e: Ereignis in fracht.geplante_ereignisse() + haus.geplante_ereignisse():
			lauf.ereignis_planen(e, PHASEN[e.art] as int)
		if eingriffe:
			for linie: int in LINIEN:
				fracht.api().linie_angelegt(linie)
				fracht.api().linie_bedient(linie, true)
			for tag: int in 14:
				var zug: Ereignis = Ereignis.new()
				zug.zeit = T0 + tag * 86400 + 43200
				zug.art = KiStub.ART_ZUG
				zug.nummer = tag
				lauf.ereignis_planen(zug, PHASEN[KiStub.ART_ZUG] as int)
		var ende: int = T0 + TAGE_14_S
		while true:
			var schritt: int = lauf.schritt(ende)
			if schritt == EreignisLauf.SCHRITT_NICHTS:
				break
			if schritt == EreignisLauf.SCHRITT_VERSCHOBEN:
				verschoben += 1
			_strom_leeren(strom)
		lauf.bis(ende)
		_strom_leeren(strom)
		var abschnitte: Array[AbschnittSchreiber] = [_schreiben(haus), _schreiben(fracht), _schreiben(ki)]
		summe = Pruefsumme.ueber_abschnitte(abschnitte).als_text()
		abschnitt = abschnitte[0].werte()

	func _strom_leeren(strom: Ereignisstrom) -> void:
		var werte: PackedInt64Array = strom.entnehmen(1000000)
		for i: int in range(0, werte.size(), Ereignisstrom.WERTE_JE_EINTRAG):
			strom_eintraege.append(werte[i])
			strom_eintraege.append(werte[i + 1])
			strom_eintraege.append(werte[i + 2])

	func _schreiben(system: Fachsystem) -> AbschnittSchreiber:
		var s: AbschnittSchreiber = AbschnittSchreiber.new()
		s.schluessel = system.schluessel()
		s.version = system.version()
		system.abschnitt_schreiben(s)
		return s

	func _regeln() -> EreignisRegeln:
		var text: String = FileAccess.get_file_as_string(REGELDATEN_PFAD)
		return RegeldatenLader.new().laden(text, "", "", "").ereignis_regeln

	## Ergebnis als eine Textzeile (für den Vergleich über Prozessgrenzen).
	func zeile() -> String:
		return "ERGEBNIS P=%s A=%s F=%s V=%d" % [summe, JSON.stringify(abschnitt).md5_text(),
				"|".join(PackedStringArray(haus.folge)).md5_text(), verschoben]


func _lauf(eingriffe: bool) -> Lauf:
	var l: Lauf = Lauf.new()
	l.rechnen(eingriffe)
	assert_int(l.fehler.wert).is_equal(0)
	assert_int(l.haus.fehlerzaehler()).is_equal(0)
	assert_int(l.verschoben).is_equal(0)
	return l


# AC-17: Kommandos und KI ändern den Abschnitt `ereignisse` und die Folge der drei Ereignisarten nicht; P ändert sich.
func test_ac17_eingriffe_aendern_ereignisse_nicht_aber_p() -> void:
	var a: Lauf = _lauf(false)
	var b: Lauf = _lauf(true)
	var arten: Dictionary = {}
	for eintrag: String in a.haus.folge:
		arten[eintrag.get_slice("/", 1)] = true
	assert_int(arten.size()).is_equal(3)
	assert_int(b.ki.zuege_anzahl).is_equal(14)
	assert_int(a.ki.zuege_anzahl).is_equal(0)
	assert_array(b.abschnitt).is_equal(a.abschnitt)
	assert_array(b.haus.folge).is_equal(a.haus.folge)
	assert_array(b.strom_eintraege).is_not_empty()
	assert_array(b.strom_eintraege).is_equal(a.strom_eintraege)
	assert_str(b.summe).is_not_equal(a.summe)


# AC-18: Zweimal im selben Prozess und einmal in einem frischen Prozess: P und Abschnitt `ereignisse` gleich.
func test_ac18_gleicher_lauf_im_selben_und_im_frischen_prozess() -> void:
	var eins: Lauf = _lauf(true)
	var zwei: Lauf = _lauf(true)
	assert_str(zwei.summe).is_equal(eins.summe)
	assert_array(zwei.abschnitt).is_equal(eins.abschnitt)
	assert_array(zwei.haus.folge).is_equal(eins.haus.folge)
	var laufer: FileAccess = FileAccess.open(LAUFER_PFAD, FileAccess.WRITE)
	assert_object(laufer).is_not_null()
	laufer.store_string("extends SceneTree\n"
			+ "func _init() -> void:\n"
			+ "\tvar skript: GDScript = load(\"%s\") as GDScript\n" % SKRIPT_PFAD
			+ "\tvar klasse: GDScript = skript.get_script_constant_map()[\"Lauf\"] as GDScript\n"
			+ "\tvar l: RefCounted = klasse.new()\n"
			+ "\tl.call(\"rechnen\", true)\n"
			+ "\tprint(l.call(\"zeile\"))\n"
			+ "\tquit()\n")
	laufer.close()
	var ausgabe: Array = []
	var code: int = OS.execute(OS.get_executable_path(), ["--headless", "--path",
			ProjectSettings.globalize_path("res://"), "-s", LAUFER_PFAD], ausgabe)
	var text: String = "".join(PackedStringArray(ausgabe))
	var gefunden: String = ""
	for zeile: String in text.split("\n"):
		if zeile.begins_with("ERGEBNIS "):
			gefunden = zeile
	assert_int(code).override_failure_message("frischer Prozess: Exit %d\n%s" % [code, text]).is_equal(0)
	assert_str(gefunden).override_failure_message("frischer Prozess ohne Ergebnis:\n" + text).is_not_empty()
	assert_str(gefunden).is_equal(eins.zeile())
