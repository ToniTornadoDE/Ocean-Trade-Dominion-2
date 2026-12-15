## Behandlung des Ereignisses `ankunft` mit der Kai-Anfrage (Schiffe und Reisen Story 016, GDD Regel 9 und
## States and Transitions, ADR-0005 §5 und §8, §13).
##
## Instanzbasiert: Abschnitt, [EngpassApi] und der Fehlerweg kommen von außen; Zufall und Uhr kommen nicht vor,
## die Zeit steht im Ereignis. Die Reihenfolge ist fest: zuerst `kai_anfragen` (das Schiff ist dabei noch in
## Überführung oder Fährt), dann erst der Wechsel von Hafen, Abschnitt und Zustand (Entscheidung engpass/022).
## Ein Fehlaufruf (falscher Zustand, veraltete Nummer, unbekannte Linie oder Hafenfolge, abgelehnter Eintritt in
## den Zähler) lässt den Zustand des Schiffs unverändert und meldet über den Fehlerweg; der Eintritt in den
## Zähler meldet [constant SchiffeZuteilung.FEHLER_WARTEZEIT]. Das Verlassen von Wartet auf Kai und das Löschen und Laden stehen in [SchiffeKai] (Story 017).
class_name SchiffeAnkunft
extends RefCounted

## Fehlerart: eine `ankunft` passt nicht zum Schiff (unbekannt, falscher Zustand, veraltete Nummer, Linie oder
## Abschnitt außerhalb der Hafenfolge). Das Schiff bleibt unverändert.
const FEHLER_ANKUNFT: StringName = &"schiffe_ankunft_fehlaufruf"

var _abschnitt: SchiffeAbschnitt
var _engpass: EngpassApi
var _kai: SchiffeKai
var _ende: SchiffeAusscheidenEnde
var _fehler: Callable


## [param fehler] hat die Form `(art: StringName, schluessel: int) -> void` ([method Fachsystem.fehler_melden]).
## [param engpass] und [param kai] dürfen nicht null sein; [param kai] löscht und lädt bei `am_kai`.
## [param ende] beendet das Ausscheiden (Story 024); ohne es bleibt ein ausscheidendes Schiff nach der Ankunft unverändert.
func _init(abschnitt: SchiffeAbschnitt, engpass: EngpassApi, kai: SchiffeKai, fehler: Callable,
		ende: SchiffeAusscheidenEnde = null) -> void:
	_abschnitt = abschnitt
	_engpass = engpass
	_kai = kai
	_ende = ende
	_fehler = fehler


## Behandelt [param ereignis] (Art `ankunft`, `quelle` = Schiff, `nummer` = Zähler der Reise, `zeit` = Ankunft).
## [param sicht] liefert die Hafenfolge der Linie des Schiffs.
func behandeln(sicht: LiniennetzLesesicht, ereignis: Ereignis) -> void:
	var s: Schiff = _abschnitt.schiff(ereignis.quelle)
	if s == null or ereignis.nummer != s.reisezaehler - 1 \
			or (s.zustand != SchiffZustand.Wert.UEBERFUEHRUNG and s.zustand != SchiffZustand.Wert.FAEHRT):
		_fehler.call(FEHLER_ANKUNFT, ereignis.quelle)
		return
	var ls: LiniennetzLesesicht.LinienSicht = sicht.linie(s.linie) if sicht != null else null
	var index: int = _ziel_index(s, ls.haefen.size()) if ls != null else -1
	if index < 0 or index >= ls.haefen.size():
		_fehler.call(FEHLER_ANKUNFT, ereignis.quelle)
		return
	var hafen: int = ls.haefen[index]
	if s.ausscheidend and _ende != null:
		_ende.beenden(s, hafen)
		return
	var antwort: EngpassApi.Antwort = _engpass.kai_anfragen(s.quelle, hafen)
	s.hafen = hafen
	s.abschnitt = index
	if antwort == EngpassApi.Antwort.AM_KAI:
		s.zustand = SchiffZustand.Wert.AM_KAI
		_kai.beginnen(sicht, s, ereignis.zeit)
		return
	s.zustand = SchiffZustand.Wert.WARTET_AUF_KAI
	if not WartezeitZaehler.eintritt(_abschnitt, s.besitzer, ereignis.zeit):
		_fehler.call(SchiffeZuteilung.FEHLER_WARTEZEIT, s.quelle)


# Index des Ankunftshafens in der Hafenfolge: nach Überführung der Wendehafen in Fahrtrichtung (hin: letzter,
# zurück: erster), sonst der nächste Abschnitt in Fahrtrichtung. Außerhalb der Folge ergibt es einen Wert außerhalb.
func _ziel_index(s: Schiff, anzahl: int) -> int:
	var hin: bool = s.richtung == Linie.Richtung.HIN
	if s.zustand == SchiffZustand.Wert.UEBERFUEHRUNG:
		return anzahl - 1 if hin else 0
	return s.abschnitt + 1 if hin else s.abschnitt - 1
