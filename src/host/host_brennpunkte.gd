## Verdrahtung der Brennpunkte-Adapter (einstieg/006, Befund B10; ADR-0005 §3 und §8, ADR-0003 §2).
## Brennpunkte ist kein Fachsystem: Der Host baut die beiden Adapter [BrennpunkteQuellenRegister] und
## [BrennpunktKatalogSichtenRegister] über dem [LesesichtRegister] des Verlaufs, dem sie gehören (Hauptverlauf nach
## dem Start, ein [KernFork] über seinem eigenen Register). Die Stelle hält keinen Zustand; die Adapter lesen bei
## jedem Aufruf neu, speichern nichts und schreiben nichts.
class_name HostBrennpunkte
extends RefCounted


## Das Paar der Adapter eines Verlaufs.
class Adapter extends RefCounted:
	var quellen: BrennpunkteQuellenRegister = null
	var sichten: BrennpunktKatalogSichtenRegister = null


## Register für einen Aufruf der Darstellung (ADR-0005 §3, ADR-0007 §1): nimmt eine Lesesicht aus dem Snapshot des Bildes;
## trägt er sie nicht, baut das Register des Verlaufs sie einmal und der Rest des Aufrufs teilt sie. Die Adapter fragen
## dieselbe Sicht je Hafen und Ziel ab; ohne das Teilen entstand sie je Bild über fünfzigmal. Außerhalb von
## [method beginnen] und [method beenden] liest es wie [LesesichtRegisterLesend] jedes Mal neu und hält nichts.
class AufrufRegister extends LesesichtRegisterLesend:
	var _snapshot: Snapshot = null
	var _gelesen: Dictionary[StringName, Lesesicht] = {}
	var _offen: bool = false

	## Beginnt einen Aufruf zu [param snapshot]; `null` heißt: alle Sichten aus dem Register.
	func beginnen(snapshot: Snapshot) -> void:
		_snapshot = snapshot
		_gelesen.clear()
		_offen = true

	## Beendet den Aufruf und gibt Snapshot und Sichten frei.
	func beenden() -> void:
		_snapshot = null
		_gelesen.clear()
		_offen = false

	func sicht(schluessel: StringName) -> Lesesicht:
		if not _offen:
			return super.sicht(schluessel)
		if not _gelesen.has(schluessel):
			var s: Lesesicht = _snapshot.sicht(schluessel) if _snapshot != null else null
			_gelesen[schluessel] = s if s != null else super.sicht(schluessel)
		return _gelesen[schluessel]


## Baut die Adapter über [param register] mit den Weltdaten und den Taktstufen aus [param befund]. `null`, wenn
## das Register oder ein nötiges Regeldaten-Objekt (Welt, Liniennetz) fehlt.
static func bauen(register: LesesichtRegister, befund: LadeBefund) -> Adapter:
	if register == null or befund == null or befund.regeln == null or befund.regeln.welt == null \
			or befund.liniennetz_regeldaten == null:
		return null
	var a: Adapter = Adapter.new()
	a.quellen = BrennpunkteQuellenRegister.new(register, befund.regeln.welt)
	a.sichten = BrennpunktKatalogSichtenRegister.new(register, befund.liniennetz_regeldaten.takt_stufen_s())
	return a


## Hängt die Adapter des Hauptverlaufs an [param e]: über der schreibgeschützten Sicht auf das Register von
## `e.kern` ([method Kern.lesesicht_register]). `true`, wenn sie gebaut sind; `false` ohne Ergebnis, Kern oder
## nötige Regeldaten (der Aufrufer meldet das als Startfehler). Der Host ruft das nach geglücktem `Kern.starten`.
## Die Adapter gehören zu genau diesem Kern: Entsteht ein neues Kern-Objekt, ruft der Host das erneut.
static func am_ergebnis_verdrahten(e: Host.Ergebnis) -> bool:
	if e == null or e.kern == null:
		return false
	var a: Adapter = bauen(e.kern.lesesicht_register(), e.befund)
	if a == null:
		return false
	e.brennpunkte_quellen = a.quellen
	e.brennpunkt_sichten = a.sichten
	return true


## Adapter über dem eigenen Register von [param fork] (nur lesend, [LesesichtRegisterLesend]). `null` ohne Fork oder
## Regeldaten. Produktaufrufer ist die Fabrik, die [HostStart] der [Prognose] reicht: Jeder Lauf-Fork der Prognose
## erhält seine Adapter über diese Methode (Prognose Story 001, AC-4).
static func fuer_fork(fork: KernFork, befund: LadeBefund) -> Adapter:
	if fork == null:
		return null
	return bauen(LesesichtRegisterLesend.new(fork.register), befund)
