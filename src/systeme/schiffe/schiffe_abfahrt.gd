## Behandlung des Ereignisses `abfahrt` (Schiffe und Reisen Story 020, GDD Regeln 11 bis 13, AC-27 und AC-42,
## ADR-0005 §5 und §8).
##
## Instanzbasiert: Abschnitt, Welt, Regeldaten, [LiniennetzApi] und der Fehlerweg kommen von außen; Zufall und
## Uhr kommen nicht vor, die Zeit steht im Ereignis. Ein Schiff, das auf die Abfahrt wartet, legt zur Zeit des
## Ereignisses ab: Fährt auf dem nächsten Abschnitt, `t_ankunft` gleich `zeit + reise_s`, Kennung der Reise aus
## (`quelle`, Zähler). Am Wendehafen (erster oder letzter Hafen der Folge) folgt genau ein `abfahrt_erfolgt`, am
## Zwischenhafen keines. `ankunft` plant sich danach aus `t_ankunft` (siehe `geplante_ereignisse`). Die Prüfung der
## `planungsnummer` steht vor jeder Zustandsänderung: ein Ereignis mit veralteter Nummer, oder für ein Schiff, das
## nicht (mehr) wartet, tut nichts und ist kein Fehler. Ein erschöpfter Reisezähler, eine `t_ankunft` über
## [constant Spielzeit.MAX_S], ein unbekanntes Schiff oder fehlende Distanz, Geschwindigkeit oder Hafenfolge lassen
## das Schiff unverändert und melden [constant FEHLER_ABFAHRT].
class_name SchiffeAbfahrt
extends RefCounted

## Fehlerart: ein `abfahrt` lässt sich nicht ausführen. Das Schiff bleibt unverändert.
const FEHLER_ABFAHRT: StringName = &"schiffe_abfahrt_fehlaufruf"

var _abschnitt: SchiffeAbschnitt
var _welt: WeltLeser
var _regeldaten: SchiffeRegeldaten
var _liniennetz: LiniennetzApi
var _fehler: Callable
var _zaehler: Fehlerzaehler


## [param fehler] hat die Form `(art: StringName, schluessel: int) -> void` ([method Fachsystem.fehler_melden]);
## [param zaehler] fängt Fehler der Zeitformel. [param liniennetz] darf nicht null sein.
func _init(abschnitt: SchiffeAbschnitt, welt: WeltLeser, regeldaten: SchiffeRegeldaten, liniennetz: LiniennetzApi,
		fehler: Callable, zaehler: Fehlerzaehler) -> void:
	_abschnitt = abschnitt
	_welt = welt
	_regeldaten = regeldaten
	_liniennetz = liniennetz
	_fehler = fehler
	_zaehler = zaehler


## Behandelt [param ereignis] (Art `abfahrt`, `quelle` = Schiff, `nummer` = `planungsnummer`, `zeit` = Abfahrt).
## [param sicht] liefert die Hafenfolge der Linie des Schiffs.
func behandeln(sicht: LiniennetzLesesicht, ereignis: Ereignis) -> void:
	var s: Schiff = _abschnitt.schiff(ereignis.quelle)
	if s == null:
		_fehler.call(FEHLER_ABFAHRT, ereignis.quelle)
		return
	if s.zustand != SchiffZustand.Wert.WARTET_AUF_ABFAHRT or ereignis.nummer != s.planungsnummer:
		return
	var ls: LiniennetzLesesicht.LinienSicht = sicht.linie(s.linie) if sicht != null else null
	var anzahl: int = ls.haefen.size() if ls != null else 0
	var ziel_index: int = s.abschnitt + 1 if s.richtung == LiniennetzApi.Richtung.HIN else s.abschnitt - 1
	if s.reisezaehler > Kennungen.ZAEHLER_MAX or anzahl < 2 or s.abschnitt < 0 or s.abschnitt >= anzahl \
			or ls.haefen[s.abschnitt] != s.hafen or ziel_index < 0 or ziel_index >= anzahl:
		_fehler.call(FEHLER_ABFAHRT, ereignis.quelle)
		return
	var reise_s: int = _reise_s(s, ls.haefen[ziel_index])
	if reise_s <= 0 or not Spielzeit.ist_gueltig(ereignis.zeit + reise_s):
		_fehler.call(FEHLER_ABFAHRT, ereignis.quelle)
		return
	s.zustand = SchiffZustand.Wert.FAEHRT
	s.t_start = ereignis.zeit
	s.t_ankunft = ereignis.zeit + reise_s
	s.t_abfahrt = Schiff.KEINE_ZEIT
	s.reise_vergeben()
	if s.abschnitt == 0 or s.abschnitt == anzahl - 1:
		_liniennetz.abfahrt_erfolgt(s.linie, s.richtung, ereignis.zeit)


# Reisezeit zum Nachbarhafen; 0, wenn Distanz oder Geschwindigkeit fehlen.
func _reise_s(s: Schiff, ziel_hafen: int) -> int:
	var geschw: int = _welt.feld(WeltLeser.ART_KLASSE, int(String(s.klasse)), &"geschwindigkeit")
	if geschw <= 0 or not _welt.hat_distanz(s.hafen, ziel_hafen):
		return 0
	return SchiffeFormeln.reise_s(_welt.distanz(s.hafen, ziel_hafen), geschw, _regeldaten.zeit_faktor_pm, _zaehler)
