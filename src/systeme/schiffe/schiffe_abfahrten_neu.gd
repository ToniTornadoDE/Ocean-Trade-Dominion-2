## Übernahme neuer Abfahrtszeiten nach einem Taktwechsel (Schiffe und Reisen Story 025, GDD Regeln 13 und 14,
## AC-28 und AC-29; ADR-0005 §8: `takt_geaendert` ist ein direkter Aufruf, kein Kern-Ereignis).
##
## Je Richtung der Linie fragt die Klasse [method LiniennetzApi.abfahrten_neu] mit der Zahl der Schiffe in Wartet auf
## Abfahrt. Die gelieferten Zeiten gehören den Wartenden in der Reihenfolge bisherige `t_abfahrt`, dann `quelle`
## (stabil, unabhängig von der Einfügefolge; keine Zeit vor `t_jetzt + 1`); jedes Schiff erhöht die `planungsnummer`, sodass das alte `abfahrt` später
## nichts tut. Schiffe Am Kai, in Fahrt, Überführung oder Wartet auf Kai bekommen keine neue Zeit; wer Am Kai liegt,
## reserviert am Ende der Liegezeit nach dem neuen Takt. Richtungen ohne Wartende lösen keinen Aufruf aus.
## Instanzbasiert; Zufall und Uhr kommen nicht vor, die Zeit ist ein Parameter.
class_name SchiffeAbfahrtenNeu
extends RefCounted

## Fehlerart: `abfahrten_neu` lieferte eine andere Zahl Zeiten als Wartende; die Zeiten werden nicht übernommen.
const FEHLER_ZEITEN: StringName = &"schiffe_abfahrten_neu_zeiten_unpassend"

var _abschnitt: SchiffeAbschnitt
var _liniennetz: LiniennetzApi
var _fehler: Callable


## [param fehler] hat die Form `(art: StringName, schluessel: int) -> void` ([method Fachsystem.fehler_melden]).
## [param liniennetz] darf nicht null sein.
func _init(abschnitt: SchiffeAbschnitt, liniennetz: LiniennetzApi, fehler: Callable) -> void:
	_abschnitt = abschnitt
	_liniennetz = liniennetz
	_fehler = fehler


## Übernimmt zur Sekunde [param t_jetzt] die neuen Zeiten der Wartenden von [param linie], erst `hin`, dann `zurueck`.
func anwenden(linie: int, t_jetzt: int) -> void:
	_richtung(linie, LiniennetzApi.Richtung.HIN, t_jetzt)
	_richtung(linie, LiniennetzApi.Richtung.ZURUECK, t_jetzt)


# Ruft `abfahrten_neu` einmal für die Richtung und verteilt die Zeiten; leere Lieferung ändert nichts (der Fehler
# steht dann beim Liniennetz), eine andere Länge meldet [constant FEHLER_ZEITEN].
func _richtung(linie: int, richtung: LiniennetzApi.Richtung, t_jetzt: int) -> void:
	var wartende: Array[Schiff] = []
	for s: Schiff in _abschnitt.schiffe():
		if s.linie == linie and s.richtung == richtung and s.zustand == SchiffZustand.Wert.WARTET_AUF_ABFAHRT:
			wartende.append(s)
	if wartende.is_empty():
		return
	wartende.sort_custom(func(x: Schiff, y: Schiff) -> bool:
		return x.t_abfahrt < y.t_abfahrt or (x.t_abfahrt == y.t_abfahrt and x.quelle < y.quelle))
	var zeiten: Array[int] = _liniennetz.abfahrten_neu(linie, richtung, wartende.size(), t_jetzt)
	if zeiten.is_empty():
		return
	if zeiten.size() != wartende.size():
		_fehler.call(FEHLER_ZEITEN, linie)
		return
	for i: int in wartende.size():
		# Das Kommando läuft in Phase 255; ein Ereignis derselben Sekunde hätte einen kleineren Schlüssel, den der
		# Kern ablehnt (GDD Edge Case „t_abfahrt gleich der aktuellen Sekunde“, AC-39): frühestens `t_jetzt + 1`.
		wartende[i].t_abfahrt = maxi(zeiten[i], t_jetzt + 1)
		wartende[i].planungsnummer += 1
