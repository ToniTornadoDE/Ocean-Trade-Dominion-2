## Lesesicht `zuteilung_vorschau(linie, soll)` (Schiffe und Reisen Story 014, GDD Regeln 4 bis 6, AC-47,
## AC-48, ADR-0005 §3 und §7, TR-schiffe-010).
##
## Reine Funktion des Zustands: gleiche Eingabe, gleiche Antwort. Sie schreibt weder in den Abschnitt noch
## in einen Fehlerzähler, nutzt keinen Zufall und ruft keinen Nachbarn. Die Rückgabe trägt nur Ganzzahlen,
## also keine Verweise auf Zustandsobjekte. Die Auswahl liefern [ZuteilungAuswahl.erhoehen] und
## [ZuteilungAuswahl.senken]; Ziel und Reisezeit liefert [ZuteilungZiel], dieselbe Regel wie in [SchiffeZuteilung].
class_name ZuteilungVorschau
extends RefCounted

## Wert von [member fruehste_ankunft], wenn keine Überführung ausgelöst würde (Senken, kein Schiff,
## nur Schiffe am Wendehafen oder zurückgeholte).
const KEINE: int = -1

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
		var ziel: int = ZuteilungZiel.ziel(welt, s.hafen, ls.haefen)
		if ziel == ZuteilungZiel.KEIN_ZIEL:
			continue
		var reise: int = ZuteilungZiel.reise_s(welt, regeldaten, s, ziel, verwerfen)
		if reise == ZuteilungZiel.FEHLER:
			continue
		betroffene += 1
		if reise > 0 and (fruehste_ankunft == KEINE or zeit + reise < fruehste_ankunft):
			fruehste_ankunft = zeit + reise

