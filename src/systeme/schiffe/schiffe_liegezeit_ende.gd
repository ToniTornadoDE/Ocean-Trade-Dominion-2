## Behandlung des Ereignisses `liegezeit_ende` (Schiffe und Reisen Story 019, GDD Regel 11 und States and
## Transitions, ADR-0005 §5 und §8, §13).
##
## Instanzbasiert: Abschnitt, Welt, Regeldaten, [EngpassApi], [LiniennetzApi] und der Fehlerweg kommen von außen;
## Zufall und Uhr kommen nicht vor, die Zeit steht im Ereignis. Die Reihenfolge ist fest: zuerst `kai_freigeben`
## (das kann über den Rückruf `kai_zugewiesen` ein anderes Schiff laden), dann der Wechsel des Zustands. Am
## Zwischenhafen legt das Schiff in derselben Sekunde ab (Fährt, ohne Reservierung). Am Wendehafen wechselt zuerst
## die Richtung, dann folgt genau ein `abfahrt_reservieren` für die neue Richtung: bei `t_abfahrt` gleich der
## Sekunde des Ereignisses ist das Schiff Fährt, sonst Wartet auf Abfahrt (auf Reede, kein Kai). Das Ereignis
## `abfahrt` selbst und `abfahrt_erfolgt` gehören zu Story 020. Ein Fehlaufruf (unbekanntes Schiff, falscher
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
var _fehler: Callable
var _zaehler: Fehlerzaehler


## [param fehler] hat die Form `(art: StringName, schluessel: int) -> void` ([method Fachsystem.fehler_melden]);
## [param zaehler] fängt Fehler der Zeitformel. Die APIs dürfen nicht null sein.
func _init(abschnitt: SchiffeAbschnitt, welt: WeltLeser, regeldaten: SchiffeRegeldaten, engpass: EngpassApi,
		liniennetz: LiniennetzApi, fehler: Callable, zaehler: Fehlerzaehler) -> void:
	_abschnitt = abschnitt
	_welt = welt
	_regeldaten = regeldaten
	_engpass = engpass
	_liniennetz = liniennetz
	_fehler = fehler
	_zaehler = zaehler


## Behandelt [param ereignis] (Art `liegezeit_ende`, `quelle` = Schiff, `nummer` = `planungsnummer`, `zeit` = Ende).
## [param sicht] liefert die Hafenfolge der Linie des Schiffs.
func behandeln(sicht: LiniennetzLesesicht, ereignis: Ereignis) -> void:
	var s: Schiff = _abschnitt.schiff(ereignis.quelle)
	if s == null or s.zustand != SchiffZustand.Wert.AM_KAI or ereignis.nummer != s.planungsnummer:
		_fehler.call(FEHLER_LIEGEZEIT_ENDE, ereignis.quelle)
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
		_ablegen(s, ereignis.zeit, reise_s)
		return
	s.richtung = richtung
	var reservierung: LiniennetzApi.Reservierung = _liniennetz.abfahrt_reservieren(s.linie, richtung, ereignis.zeit)
	s.t_abfahrt = reservierung.t_abfahrt
	if reservierung.t_abfahrt <= ereignis.zeit:
		_ablegen(s, ereignis.zeit, reise_s)
		return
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


# Legt in der Sekunde [param zeit] ab: Fährt auf dem Abschnitt; `ankunft` plant sich aus `t_ankunft` und dem Zähler.
func _ablegen(s: Schiff, zeit: int, reise_s: int) -> void:
	s.zustand = SchiffZustand.Wert.FAEHRT
	s.t_start = zeit
	s.t_ankunft = zeit + reise_s
	s.t_abfahrt = Schiff.KEINE_ZEIT
	s.reise_vergeben()
