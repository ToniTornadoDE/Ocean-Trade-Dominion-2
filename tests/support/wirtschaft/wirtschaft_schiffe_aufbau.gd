## Aufbau von Wirtschaft mit dem echten [SchiffeSystem] (Story 027, AC-44 und AC-45; Befund B1):
## ein [WeltLeser] mit den echten Klassenwerten `WA0` (K: Kaufpreis 7 200 000, Betrieb 800 000 je
## Tag;
## H: 24 000 000 und 2 600 000), ein [LesesichtRegister] über beide Systeme und, auf Wunsch, ein
## [EreignisLauf] mit den Stichtagen (und den Systemen aus `zusatz`). Wirtschaft bekommt KEINE Flotten-Quelle: sie liest die Flotte
## über das
## Register, wie im Host (`HostSysteme` übergibt `null`). Keine Uhr, kein Zufall.
class_name WirtschaftSchiffeAufbau
extends RefCounted

## Weltsekunde "+0" der GDD-Szenarien.
const T_W: int = WirtschaftSzenario.T_W
const KLASSE_K: int = 1
const KLASSE_H: int = 2
const HAFEN: int = 1

var spielzeit: Spielzeit
var fehler: Fehlerzaehler = Fehlerzaehler.new()
var schiffe: SchiffeSystem
var wirtschaft: Wirtschaft
var register: LesesichtRegister
var lauf: EreignisLauf = null
var _naechste_nummer: Dictionary[int, int] = {}


## Abschnitt `welt` mit K und H und den echten Preisen und Betriebskosten von `WA0`.
static func welt_leser() -> WeltLeser:
	var abschnitt: Dictionary = SchiffeFixture.welt()
	abschnitt.erase("abdruck")
	var klassen: Array = abschnitt["schiffsklassen"] as Array
	for roh: Variant in klassen:
		var eintrag: Dictionary = roh as Dictionary
		var klasse: StringName = RegeldatenWa0.KLASSE_K if eintrag["id"] == "1" else RegeldatenWa0.KLASSE_H
		eintrag["kaufpreis"] = str(RegeldatenWa0.kaufpreis(klasse))
		eintrag["betriebskosten_tag"] = str(RegeldatenWa0.betriebskosten_tag(klasse))
	return WeltLeser.aus_abschnitt(AbdruckHelfer.mit_abdruck(abschnitt))


## Baut Wirtschaft für Besitzer 1 und 2 und das echte Schiffe zur Sekunde [param start_s].
## [param flotten] bildet Besitzer auf Array[Vector2i] (x = Klasse, y = Zahl) ab; die Schiffe liegen
## in Hafen 1.
## Mit [param mit_lauf] steht der Ereignislauf mit den Stichtagen bereit.
static func bauen(flotten: Dictionary, start_s: int = T_W, mit_lauf: bool = true,
		zusatz: Array[Fachsystem] = []) -> WirtschaftSchiffeAufbau:
	var a: WirtschaftSchiffeAufbau = WirtschaftSchiffeAufbau.new()
	var welt: WeltLeser = welt_leser()
	a.spielzeit = Spielzeit.new(start_s)
	a.schiffe = SchiffeSystem.new(KernEinstellungen.new(), SchiffeFixture.regeldaten(), welt)
	var besitzer: Array[int] = [1, 2]
	a.wirtschaft = Wirtschaft.new(KernEinstellungen.new(), RegeldatenWa0.regeldaten(), welt, null, besitzer)
	a.wirtschaft.fehler_port_setzen(FehlerPort.new(a.fehler))
	a.schiffe.fehler_port_setzen(FehlerPort.new(a.fehler))
	var systeme: Array[Fachsystem] = [a.schiffe, a.wirtschaft]
	a.register = LesesichtRegister.new(a.spielzeit, systeme)
	a.schiffe.startzustand_anlegen(Gruendung.new(), a.register)
	a.wirtschaft.startzustand_anlegen(Gruendung.new(), a.register)
	for b: int in flotten.keys():
		for paar: Vector2i in (flotten[b] as Array):
			for i: int in paar.y:
				a.schiff_anlegen(b, paar.x)
	if mit_lauf:
		a._lauf_bauen(zusatz)
	return a


## Legt ein Schiff der [param klasse] für [param besitzer] an (Teilwirkung von Schiffe).
func schiff_anlegen(besitzer: int, klasse: int) -> void:
	var n: int = _naechste_nummer.get(besitzer, 0) + 1
	_naechste_nummer[besitzer] = n
	schiffe.api().schiff_anlegen(besitzer * Kennungen.LAUFNUMMERN + n, besitzer, HAFEN, klasse)


func _lauf_bauen(zusatz: Array[Fachsystem]) -> void:
	var befund: LadeBefund = EreignisseAufbau.regeln_befund()
	var phase: int = befund.regeln.ereignisphasen()[Wirtschaft.EREIGNIS_STICHTAG]
	var systeme: Array[Fachsystem] = [wirtschaft]
	systeme.append_array(zusatz)
	lauf = EreignisLauf.new(EreignisWarteschlange.new(), spielzeit, fehler, systeme, 100)
	lauf.phasen_setzen({Wirtschaft.EREIGNIS_STICHTAG: phase})
	lauf.folgeplan_setzen([Wirtschaft.SCHLUESSEL])
	for e: Ereignis in wirtschaft.geplante_ereignisse():
		lauf.ereignis_planen(e, phase)


## Prüfsumme P über die Abschnitte von Wirtschaft und Schiffe.
func pruefsumme() -> String:
	var abschnitte: Array[AbschnittSchreiber] = []
	for system: Fachsystem in [schiffe, wirtschaft]:
		var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
		schreiber.schluessel = system.schluessel()
		schreiber.version = system.version()
		system.abschnitt_schreiben(schreiber)
		abschnitte.append(schreiber)
	return Pruefsumme.ueber_abschnitte(abschnitte).als_text()
