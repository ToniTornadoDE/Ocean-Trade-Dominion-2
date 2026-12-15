## Wirkung von `linie_aufgeloest` (Schiffe und Reisen Story 026, GDD Regeln 16 und 19, AC-31; ADR-0005 §8: direkter
## synchroner Aufruf von Liniennetz).
##
## Schiffe in Wartet auf Abfahrt und Wartet auf Kai sind sofort unzugeteilt (aus der Warteschlange mit `kai_verlassen`,
## Posten an Fracht zurück); ihre Abfahrten verfallen ohne Storno, das alte `abfahrt` tut nichts, weil die
## `planungsnummer` nicht mehr passt. Schiffe Am Kai, in Überführung oder Fahrt werden `ausscheidend` (Ende: Story 024).
## Sinkt die Zahl der zugeteilten Schiffe von mehr als 0 auf 0, folgt im selben Schritt genau ein
## `linie_bedient(linie, nein)`. Instanzbasiert; die Zeit ist ein Parameter.
class_name SchiffeLinieAufgeloest
extends RefCounted

var _abschnitt: SchiffeAbschnitt
var _fracht: FrachtApi
var _zuteilung: SchiffeZuteilung


## [param zuteilung] liefert das Unzuteilen und Ausscheiden; [param fracht] darf nicht null sein.
func _init(abschnitt: SchiffeAbschnitt, fracht: FrachtApi, zuteilung: SchiffeZuteilung) -> void:
	_abschnitt = abschnitt
	_fracht = fracht
	_zuteilung = zuteilung


## Löst die Schiffe von [param linie] zur Sekunde [param zeit] auf. Schiffe, die schon ausscheiden, bleiben unberührt.
func anwenden(linie: int, zeit: int) -> void:
	var vorher: int = SchiffszahlPruefung.zugeteilt(_abschnitt, linie)
	for s: Schiff in _abschnitt.schiffe():
		if s.linie != linie or s.ausscheidend:
			continue
		if s.zustand == SchiffZustand.Wert.WARTET_AUF_ABFAHRT or s.zustand == SchiffZustand.Wert.WARTET_AUF_KAI:
			_zuteilung.sofort_unzuteilen(s, zeit)
		elif s.zustand != SchiffZustand.Wert.UNZUGETEILT:
			_zuteilung.ausscheiden_markieren(s)
	if vorher > 0 and SchiffszahlPruefung.zugeteilt(_abschnitt, linie) == 0:
		_fracht.linie_bedient(linie, false)
