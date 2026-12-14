## Fixture `W1`: Häfen 1 bis 6 und die Distanzen der Paare 1-2, 1-3 und 2-3 (Story 007, GDD
## "Testvoraussetzungen"). Der Double liefert nur Distanz und Bekanntheit, keine Erlösformel:
## mit `WA0` folgen daraus `erloes_je_teu` 7 000, 17 000 und 12 000. Kennung 99 ist ein
## unbekannter Hafen und eine unbekannte Klasse. Die Distanz ist symmetrisch; ein fehlendes
## Paar oder Herkunft = Ziel liefert 0 (wie im GDD AC-1).
class_name WeltdatenW1
extends RefCounted

## Bekannte Häfen.
const HAEFEN: Array[int] = [1, 2, 3, 4, 5, 6]
## Bekannte Klassen: 1 = K, 2 = H.
const KLASSEN: Array[int] = [1, 2]
## Unbekannte Kennung für Hafen und Klasse.
const UNBEKANNT: int = 99
## Distanzen in sm, Schlüssel `herkunft * 100 + ziel` mit herkunft < ziel.
const _DISTANZEN: Dictionary = {102: 100, 103: 300, 203: 200}


## Wahr, wenn der Hafen in `W1` liegt.
func hafen_bekannt(hafen: int) -> bool:
	return HAEFEN.has(hafen)


## Wahr, wenn die Klasse in `W1` liegt.
func klasse_bekannt(klasse: int) -> bool:
	return KLASSEN.has(klasse)


## Distanz in sm; 0 bei fehlendem Paar, gleichem Hafen oder unbekanntem Hafen.
func distanz(herkunft: int, ziel: int) -> int:
	var kleiner: int = mini(herkunft, ziel)
	var groesser: int = maxi(herkunft, ziel)
	return _DISTANZEN.get(kleiner * 100 + groesser, 0)


## Die Klassenkennungen für die Rahmenrechnung (Story 011).
func klassen() -> Array[int]:
	return KLASSEN


## Kaufpreis der Klasse nach `WA0` (1 = K, 2 = H); 0 für eine unbekannte Klasse.
func kaufpreis(klasse: int) -> int:
	if klasse == 1:
		return RegeldatenWa0.kaufpreis(RegeldatenWa0.KLASSE_K)
	if klasse == 2:
		return RegeldatenWa0.kaufpreis(RegeldatenWa0.KLASSE_H)
	return 0


## Betriebskosten je Tag der Klasse nach `WA0` (1 = K, 2 = H); 0 für eine unbekannte Klasse.
func betriebskosten_tag(klasse: int) -> int:
	if klasse == 1:
		return RegeldatenWa0.betriebskosten_tag(RegeldatenWa0.KLASSE_K)
	if klasse == 2:
		return RegeldatenWa0.betriebskosten_tag(RegeldatenWa0.KLASSE_H)
	return 0
