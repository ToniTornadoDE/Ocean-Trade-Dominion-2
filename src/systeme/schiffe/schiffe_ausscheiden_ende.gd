## Ende des Ausscheidens (Schiffe und Reisen Story 024, GDD Regeln 6, 16, 19, AC-21, AC-22): ein ausscheidendes
## Schiff ist am Ende seiner Überführung, seiner Fahrt oder seiner Liegezeit unzugeteilt.
##
## Instanzbasiert: Abschnitt, [FrachtApi] und der Fehlerweg kommen von außen; Zufall und Uhr kommen nicht vor.
## Alle Posten gehen im selben Schritt über `ladung_zurueck` an den Hafen des Endes; das Schiff legt nicht an, es
## gibt kein `kai_anfragen` und kein `abfahrt_reservieren`. Die Zahl der zugeteilten Schiffe ändert sich nicht
## (ausscheidende zählten schon nicht mit), daher folgt kein `linie_bedient`. Den Kai gibt der Aufrufer frei.
class_name SchiffeAusscheidenEnde
extends RefCounted

var _fracht: FrachtApi


## [param fracht] darf nicht null sein.
func _init(fracht: FrachtApi) -> void:
	_fracht = fracht


## Beendet das Ausscheiden von [param s] am Hafen [param hafen]: Ladung zurück, `planungsnummer` weiter (alte
## Ereignisse verfallen), Linie [constant Schiff.KEINE_LINIE], Zustand Unzugeteilt, Zeiten gelöscht.
func beenden(s: Schiff, hafen: int) -> void:
	s.hafen = hafen
	if not s.posten.is_empty():
		_fracht.ladung_zurueck(hafen, s.posten.duplicate())
		s.posten = []
	s.planungsnummer += 1
	s.ausscheidend = false
	s.linie = Schiff.KEINE_LINIE
	s.zustand = SchiffZustand.Wert.UNZUGETEILT
	s.t_abfahrt = Schiff.KEINE_ZEIT
	s.t_start = Schiff.KEINE_ZEIT
	s.t_ankunft = Schiff.KEINE_ZEIT
