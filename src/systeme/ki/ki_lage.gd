## Lagebild eines KI-Zugs (Story ki/005, GDD Regel 8 und 11, Interactions with Other Systems; ADR-0005 §3 und §7).
##
## Reiner Wertträger: [method bauen] liest am Zuganfang über das [LesesichtRegister] des Verlaufs, was die KI lesen
## darf (ADR-0005 §7, Zeile KI-Reederei), und kopiert es in eigene Werte. Die Stufen lesen nur noch dieses Objekt.
## Die KI hält kein Lagebild zwischen zwei Zügen. Gelesen werden nur Besitzer 2 (der eigene Besitzer), die Welt-Ladung
## (Besitzer 0) und `heimatregion` von Besitzer 1. Nie gelesen: Brennpunkte, Prognose, Nachweis, Ereignisse, Log,
## Besuche, Anwesenheit.
## Jeder Lesezugriff geht an den Beobachter (Callable `(sicht, methode, besitzer, argumente) -> void`), den Tests
## an das Leseprotokoll hängen. Offen: Linienlänge (braucht die Weltdaten als Konstruktor-Abhängigkeit) und
## Kreditrahmen, Schuld und Zustand fremder Konten (die Wirtschafts-Lesesicht liefert sie nur für Besitzer 1).
class_name KiLage
extends RefCounted

const SICHT_LINIENNETZ: StringName = &"liniennetz"
const SICHT_SCHIFFE: StringName = &"schiffe"
const SICHT_FRACHT: StringName = &"fracht"
const SICHT_ENGPASS: StringName = &"engpass"
const SICHT_WIRTSCHAFT: StringName = &"wirtschaft"
const SICHT_INVESTITIONEN: StringName = &"investitionen"
const SICHT_IDENTITAET: StringName = &"identitaet"
## Besitzer der Welt-Ladung.
const BESITZER_WELT: int = 0
## Besitzer 1 (Spieler): nur seine Heimatregion wird gelesen.
const BESITZER_SPIELER: int = 1
## Fahrtrichtungen wie `Linie.Richtung` (HIN, ZURUECK), als Ganzzahl.
const RICHTUNG_HIN: int = 0
const RICHTUNG_ZURUECK: int = 1
## Schiff ohne Linie (Zustand unzugeteilt).
const KEINE_LINIE: int = 0
## Ganzzahlwert des Kontozustands „im Dispo“ (`Konto.Zustand.IM_DISPO`); die KI nennt die Klasse eines anderen Systems nicht.
const ZUSTAND_DISPO: int = 1
## „Kein Preis“ (Preis unbekannt): Die Stufen kaufen dann nicht. Gleich dem Wert, den Investitionen für „kein Preis“ meldet.
const KEIN_PREIS: int = -1
## Ganzzahlwert der Lage `im_takt` (`LageUrteil.Lage.IM_TAKT`) und der Engpassgründe (`EngpassBesitzerSicht.Grund`).
const LAGE_IM_TAKT: int = 0
const GRUND_KAI: int = 0
const GRUND_UMSTIEG: int = 1


## Eine eigene Linie.
class LinieLage:
	extends RefCounted
	var quelle: int = 0
	var haefen: Array[int] = []
	var takt_s: int = 0
	var lage: int = 0
	var schiffe_bedarf: int = 0
	## Zugeteilte Schiffe (ausscheidende zählen nicht).
	var schiffe_zugeteilt: int = 0
	## Eigene wartende TEU nach Wegplan, über alle Häfen der Linie.
	var wartend_hin: int = 0
	var wartend_zurueck: int = 0
	## Index der Taktstufe (0 = längster Takt) und Zahl der Stufen; -1 und 0, wenn die Sicht sie nicht kennt.
	var takt_stufe: int = -1
	var stufenzahl: int = 0


## Ein eigenes Schiff.
class SchiffLage:
	extends RefCounted
	var quelle: int = 0
	var klasse: StringName = &""
	var linie: int = 0
	var zustand: int = 0
	var hafen: int = 0
	var ausscheidend: bool = false


## Ein Engpass der eigenen Liste.
class EngpassLage:
	extends RefCounted
	var hafen: int = 0
	var schwere_pm: int = 0
	## Gründe als Ganzzahl (`EngpassBesitzerSicht.Grund`), der schwerere zuerst.
	var gruende: Array[int] = []


## Besitzer, dessen Lage das Bild zeigt.
var besitzer: int = 0
## Weltsekunde des Baus.
var zeit_s: int = 0
## Eigene Linien, aufsteigend nach `quelle`.
var linien: Array[LinieLage] = []
## Eigene Schiffe, aufsteigend nach `quelle`.
var schiffe: Array[SchiffLage] = []
## Welt-Ladung: Hafen -> (Ziel -> TEU).
var welt_ladung: Dictionary[int, Dictionary] = {}
## Grundsätze des eigenen Besitzers.
var grundsatz_am_kai: StringName = &""
var grundsatz_beim_laden: StringName = &""
var grundsatz_bei_stau: StringName = &""
## Weltsekunde der letzten Änderung der Fächer Beim Laden und Bei Stau (`grundsatz_seit`, eigener Zustand der KI).
var seit_beim_laden: int = 0
var seit_bei_stau: int = 0
## Eigene Engpassliste (schwerste zuerst) und Gesamtzahl.
var engpaesse: Array[EngpassLage] = []
var engpass_gesamt: int = 0
## Kais je Hafen der eigenen Engpässe mit Grund Kai; nur S2 und S3 lesen sie, und nur dort.
var kais: Dictionary[int, int] = {}
## Eigenes Konto: hat es eins, `kasse`, im Dispo (kasse < 0).
var hat_konto: bool = false
var kasse: int = 0
var im_dispo: bool = false
## Kreditrahmen und offene Schuld des eigenen Kontos (für S8); 0 ohne Konto.
var kreditrahmen: int = 0
var schuld: int = 0
## Ob die Sicht den Zustand des eigenen Kontos als „im Dispo“ meldet (für S8).
var zustand_dispo: bool = false
## Erschlossene Regionen, Preise (Investitionen).
var regionen: Array[int] = []
var preis_schiff: Dictionary[int, int] = {}
var preis_linie: int = KEIN_PREIS
var preis_kai: int = KEIN_PREIS
var preis_naechste_region: int = 0
## Erschlossene Häfen unter den Häfen des Bildes (Hafen -> true).
var erschlossen: Dictionary[int, bool] = {}
## Heimatregion von Besitzer 1; 0 heißt leer.
var heimatregion_spieler: int = 0


## Eigene Linie [param quelle]; null, wenn es sie nicht gibt.
func linie(quelle: int) -> LinieLage:
	for l: LinieLage in linien:
		if l.quelle == quelle:
			return l
	return null


## `welt_wartend(a, b)`: Welt-Ladung, die an [param a] mit Ziel [param b] wartet; 0, wenn keine.
func welt_wartend(a: int, b: int) -> int:
	return (welt_ladung.get(a, {}) as Dictionary).get(b, 0)


## Baut das Lagebild von [param besitzer_] aus [param register]. [param beobachter] hört jeden Lesezugriff
## (kann ungültig sein). Fehlt eine Sicht, bleibt der Teil leer. [param investitionen] ist die Sicht, die der Aufrufer im
## selben Aufruf schon las; ohne sie liest das Lagebild die Sicht selbst. Es behält sie nicht.
static func bauen(register: LesesichtRegister, besitzer_: int, beobachter: Callable = Callable(),
		investitionen: InvestitionenLesesicht = null) -> KiLage:
	var l: KiLage = KiLage.new()
	l.besitzer = besitzer_
	l.zeit_s = register.laufzeit_s()
	var haefen: Dictionary[int, bool] = {}
	l._linien_lesen(register, beobachter, haefen)
	l._schiffe_lesen(register, beobachter)
	l._fracht_lesen(register, beobachter)
	l._engpass_lesen(register, beobachter, haefen)
	l._wirtschaft_lesen(register, beobachter)
	l._investitionen_lesen(register, beobachter, haefen, investitionen)
	l._identitaet_lesen(register, beobachter)
	return l


static func _melden(beobachter: Callable, sicht: StringName, methode: StringName, besitzer_: int,
		argumente: Array = []) -> void:
	if beobachter.is_valid():
		beobachter.call(sicht, methode, besitzer_, argumente)


func _linien_lesen(register: LesesichtRegister, b: Callable, haefen: Dictionary[int, bool]) -> void:
	var netz: LiniennetzLesesicht = register.sicht(SICHT_LINIENNETZ) as LiniennetzLesesicht
	if netz == null:
		return
	_melden(b, SICHT_LINIENNETZ, &"linien", besitzer)
	for ls: LiniennetzLesesicht.LinienSicht in netz.linien():
		if ls.besitzer != besitzer or ls.status != 0:
			continue
		var n: LinieLage = LinieLage.new()
		n.quelle = ls.quelle
		n.haefen = ls.haefen.duplicate()
		n.takt_s = ls.takt_s
		n.lage = ls.lage
		n.schiffe_bedarf = ls.schiffe_bedarf
		n.takt_stufe = ls.takt_stufe
		n.stufenzahl = ls.stufenzahl
		linien.append(n)
		for h: int in n.haefen:
			haefen[h] = true


func _schiffe_lesen(register: LesesichtRegister, b: Callable) -> void:
	var sicht: SchiffeLesesicht = register.sicht(SICHT_SCHIFFE) as SchiffeLesesicht
	if sicht == null:
		return
	_melden(b, SICHT_SCHIFFE, &"schiffe", besitzer)
	# Linie -> zugeteilte Schiffe, gezählt wie `schiffe_zugeteilt` der Sicht, die je Linie alle Schiffe durchginge.
	var zugeteilt: Dictionary[int, int] = {}
	for s: SchiffeLesesicht.SchiffSicht in sicht.schiffe():
		if not s.ausscheidend:
			zugeteilt[s.linie] = zugeteilt.get(s.linie, 0) + 1
		if s.besitzer != besitzer:
			continue
		var n: SchiffLage = SchiffLage.new()
		n.quelle = s.quelle
		n.klasse = s.klasse
		n.linie = s.linie
		n.zustand = s.zustand
		n.hafen = s.hafen
		n.ausscheidend = s.ausscheidend
		schiffe.append(n)
	for n: LinieLage in linien:
		n.schiffe_zugeteilt = zugeteilt.get(n.quelle, 0)


func _fracht_lesen(register: LesesichtRegister, b: Callable) -> void:
	var sicht: FrachtLesesicht = register.sicht(SICHT_FRACHT) as FrachtLesesicht
	if sicht == null:
		return
	_melden(b, SICHT_FRACHT, &"haefen", BESITZER_WELT)
	for h: int in sicht.haefen():
		_melden(b, SICHT_FRACHT, &"wartend_welt_je_ziel", BESITZER_WELT, [h])
		var je_ziel: Dictionary[int, int] = sicht.wartend_welt_je_ziel(h)
		if not je_ziel.is_empty():
			welt_ladung[h] = je_ziel
	for n: LinieLage in linien:
		for h: int in n.haefen:
			_melden(b, SICHT_FRACHT, &"linie_wartend", besitzer, [n.quelle, RICHTUNG_HIN, h])
			n.wartend_hin += sicht.linie_wartend(n.quelle, RICHTUNG_HIN, h)
			_melden(b, SICHT_FRACHT, &"linie_wartend", besitzer, [n.quelle, RICHTUNG_ZURUECK, h])
			n.wartend_zurueck += sicht.linie_wartend(n.quelle, RICHTUNG_ZURUECK, h)


# Die Kaizahl liest es nur an Häfen mit Kai-Engpass (höchstens drei): Jede `paar_sicht` baut die ganze Fracht-Sicht neu.
func _engpass_lesen(register: LesesichtRegister, b: Callable, haefen: Dictionary[int, bool]) -> void:
	var fassade: EngpassRegisterLesesicht = register.sicht(SICHT_ENGPASS) as EngpassRegisterLesesicht
	if fassade == null:
		return
	_melden(b, SICHT_ENGPASS, &"besitzer_sicht", besitzer, [besitzer])
	var sicht := fassade.besitzer_sicht(besitzer)
	if sicht == null:
		return
	grundsatz_am_kai = sicht.am_kai
	grundsatz_beim_laden = sicht.beim_laden
	grundsatz_bei_stau = sicht.bei_stau
	engpass_gesamt = sicht.gesamtzahl
	for e in sicht.engpaesse:
		var n: EngpassLage = EngpassLage.new()
		n.hafen = e.hafen
		n.schwere_pm = e.schwere_pm
		for g in e.gruende:
			n.gruende.append(int(g))
		engpaesse.append(n)
		haefen[n.hafen] = true
		if not n.gruende.has(GRUND_KAI):
			continue
		_melden(b, SICHT_ENGPASS, &"paar_sicht", besitzer, [besitzer, n.hafen])
		var p := fassade.paar_sicht(besitzer, n.hafen)
		if p != null:
			kais[n.hafen] = p.kais


func _wirtschaft_lesen(register: LesesichtRegister, b: Callable) -> void:
	var sicht: WirtschaftLesesicht = register.sicht(SICHT_WIRTSCHAFT) as WirtschaftLesesicht
	if sicht == null:
		return
	_melden(b, SICHT_WIRTSCHAFT, &"kasse_von", besitzer, [besitzer])
	hat_konto = sicht.hat_konto(besitzer)
	kasse = sicht.kasse_von(besitzer)
	_melden(b, SICHT_WIRTSCHAFT, &"rahmen_von", besitzer, [besitzer])
	kreditrahmen = sicht.rahmen_von(besitzer)
	_melden(b, SICHT_WIRTSCHAFT, &"schuld_von", besitzer, [besitzer])
	schuld = sicht.schuld_von(besitzer)
	_melden(b, SICHT_WIRTSCHAFT, &"zustand_von", besitzer, [besitzer])
	zustand_dispo = hat_konto and int(sicht.zustand_von(besitzer)) == ZUSTAND_DISPO
	im_dispo = hat_konto and (kasse < 0 or zustand_dispo)


func _investitionen_lesen(register: LesesichtRegister, b: Callable, haefen: Dictionary[int, bool],
		gelesen: InvestitionenLesesicht) -> void:
	var sicht: InvestitionenLesesicht = gelesen
	if sicht == null:
		sicht = register.sicht(SICHT_INVESTITIONEN) as InvestitionenLesesicht
	if sicht == null:
		return
	_melden(b, SICHT_INVESTITIONEN, &"besitzer_sicht", besitzer, [besitzer])
	var s := sicht.besitzer_sicht(besitzer)
	if s == null:
		return
	regionen = s.regionen.duplicate()
	preis_schiff = s.preis_schiff.duplicate()
	preis_linie = s.preis_linie
	preis_kai = s.preis_kai
	preis_naechste_region = s.preis_naechste_region
	for h: int in welt_ladung:
		haefen[h] = true
	var liste: Array[int] = haefen.keys()
	liste.sort()
	for h: int in liste:
		_melden(b, SICHT_INVESTITIONEN, &"erschlossen", besitzer, [besitzer, h])
		erschlossen[h] = sicht.erschlossen(besitzer, h)


func _identitaet_lesen(register: LesesichtRegister, b: Callable) -> void:
	# Der Zugriff zählt auch dann, wenn Identität (noch) keine Lesesicht im Register anbietet: Heimatregion bleibt 0.
	_melden(b, SICHT_IDENTITAET, &"heimatregion", BESITZER_SPIELER)
	var sicht: IdentitaetLesesicht = register.sicht(SICHT_IDENTITAET) as IdentitaetLesesicht
	if sicht == null:
		return
	heimatregion_spieler = sicht.heimatregion
