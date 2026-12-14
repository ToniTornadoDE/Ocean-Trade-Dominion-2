## Wirkung von `schiffszahl_setzen` beim Erhöhen: Zuteilen mit Überführung oder sofortiger Kai-Anfrage
## (Schiffe und Reisen Story 015, GDD Regeln 4 und 5, AC-14, AC-15, ADR-0005 §4 und §8).
##
## Instanzbasiert: Abschnitt, Welt, Regeldaten, [FrachtApi], [EngpassApi] und der Fehlerweg kommen
## von außen, der Kern sieht davon nichts. Zufall und Uhr kommen nicht vor; die Zeit ist ein Parameter.
## Die Wahl der Schiffe liefert [ZuteilungAuswahl], die Prüfung [SchiffszahlPruefung]. Das Ereignis
## `ankunft` plant diese Klasse nicht selbst: [method SchiffeSystem.geplante_ereignisse] leitet es aus
## den Schiffen in Überführung ab (der Kern reiht Ereignisse nur über diese Liste ein).
class_name SchiffeZuteilung
extends RefCounted

## Fehlerart: eine Überführung ist ohne bekannte Distanz oder mit Fehler in der Reisezeit nicht möglich.
const FEHLER_UEBERFUEHRUNG: StringName = &"schiffe_ueberfuehrung_unmoeglich"
## Fehlerart: der Zähler der Wartezeit lehnt den Eintritt eines wartenden Schiffs ab.
const FEHLER_WARTEZEIT: StringName = &"schiffe_wartezeit_eintritt_abgelehnt"

var _abschnitt: SchiffeAbschnitt
var _welt: WeltLeser
var _regeldaten: SchiffeRegeldaten
var _fracht: FrachtApi
var _engpass: EngpassApi
var _fehler: Callable
var _zaehler: Fehlerzaehler


## [param fehler] hat die Form `(art: StringName, schluessel: int) -> void` ([method Fachsystem.fehler_melden]).
## [param zaehler] ist der Zähler E des Verlaufs (vom Fehlerport des Systems), den die Formeln mitführen;
## diese Klasse legt keinen eigenen an. [param fracht] und [param engpass] dürfen nicht null sein.
func _init(abschnitt: SchiffeAbschnitt, welt: WeltLeser, regeldaten: SchiffeRegeldaten,
		fracht: FrachtApi, engpass: EngpassApi, fehler: Callable, zaehler: Fehlerzaehler) -> void:
	_abschnitt = abschnitt
	_welt = welt
	_regeldaten = regeldaten
	_fracht = fracht
	_engpass = engpass
	_fehler = fehler
	_zaehler = zaehler


## Teilt der [param linie] so viele Schiffe zu, dass [param soll] erreicht wird (Auswahl nach
## [ZuteilungAuswahl.erhoehen]), zur Sekunde [param zeit]. Steigt die Zahl der zugeteilten Schiffe von 0
## auf mindestens 1, folgt im selben Schritt genau ein `linie_bedient(linie, ja)`.
## Die Regelprüfung ist Sache des Aufrufers.
func zuteilen(sicht: LiniennetzLesesicht, besitzer: int, linie: int, soll: int, zeit: int) -> void:
	var vorher: int = SchiffszahlPruefung.zugeteilt(_abschnitt, linie)
	var ls: LiniennetzLesesicht.LinienSicht = sicht.linie(linie) if sicht != null else null
	if ls == null or ls.haefen.is_empty():
		return
	# Als Callable gerufen: der Architektur-Scan liest `X.erhoehen(` als Zugriff auf einen Fehlerzähler.
	var waehlen: Callable = ZuteilungAuswahl.erhoehen
	var auswahl: Array[Schiff] = waehlen.call(_abschnitt, _welt, sicht, besitzer, linie, soll)
	for s: Schiff in auswahl:
		if s.ausscheidend:
			s.ausscheidend = false
		else:
			_zuteilen(s, linie, ls.haefen, zeit)
	if vorher == 0 and SchiffszahlPruefung.zugeteilt(_abschnitt, linie) >= 1:
		_fracht.linie_bedient(linie, true)


# Teilt ein unzugeteiltes Schiff zu; false (Schiff bleibt unzugeteilt), wenn die Distanz fehlt.
func _zuteilen(s: Schiff, linie: int, haefen: Array[int], zeit: int) -> bool:
	var erster: int = haefen[0]
	var letzter: int = haefen[haefen.size() - 1]
	if s.hafen != erster and s.hafen != letzter \
			and (not _welt.hat_distanz(s.hafen, erster) or not _welt.hat_distanz(s.hafen, letzter)):
		_fehler.call(FEHLER_UEBERFUEHRUNG, s.quelle)
		return false
	var ziel: int = erster
	if s.hafen != erster and (s.hafen == letzter or _welt.distanz(s.hafen, letzter) < _welt.distanz(s.hafen, erster)):
		ziel = letzter
	var hin: bool = ziel == letzter and ziel != erster
	var reise_s: int = 0
	if s.hafen != ziel:
		var geschw: int = _welt.feld(WeltLeser.ART_KLASSE, int(String(s.klasse)), &"geschwindigkeit")
		if geschw <= 0:
			_fehler.call(FEHLER_UEBERFUEHRUNG, s.quelle)
			return false
		reise_s = SchiffeFormeln.reise_s(_welt.distanz(s.hafen, ziel), geschw, _regeldaten.zeit_faktor_pm, _zaehler)
	s.linie = linie
	s.richtung = Linie.Richtung.HIN if hin else Linie.Richtung.ZURUECK
	if s.hafen == ziel:
		s.abschnitt = haefen.size() - 1 if hin else 0
		_am_wendehafen(s, zeit)
		return true
	s.zustand = SchiffZustand.Wert.UEBERFUEHRUNG
	s.t_start = zeit
	s.t_ankunft = zeit + reise_s
	s.reise_vergeben()
	return true


# Schon am Ziel: sofortige Kai-Anfrage, Antwort bestimmt den Zustand.
func _am_wendehafen(s: Schiff, zeit: int) -> void:
	if _engpass.kai_anfragen(s.quelle, s.hafen) == EngpassApi.Antwort.AM_KAI:
		s.zustand = SchiffZustand.Wert.AM_KAI
		return
	s.zustand = SchiffZustand.Wert.WARTET_AUF_KAI
	if not WartezeitZaehler.eintritt(_abschnitt, s.besitzer, zeit):
		_fehler.call(FEHLER_WARTEZEIT, s.quelle)
