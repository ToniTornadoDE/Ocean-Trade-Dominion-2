## Lesesicht von Investitionen und Netzstile (Story investitionen/010, GDD Regeln 11, 17, 19, Edge Case „Hafen nicht
## erschlossen“, AC-18, AC-26; ADR-0005 §3 und §7, TR-investitionen-008 und -011).
##
## Je Besitzer mit Regionsliste eine [BesitzerSicht]: erschlossene Regionen, `erschlossen(hafen)`, die aktuellen Preise
## (Schiff je Klasse, Linie, ein zusätzlicher Kai, nächste Region oder „keine“), je Kaufart die Deckung durch die Kasse und das
## Stilmaß. Die Sicht besteht nur aus Werten und Kopien und hält keine Referenz auf Zustandsobjekte. Sie wird bei jedem Aufruf
## von [method Investitionen.lesesicht] neu gebaut, nie zwischengespeichert, und gilt nur für den Zeitpunkt `gueltig_ab_s`. Der
## Bau liest nur: kein Schreiben in den Zustand, kein Fehlerzähler, kein Kommando-Log.
##
## [method kauf_vorpruefen] ist die wirkungsfreie Vorprüfung für Oberfläche und KI vor einem Kaufkommando. Sie liest nur die
## Werte dieser Sicht; sie ist kein Kommando, vergibt keine Eingriffs-ID und zählt keinen Fehler. „Erschlossen“ ist bewusst nicht
## Teil von `kommando_pruefen`, damit geloggte Käufe im Kontrollverlauf laufen (GDD Regel 11).
##
## Kasse und Deckung kommen aus der Lesesicht der Wirtschaft, die jedes Konto trägt (`kauf_pruefen` je Konto). Hat ein Besitzer
## kein Konto, ist [member BesitzerSicht.kasse_bekannt] falsch und keine Kaufart gedeckt.
class_name InvestitionenLesesicht
extends Lesesicht

## Antwort von [method kauf_vorpruefen]: Alle bekannten Häfen des Kommandos sind erschlossen (oder es gibt keine).
const GRUND_OK: StringName = &"ok"
## Antwort von [method kauf_vorpruefen]: Ein bekannter Hafen des Kommandos liegt in keiner erschlossenen Region des Besitzers.
const GRUND_HAFEN_NICHT_ERSCHLOSSEN: StringName = &"hafen_nicht_erschlossen"
## Preis „keine“ der nächsten Region, wenn alle Regionen erschlossen sind.
const KEIN_PREIS: int = InvestitionenFormeln.PREIS_UNGUELTIG

# Besitzer -> Sicht.
var _sichten: Dictionary[int, BesitzerSicht] = {}
# Bekannte Häfen der Weltdaten (Hafen -> true); unbekannte Kennungen lässt die Vorprüfung durch.
var _bekannte_haefen: Dictionary[int, bool] = {}


## Die Sicht eines Besitzers; nur Werte.
class BesitzerSicht:
	extends RefCounted

	## Der Besitzer.
	var besitzer: int = 0
	## Erschlossene Regionen, aufsteigend.
	var regionen: Array[int] = []
	## Preis eines Schiffs je Klasse (Klasse -> Preis).
	var preis_schiff: Dictionary[int, int] = {}
	## Preis einer Linie.
	var preis_linie: int = 0
	## Preis eines zusätzlichen Kais (je Hafen gleich).
	var preis_kai: int = 0
	## Preis der nächsten Region; [constant InvestitionenLesesicht.KEIN_PREIS], wenn alle erschlossen sind („keine“).
	var preis_naechste_region: int = KEIN_PREIS
	## Wahr, wenn die Kasse dieses Besitzers in der Sicht steht; sonst ist nichts gedeckt.
	var kasse_bekannt: bool = false
	## Kasse des Besitzers; nur gültig, wenn [member kasse_bekannt] wahr ist.
	var kasse: int = 0
	## Gedeckt je Schiffsklasse (Klasse -> Deckung).
	var gedeckt_schiff: Dictionary[int, bool] = {}
	## Gedeckt: Linie.
	var gedeckt_linie: bool = false
	## Gedeckt: ein zusätzlicher Kai.
	var gedeckt_kai: bool = false
	## Gedeckt: die nächste Region (falsch, wenn es keine gibt).
	var gedeckt_region: bool = false
	## Stilmaß `hub_pm`; 0 heißt „zu klein“.
	var hub_pm: int = 0
	## Etikett des Stilmaßes.
	var stil_etikett: String = InvestitionenFormeln.ETIKETT_ZU_KLEIN
	# Erschlossene bekannte Häfen (Hafen -> true).
	var _erschlossene_haefen: Dictionary[int, bool] = {}

	## Ob [param hafen] in einer erschlossenen Region liegt; ein unbekannter Hafen ist nie erschlossen.
	func erschlossen(hafen: int) -> bool:
		return _erschlossene_haefen.get(hafen, false)

	## Ob die Kasse [param klasse] deckt; falsch für eine unbekannte Klasse.
	func schiff_gedeckt(klasse: int) -> bool:
		return gedeckt_schiff.get(klasse, false)

	## Tiefe Kopie.
	func kopieren() -> BesitzerSicht:
		var k: BesitzerSicht = BesitzerSicht.new()
		k.besitzer = besitzer
		k.regionen = regionen.duplicate()
		k.preis_schiff = preis_schiff.duplicate()
		k.preis_linie = preis_linie
		k.preis_kai = preis_kai
		k.preis_naechste_region = preis_naechste_region
		k.kasse_bekannt = kasse_bekannt
		k.kasse = kasse
		k.gedeckt_schiff = gedeckt_schiff.duplicate()
		k.gedeckt_linie = gedeckt_linie
		k.gedeckt_kai = gedeckt_kai
		k.gedeckt_region = gedeckt_region
		k.hub_pm = hub_pm
		k.stil_etikett = stil_etikett
		k._erschlossene_haefen = _erschlossene_haefen.duplicate()
		return k


## Trägt die Sicht eines Besitzers ein (Aufbau durch [method Investitionen.lesesicht]); ein Besitzer erscheint einmal.
func besitzer_eintragen(sicht: BesitzerSicht) -> void:
	_sichten[sicht.besitzer] = sicht


## Trägt die bekannten Häfen der Weltdaten ein (Aufbau durch [method Investitionen.lesesicht]).
func haefen_eintragen(haefen: PackedInt64Array) -> void:
	for hafen: int in haefen:
		_bekannte_haefen[hafen] = true


## Die Besitzer mit Sicht, aufsteigend.
func besitzer() -> Array[int]:
	var liste: Array[int] = _sichten.keys()
	liste.sort()
	return liste


## Kopie der Sicht von [param besitzer_]; null, wenn er keine Regionsliste hat.
func besitzer_sicht(besitzer_: int) -> BesitzerSicht:
	var sicht: BesitzerSicht = _sichten.get(besitzer_)
	return sicht.kopieren() if sicht != null else null


## Ob [param hafen] in einer erschlossenen Region von [param besitzer_] liegt; falsch ohne Sicht des Besitzers.
func erschlossen(besitzer_: int, hafen: int) -> bool:
	var sicht: BesitzerSicht = _sichten.get(besitzer_)
	return sicht != null and sicht.erschlossen(hafen)


## Wirkungsfreie Vorprüfung von [param kommando] für [param besitzer_] (ADR-0005 §7). Betroffene Häfen: bei `linie_kaufen` alle
## der Folge, bei `schiff_kaufen` und `kai_kaufen` der Hafen. Ist ein bekannter Hafen nicht erschlossen, lautet die Antwort
## [constant GRUND_HAFEN_NICHT_ERSCHLOSSEN]; sonst [constant GRUND_OK]. Unbekannte Kennungen, andere Kommandoarten und
## ungültige Nutzdaten lässt sie durch: Das Kommando lehnt sie selbst ab (`hafen_unbekannt`, `nutzdaten_ungueltig`).
func kauf_vorpruefen(besitzer_: int, kommando: Kommando) -> StringName:
	for hafen: int in _haefen_von(kommando):
		if _bekannte_haefen.has(hafen) and not erschlossen(besitzer_, hafen):
			return GRUND_HAFEN_NICHT_ERSCHLOSSEN
	return GRUND_OK


# Die ganzzahligen Häfen, die [param kommando] betrifft; Einträge anderen Typs fehlen.
func _haefen_von(kommando: Kommando) -> Array[int]:
	var liste: Array[int] = []
	if kommando.art == InvestitionenKauf.ART_SCHIFF_KAUFEN or kommando.art == Investitionen.ART_KAI_KAUFEN:
		var hafen: Variant = kommando.nutzdaten.get(InvestitionenKauf.NUTZ_HAFEN)
		if typeof(hafen) == TYPE_INT:
			liste.append(hafen as int)
	elif kommando.art == Investitionen.ART_LINIE_KAUFEN:
		var folge: Variant = kommando.nutzdaten.get(Investitionen.NUTZ_HAEFEN)
		if folge is Array:
			for hafen: Variant in folge as Array:
				if typeof(hafen) == TYPE_INT:
					liste.append(hafen as int)
	return liste
