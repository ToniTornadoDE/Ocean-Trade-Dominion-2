## Prüft die gelieferte Ladung eines Schiffs (Schiffe und Reisen Story 018, GDD Regeln 10, 17 und 18; Edge Case
## "`ladung_holen` liefert mehr als `frei`"; AC-32 Teil 1, AC-33, AC-34).
##
## Reine Logik ohne Zustand: Das Schiff nimmt die gelieferten Posten in gelieferter Reihenfolge an, wenn der Posten
## in den verbleibenden freien Platz passt und sein Ausstiegshafen gültig ist. Alle anderen gehen ganz zurück; das
## System teilt keine Posten. Gültig ist ein Ausstiegshafen, der auf der Linie in Fahrtrichtung nach dem aktuellen
## Hafen liegt. Die Summe der angenommenen Posten übersteigt `frei` nie; `frei` ist 0, wenn die Kapazität gesunken ist.
class_name SchiffeLadung
extends RefCounted

## Ergebnis der Prüfung: angenommene und zurückzugebende Posten, je in gelieferter Reihenfolge.
class Ergebnis extends RefCounted:
	## Posten, die an Bord kommen.
	var angenommen: Array[Posten] = []
	## Posten, die über `ladung_zurueck` zurückgehen.
	var zurueck: Array[Posten] = []


## Prüft [param geliefert] gegen [param frei] TEU Platz und die Häfen [param gueltige_haefen].
## Ein Posten mit Menge unter 1 ist ungültig.
static func pruefen(geliefert: Array[Posten], frei: int, gueltige_haefen: Array[int]) -> Ergebnis:
	var e: Ergebnis = Ergebnis.new()
	var rest: int = maxi(0, frei)
	for p: Posten in geliefert:
		if p.menge_teu > 0 and p.menge_teu <= rest and gueltige_haefen.has(p.ausstieg_hafen):
			e.angenommen.append(p)
			rest -= p.menge_teu
		else:
			e.zurueck.append(p)
	return e


## Häfen hinter dem Hafen mit Index [param index] auf der Folge [param haefen]; [param hin] ist wahr bei Fahrtrichtung `hin`, sonst `zurück`.
static func gueltige_haefen(haefen: Array[int], index: int, hin: bool) -> Array[int]:
	var g: Array[int] = []
	if index < 0 or index >= haefen.size():
		return g
	if hin:
		g.assign(haefen.slice(index + 1))
	else:
		g.assign(haefen.slice(0, index))
	return g
