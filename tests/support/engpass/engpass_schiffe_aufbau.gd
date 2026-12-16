## Gemeinsamer Aufbau der Engpass-Integrationstests mit echtem [Engpass], echtem [Fracht] und echtem
## [SchiffeSystem], verdrahtet über das [ApiRegister] (Engpass Stories 026 und 028). Linie [constant L] über die
## Häfen 1, 2, 3 von Besitzer 1, ein Kai an Hafen 2 (Engpass `kais_max` 4, `start_kais` aus [WeltMini]). Der Kern
## ist nicht beteiligt; der Test setzt die Laufzeit über [member Register.zeit].
## Mit [param protokoll] zeichnen Hüllen jeden Aufruf über [EngpassApi] und [SchiffeApi] auf, und das Register
## jede angefragte Lesesicht (ADR-0005 §8, zweiter Test).
class_name EngpassSchiffeAufbau
extends RefCounted

const LiniennetzFake: GDScript = preload("res://tests/fixtures/schiffe/liniennetz_api_fake.gd")
const T: int = 1794200000
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const L: int = 1
const BESITZER: int = 1
const HAFEN: int = 2

var register: Register = Register.new()
var fracht: Fracht
var engpass: Engpass
var schiffe: SchiffeSystem
var stub: ZwStub = ZwStub.new()
var fehler_e: Fehlerzaehler = Fehlerzaehler.new()
var fehler_s: Fehlerzaehler = Fehlerzaehler.new()
var port_e: FehlerPort
var port_s: FehlerPort
## Register des Aufrufers `engpass`; sein [method ApiRegister.fehler] zeigt eine Anfrage außerhalb der Matrix.
var register_engpass: ApiRegister
## Register des Aufrufers `schiffe`.
var register_schiffe: ApiRegister
## Aufrufprotokoll (nur mit `protokoll`): je Aufruf `aufrufer`, `angerufener`, `rolle`, `methode`, `schiff`.
var aufrufe: Array[Dictionary] = []


class KeineQuelle extends UmlaufQuelle:
	func umlauf_s(_haefen: Array[int], _bezugsklasse: int) -> int:
		return UmlaufQuelle.KEINE


## Register mit der Liniennetz-Sicht, optional der Schiffe-Sicht und veränderlicher Laufzeit.
class Register extends LesesichtRegister:
	var liniennetz: LiniennetzLesesicht = null
	var zeit: int = T
	## Gesetzt: das Register baut die Schiffe-Sicht je Anfrage neu aus dem Zustand.
	var schiffe: SchiffeSystem = null
	var schiffe_regeldaten: SchiffeRegeldaten = null
	var schiffe_welt: WeltLeser = null
	## Jeder angefragte Schlüssel, in der Reihenfolge.
	var angefragt: Array[StringName] = []

	func sicht(schluessel: StringName) -> Lesesicht:
		angefragt.append(schluessel)
		if schluessel == &"schiffe" and schiffe != null:
			return SchiffeLesesicht.aufbauen(schiffe.zustand(), schiffe_welt, schiffe_regeldaten, liniennetz, zeit)
		return liniennetz if schluessel == &"liniennetz" else null

	func laufzeit_s() -> int:
		return zeit


## Hülle um die [EngpassApi]: zeichnet auf und reicht durch.
class EngpassHuelle extends EngpassApi:
	var _innen: EngpassApi
	var _aufrufer: StringName
	var _aufrufe: Array[Dictionary]

	func _init(innen: EngpassApi, aufrufer: StringName, aufrufe_: Array[Dictionary]) -> void:
		_innen = innen
		_aufrufer = aufrufer
		_aufrufe = aufrufe_

	func _merke(methode: StringName, schiff: int = 0) -> void:
		_aufrufe.append({"aufrufer": _aufrufer, "angerufener": &"engpass", "rolle": &"EngpassApi",
				"methode": methode, "schiff": schiff})

	func kai_anfragen(schiff: int, hafen: int) -> EngpassApi.Antwort:
		_merke(&"kai_anfragen", schiff)
		return _innen.kai_anfragen(schiff, hafen)

	func kai_freigeben(schiff: int, hafen: int) -> void:
		_merke(&"kai_freigeben", schiff)
		_innen.kai_freigeben(schiff, hafen)

	func kai_verlassen(schiff: int, hafen: int) -> void:
		_merke(&"kai_verlassen", schiff)
		_innen.kai_verlassen(schiff, hafen)

	func kais_setzen_pruefen(besitzer: int, hafen: int, zahl: int) -> PruefErgebnis:
		_merke(&"kais_setzen_pruefen")
		return _innen.kais_setzen_pruefen(besitzer, hafen, zahl)

	func kais_setzen(besitzer: int, hafen: int, zahl: int) -> void:
		_merke(&"kais_setzen")
		_innen.kais_setzen(besitzer, hafen, zahl)

	func lade_regeln(besitzer: int, hafen: int) -> LadeRegeln:
		_merke(&"lade_regeln")
		return _innen.lade_regeln(besitzer, hafen)

	func wert_ersatz(herkunft: int, ziel: int) -> int:
		_merke(&"wert_ersatz")
		return _innen.wert_ersatz(herkunft, ziel)


## Hülle um die [SchiffeApi] (Aufrufer `engpass`): zeichnet auf und reicht durch.
class SchiffeHuelle extends SchiffeApi:
	var _innen: SchiffeApi
	var _aufrufe: Array[Dictionary]

	func _init(innen: SchiffeApi, aufrufe_: Array[Dictionary]) -> void:
		_innen = innen
		_aufrufe = aufrufe_

	func _merke(methode: StringName, schiff: int = 0) -> void:
		_aufrufe.append({"aufrufer": &"engpass", "angerufener": &"schiffe", "rolle": &"SchiffeApi",
				"methode": methode, "schiff": schiff})

	func kai_zugewiesen(schiff: int) -> void:
		_merke(&"kai_zugewiesen", schiff)
		_innen.kai_zugewiesen(schiff)

	func takt_geaendert(linie: int) -> void:
		_merke(&"takt_geaendert")
		_innen.takt_geaendert(linie)

	func linie_aufgeloest(linie: int) -> void:
		_merke(&"linie_aufgeloest")
		_innen.linie_aufgeloest(linie)

	func schiff_anlegen_pruefen(besitzer: int, hafen: int, klasse: int) -> PruefErgebnis:
		_merke(&"schiff_anlegen_pruefen")
		return _innen.schiff_anlegen_pruefen(besitzer, hafen, klasse)

	func schiff_anlegen(quelle: int, besitzer: int, hafen: int, klasse: int) -> void:
		_merke(&"schiff_anlegen", quelle)
		_innen.schiff_anlegen(quelle, besitzer, hafen, klasse)


## Baut den Aufbau. [param linien] (je `[Kennung, Häfen]`) ersetzt die eine Linie [constant L] durch mehrere
## Linien von Besitzer 1; die Aufrufer teilen Schiffe selbst zu. [param grundsatz] ist der Grundsatz Bei Stau (`voll_laden` ist die Vorgabe und braucht kein
## Kommando); [param protokoll] schaltet die Aufrufhüllen ein; [param schiffe_sicht] gibt Engpass die echte
## Schiffe-Sicht (sonst fehlt sie und `kai_freigeben` prüft nicht, ob das Schiff am Kai liegt).
static func bauen(grundsatz: String = "kurz_laden", protokoll: bool = false,
		schiffe_sicht: bool = false, linien: Array[Array] = []) -> EngpassSchiffeAufbau:
	var a: EngpassSchiffeAufbau = EngpassSchiffeAufbau.new()
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	assert(ln.ok())
	var netz: Liniennetz = Liniennetz.new(KernEinstellungen.new(), ln.regeldaten,
			WeltLeser.aus_abschnitt(WeltMini.daten()))
	var haefen: Array[int] = [1, 2, 3]
	if linien.is_empty():
		netz.zustand().setzen(Linie.new(L, BESITZER, haefen, 1))
	for eintrag: Array in linien:
		netz.zustand().setzen(Linie.new(eintrag[0] as int, BESITZER, eintrag[1] as Array[int], 1))
	a.register.liniennetz = LiniennetzLesesicht.aufbauen(netz.zustand(), ln.regeldaten, KeineQuelle.new(),
			{} as Dictionary[int, int], T)
	a.fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
	a.fracht.zufall_setzen(a.stub.zufall_wert)
	a.fracht.welt_setzen(WeltLeser.aus_abschnitt(NetzWp.welt_abschnitt()))
	a.fracht.startzustand_anlegen(Gruendung.new(), a.register)
	var regeldaten: EngpassRegeldaten = EngpassRegeldaten.pruefen(7200, 600, 60, 1200, 6, 300, 120).regeldaten
	a.engpass = Engpass.new(KernEinstellungen.new(), regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))
	a.engpass.kais_max_setzen(4)
	a.engpass.lesesichten_setzen(a.register)
	a.schiffe = SchiffeSystem.new(KernEinstellungen.new(), SchiffeFixture.regeldaten(), SchiffeFixture.welt_leser())
	if schiffe_sicht:
		a.register.schiffe = a.schiffe
		a.register.schiffe_regeldaten = SchiffeFixture.regeldaten()
		a.register.schiffe_welt = SchiffeFixture.welt_leser()
	a.port_e = FehlerPort.new(a.fehler_e)
	a.port_s = FehlerPort.new(a.fehler_s)
	a.engpass.fehler_port_setzen(a.port_e)
	a.schiffe.fehler_port_setzen(a.port_s)
	var engpass_fuer_fracht: EngpassApi = a.engpass.api()
	var engpass_fuer_schiffe: EngpassApi = a.engpass.api()
	if protokoll:
		engpass_fuer_fracht = EngpassHuelle.new(engpass_fuer_fracht, &"fracht", a.aufrufe)
		engpass_fuer_schiffe = EngpassHuelle.new(engpass_fuer_schiffe, &"schiffe", a.aufrufe)
	a.fracht.engpass_setzen(engpass_fuer_fracht)
	var angebot: Dictionary = {
		ApiRegister.angebot_schluessel(&"liniennetz", &"LiniennetzApi"): LiniennetzFake.new(),
		ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi"): a.fracht.api(),
		ApiRegister.angebot_schluessel(&"engpass", &"EngpassApi"): engpass_fuer_schiffe,
	}
	a.register_schiffe = ApiRegister.new(&"schiffe", angebot)
	a.schiffe.apis_verdrahten(a.register_schiffe)
	a.schiffe.nach_laden_ableiten(a.register)
	var schiffe_api: SchiffeApi = a.schiffe.api()
	if protokoll:
		schiffe_api = SchiffeHuelle.new(schiffe_api, a.aufrufe)
	var fuer_engpass: Dictionary = {
		ApiRegister.angebot_schluessel(&"schiffe", &"SchiffeApi"): schiffe_api,
		ApiRegister.angebot_schluessel(&"wirtschaft", &"WirtschaftApi"): WaDouble.new(),
	}
	a.register_engpass = ApiRegister.new(&"engpass", fuer_engpass)
	a.engpass.apis_verdrahten(a.register_engpass)
	a.fracht.api().linie_bedient(L, true)
	a.fracht.abschluss_nach_aufruf()
	if grundsatz != "voll_laden":
		var k: Kommando = Kommando.new()
		k.art = &"grundsatz_setzen"
		k.besitzer = BESITZER
		k.nutzdaten = {"fach": "bei_stau", "wahl": grundsatz}
		a.engpass.kommando_anwenden(k)
	return a
