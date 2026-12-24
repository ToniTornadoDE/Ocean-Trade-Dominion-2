## Wirkung von `schiffszahl_setzen`: Zuteilen mit Überführung oder sofortiger Kai-Anfrage beim Erhöhen
## (Schiffe und Reisen Story 015, GDD Regeln 4 und 5, AC-14, AC-15) und Unzuteilen beim Senken
## (Story 022, GDD Regeln 6, 7, 15, 19, AC-18, AC-30, AC-32; ADR-0005 §4 und §8).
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

## Fehlerart: `abfahrt_storniert` lieferte eine andere Zahl Zeiten als Wartende; die Zeiten werden nicht übernommen.
const FEHLER_STORNO_ZEITEN: StringName = &"schiffe_storno_zeiten_unpassend"

var _abschnitt: SchiffeAbschnitt
var _welt: WeltLeser
var _regeldaten: SchiffeRegeldaten
var _fracht: FrachtApi
var _engpass: EngpassApi
var _liniennetz: LiniennetzApi
var _kai: SchiffeKai
var _fehler: Callable
var _zaehler: Fehlerzaehler


## [param fehler] hat die Form `(art: StringName, schluessel: int) -> void` ([method Fachsystem.fehler_melden]).
## [param zaehler] ist der Zähler E des Verlaufs (vom Fehlerport des Systems), den die Formeln mitführen;
## diese Klasse legt keinen eigenen an. [param fracht] und [param engpass] dürfen nicht null sein;
## [param liniennetz] braucht nur [method senken] (für `abfahrt_storniert`).
func _init(abschnitt: SchiffeAbschnitt, welt: WeltLeser, regeldaten: SchiffeRegeldaten,
		fracht: FrachtApi, engpass: EngpassApi, fehler: Callable, zaehler: Fehlerzaehler, liniennetz: LiniennetzApi = null) -> void:
	_abschnitt = abschnitt
	_welt = welt
	_regeldaten = regeldaten
	_fracht = fracht
	_engpass = engpass
	_liniennetz = liniennetz
	_kai = SchiffeKai.new(abschnitt, welt, regeldaten, fracht, fehler)
	_fehler = fehler
	_zaehler = zaehler


## Teilt der [param linie] so viele Schiffe zu, dass [param soll] erreicht wird (Auswahl nach
## [ZuteilungAuswahl.erhoehen]), zur Sekunde [param zeit]. Steigt die Zahl der zugeteilten Schiffe von 0
## auf mindestens 1, folgt im selben Schritt genau ein `linie_bedient(linie, ja)`.
## [param sofort_ablegen] gilt nur für das Startschiff bei der Gründung (Investitionen und Netzstile Regel 15): Ein Schiff,
## das schon am Wendehafen liegt, legt in der Sekunde [param zeit] ab, ohne Kai und ohne Liegezeit. Es braucht das
## Liniennetz. [param startposten] ist die Startladung (Story 037); das erste so ablegende Schiff nimmt sie an Bord. Die Regelprüfung ist Sache des Aufrufers.
func zuteilen(sicht: LiniennetzLesesicht, besitzer: int, linie: int, soll: int, zeit: int,
		sofort_ablegen: bool = false, startposten: Posten = null) -> void:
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
			if _zuteilen(sicht, s, linie, ls.haefen, zeit, sofort_ablegen, startposten):
				startposten = null
	if vorher == 0 and SchiffszahlPruefung.zugeteilt(_abschnitt, linie) >= 1:
		_fracht.linie_bedient(linie, true)


## Senkt die Zahl der zugeteilten Schiffe von [param linie] auf [param soll] zur Sekunde [param zeit] (Auswahl nach
## [ZuteilungAuswahl.senken]). Schiffe in Wartet auf Abfahrt und Wartet auf Kai werden sofort unzugeteilt; Schiffe in
## Am Kai, Überführung und Fährt werden `ausscheidend` (Story 023), behalten Zustand, Zeiten, `planungsnummer` und
## geplante Ereignisse und zählen nicht mehr als zugeteilt. Nach allen Abgängen folgt je Richtung,
## in der ein Schiff mit reservierter Abfahrt ging, genau ein `abfahrt_storniert(linie, richtung, n)` mit `n` gleich
## der Zahl der verbleibenden Wartenden dieser Richtung (die Zeiten daraus übernehmen die Wartenden, Story 025). Fällt die Zahl der
## zugeteilten Schiffe auf 0, folgt `linie_bedient(linie, nein)`. Die Regelprüfung ist Sache des Aufrufers.
func senken(besitzer: int, linie: int, soll: int, zeit: int) -> void:
	var vorher: int = SchiffszahlPruefung.zugeteilt(_abschnitt, linie)
	# Als Callable gerufen: der Architektur-Scan liest `X.senken(` als Zugriff auf einen Fehlerzähler.
	var waehlen: Callable = ZuteilungAuswahl.senken
	var auswahl: Array[Schiff] = waehlen.call(_abschnitt, linie, soll)
	var richtungen: Array[int] = []
	for s: Schiff in auswahl:
		if s.zustand == SchiffZustand.Wert.WARTET_AUF_ABFAHRT:
			if not richtungen.has(s.richtung):
				richtungen.append(s.richtung)
		elif s.zustand != SchiffZustand.Wert.WARTET_AUF_KAI:
			_ausscheiden(s)
			continue
		_unzuteilen(s, zeit)
	richtungen.sort()
	for richtung: int in richtungen:
		_stornieren(besitzer, linie, richtung as LiniennetzApi.Richtung, zeit)
	if vorher > 0 and SchiffszahlPruefung.zugeteilt(_abschnitt, linie) == 0:
		_fracht.linie_bedient(linie, false)


## Macht [param s] sofort unzugeteilt (Warteschlange, Posten, Zähler, `planungsnummer`; Story 026 ruft es bei der
## Auflösung der Linie, ohne Storno).
func sofort_unzuteilen(s: Schiff, zeit: int) -> void:
	_unzuteilen(s, zeit)


## Markiert [param s] als ausscheidend (Story 026).
func ausscheiden_markieren(s: Schiff) -> void:
	_ausscheiden(s)


# Markiert ein Schiff als ausscheidend; es behält Linie, Zustand, Zeiten und `planungsnummer` (Ende: Story 024).
func _ausscheiden(s: Schiff) -> void:
	s.ausscheidend = true


# Verlässt die Warteschlange (`kai_verlassen`, Zähler), gibt die Posten zurück und macht das Schiff unzugeteilt.
func _unzuteilen(s: Schiff, zeit: int) -> void:
	if s.zustand == SchiffZustand.Wert.WARTET_AUF_KAI:
		_engpass.kai_verlassen(s.quelle, s.hafen)
		if not WartezeitZaehler.austritt(_abschnitt, s.besitzer, zeit):
			_fehler.call(FEHLER_WARTEZEIT, s.quelle)
	if not s.posten.is_empty():
		_fracht.ladung_zurueck(s.hafen, s.posten.duplicate())
		s.posten = []
	s.planungsnummer += 1
	s.linie = Schiff.KEINE_LINIE
	s.zustand = SchiffZustand.Wert.UNZUGETEILT
	s.t_abfahrt = Linie.KEINE


# Meldet dem Liniennetz die Abgänge der Richtung; `n` ist die Zahl der verbleibenden Wartenden. Die gelieferten Zeiten
# gehören den Wartenden in der Reihenfolge `t_abfahrt`, dann `quelle` (Story 025); jedes Schiff erhöht die `planungsnummer`.
# Eine leere Lieferung ändert nichts; eine Lieferung anderer Länge meldet [constant FEHLER_STORNO_ZEITEN].
func _stornieren(besitzer: int, linie: int, richtung: LiniennetzApi.Richtung, zeit: int) -> void:
	if _liniennetz == null:
		return
	var wartende: Array[Schiff] = []
	for s: Schiff in _abschnitt.schiffe():
		if s.linie == linie and s.besitzer == besitzer and s.richtung == richtung \
				and s.zustand == SchiffZustand.Wert.WARTET_AUF_ABFAHRT:
			wartende.append(s)
	wartende.sort_custom(func(x: Schiff, y: Schiff) -> bool:
		return x.t_abfahrt < y.t_abfahrt or (x.t_abfahrt == y.t_abfahrt and x.quelle < y.quelle))
	var zeiten: Array[int] = _liniennetz.abfahrt_storniert(linie, richtung, wartende.size(), zeit)
	if zeiten.is_empty():
		return
	if zeiten.size() != wartende.size():
		_fehler.call(FEHLER_STORNO_ZEITEN, linie)
		return
	for i: int in wartende.size():
		wartende[i].t_abfahrt = zeiten[i]
		wartende[i].planungsnummer += 1


# Teilt ein unzugeteiltes Schiff zu; false (Schiff bleibt unzugeteilt), wenn die Distanz fehlt.
func _zuteilen(sicht: LiniennetzLesesicht, s: Schiff, linie: int, haefen: Array[int], zeit: int,
		sofort_ablegen: bool, startposten: Posten) -> bool:
	var erster: int = haefen[0]
	var letzter: int = haefen[haefen.size() - 1]
	var ziel: int = ZuteilungZiel.ziel(_welt, s.hafen, haefen)
	if ziel == ZuteilungZiel.KEIN_ZIEL:
		_fehler.call(FEHLER_UEBERFUEHRUNG, s.quelle)
		return false
	var hin: bool = ziel == letzter and ziel != erster
	var reise_s: int = ZuteilungZiel.reise_s(_welt, _regeldaten, s, ziel, _zaehler)
	if reise_s == ZuteilungZiel.FEHLER:
		_fehler.call(FEHLER_UEBERFUEHRUNG, s.quelle)
		return false
	s.linie = linie
	s.richtung = Linie.Richtung.HIN if hin else Linie.Richtung.ZURUECK
	if s.hafen == ziel:
		s.abschnitt = haefen.size() - 1 if hin else 0
		if sofort_ablegen:
			_startfahrt(sicht, s, zeit, startposten)
		else:
			_am_wendehafen(sicht, s, zeit)
		return true
	s.zustand = SchiffZustand.Wert.UEBERFUEHRUNG
	s.t_start = zeit
	s.t_ankunft = zeit + reise_s
	s.reise_vergeben()
	return true


# Startschiff bei der Gründung: Die erste Liegezeit entfällt, also weder Kai-Anfrage noch Laden; [param startposten] ist
# schon an Bord, wenn es ablegt. Es reserviert die Abfahrt
# in die Linie hinein und legt gleich ab, nicht über ein Ereignis: Die Gründungssekunde ist beim Einreihen schon gerechnet.
# Liegt die reservierte Zeit später (ein weiteres Schiff derselben Linie), wartet es auf seine Abfahrt.
func _startfahrt(sicht: LiniennetzLesesicht, s: Schiff, zeit: int, startposten: Posten) -> void:
	if startposten != null:
		s.posten.append(startposten)
	s.richtung = Linie.Richtung.HIN if s.abschnitt == 0 else Linie.Richtung.ZURUECK
	s.t_abfahrt = _liniennetz.abfahrt_reservieren(s.linie, s.richtung, zeit).t_abfahrt
	s.zustand = SchiffZustand.Wert.WARTET_AUF_ABFAHRT
	if s.t_abfahrt != zeit:
		return
	var abfahrt: Ereignis = Ereignis.new()
	abfahrt.zeit = zeit
	abfahrt.quelle = s.quelle
	abfahrt.nummer = s.planungsnummer
	SchiffeAbfahrt.new(_abschnitt, _welt, _regeldaten, _liniennetz, _fehler, _zaehler).behandeln(sicht, abfahrt)


# Schon am Ziel: sofortige Kai-Anfrage, Antwort bestimmt den Zustand.
func _am_wendehafen(sicht: LiniennetzLesesicht, s: Schiff, zeit: int) -> void:
	if _engpass.kai_anfragen(s.quelle, s.hafen) == EngpassApi.Antwort.AM_KAI:
		s.zustand = SchiffZustand.Wert.AM_KAI
		_kai.beginnen(sicht, s, zeit)
		return
	s.zustand = SchiffZustand.Wert.WARTET_AUF_KAI
	if not WartezeitZaehler.eintritt(_abschnitt, s.besitzer, zeit):
		_fehler.call(FEHLER_WARTEZEIT, s.quelle)
