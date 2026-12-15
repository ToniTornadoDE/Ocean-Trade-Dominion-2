## Kai erhalten: Löschen, Laden und Beginn der Liegezeit (Schiffe und Reisen Story 017, GDD Regeln 9 und 10, AC-25,
## AC-35 Zeile 10; Austritt aus dem Zähler `wartezeit_kai_s` nach Story 016 AC-B1).
##
## Instanzbasiert: Abschnitt, Welt, Regeldaten, [FrachtApi] und der Fehlerweg kommen von außen; Zufall und Uhr
## kommen nicht vor, die Zeit ist ein Parameter. Die Reihenfolge ist fest: zuerst `ladung_abgeben` für die Posten
## mit Ausstieg am Hafen (entfällt ohne Posten), dann `ladung_holen(hafen, linie, richtung, frei)` (entfällt bei
## `frei` 0), dann steht das Liegezeitende. Das Ende steht in `t_abfahrt`; das Ereignis `liegezeit_ende` leitet
## [method SchiffeSystem.geplante_ereignisse] daraus ab, die Behandlung folgt in Story 019. Im Rückruf
## `kai_zugewiesen` ruft diese Klasse kein `kai_anfragen` (ADR-0005 §8). Prüfung und Rückgabe überzähliger Posten
## gehören zu Story 018 ([SchiffeLadung]).
class_name SchiffeKai
extends RefCounted

## Fehlerart: `kai_zugewiesen` erreicht ein unbekanntes Schiff oder eines, das nicht in Wartet auf Kai ist.
const FEHLER_ZUWEISUNG: StringName = &"schiffe_kai_zuweisung_fehlaufruf"
## Fehlerart: der Zähler der Wartezeit lehnt den Austritt eines Schiffs aus Wartet auf Kai ab.
const FEHLER_WARTEZEIT_AUSTRITT: StringName = &"schiffe_wartezeit_austritt_abgelehnt"

## Fehlerart: die Lieferung von `ladung_holen` enthielt Posten, die nicht passen oder nicht gültig sind (Story 018).
const FEHLER_LADUNG_UEBERZAEHLIG: StringName = &"schiffe_ladung_ueberzaehlig"

var _abschnitt: SchiffeAbschnitt
var _welt: WeltLeser
var _regeldaten: SchiffeRegeldaten
var _fracht: FrachtApi
var _fehler: Callable


## [param fehler] hat die Form `(art: StringName, schluessel: int) -> void` ([method Fachsystem.fehler_melden]).
## [param fracht] darf nicht null sein.
func _init(abschnitt: SchiffeAbschnitt, welt: WeltLeser, regeldaten: SchiffeRegeldaten, fracht: FrachtApi,
		fehler: Callable) -> void:
	_abschnitt = abschnitt
	_welt = welt
	_regeldaten = regeldaten
	_fracht = fracht
	_fehler = fehler


## Rückruf von Engpass: [param quelle] hat den Kai aus der Warteschlange erhalten, zur Sekunde [param zeit].
## Verlässt das Schiff Wartet auf Kai (Zähler), ist es Am Kai und löscht und lädt jetzt. Ein unbekanntes oder
## nicht wartendes Schiff bleibt unverändert und meldet [constant FEHLER_ZUWEISUNG].
func zugewiesen(sicht: LiniennetzLesesicht, quelle: int, zeit: int) -> void:
	var s: Schiff = _abschnitt.schiff(quelle)
	if s == null or s.zustand != SchiffZustand.Wert.WARTET_AUF_KAI:
		_fehler.call(FEHLER_ZUWEISUNG, quelle)
		return
	if not WartezeitZaehler.austritt(_abschnitt, s.besitzer, zeit):
		_fehler.call(FEHLER_WARTEZEIT_AUSTRITT, s.quelle)
	s.zustand = SchiffZustand.Wert.AM_KAI
	beginnen(sicht, s, zeit)


## Löscht und lädt [param s] am Hafen `s.hafen` zur Sekunde [param zeit] und setzt das Liegezeitende in
## `t_abfahrt`. Das Schiff ist schon Am Kai. Am Wendehafen gilt für die Anfrage die Richtung der nächsten Abfahrt
## (am letzten Hafen zurück, am ersten hin); `s.richtung` ändert erst Story 019.
func beginnen(sicht: LiniennetzLesesicht, s: Schiff, zeit: int) -> void:
	var kapazitaet: int = _welt.feld(WeltLeser.ART_KLASSE, int(String(s.klasse)), &"kapazitaet")
	var aussteigend: Array[Posten] = []
	var bleibend: Array[Posten] = []
	var geloescht: int = 0
	for p: Posten in s.posten:
		if p.ausstieg_hafen == s.hafen:
			aussteigend.append(p)
			geloescht += p.menge_teu
		else:
			bleibend.append(p)
	s.posten = bleibend
	if not aussteigend.is_empty():
		_fracht.ladung_abgeben(s.hafen, aussteigend)
	var geladen: int = _laden(sicht, s, s.frei(kapazitaet))
	s.t_abfahrt = zeit + SchiffeFormeln.liegezeit_s(_regeldaten.grund_s, _regeldaten.je_teu_s, geloescht, geladen)


# Fragt `frei` TEU an und prüft die Lieferung (Story 018): angenommene Posten kommen an Bord, die übrigen gehen im
# selben Schritt über `ladung_zurueck` zurück, mit einem Fehler je Anfrage mit Rückgabe. Gibt die geladenen TEU zurück.
func _laden(sicht: LiniennetzLesesicht, s: Schiff, frei: int) -> int:
	if frei <= 0:
		return 0
	var richtung: Linie.Richtung = _abfahrtsrichtung(sicht, s)
	var geliefert: Array[Posten] = _fracht.ladung_holen(s.hafen, s.linie, richtung, frei)
	var ls: LiniennetzLesesicht.LinienSicht = sicht.linie(s.linie) if sicht != null else null
	var gueltig: Array[int] = []
	if ls != null:
		gueltig = SchiffeLadung.gueltige_haefen(ls.haefen, s.abschnitt, richtung == Linie.Richtung.HIN)
	var ergebnis: SchiffeLadung.Ergebnis = SchiffeLadung.pruefen(geliefert, frei, gueltig)
	var geladen: int = 0
	for p: Posten in ergebnis.angenommen:
		s.posten.append(p)
		geladen += p.menge_teu
	if not ergebnis.zurueck.is_empty():
		_fracht.ladung_zurueck(s.hafen, ergebnis.zurueck)
		_fehler.call(FEHLER_LADUNG_UEBERZAEHLIG, s.quelle)
	return geladen


# Richtung der nächsten Abfahrt: am letzten Hafen der Folge zurück, am ersten hin, sonst die des Schiffs.
func _abfahrtsrichtung(sicht: LiniennetzLesesicht, s: Schiff) -> Linie.Richtung:
	var ls: LiniennetzLesesicht.LinienSicht = sicht.linie(s.linie) if sicht != null else null
	if ls == null or ls.haefen.size() < 2:
		return s.richtung
	if s.abschnitt == ls.haefen.size() - 1:
		return Linie.Richtung.ZURUECK
	if s.abschnitt == 0:
		return Linie.Richtung.HIN
	return s.richtung
