## Simulationskern Story 060: Der Fork verdrahtet seine Kopien neu (ADR-0005 §3). Die Kopie von Ereignisse
## bekommt die [FrachtApi] der Fracht-Kopie desselben Forks (AC-1), ein Ereignis im Fork ändert nur diese Kopie
## (AC-2), und eine fehlende Verdrahtung ist ein benannter Fehler im Fork (AC-3).
extends GdUnitTestSuite

const T0: int = 1000
const WELT_SEED: int = 20261215
const FAKTOR_PM: int = 1500
const DAUER_S: int = 3600


class Aufbau extends RefCounted:
	var verlauf: KernFork.Verlauf
	var fracht: Fracht
	var haus: Ereignisse


func _bauen(angebot_mit_fracht: bool) -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
	a.haus = Ereignisse.new(KernEinstellungen.new(), EreignisRegeln.new())
	var angebot: Dictionary = {ApiRegister.angebot_schluessel(&"engpass", &"EngpassApi"): EngpassDouble.new()}
	angebot[ApiRegister.angebot_schluessel(&"wirtschaft", &"WirtschaftApi")] = WaDouble.new()
	if angebot_mit_fracht:
		angebot[ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi")] = a.fracht.api()
	a.haus.apis_verdrahten(ApiRegister.new(&"ereignisse", angebot))
	var v: KernFork.Verlauf = KernFork.Verlauf.new()
	v.systeme = [a.fracht, a.haus] as Array[Fachsystem]
	v.schlange = EreignisWarteschlange.new()
	v.spielzeit = Spielzeit.new(T0)
	v.fehler = Fehlerzaehler.new()
	v.besitz = Besitz.new()
	v.log = KommandoLog.new()
	v.zufall = ZufallZustand.new()
	v.welt_seed = WELT_SEED
	v.lauf = EreignisLauf.new(v.schlange, v.spielzeit, v.fehler, v.systeme, 100)
	v.angebot = angebot
	a.verlauf = v
	return a


func _system(fork: KernFork, schluessel: StringName) -> Fachsystem:
	for system: Fachsystem in fork.systeme():
		if system.schluessel() == schluessel:
			return system
	return null


# Die verdrahtete FrachtApi von Ereignisse (privates Feld; die Kopie ist ein einfaches Ereignisse).
func _fracht_api(haus: Ereignisse) -> FrachtApi:
	return haus.get(&"_fracht") as FrachtApi


func _summe(system: Fachsystem) -> String:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	s.schluessel = system.schluessel()
	s.version = system.version()
	system.abschnitt_schreiben(s)
	var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte([s] as Array[AbschnittSchreiber])
	assert_bool(e.ok).is_true()
	return e.als_text()


# AC-1: Die Ereignisse-Kopie zeigt auf die Fracht-Kopie desselben Forks, nicht auf das Original.
func test_ac1_fork_ereignisse_traegt_fracht_api_der_fork_kopie() -> void:
	var a: Aufbau = _bauen(true)
	var fork: KernFork = KernFork.erzeugen(&"prognose", KernFork.KEIN_ERSATZ, a.verlauf)
	var haus_kopie: Ereignisse = _system(fork, &"ereignisse") as Ereignisse
	var fracht_kopie: Fracht = _system(fork, &"fracht") as Fracht
	assert_object(_fracht_api(haus_kopie)).is_not_null()
	assert_bool(_fracht_api(haus_kopie) == fracht_kopie.api()).is_true()
	assert_bool(_fracht_api(haus_kopie) == a.fracht.api()).is_false()
	assert_bool(_fracht_api(a.haus) == a.fracht.api()).is_true()
	assert_int(fork.fehler_wert()).is_equal(0)


# AC-2: nachfrage_faktor im Fork ändert nur die Fracht-Kopie; die Prüfsumme des Hauptverlaufs bleibt gleich.
func test_ac2_nachfrage_faktor_im_fork_aendert_nur_die_kopie() -> void:
	var a: Aufbau = _bauen(true)
	a.fracht.startzustand_anlegen(Gruendung.new(), LesesichtRegister.new())
	var haupt_vorher: String = _summe(a.fracht)
	var fork: KernFork = KernFork.erzeugen(&"prognose", KernFork.KEIN_ERSATZ, a.verlauf)
	var haus_kopie: Ereignisse = _system(fork, &"ereignisse") as Ereignisse
	var fracht_kopie: Fracht = _system(fork, &"fracht") as Fracht
	var kopie_vorher: String = _summe(fracht_kopie)
	var hafen: int = FnWelt12.haefen()[0]
	assert_bool(_fracht_api(haus_kopie).nachfrage_faktor(hafen, FAKTOR_PM, DAUER_S)).is_true()
	assert_str(_summe(fracht_kopie)).is_not_equal(kopie_vorher)
	assert_str(_summe(a.fracht)).is_equal(haupt_vorher)


# AC-3: Fehlt die Fracht im Angebot, meldet der Fork einen benannten Fehler in sein E; der Hauptverlauf bleibt rein.
func test_ac3_fehlende_verdrahtung_ist_benannter_fehler_im_fork() -> void:
	var a: Aufbau = _bauen(false)
	var fork: KernFork = KernFork.erzeugen(&"prognose", KernFork.KEIN_ERSATZ, a.verlauf)
	assert_int(fork.fehler_wert()).is_greater(0)
	assert_str(String(fork.fehler_port().erste_art())).is_equal("fork_verdrahtung_fehlt")
	assert_int(a.verlauf.fehler.wert).is_equal(0)
