## Prüfkette von `linie_anlegen` (Liniennetz Story 006, ADR-0005 §4, GDD Core Rules 2 bis 5,
## TR-liniennetz-004).
##
## Wirkungsfrei: liest nur den Zustand, die Regeldaten und die Weltdaten (`hat_kennung`), ändert
## nichts und meldet keinen Fehler. Die Gründe stehen in [constant GRUENDE] in der Reihenfolge der
## GDD-Tabelle; der erste Verstoß gewinnt. Zählen und Vergleichen betreffen nur aktive Linien
## desselben Besitzers. „Erschlossen“ (`hafen_nicht_erschlossen`) prüft Investitionen, nicht hier.
class_name LinieAnlegenPruefung
extends RefCounted

## Grund: Zahl der Häfen außerhalb von 2 bis `haefen_je_linie_max`.
const GRUND_HAEFEN_ZAHL: StringName = &"haefen_zahl"
## Grund: ein Hafen fehlt in den Weltdaten.
const GRUND_HAFEN_UNBEKANNT: StringName = &"hafen_unbekannt"
## Grund: ein Hafen kommt in der Folge mehrfach vor.
const GRUND_HAFEN_DOPPELT: StringName = &"hafen_doppelt"
## Grund: der Besitzer hat die Folge oder ihre Umkehrung schon als aktive Linie.
const GRUND_LINIE_DOPPELT: StringName = &"linie_doppelt"
## Grund: der Besitzer hat schon `linien_max` aktive Linien.
const GRUND_LINIEN_MAX: StringName = &"linien_max"
## Grund: die Stufe liegt außerhalb von `takt_stufen_s`.
const GRUND_TAKT_UNGUELTIG: StringName = &"takt_ungueltig"
## Alle Gründe in Prüfreihenfolge.
const GRUENDE: Array[StringName] = [
	GRUND_HAEFEN_ZAHL, GRUND_HAFEN_UNBEKANNT, GRUND_HAFEN_DOPPELT,
	GRUND_LINIE_DOPPELT, GRUND_LINIEN_MAX, GRUND_TAKT_UNGUELTIG,
]

var _regeldaten: LiniennetzRegeldaten
var _welt: WeltLeser
var _stufen: Taktstufen


## [param regeldaten] liefert die Höchstzahlen und Stufen, [param welt] die Häfen.
func _init(regeldaten: LiniennetzRegeldaten, welt: WeltLeser) -> void:
	_regeldaten = regeldaten
	_welt = welt
	_stufen = Taktstufen.new(regeldaten)


## Erster Verstoß in Tabellenreihenfolge, sonst `&""`. Ändert [param zustand] nie.
func pruefen(zustand: LiniennetzZustand, besitzer: int, haefen: Array[int], stufe: int) -> StringName:
	if not _zahl_gueltig(haefen):
		return GRUND_HAEFEN_ZAHL
	if not _alle_bekannt(haefen):
		return GRUND_HAFEN_UNBEKANNT
	if _hat_doppelten(haefen):
		return GRUND_HAFEN_DOPPELT
	if _ist_doppelte_linie(zustand, besitzer, haefen):
		return GRUND_LINIE_DOPPELT
	if _aktive_zahl(zustand, besitzer) >= _regeldaten.linien_max():
		return GRUND_LINIEN_MAX
	if not _stufen.takt_s(stufe).ok:
		return GRUND_TAKT_UNGUELTIG
	return &""


func _zahl_gueltig(haefen: Array[int]) -> bool:
	return haefen.size() >= LiniennetzRegeldaten.HAEFEN_MIN and haefen.size() <= _regeldaten.haefen_je_linie_max()


func _alle_bekannt(haefen: Array[int]) -> bool:
	for h: int in haefen:
		if not _welt.hat_kennung(WeltLeser.ART_HAFEN, h):
			return false
	return true


func _hat_doppelten(haefen: Array[int]) -> bool:
	var gesehen: Dictionary[int, bool] = {}
	for h: int in haefen:
		if gesehen.has(h):
			return true
		gesehen[h] = true
	return false


func _ist_doppelte_linie(zustand: LiniennetzZustand, besitzer: int, haefen: Array[int]) -> bool:
	var umgekehrt: Array[int] = haefen.duplicate()
	umgekehrt.reverse()
	for linie: Linie in zustand.linien():
		if not _zaehlt(linie, besitzer):
			continue
		if linie.haefen == haefen or linie.haefen == umgekehrt:
			return true
	return false


func _aktive_zahl(zustand: LiniennetzZustand, besitzer: int) -> int:
	var n: int = 0
	for linie: Linie in zustand.linien():
		if _zaehlt(linie, besitzer):
			n += 1
	return n


func _zaehlt(linie: Linie, besitzer: int) -> bool:
	return linie.besitzer == besitzer and linie.status == Linie.Status.AKTIV
