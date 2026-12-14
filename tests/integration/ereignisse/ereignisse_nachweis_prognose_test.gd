## Ereignisse (klein) Story 016: Kontrollverlauf des Nachweises und Prognose-Fork (GDD AC-25, AC-26; Regeln 6 und 10;
## Edge Cases "Prognose in der Planungssekunde" und "Kontrollverlauf"). Echte [Fracht] und echte [Ereignisse] laufen mit
## echter Zufallsquelle ([ZufallZustand]) im [EreignisLauf]; die KI ist der [KiStub]. Die Forks entstehen über
## [method KernFork.erzeugen] aus einem gemeinsamen Zwischenstand, wie der Kern sie bildet: der Hauptverlauf und der
## Kontrollverlauf mit dem Seed des Hauptverlaufs, die Prognosen mit dem Ersatz-Seed. Der Spielereingriff X ist ein
## Aufruf der echten [FrachtApi] (drei Linien) plus die Meldung an die KI; er steht nicht im Kommando-Log, deshalb
## läuft die Kontrolle ohne [Kontrollverlauf]-Klasse (deren Log-Weg belegt Simulationskern 033). Der Schalter
## "ereignis_planen aus" (Story 003) ist im Test der Fork, dessen Terminkalender den Termin der Planung nicht trägt.
extends GdUnitTestSuite

const REGELDATEN_PFAD: String = "res://assets/data/regeldaten/regeldaten.json"
const T0: int = 1794096000 - (1794096000 % 86400)
const TAG_S: int = 86400
const WELT_SEED: int = 20261214
const QUELLE_W: int = 4711
const MAX_JE_SEKUNDE: int = 7000
const PHASEN: Dictionary = {&"ereignis_planen": 3, &"ereignis_beginn": 4, &"ereignis_ende": 4,
		&"nachfrage_wandel": 5, &"fracht_entsteht": 10, &"ki_zug": 60}
const LINIEN: Array[int] = [8388608, 8388609, 8388610]
const T_X: int = T0 + 3 * TAG_S + 3600
const ENDE_7_TAGE: int = T0 + 7 * TAG_S
const HORIZONT_S: int = 172800
const VORLAUF_S: int = 176400
const MESS_SCHRITT_S: int = 43200


## Register, dessen Laufzeit die Spielzeit des Laufs ist.
class ZeitRegister extends LesesichtRegister:
	var spielzeit: Spielzeit

	func laufzeit_s() -> int:
		return spielzeit.sekunden()


## Der gemeinsame Zwischenstand eines Verlaufs: echte Systeme, Zufallszustand und Terminkalender.
class Stand extends RefCounted:
	var verlauf: KernFork.Verlauf = KernFork.Verlauf.new()
	var fracht: Fracht
	var haus: Ereignisse
	var ki: KiStub
	var zufall: ZufallZustand = ZufallZustand.new()
	var register: ZeitRegister = ZeitRegister.new()


func _regeln() -> EreignisRegeln:
	var befund: LadeBefund = RegeldatenLader.new().laden(FileAccess.get_file_as_string(REGELDATEN_PFAD), "", "", "")
	assert_bool(befund.ist_gueltig()).override_failure_message("Regeldaten laden: ungueltig").is_true()
	return befund.ereignis_regeln


func _verdrahten(fracht: Fracht, haus: Ereignisse) -> void:
	haus.apis_verdrahten(ApiRegister.new(&"ereignisse",
			{ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi"): fracht.api()}))


# Hauptverlauf im Zwischenstand: Weltplan in T0 gegründet, KI-Züge täglich um 12:00, gerechnet bis [param bis_s].
func _stand(bis_s: int) -> Stand:
	var s: Stand = Stand.new()
	var v: KernFork.Verlauf = s.verlauf
	v.welt_seed = WELT_SEED
	v.spielzeit = Spielzeit.new(T0)
	v.fehler = Fehlerzaehler.new()
	v.besitz = Besitz.new()
	v.log = KommandoLog.new()
	v.zufall = s.zufall
	v.schlange = EreignisWarteschlange.new()
	s.register.spielzeit = v.spielzeit
	var fehler: Fehlerzaehler = v.fehler
	var zufall: ZufallZustand = s.zufall
	var ziehen: Callable = func(quelle: int, art: int, index: int) -> int:
		return zufall.ziehen(WELT_SEED, quelle, art, index, fehler)
	var rein: Callable = func(quelle: int, art: int, index: int) -> int:
		return Zufall.zufall_wert(WELT_SEED, quelle, art, index)
	s.fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
	s.fracht.zufall_setzen(ziehen)
	s.fracht.zufall_rein_setzen(rein)
	var regionen: Dictionary[int, int] = {}
	for h: int in FnWelt12.haefen():
		regionen[h] = FnWelt12.region(h)
	s.fracht.regionen_setzen(regionen)
	s.haus = Ereignisse.new(KernEinstellungen.new(), _regeln())
	_verdrahten(s.fracht, s.haus)
	s.haus.haefen_setzen(FnWelt12.haefen())
	s.haus.zufall_setzen(ziehen)
	s.haus.zufall_rein_setzen(rein)
	s.ki = KiStub.new(SzFabrik.SammelPort.new())
	s.ki.reagiert_auf_eingriff = true
	v.systeme = [s.fracht, s.ki, s.haus] as Array[Fachsystem]
	v.lauf = EreignisLauf.new(v.schlange, v.spielzeit, v.fehler, v.systeme, MAX_JE_SEKUNDE)
	v.lauf.phasen_setzen(PHASEN)
	v.lauf.folgeplan_setzen([&"fracht", &"ereignisse"] as Array[StringName])
	s.fracht.startzustand_anlegen(Gruendung.new(), s.register)
	s.haus.startzustand_anlegen(Gruendung.new(), s.register)
	s.haus.zustand().quelle = QUELLE_W
	for e: Ereignis in s.fracht.geplante_ereignisse() + s.haus.geplante_ereignisse():
		assert_bool(v.lauf.ereignis_planen(e, PHASEN[e.art] as int)).is_true()
	for tag: int in 7:
		var zug: Ereignis = Ereignis.new()
		zug.zeit = T0 + tag * TAG_S + 43200
		zug.art = KiStub.ART_ZUG
		zug.nummer = tag
		assert_bool(v.lauf.ereignis_planen(zug, PHASEN[KiStub.ART_ZUG] as int)).is_true()
	v.lauf.bis(bis_s)
	assert_int(v.fehler.wert).is_equal(0)
	return s


func _system(fork: KernFork, schluessel: StringName) -> Fachsystem:
	for system: Fachsystem in fork.systeme():
		if system.schluessel() == schluessel:
			return system
	return null


# Fork aus dem Zwischenstand; die Kopie von Ereignisse trägt keine FrachtApi, sie wird auf die Fracht des Forks gelegt.
func _fork(v: KernFork.Verlauf, art: StringName, seed_ersatz: int) -> KernFork:
	var fork: KernFork = KernFork.erzeugen(art, seed_ersatz, v)
	_verdrahten(_system(fork, &"fracht") as Fracht, _system(fork, &"ereignisse") as Ereignisse)
	return fork


func _abschnitt(system: Fachsystem) -> AbschnittSchreiber:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	s.schluessel = system.schluessel()
	s.version = system.version()
	system.abschnitt_schreiben(s)
	return s


func _summe(system: Fachsystem) -> String:
	var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte([_abschnitt(system)] as Array[AbschnittSchreiber])
	assert_bool(e.ok).is_true()
	return e.als_text()


# Kennung, Hafen, Anlass, Faktor, Beginn, Dauer (Stellen 0 bis 5) und Zustand eines Ereignisses.
func _tupel(e: EreignisEintrag) -> Array:
	return [e.kennung, e.hafen, e.anlass, e.faktor, e.beginn, e.dauer, e.zustand]


func _tupel_je_kennung(haus: Ereignisse) -> Dictionary:
	var ergebnis: Dictionary = {}
	for e: EreignisEintrag in haus.zustand().eintraege():
		ergebnis[e.kennung] = _tupel(e)
	return ergebnis


# Arten der Kommandos im Log eines Forks, in Reihenfolge.
func _log_arten(fork: KernFork) -> Array[StringName]:
	var log: KommandoLog = fork.als_verlauf().log
	var arten: Array[StringName] = []
	for i: int in log.groesse():
		arten.append(log.eintrag(i).art)
	return arten


# AC-25: Hauptverlauf mit X an Tag 3 und Kontrollverlauf ohne X, beide ab dem Zwischenstand vor X mit dem Welt-Seed.
func test_ac25_kontrollverlauf_sieht_dieselben_ereignisse() -> void:
	var stand: Stand = _stand(T0 + 3 * TAG_S)
	var haupt: KernFork = _fork(stand.verlauf, &"haupt", KernFork.KEIN_ERSATZ)
	var kontrolle: KernFork = _fork(stand.verlauf, &"kontrolle", KernFork.KEIN_ERSATZ)
	assert_int(haupt.seed_wirksam()).is_equal(WELT_SEED)
	assert_int(kontrolle.seed_wirksam()).is_equal(WELT_SEED)
	haupt.bis(T_X)
	kontrolle.bis(T_X)
	# Spielereingriff X nur im Hauptverlauf: drei Linien und die Meldung an die KI.
	var fracht: Fracht = _system(haupt, &"fracht") as Fracht
	for linie: int in LINIEN:
		fracht.api().linie_angelegt(linie)
		fracht.api().linie_bedient(linie, true)
	(_system(haupt, &"ki") as KiStub).eingriff_melden(1)
	haupt.bis(ENDE_7_TAGE)
	kontrolle.bis(ENDE_7_TAGE)
	assert_int(haupt.fehler_wert()).is_equal(0)
	assert_int(kontrolle.fehler_wert()).is_equal(0)
	# Die KI-Kommandos unterscheiden sich: nach X wählt sie einmal die Reaktion; vier Züge an den Tagen 3 bis 6.
	var arten_haupt: Array[StringName] = _log_arten(haupt)
	var arten_kontrolle: Array[StringName] = _log_arten(kontrolle)
	assert_int(arten_haupt.size()).is_equal(4)
	assert_array(arten_haupt).is_not_equal(arten_kontrolle)
	assert_array(arten_haupt).contains([KiStub.ART_REAKTION])
	assert_array(arten_kontrolle).not_contains([KiStub.ART_REAKTION])
	assert_str(_summe(_system(haupt, &"fracht"))).is_not_equal(_summe(_system(kontrolle, &"fracht")))
	# Dieselben Ereignisse: Tupel, Zustände und der ganze Abschnitt `ereignisse`.
	var haus_haupt: Ereignisse = _system(haupt, &"ereignisse") as Ereignisse
	var haus_kontrolle: Ereignisse = _system(kontrolle, &"ereignisse") as Ereignisse
	var zustaende: Dictionary = {}
	for e: EreignisEintrag in haus_haupt.zustand().eintraege():
		zustaende[e.zustand] = true
	assert_int(zustaende.size()).is_equal(3)
	assert_dict(_tupel_je_kennung(haus_kontrolle)).is_equal(_tupel_je_kennung(haus_haupt))
	assert_array(_abschnitt(haus_kontrolle).werte()).is_equal(_abschnitt(haus_haupt).werte())
	assert_str(_summe(haus_kontrolle)).is_equal(_summe(haus_haupt))
	assert_int(haus_haupt.fehlerzaehler()).is_equal(0)
	assert_int(haus_kontrolle.fehlerzaehler()).is_equal(0)


# Verlauf mit dem Terminkalender des Zwischenstands ohne die Planung `ereignis_planen`; die Systeme bleiben dieselben.
func _ohne_planen(stand: Stand) -> KernFork.Verlauf:
	var v: KernFork.Verlauf = stand.verlauf
	var phasen: PackedInt64Array = v.schlange.phasen()
	var eintraege: Array[Ereignis] = v.schlange.eintraege_kopieren()
	var schlange: EreignisWarteschlange = EreignisWarteschlange.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	for i: int in eintraege.size():
		if eintraege[i].art != Ereignisse.EREIGNIS_PLANEN:
			assert_bool(schlange.planen(eintraege[i], phasen[i] as int, fehler)).is_true()
	assert_int(schlange.groesse()).is_equal(v.schlange.groesse() - 1)
	var ohne: KernFork.Verlauf = KernFork.Verlauf.new()
	ohne.systeme = v.systeme
	ohne.schlange = schlange
	ohne.spielzeit = v.spielzeit
	ohne.fehler = v.fehler
	ohne.besitz = v.besitz
	ohne.log = v.log
	ohne.zufall = v.zufall
	ohne.welt_seed = v.welt_seed
	ohne.lauf = v.lauf.duplizieren(schlange, v.spielzeit, v.fehler, v.systeme)
	return ohne


# AC-26: Die Prognose startet in Sekunde Sp (die Planung für Sp steht noch im Terminkalender) mit dem Prognose-Seed.
func test_ac26_prognose_zieht_nur_jenseits_des_horizonts() -> void:
	var stand: Stand = _stand(T0 + 2 * TAG_S)
	var z: EreignisseZustand = stand.haus.zustand()
	var sp: int = z.naechste_planung
	assert_int(sp).is_greater(T0 + 2 * TAG_S + 1)
	assert_bool(stand.verlauf.schlange.enthaelt(Ereignisse.EREIGNIS_PLANEN, z.quelle, z.k)).is_true()
	stand.verlauf.lauf.bis(sp - 1)
	assert_int(stand.verlauf.spielzeit.sekunden()).is_equal(sp - 1)
	assert_bool(stand.verlauf.schlange.enthaelt(Ereignisse.EREIGNIS_PLANEN, z.quelle, z.k)).is_true()
	var haupt_vorher: Dictionary = _tupel_je_kennung(stand.haus)
	var prognose_seed: int = KernFork.prognose_seed(WELT_SEED, 1)
	assert_int(prognose_seed).is_not_equal(KernFork.KEIN_ERSATZ)
	var mit: KernFork = _fork(stand.verlauf, &"prognose", prognose_seed)
	var ohne: KernFork = _fork(_ohne_planen(stand), &"prognose", prognose_seed)
	assert_int(mit.warteschlange_groesse()).is_equal(ohne.warteschlange_groesse() + 1)
	var messpunkte_mit: Array[String] = []
	var messpunkte_ohne: Array[String] = []
	for i: int in range(1, HORIZONT_S / MESS_SCHRITT_S + 1):
		mit.bis(sp + i * MESS_SCHRITT_S)
		ohne.bis(sp + i * MESS_SCHRITT_S)
		messpunkte_mit.append(_summe(_system(mit, &"fracht")))
		messpunkte_ohne.append(_summe(_system(ohne, &"fracht")))
	assert_int(mit.spielzeit_s()).is_equal(sp + HORIZONT_S)
	assert_int(mit.fehler_wert()).is_equal(0)
	assert_int(ohne.fehler_wert()).is_equal(0)
	var haus_mit: Ereignisse = _system(mit, &"ereignisse") as Ereignisse
	var haus_ohne: Ereignisse = _system(ohne, &"ereignisse") as Ereignisse
	var neu: int = 0
	var alt_im_horizont: int = 0
	for e: EreignisEintrag in haus_mit.zustand().eintraege():
		if not haupt_vorher.has(e.kennung):
			# (a) Im Fork entstanden, auch (W, k) mit Prognose-Seed: Beginn erst jenseits des Horizonts.
			neu += 1
			assert_int(e.beginn).is_greater_equal(sp + VORLAUF_S)
		elif e.beginn <= sp + HORIZONT_S:
			# (b) Im Horizont stand das Ereignis schon zu Beginn von Sp im Hauptzustand, mit gleichem Tupel.
			alt_im_horizont += 1
			assert_array(_tupel(e).slice(0, 6)).is_equal((haupt_vorher[e.kennung] as Array).slice(0, 6))
		if e.beginn <= sp + HORIZONT_S:
			assert_bool(haupt_vorher.has(e.kennung)).is_true()
	assert_int(neu).is_greater(0)
	assert_int(alt_im_horizont).is_greater(0)
	assert_int(haus_ohne.zustand().eintraege().size()).is_less(haus_mit.zustand().eintraege().size())
	# (c) Alle Messpunkte gleich denen des Forks ohne `ereignis_planen`.
	assert_array(messpunkte_mit).is_equal(messpunkte_ohne)
