## Prüfkette von `schiffszahl_setzen` (Schiffe und Reisen Story 011, GDD Regeln 3 und 4, AC-9 bis AC-11,
## ADR-0005 §4, TR-schiffe-004).
##
## Die Prüfung ist wirkungsfrei und liefert den ersten Grund in der Reihenfolge `linie_unbekannt`,
## `nicht_besitzer`, `linie_aufgeloest`, `soll_ungueltig`, `soll_unveraendert`, `zu_wenig_schiffe`; bei
## Annahme ist der Grund leer. Die Linie kennt die Prüfung nur über die [LiniennetzLesesicht] (bekannt,
## Besitzer, Status); es gibt keine Teilzuteilung. Die Kommandoart steht nur als Name im Code.
class_name SchiffszahlPruefung
extends RefCounted

## Ablehnungsgrund: die Linie steht nicht in der Lesesicht des Liniennetzes.
const GRUND_LINIE_UNBEKANNT: StringName = &"linie_unbekannt"
## Ablehnungsgrund: die Linie gehört einem anderen Besitzer.
const GRUND_NICHT_BESITZER: StringName = &"nicht_besitzer"
## Ablehnungsgrund: die Linie ist aufgelöst.
const GRUND_LINIE_AUFGELOEST: StringName = &"linie_aufgeloest"
## Ablehnungsgrund: `soll` liegt unter 0 oder über `flotte_max`.
const GRUND_SOLL_UNGUELTIG: StringName = &"soll_ungueltig"
## Ablehnungsgrund: `soll` gleicht der Zahl der zugeteilten Schiffe.
const GRUND_SOLL_UNVERAENDERT: StringName = &"soll_unveraendert"
## Ablehnungsgrund: unzugeteilte und ausscheidende Schiffe reichen für `soll` nicht.
const GRUND_ZU_WENIG_SCHIFFE: StringName = &"zu_wenig_schiffe"


## Zahl der zugeteilten Schiffe von [param linie]; ausscheidende zählen nicht (GDD Regel 4).
static func zugeteilt(abschnitt: SchiffeAbschnitt, linie: int) -> int:
	var n: int = 0
	for s: Schiff in abschnitt.schiffe():
		if s.linie == linie and not s.ausscheidend:
			n += 1
	return n


## Dieselbe Zahl für alle Linien in einem Durchgang; eine Linie ohne zugeteiltes Schiff fehlt.
static func zugeteilt_je_linie(abschnitt: SchiffeAbschnitt) -> Dictionary[int, int]:
	var r: Dictionary[int, int] = {}
	for s: Schiff in abschnitt.schiffe():
		if s.linie != Schiff.KEINE_LINIE and not s.ausscheidend:
			r[s.linie] = r.get(s.linie, 0) + 1
	return r


## Der erste Grund der Kette, sonst `&""`. [param sicht] darf `null` sein (keine Lesesicht
## verdrahtet): dann ist die Linie unbekannt. Ohne Wirkung auf [param abschnitt].
static func pruefen(abschnitt: SchiffeAbschnitt, regeldaten: SchiffeRegeldaten, sicht: LiniennetzLesesicht,
		besitzer: int, linie: int, soll: int) -> StringName:
	var ls: LiniennetzLesesicht.LinienSicht = sicht.linie(linie) if sicht != null else null
	if ls == null:
		return GRUND_LINIE_UNBEKANNT
	if ls.besitzer != besitzer:
		return GRUND_NICHT_BESITZER
	if ls.status == Linie.Status.AUFGELOEST:
		return GRUND_LINIE_AUFGELOEST
	if soll < 0 or soll > regeldaten.flotte_max:
		return GRUND_SOLL_UNGUELTIG
	var aktuell: int = 0
	var verfuegbar: int = 0
	for s: Schiff in abschnitt.schiffe():
		if s.besitzer == besitzer and s.linie == Schiff.KEINE_LINIE:
			verfuegbar += 1
		elif s.linie == linie:
			if s.ausscheidend:
				verfuegbar += 1
			else:
				aktuell += 1
	if soll == aktuell:
		return GRUND_SOLL_UNVERAENDERT
	if soll > aktuell + verfuegbar:
		return GRUND_ZU_WENIG_SCHIFFE
	return &""
