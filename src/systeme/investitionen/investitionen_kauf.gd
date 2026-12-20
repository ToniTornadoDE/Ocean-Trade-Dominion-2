## Gemeinsamer Kaufrahmen von Investitionen und Netzstile (Story investitionen/005, GDD Regeln 1 bis 4, ADR-0005 §4,
## §6 und §8).
##
## Der Rahmen verkettet die Prüfung eines Kaufkommandos in fester Reihenfolge: eigene Nutzdaten, Prüfung des Zielsystems,
## Preis, zuletzt `kauf_pruefen` der Wirtschaft; der erste Grund gilt ([method pruefen], ohne Wirkung). [method anwenden]
## wiederholt diese ganze Prüfung, bucht dann mit `kauf_buchen` und führt die Teilwirkung des Zielsystems im selben Schritt
## aus. Scheitert die wiederholte Prüfung, bucht und ändert er nichts. Je Kommandoart hängt eine [Kaufart] ihre Teilprüfung,
## ihren Preis und ihre Teilwirkung ein; die Stories 007 bis 009 ergänzen weitere Arten.
##
## Der Rahmen kennt nur APIs, die [method Investitionen.apis_verdrahten] aus dem [ApiRegister] holt, und meldet keine
## Fehler selbst: das Ergebnis nennt den Grund, die Hülle zählt ihn ([method Fachsystem.fehler_melden]). Kein Fließkomma.
class_name InvestitionenKauf
extends RefCounted

## Nutzdaten-Schlüssel: Hafen (Ganzzahl) von `schiff_kaufen`.
const NUTZ_HAFEN: String = "hafen"
## Nutzdaten-Schlüssel: Schiffsklasse (Ganzzahl) von `schiff_kaufen`.
const NUTZ_KLASSE: String = "klasse"
## Nutzdaten-Schlüssel: Anzahl neuer Stammobjekte; der Absender setzt sie, der Kern merkt die IDs vor.
const NUTZ_STAMM_NEU: String = KommandoDienst.NUTZ_STAMM_NEU
## Nutzdaten-Schlüssel: vom Kern vorgemerkte IDs (Liste von Ganzzahlen).
const NUTZ_NEUE_QUELLEN: String = KommandoDienst.NUTZ_NEUE_QUELLEN

## Kommandoart `schiff_kaufen`.
const ART_SCHIFF_KAUFEN: StringName = &"schiff_kaufen"
## Kaufart `schiff` im Argument `art` von `kauf_buchen` (Wirtschaft Regel 7: Schiff trägt die Kaufmarke).
const KAUFART_SCHIFF: int = 0

## Grund: Die Nutzdaten fehlen oder haben den falschen Typ.
const GRUND_NUTZDATEN: StringName = &"nutzdaten_ungueltig"
## Grund: Die Klasse hat keinen Preis in den Weltdaten.
const GRUND_KLASSE_UNBEKANNT: StringName = &"klasse_unbekannt"
## Grund: `kauf_pruefen` verneint.
const GRUND_KASSE: StringName = &"kasse_reicht_nicht"
## Wirkungsfehler: Die vorgemerkte `quelle` fehlt in den Nutzdaten (Programmfehler des Absenders).
const GRUND_QUELLE_FEHLT: StringName = &"quelle_fehlt"
## Wirkungsfehler: `kauf_buchen` bucht trotz bestandener Prüfung nicht (Programmfehler).
const GRUND_BUCHUNG: StringName = &"buchung_scheitert"


## Ergebnis von [method anwenden]: `grund` ist leer, wenn der Kauf gewirkt hat; sonst nennt er, was scheiterte.
class Ergebnis:
	extends RefCounted
	## Leer bei Erfolg.
	var grund: StringName = &""
	## Die Wirkung mit dem gezahlten Betrag; bei Scheitern leer (Betrag 0).
	var wirkung: Wirkung = Wirkung.new()
	## true, wenn der Fehler ein Programmfehler ist (kein Prüfgrund der wiederholten Prüfung).
	var programmfehler: bool = false


## Ein Kaufkommando als Einhängepunkt des Rahmens. Die Grundklasse lehnt nichts ab und kostet nichts.
class Kaufart:
	extends RefCounted

	## Kommandoart dieser Kaufart.
	func kommandoart() -> StringName:
		return &""

	## Erster Grund der eigenen Nutzdaten (Typen), sonst leer.
	func nutzdaten_grund(_kommando: Kommando) -> StringName:
		return &""

	## Erster Grund der Prüfung des Zielsystems in dessen Reihenfolge, sonst leer. Ohne Wirkung.
	func ziel_grund(_kommando: Kommando) -> StringName:
		return &""

	## Preis dieses Kaufs; [constant InvestitionenFormeln.PREIS_UNGUELTIG], wenn es keinen gibt.
	func preis(_kommando: Kommando) -> int:
		return InvestitionenFormeln.PREIS_UNGUELTIG

	## Grund, den der Rahmen meldet, wenn [method preis] keinen Preis liefert.
	func preis_grund() -> StringName:
		return GRUND_NUTZDATEN

	## Argument `art` von `kauf_buchen`.
	func kaufart() -> int:
		return KAUFART_SCHIFF

	## Argument `klasse` von `kauf_buchen`; 0, wenn die Art keine Klasse hat.
	func klasse(_kommando: Kommando) -> int:
		return 0

	## true, wenn der Kauf ein Stammobjekt erzeugt und eine vorgemerkte `quelle` braucht.
	func braucht_quelle() -> bool:
		return false

	## Teilwirkung des Zielsystems mit denselben Nutzdaten; [param quelle] ist 0, wenn [method braucht_quelle] falsch ist.
	func teilwirkung(_kommando: Kommando, _quelle: int) -> void:
		return


## `schiff_kaufen(hafen, klasse)`: Teilprüfung `schiff_anlegen_pruefen`, Preis `kaufpreis` der Klasse, Teilwirkung
## `schiff_anlegen` mit der vorgemerkten `quelle`. Eingriffs-ID 0; das Kommando ruft weder `schiffszahl_setzen` noch
## eine Zuteilung (GDD Regel 8).
class SchiffKaufen:
	extends Kaufart

	var _schiffe: SchiffeApi
	var _welt: WeltLeser

	## [param schiffe] ist die Schnittstelle von Schiffe und Reisen, [param welt] liefert `kaufpreis` je Klasse.
	func _init(schiffe: SchiffeApi, welt: WeltLeser) -> void:
		_schiffe = schiffe
		_welt = welt

	func kommandoart() -> StringName:
		return ART_SCHIFF_KAUFEN

	func nutzdaten_grund(kommando: Kommando) -> StringName:
		if typeof(kommando.nutzdaten.get(NUTZ_HAFEN)) != TYPE_INT or typeof(kommando.nutzdaten.get(NUTZ_KLASSE)) != TYPE_INT:
			return GRUND_NUTZDATEN
		return &""

	func ziel_grund(kommando: Kommando) -> StringName:
		var ergebnis: PruefErgebnis = _schiffe.schiff_anlegen_pruefen(kommando.besitzer, _hafen(kommando), klasse(kommando))
		return &"" if ergebnis.angenommen else ergebnis.grund

	func preis(kommando: Kommando) -> int:
		if _welt == null or not _welt.hat_kennung(WeltLeser.ART_KLASSE, klasse(kommando)):
			return InvestitionenFormeln.PREIS_UNGUELTIG
		return InvestitionenFormeln.kaufpreis_schiff(_welt.feld(WeltLeser.ART_KLASSE, klasse(kommando), &"kaufpreis"))

	func preis_grund() -> StringName:
		return GRUND_KLASSE_UNBEKANNT

	func kaufart() -> int:
		return KAUFART_SCHIFF

	func klasse(kommando: Kommando) -> int:
		return kommando.nutzdaten.get(NUTZ_KLASSE, 0) as int

	func braucht_quelle() -> bool:
		return true

	func teilwirkung(kommando: Kommando, quelle: int) -> void:
		_schiffe.schiff_anlegen(quelle, kommando.besitzer, _hafen(kommando), klasse(kommando))

	func _hafen(kommando: Kommando) -> int:
		return kommando.nutzdaten.get(NUTZ_HAFEN, 0) as int


var _wirtschaft: WirtschaftApi
# Kommandoart -> Kaufart.
var _arten: Dictionary = {}


## [param wirtschaft] ist die Schnittstelle von Wirtschaft und Abrechnung, [param arten] die Kaufarten dieses Rahmens.
func _init(wirtschaft: WirtschaftApi, arten: Array[Kaufart]) -> void:
	_wirtschaft = wirtschaft
	for art: Kaufart in arten:
		_arten[art.kommandoart()] = art


## Nutzdaten eines `schiff_kaufen` samt der Anforderung einer `quelle` (ein neues Stammobjekt, keine Eingriffs-ID).
static func schiff_nutzdaten(hafen: int, klasse: int) -> Dictionary:
	return {NUTZ_HAFEN: hafen, NUTZ_KLASSE: klasse, NUTZ_STAMM_NEU: 1}


## Die Kommandoarten dieses Rahmens in der Reihenfolge der Anmeldung.
func kommandoarten() -> Array[StringName]:
	var liste: Array[StringName] = []
	for art: StringName in _arten:
		liste.append(art)
	return liste


## Erster Grund der Prüfkette von [param kommando], sonst leer. Wirkungsfrei. Die Art muss zu [method kommandoarten] gehören.
func pruefen(kommando: Kommando) -> StringName:
	var kaufart: Kaufart = _arten.get(kommando.art)
	var grund: StringName = kaufart.nutzdaten_grund(kommando)
	if grund != &"":
		return grund
	# Ein Kauf mit Stammobjekt muss genau eines anfordern, sonst legt der Kern keine `quelle` vor und die Wirkung scheitert
	# nach der Annahme (ADR-0001, ADR-0005 §4: die Prüfung entscheidet alles).
	if kaufart.braucht_quelle() and not _stamm_neu_genau_eines(kommando):
		return GRUND_NUTZDATEN
	grund = kaufart.ziel_grund(kommando)
	if grund != &"":
		return grund
	var preis: int = kaufart.preis(kommando)
	if preis <= 0:
		return kaufart.preis_grund()
	if not _wirtschaft.kauf_pruefen(kommando.besitzer, preis):
		return GRUND_KASSE
	return &""


## Wiederholt die ganze Prüfung. Besteht sie, bucht `kauf_buchen` den Preis, danach folgt die Teilwirkung des Zielsystems
## mit der vorgemerkten `quelle` aus den Nutzdaten. Scheitert sie, bucht und ändert der Rahmen nichts.
func anwenden(kommando: Kommando) -> Ergebnis:
	var ergebnis: Ergebnis = Ergebnis.new()
	var kaufart: Kaufart = _arten.get(kommando.art)
	ergebnis.grund = pruefen(kommando)
	if ergebnis.grund != &"":
		return ergebnis
	var quelle: int = 0
	if kaufart.braucht_quelle():
		quelle = _quelle_von(kommando)
		if quelle == 0:
			ergebnis.grund = GRUND_QUELLE_FEHLT
			ergebnis.programmfehler = true
			return ergebnis
	var preis: int = kaufart.preis(kommando)
	if not _wirtschaft.kauf_buchen(kommando.besitzer, preis, kaufart.kaufart(), kaufart.klasse(kommando)):
		ergebnis.grund = GRUND_BUCHUNG
		ergebnis.programmfehler = true
		return ergebnis
	kaufart.teilwirkung(kommando, quelle)
	ergebnis.wirkung.betrag = preis
	return ergebnis


# true, wenn die Nutzdaten als Ganzzahl genau ein neues Stammobjekt anfordern.
func _stamm_neu_genau_eines(kommando: Kommando) -> bool:
	var wert: Variant = kommando.nutzdaten.get(NUTZ_STAMM_NEU)
	return typeof(wert) == TYPE_INT and (wert as int) == 1


# Erste vorgemerkte `quelle` der Nutzdaten; 0, wenn keine gültige dort steht.
func _quelle_von(kommando: Kommando) -> int:
	var liste: Variant = kommando.nutzdaten.get(NUTZ_NEUE_QUELLEN)
	if not (liste is Array) or (liste as Array).is_empty():
		return 0
	var wert: Variant = (liste as Array)[0]
	if typeof(wert) != TYPE_INT or not Kennungen.quelle_gueltig(wert as int):
		return 0
	return wert as int
