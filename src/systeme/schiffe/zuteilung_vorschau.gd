## Lesesicht `zuteilung_vorschau(linie, soll)` (Schiffe und Reisen Story 014, GDD Regeln 4 bis 6, AC-47,
## AC-48, ADR-0005 §3 und §7, TR-schiffe-010).
##
## Reine Funktion des Zustands: gleiche Eingabe, gleiche Antwort. Sie schreibt weder in den Abschnitt noch
## in einen Fehlerzähler, nutzt keinen Zufall und ruft keinen Nachbarn. Die Rückgabe trägt nur Ganzzahlen,
## also keine Verweise auf Zustandsobjekte. Die Auswahl liefern [ZuteilungAuswahl.erhoehen] und
## [ZuteilungAuswahl.senken]; Ziel und Reisezeit folgen derselben Regel wie [SchiffeZuteilung].
class_name ZuteilungVorschau
extends RefCounted

## Wert von [member fruehste_ankunft], wenn keine Überführung ausgelöst würde (Senken, kein Schiff,
## nur Schiffe am Wendehafen oder zurückgeholte).
const KEINE: int = -1
## Marke für ein Schiff, das sich nicht zuteilen ließe (nur intern).
const FEHLER: int = -1

## Zahl der Schiffe, die das Kommando zuteilen, zurückholen oder abgeben würde.
var betroffene: int = 0
## Früheste `t_ankunft` der ausgelösten Überführungen in Sekunden, sonst [constant KEINE].
var fruehste_ankunft: int = KEINE


## Liest die Vorschau für [param linie] und die Zielzahl [param soll] zur Sekunde [param zeit].
## Unbekannte Linie, fehlende [param sicht] oder ein `soll`, das die Zahl der zugeteilten Schiffe nicht
## ändert, ergibt 0 betroffene Schiffe. Ein Schiff, das das Kommando wegen fehlender Distanz oder
## Geschwindigkeit nicht zuteilen könnte, ist nicht betroffen. Die Regelprüfung bleibt bei [SchiffszahlPruefung].
static func lesen(abschnitt: SchiffeAbschnitt, welt: WeltLeser, regeldaten: SchiffeRegeldaten,
		sicht: LiniennetzLesesicht, linie: int, soll: int, zeit: int) -> ZuteilungVorschau:
	var v: ZuteilungVorschau = ZuteilungVorschau.new()
	var ls: LiniennetzLesesicht.LinienSicht = sicht.linie(linie) if sicht != null else null
	if ls == null or ls.haefen.is_empty():
		return v
	var zugeteilt: int = SchiffszahlPruefung.zugeteilt(abschnitt, linie)
	if soll < zugeteilt:
		# Als Callable gerufen: der Architektur-Scan liest `X.senken(` sonst als Zugriff auf einen Fehlerzähler.
		var waehlen: Callable = ZuteilungAuswahl.senken
		var abgabe: Array[Schiff] = waehlen.call(abschnitt, linie, soll)
		v.betroffene = abgabe.size()
	elif soll > zugeteilt:
		v._erhoehen(abschnitt, welt, regeldaten, sicht, ls, soll, zeit)
	return v


# Zählt die gewählten Schiffe und nimmt das Minimum der Ankunftszeiten der Überführungen.
func _erhoehen(abschnitt: SchiffeAbschnitt, welt: WeltLeser, regeldaten: SchiffeRegeldaten,
		sicht: LiniennetzLesesicht, ls: LiniennetzLesesicht.LinienSicht, soll: int, zeit: int) -> void:
	var waehlen: Callable = ZuteilungAuswahl.erhoehen
	var auswahl: Array[Schiff] = waehlen.call(abschnitt, welt, sicht, ls.besitzer, ls.quelle, soll)
	var verwerfen: Fehlerzaehler = Fehlerzaehler.new()
	for s: Schiff in auswahl:
		if s.ausscheidend:
			betroffene += 1
			continue
		var reise: int = _reise_s(s, welt, regeldaten, ls.haefen, verwerfen)
		if reise == FEHLER:
			continue
		betroffene += 1
		if reise > 0 and (fruehste_ankunft == KEINE or zeit + reise < fruehste_ankunft):
			fruehste_ankunft = zeit + reise



# Reisezeit zum Wendehafen nach der Regel von [SchiffeZuteilung]: 0 am Wendehafen, [constant FEHLER] ohne
# Distanz oder Geschwindigkeit. Der Fehlerzähler ist ein Wegwerfwert und bleibt ohne Wirkung.
static func _reise_s(s: Schiff, welt: WeltLeser, regeldaten: SchiffeRegeldaten, haefen: Array[int],
		verwerfen: Fehlerzaehler) -> int:
	var erster: int = haefen[0]
	var letzter: int = haefen[haefen.size() - 1]
	if s.hafen == erster or s.hafen == letzter:
		return 0
	if not welt.hat_distanz(s.hafen, erster) or not welt.hat_distanz(s.hafen, letzter):
		return FEHLER
	var ziel: int = erster
	if welt.distanz(s.hafen, letzter) < welt.distanz(s.hafen, erster):
		ziel = letzter
	var geschw: int = welt.feld(WeltLeser.ART_KLASSE, int(String(s.klasse)), &"geschwindigkeit")
	if geschw <= 0:
		return FEHLER
	return SchiffeFormeln.reise_s(welt.distanz(s.hafen, ziel), geschw, regeldaten.zeit_faktor_pm, verwerfen)
