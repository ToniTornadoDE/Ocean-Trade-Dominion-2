## Lauf des Standardszenarios `SR` (Schiffe Story 031, GDD Acceptance Criteria Szenario `SR`) ohne Kern.
## Echt sind [Liniennetz] und [SchiffeSystem] samt [EreignisWarteschlange] mit den Phasen aus den ausgelieferten
## Regeldaten der Ereignisarten; [FrachtDouble] (`FN-Double`, Modus `SR`) und [EngpassDouble] (`EG-Double`, 1 Kai je
## Hafen) stehen für die Nachbarn. Kommandos laufen als Ereignis der Phase 255 mit Quelle 0 und gehen ins
## [KommandoLog]; angenommen wird nach `kommando_pruefen`, gewirkt wird über `kommando_anwenden`.
## "Live" ist [method bis] in Schritten zu 1 s, "Nachholen" ein einziger Aufruf; beide teilen sich die Schleife.
## Keine Uhr, kein Zufall: der Lauf liest nur die Zeit des Registers.
class_name SrLauf
extends RefCounted

const T: int = 1794090000
const TAG: int = 86400
## Letzte Sekunde nach Tag 6.
const ENDE_S: int = T + 7 * TAG - 1
## Letzte Sekunde von Tag 3, der Speicherpunkt von AC-44.
const TAG3_ENDE_S: int = T + 4 * TAG - 1
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const BESITZER_SPIELER: int = 1
const BESITZER_KI: int = 2
const ART_SCHIFFSZAHL: StringName = &"schiffszahl_setzen"
const ART_TAKT: StringName = &"takt_setzen"
const ART_AUFLOESEN: StringName = &"linie_aufloesen"
## Linien: L und M gehören Besitzer 1, N Besitzer 2; der Zähler je Besitzer teilt sich mit den Schiffen.
const L: int = (BESITZER_SPIELER << 23) + 1
const M: int = (BESITZER_SPIELER << 23) + 2
const N: int = (BESITZER_KI << 23) + 1

## Phasen der Ereignisarten, einmal aus den Regeldaten geladen.
static var _phasen: Dictionary = {}


## Lesesicht-Register mit der Liniennetz-Sicht, die je Anfrage aus dem lebenden Zustand entsteht.
class Register extends LesesichtRegister:
	var netz: Liniennetz = null
	var schiffe: SchiffeSystem = null
	var regeldaten: LiniennetzRegeldaten = null
	var zeit: int = SrLauf.T

	func sicht(schluessel: StringName) -> Lesesicht:
		if schluessel != &"liniennetz":
			return null
		var zugeteilt: Dictionary[int, int] = {}
		for q: int in netz.zustand().quellen():
			zugeteilt[q] = SchiffszahlPruefung.zugeteilt(schiffe.zustand(), q)
		return LiniennetzLesesicht.aufbauen(netz.zustand(), regeldaten, schiffe.umlauf_quelle(), zugeteilt, zeit)

	func laufzeit_s() -> int:
		return zeit


var netz: Liniennetz
var schiffe: SchiffeSystem
var fracht: FrachtDouble
var engpass: EngpassDouble
var register: Register = Register.new()
var e_schiffe: Fehlerzaehler = Fehlerzaehler.new()
var e_netz: Fehlerzaehler = Fehlerzaehler.new()
var e_schlange: Fehlerzaehler = Fehlerzaehler.new()
var schlange: EreignisWarteschlange = EreignisWarteschlange.new()
var kommando_log: KommandoLog = KommandoLog.new()
## Eine Zeile je gelaufenes Ereignis oder Kommando, in Laufreihenfolge.
var protokoll: Array[String] = []
## Abgelehnte Kommandos (Prüfung scheitert); sie kommen nicht ins Log.
var abgelehnt: Array[String] = []
## Zeit (Sekunde), bis zu der der Lauf gerechnet hat.
var zeit: int = T - 1
## Kehrt die Einfügefolge neuer Ereignisse um (größere `quelle` zuerst).
var umgekehrt: bool = false
var _bekannt: Dictionary = {}
var _kommandos: Dictionary[int, Kommando] = {}
var _naechste_nummer: int = 0
var _ln: LiniennetzRegeldaten


## Baut `SR` bis einschließlich der Schiffe und Linien; die Kommandos plant [method kommandos_planen].
static func bauen(umgekehrt_: bool = false) -> SrLauf:
	var a: SrLauf = SrLauf.new()
	a.umgekehrt = umgekehrt_
	a._ln = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250).regeldaten
	a.netz = Liniennetz.new(KernEinstellungen.new(), a._ln, SchiffeFixture.welt_leser())
	a.schiffe = SchiffeSystem.new(KernEinstellungen.new(), SchiffeFixture.regeldaten(), SchiffeFixture.welt_leser())
	a.fracht = FrachtDouble.new()
	a.fracht.sr_modus_setzen(true)
	a.engpass = EngpassDouble.new()
	a._verdrahten()
	a._startzustand()
	a._nachplanen()
	return a


## Liest den Zustand aus [param stand] ([method speichern]) in frische Systeme; die Nachbar-Doubles
## [param fracht_] und [param engpass_] bleiben dieselben (sie gehören anderen Epics und halten ihren Stand selbst).
static func laden(stand: Dictionary, fracht_: FrachtDouble, engpass_: EngpassDouble, umgekehrt_: bool = false) -> SrLauf:
	var a: SrLauf = SrLauf.new()
	a.umgekehrt = umgekehrt_
	a._ln = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250).regeldaten
	a.netz = Liniennetz.new(KernEinstellungen.new(), a._ln, SchiffeFixture.welt_leser())
	a.schiffe = SchiffeSystem.new(KernEinstellungen.new(), SchiffeFixture.regeldaten(), SchiffeFixture.welt_leser())
	a.fracht = fracht_
	a.engpass = engpass_
	a._verdrahten()
	# Die Aufrufe stehen ausserhalb von `assert`: das Export-Release wertet `assert` nicht aus.
	var schiffe_gelesen: bool = a.schiffe.abschnitt_lesen(AbschnittLeser.new(stand["schiffe"] as Array), a.schiffe.version())
	var netz_gelesen: bool = a.netz.abschnitt_lesen(AbschnittLeser.new(stand["liniennetz"] as Array), a.netz.version())
	assert(schiffe_gelesen and netz_gelesen)
	a.zeit = stand["zeit"] as int
	a.register.zeit = a.zeit
	a.schiffe.nach_laden_ableiten(a.register)
	a.engpass.schiffe_setzen(a.schiffe.api())
	a._nachplanen()
	return a


## Fork: tiefe Kopie von Systemen und Warteschlange mit eigenen Doubles; der Hauptlauf bleibt unberührt.
func fork() -> SrLauf:
	var a: SrLauf = SrLauf.new()
	a._ln = _ln
	a.netz = netz.kopieren() as Liniennetz
	a.schiffe = schiffe.kopieren() as SchiffeSystem
	a.fracht = FrachtDouble.new()
	a.fracht.sr_modus_setzen(true)
	a.engpass = EngpassDouble.new()
	a._verdrahten()
	a.schiffe.nach_laden_ableiten(a.register)
	a.engpass.schiffe_setzen(a.schiffe.api())
	a.zeit = zeit
	a.register.zeit = zeit
	a.schlange = schlange.duplizieren()
	a._bekannt = _bekannt.duplicate()
	for k: int in _kommandos:
		a._kommandos[k] = KommandoLog.kopiere_kommando(_kommandos[k])
	a._naechste_nummer = _naechste_nummer
	return a


## Phasen der Ereignisarten aus den Regeldaten, einmal geladen.
static func phasen() -> Dictionary:
	if _phasen.is_empty():
		var befund: LadeBefund = EreignisseAufbau.regeln_befund()
		assert(befund.ist_gueltig())
		_phasen = befund.regeln.ereignisphasen()
	return _phasen


## Die Kommandofolge von `SR` als [Zeit, Besitzer, Art, Nutzdaten]; nur Einträge ab [param ab_s] (Sekunde).
static func kommandofolge(ab_s: int = 0) -> Array[Kommando]:
	var roh: Array[Array] = [
		[T, BESITZER_SPIELER, ART_SCHIFFSZAHL, {"linie": L, "soll": 4}],
		[T, BESITZER_KI, ART_SCHIFFSZAHL, {"linie": N, "soll": 2}],
		[T + TAG, BESITZER_SPIELER, ART_SCHIFFSZAHL, {"linie": L, "soll": 2}],
		[T + 2 * TAG, BESITZER_SPIELER, ART_TAKT, {"linie": L, "stufe": 1}],
		[T + 3 * TAG, BESITZER_SPIELER, ART_SCHIFFSZAHL, {"linie": L, "soll": 5}],
		[T + 4 * TAG, BESITZER_SPIELER, ART_AUFLOESEN, {"linie": L}],
	]
	var liste: Array[Kommando] = []
	for r: Array in roh:
		if (r[0] as int) < ab_s:
			continue
		var k: Kommando = Kommando.new()
		k.zeitstempel = r[0] as int
		k.besitzer = r[1] as int
		k.art = r[2] as StringName
		k.nutzdaten = (r[3] as Dictionary).duplicate()
		liste.append(k)
	return liste


## Reiht die Kommandos ab [param ab_s] als Ereignisse der Phase 255 mit Quelle 0 ein.
func kommandos_planen(ab_s: int = 0) -> void:
	for k: Kommando in kommandofolge(ab_s):
		var e: Ereignis = Ereignis.new()
		e.zeit = k.zeitstempel
		e.art = k.art
		e.quelle = 0
		e.nummer = _naechste_nummer
		_kommandos[_naechste_nummer] = k
		_naechste_nummer += 1
		var geplant: bool = schlange.planen(e, EreignisSchluessel.PHASE_KOMMANDO, e_schlange)
		assert(geplant)


## Reiht ein einzelnes Kommando in der Sekunde [param zeit_s] ein (für den Fork).
func kommando_einreihen(k: Kommando, zeit_s: int) -> void:
	k.zeitstempel = zeit_s
	var e: Ereignis = Ereignis.new()
	e.zeit = zeit_s
	e.art = k.art
	e.quelle = 0
	e.nummer = _naechste_nummer
	_kommandos[_naechste_nummer] = k
	_naechste_nummer += 1
	var geplant: bool = schlange.planen(e, EreignisSchluessel.PHASE_KOMMANDO, e_schlange)
	assert(geplant)


## Rechnet alle Ereignisse und Kommandos mit `zeit <= ende_s`. Live ruft den Lauf je Sekunde, Nachholen einmal.
func bis(ende_s: int) -> void:
	while not schlange.ist_leer() and schlange.vorschau().zeit <= ende_s:
		var e: Ereignis = schlange.entnehmen()
		register.zeit = e.zeit
		if e.quelle == 0 and _kommandos.has(e.nummer) and e.art == _kommandos[e.nummer].art:
			_kommando_ausfuehren(_kommandos[e.nummer])
		else:
			protokoll.append("%d|%s|%d|%d" % [e.zeit, e.art, e.quelle, e.nummer])
			schiffe.ereignis_behandeln(e)
		schlange.laufendes_beenden()
		_nachplanen()
	zeit = maxi(zeit, ende_s)
	register.zeit = zeit


## Die Zustandsprüfsumme P über `schiffe` und `liniennetz` als Text (Wortfolge).
func pruefsumme() -> String:
	var liste: Array[AbschnittSchreiber] = [_schreiber(schiffe), _schreiber(netz)]
	var p: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(liste)
	assert(p.ok)
	return p.als_text()


## Der Fehlerzähler E aus Schiffe, Liniennetz und Warteschlange.
func fehler() -> int:
	return e_schiffe.wert + e_netz.wert + e_schlange.wert


## Die Werte des Abschnitts von [param system].
func abschnittswerte(system: Fachsystem) -> Array:
	return _schreiber(system).werte()


## Stand zum Laden: beide Abschnitte und die erreichte Zeit.
func speichern() -> Dictionary:
	return {"schiffe": abschnittswerte(schiffe), "liniennetz": abschnittswerte(netz), "zeit": zeit}


func _schreiber(system: Fachsystem) -> AbschnittSchreiber:
	var w: AbschnittSchreiber = AbschnittSchreiber.new()
	w.schluessel = system.schluessel()
	w.version = system.version()
	system.abschnitt_schreiben(w)
	return w


func _verdrahten() -> void:
	schiffe.fehler_port_setzen(FehlerPort.new(e_schiffe))
	netz.fehler_port_setzen(FehlerPort.new(e_netz))
	register.netz = netz
	register.schiffe = schiffe
	register.regeldaten = _ln
	var fuer_schiffe: Dictionary = {
		ApiRegister.angebot_schluessel(&"liniennetz", &"LiniennetzApi"): netz.api(),
		ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi"): fracht,
		ApiRegister.angebot_schluessel(&"engpass", &"EngpassApi"): engpass,
	}
	schiffe.apis_verdrahten(ApiRegister.new(&"schiffe", fuer_schiffe))
	var fuer_netz: Dictionary = {
		ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi"): fracht,
		ApiRegister.angebot_schluessel(&"schiffe", &"SchiffeApi"): schiffe.api(),
	}
	netz.apis_verdrahten(ApiRegister.new(&"liniennetz", fuer_netz))


# Linien L = [1, 2, 3], M = [4, 5] (Besitzer 1), N = [5, 6] (Besitzer 2), Stufe 3; Schiffe nach GDD `SR`.
func _startzustand() -> void:
	var l_haefen: Array[int] = [1, 2, 3]
	var m_haefen: Array[int] = [4, 5]
	var n_haefen: Array[int] = [5, 6]
	netz.zustand().setzen(Linie.new(L, BESITZER_SPIELER, l_haefen, 3))
	netz.zustand().setzen(Linie.new(M, BESITZER_SPIELER, m_haefen, 3))
	netz.zustand().setzen(Linie.new(N, BESITZER_KI, n_haefen, 3))
	fracht.linie_setzen(L, l_haefen)
	fracht.linie_setzen(M, m_haefen)
	fracht.linie_setzen(N, n_haefen)
	schiffe.startzustand_anlegen(Gruendung.new(), register)
	engpass.schiffe_setzen(schiffe.api())
	var anlegen: Array[Array] = [
		[(BESITZER_SPIELER << 23) + 3, BESITZER_SPIELER, 1, SchiffeFixture.KLASSE_K],
		[(BESITZER_SPIELER << 23) + 4, BESITZER_SPIELER, 4, SchiffeFixture.KLASSE_K],
		[(BESITZER_SPIELER << 23) + 5, BESITZER_SPIELER, 6, SchiffeFixture.KLASSE_K],
		[(BESITZER_SPIELER << 23) + 6, BESITZER_SPIELER, 2, SchiffeFixture.KLASSE_H],
		[(BESITZER_SPIELER << 23) + 7, BESITZER_SPIELER, 5, SchiffeFixture.KLASSE_H],
		[(BESITZER_KI << 23) + 2, BESITZER_KI, 5, SchiffeFixture.KLASSE_H],
		[(BESITZER_KI << 23) + 3, BESITZER_KI, 5, SchiffeFixture.KLASSE_H],
	]
	for s: Array in anlegen:
		schiffe.api().schiff_anlegen(s[0] as int, s[1] as int, s[2] as int, s[3] as int)


func _kommando_ausfuehren(k: Kommando) -> void:
	var system: Fachsystem = schiffe if k.art == ART_SCHIFFSZAHL else netz
	var r: PruefErgebnis = system.kommando_pruefen(k)
	if not r.angenommen:
		abgelehnt.append("%d|%s|%s" % [k.zeitstempel, k.art, r.grund])
		return
	kommando_log.anhaengen(KommandoLog.kopiere_kommando(k))
	protokoll.append("%d|kommando|%s|%d" % [k.zeitstempel, k.art, k.nutzdaten.get("linie", 0) as int])
	system.kommando_anwenden(k)


# Reiht jedes geplante Ereignis ein, das die Schlange noch nicht kennt. `planungsnummer` bleibt über mehrere Reisen
# gleich, deshalb gehört die Zeit in den Schlüssel.
func _nachplanen() -> void:
	var neu: Array[Ereignis] = []
	for e: Ereignis in schiffe.geplante_ereignisse():
		var schluessel: String = "%s|%d|%d|%d" % [e.art, e.quelle, e.nummer, e.zeit]
		if _bekannt.has(schluessel):
			continue
		_bekannt[schluessel] = true
		neu.append(e)
	neu.sort_custom(func(x: Ereignis, y: Ereignis) -> bool:
		return x.quelle > y.quelle if umgekehrt else x.quelle < y.quelle)
	for e: Ereignis in neu:
		var geplant: bool = schlange.planen(e, phasen()[e.art] as int, e_schlange)
		assert(geplant)
