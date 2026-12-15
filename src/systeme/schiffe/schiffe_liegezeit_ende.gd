## Behandlung des Ereignisses `liegezeit_ende` (Schiffe und Reisen Story 019, GDD Regel 11 und States and
## Transitions, ADR-0005 §5 und §8, §13).
##
## Instanzbasiert: Abschnitt, Welt, Regeldaten, [EngpassApi], [LiniennetzApi] und der Fehlerweg kommen von außen;
## Zufall und Uhr kommen nicht vor, die Zeit steht im Ereignis. Die Reihenfolge ist fest: zuerst `kai_freigeben`
## (das kann über den Rückruf `kai_zugewiesen` ein anderes Schiff laden), dann der Wechsel des Zustands. Am
## Zwischenhafen ist das Schiff danach Wartet auf Abfahrt mit `t_abfahrt` gleich der Sekunde des Ereignisses, ohne
## Reservierung. Am Wendehafen wechselt zuerst die Richtung, dann folgt genau ein `abfahrt_reservieren` für die
## neue Richtung; das Schiff ist Wartet auf Abfahrt (auf Reede, kein Kai) mit der reservierten Zeit. Abgelegt wird
## immer über das Ereignis `abfahrt` in Phase 30 (Story 020, [SchiffeAbfahrt]), auch bei `t_abfahrt` gleich jetzt
## (Entscheidung des Koordinators 2026-12-15, nach GDD Regel 11 und ADR-0005 §5). Ein Fehlaufruf (unbekanntes Schiff, falscher
## Zustand, veraltete Nummer, Hafen außerhalb der Folge, fehlende Distanz oder Geschwindigkeit) lässt das Schiff
## unverändert, gibt keinen Kai frei und meldet [constant FEHLER_LIEGEZEIT_ENDE].
class_name SchiffeLiegezeitEnde
extends RefCounted

## Fehlerart: ein `liegezeit_ende` passt nicht zum Schiff. Das Schiff bleibt unverändert.
const FEHLER_LIEGEZEIT_ENDE: StringName = &"schiffe_liegezeit_ende_fehlaufruf"

var _abschnitt: SchiffeAbschnitt
var _welt: WeltLeser
var _regeldaten: SchiffeRegeldaten
var _engpass: EngpassApi
var _liniennetz: LiniennetzApi
var _ende: SchiffeAusscheidenEnde
var _fehler: Callable
var _zaehler: Fehlerzaehler


## [param fehler] hat die Form `(art: StringName, schluessel: int) -> void` ([method Fachsystem.fehler_melden]);
## [param zaehler] fängt Fehler der Zeitformel. Die APIs dürfen nicht null sein. [param ende] beendet das
## Ausscheiden eines ausscheidenden Schiffs am Kai (Story 024); ohne es gibt es keinen Sonderweg.
func _init(abschnitt: SchiffeAbschnitt, welt: WeltLeser, regeldaten: SchiffeRegeldaten, engpass: EngpassApi,
		liniennetz: LiniennetzApi, fehler: Callable, zaehler: Fehlerzaehler,
		ende: SchiffeAusscheidenEnde = null) -> void:
	_abschnitt = abschnitt
	_welt = welt
	_regeldaten = regeldaten
	_engpass = engpass
	_liniennetz = liniennetz
	_fehler = fehler
	_zaehler = zaehler
	_ende = ende


## Behandelt [param ereignis] (Art `liegezeit_ende`, `quelle` = Schiff, `nummer` = `planungsnummer`, `zeit` = Ende).
## [param sicht] liefert die Hafenfolge der Linie des Schiffs.
func behandeln(sicht: LiniennetzLesesicht, ereignis: Ereignis) -> void:
	var s: Schiff = _abschnitt.schiff(ereignis.quelle)
	if s == null or s.zustand != SchiffZustand.Wert.AM_KAI or ereignis.nummer != s.planungsnummer:
		_fehler.call(FEHLER_LIEGEZEIT_ENDE, ereignis.quelle)
		return
	if s.ausscheidend and _ende != null:
		_engpass.kai_freigeben(s.quelle, s.hafen)
		_ende.beenden(s, s.hafen)
		return
	var ls: LiniennetzLesesicht.LinienSicht = sicht.linie(s.linie) if sicht != null else null
	var anzahl: int = ls.haefen.size() if ls != null else 0
	if anzahl < 2 or s.abschnitt < 0 or s.abschnitt >= anzahl or ls.haefen[s.abschnitt] != s.hafen:
		_fehler.call(FEHLER_LIEGEZEIT_ENDE, ereignis.quelle)
		return
	var richtung: LiniennetzApi.Richtung = _naechste_richtung(s, anzahl)
	var wende: bool = richtung != s.richtung
	var ziel_index: int = s.abschnitt + 1 if richtung == LiniennetzApi.Richtung.HIN else s.abschnitt - 1
	var reise_s: int = _reise_s(s, ls.haefen[ziel_index])
	if reise_s <= 0:
		_fehler.call(FEHLER_LIEGEZEIT_ENDE, ereignis.quelle)
		return
	_engpass.kai_freigeben(s.quelle, s.hafen)
	if not wende:
		s.zustand = SchiffZustand.Wert.WARTET_AUF_ABFAHRT
		s.t_abfahrt = ereignis.zeit
		return
	s.richtung = richtung
	var reservierung: LiniennetzApi.Reservierung = _liniennetz.abfahrt_reservieren(s.linie, richtung, ereignis.zeit)
	s.t_abfahrt = reservierung.t_abfahrt
	s.zustand = SchiffZustand.Wert.WARTET_AUF_ABFAHRT


# Richtung der nächsten Abfahrt: am letzten Hafen zurück, am ersten hin, sonst die des Schiffs.
func _naechste_richtung(s: Schiff, anzahl: int) -> LiniennetzApi.Richtung:
	if s.abschnitt == anzahl - 1:
		return LiniennetzApi.Richtung.ZURUECK
	if s.abschnitt == 0:
		return LiniennetzApi.Richtung.HIN
	return s.richtung


# Reisezeit zum Nachbarhafen; 0, wenn Distanz oder Geschwindigkeit fehlen.
func _reise_s(s: Schiff, ziel_hafen: int) -> int:
	var geschw: int = _welt.feld(WeltLeser.ART_KLASSE, int(String(s.klasse)), &"geschwindigkeit")
	if geschw <= 0 or not _welt.hat_distanz(s.hafen, ziel_hafen):
		return 0
	return SchiffeFormeln.reise_s(_welt.distanz(s.hafen, ziel_hafen), geschw, _regeldaten.zeit_faktor_pm, _zaehler)
