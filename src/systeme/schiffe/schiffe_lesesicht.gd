## Lesesicht von Schiffe und Reisen (Story 030, GDD Vertrag mit dem Simulationskern, AC-46, ADR-0005 §3 und §7,
## TR-schiffe-010).
##
## Unveränderliche Sicht auf einen Snapshot: je Schiff die Felder von [SchiffSicht], je Linie
## `schiffe_zugeteilt`, je Besitzer die Flotte je Klasse und `wartezeit_kai_s`, dazu die Methode
## `zuteilung_vorschau`. Die Sicht hält nur Werte und eine private tiefe Kopie des Abschnitts; jede Rückgabe ist
## neu (Schreiben hinein ändert weder den Zustand noch eine zweite Lesung). Die Sicht ruft keinen Nachbarn und
## schreibt nichts. Sie wird nicht zwischengespeichert, der Aufrufer liest sie je Snapshot neu aus dem Register.
class_name SchiffeLesesicht
extends Lesesicht

## Zustandswerte eines Schiffs (Story 036). Gleich den Werten von [enum SchiffZustand.Wert]; fremde Systeme
## vergleichen [member SchiffSicht.zustand] damit, ohne `SchiffZustand` zu nennen (ADR-0005 §8).
const ZUSTAND_UNZUGETEILT: int = SchiffZustand.Wert.UNZUGETEILT
const ZUSTAND_UEBERFUEHRUNG: int = SchiffZustand.Wert.UEBERFUEHRUNG
const ZUSTAND_FAEHRT: int = SchiffZustand.Wert.FAEHRT
const ZUSTAND_WARTET_AUF_KAI: int = SchiffZustand.Wert.WARTET_AUF_KAI
const ZUSTAND_AM_KAI: int = SchiffZustand.Wert.AM_KAI
const ZUSTAND_WARTET_AUF_ABFAHRT: int = SchiffZustand.Wert.WARTET_AUF_ABFAHRT

## Wert eines Schiffs zum Zeitpunkt der Sicht; ohne Verweis auf das Zustandsobjekt.
class SchiffSicht:
	extends RefCounted
	var quelle: int = 0
	var besitzer: int = 0
	var klasse: StringName = &""
	var linie: int = 0
	var zustand: SchiffZustand.Wert = SchiffZustand.Wert.UNZUGETEILT
	var ausscheidend: bool = false
	## Aktueller Hafen oder Starthafen des laufenden Abschnitts.
	var hafen: int = 0
	## Hafen am Ende der laufenden Reise; bei nicht fahrenden Schiffen der aktuelle Hafen, 0 (unbekannt) wenn die
	## Linie fehlt.
	var ziel_hafen: int = 0
	var richtung: Linie.Richtung = Linie.Richtung.HIN
	var t_start: int = Linie.KEINE
	var t_ankunft: int = Linie.KEINE
	## Voraussichtliche nächste Abfahrt (GDD Lesesicht, AC-46): wartend die reservierte Zeit, Am Kai das Ende der Liegezeit,
	## im Wendehafen frühestens die nächste freie Abfahrt der neuen Richtung; sonst [constant Linie.KEINE].
	var t_abfahrt: int = Linie.KEINE
	var ladung_teu: int = 0


# Privat, nur für die Methoden der Sicht; nie nach außen gereicht.
var _abschnitt: SchiffeAbschnitt
var _welt: WeltLeser
var _regeldaten: SchiffeRegeldaten
var _liniennetz: LiniennetzLesesicht


## Baut die Sicht zur Sekunde [param zeit] ([member gueltig_ab_s]) für [param snapshot]. [param liniennetz] darf
## `null` sein (dann bleibt `ziel_hafen` fahrender Schiffe 0).
static func aufbauen(abschnitt: SchiffeAbschnitt, welt: WeltLeser, regeldaten: SchiffeRegeldaten,
		liniennetz: LiniennetzLesesicht, zeit: int, snapshot: int = -1) -> SchiffeLesesicht:
	var v: SchiffeLesesicht = SchiffeLesesicht.new()
	v.snapshot_id = snapshot
	v.gueltig_ab_s = zeit
	v._abschnitt = abschnitt.kopieren()
	v._welt = welt
	v._regeldaten = regeldaten
	v._liniennetz = liniennetz
	return v


## Alle Schiffe aufsteigend nach `quelle`, als neue Werte.
func schiffe() -> Array[SchiffSicht]:
	var r: Array[SchiffSicht] = []
	for s: Schiff in _abschnitt.schiffe():
		r.append(_sicht_von(s))
	return r


## Das Schiff [param quelle] als neuer Wert, `null` wenn es fehlt.
func schiff(quelle: int) -> SchiffSicht:
	var s: Schiff = _abschnitt.schiff(quelle)
	return _sicht_von(s) if s != null else null


## Wahr, wenn das Schiff [param schiff] (`quelle`) am Kai liegt; falsch für ein fehlendes Schiff.
func am_kai(schiff: int) -> bool:
	var s: Schiff = _abschnitt.schiff(schiff)
	return s != null and SchiffZustand.hat_kai(s.zustand)


## Lösch-Menge des Schiffs [param schiff] (`quelle`) an [param hafen] in TEU: Summe der Posten mit Ausstieg dort; 0 für ein
## fehlendes Schiff. Engpass ordnet damit `wenig_arbeit` (Engpass Regel 7, Story engpass/038).
func loesch_menge(schiff: int, hafen: int) -> int:
	var s: Schiff = _abschnitt.schiff(schiff)
	var summe: int = 0
	if s != null:
		for p: Posten in s.posten:
			if p.ausstieg_hafen == hafen:
				summe += p.menge_teu
	return summe


## Zahl der Schiffe von [param linie]; ausscheidende zählen nicht (GDD Regel 4).
func schiffe_zugeteilt(linie: int) -> int:
	return SchiffszahlPruefung.zugeteilt(_abschnitt, linie)


## Geplante Liegezeit `halt_s` der Bezugsklasse von [param linie] in Sekunden (GDD Formulas `halt_s`, „Bezugsklasse“);
## ohne zugeteilte Schiffe die des Küstenfrachters, 0 ohne Klasse in den Weltdaten. Engpass rechnet damit `kai_last_pm`.
func halt_plan_s(linie: int) -> int:
	var zugeteilt: Dictionary[int, int] = Bezugsklasse.zaehlen(_abschnitt.schiffe(), linie,
			func(klasse: StringName) -> int: return int(String(klasse)))
	var klasse: int = Bezugsklasse.bestimmen(_welt, zugeteilt)
	if klasse == Bezugsklasse.KEINE:
		return 0
	# Wegwerfzähler: Lesen ändert den Fehlerzähler des Kerns nicht.
	return SchiffeFormeln.halt_s(_welt.feld(WeltLeser.ART_KLASSE, klasse, &"kapazitaet"), _regeldaten.fuell_plan_pm,
			_regeldaten.grund_s, _regeldaten.je_teu_s, Fehlerzaehler.new())


## Zahl der Schiffe je Linie wie [method schiffe_zugeteilt], in einem Durchgang; eine Linie ohne Schiff fehlt. Neue Kopie.
func zugeteilt_je_linie() -> Dictionary[int, int]:
	return SchiffszahlPruefung.zugeteilt_je_linie(_abschnitt)


## Flotte von [param besitzer]: `klasse` (StringName) auf Zahl der Schiffe, alle Zustände. Neue Kopie.
func flotte(besitzer: int) -> Dictionary:
	var r: Dictionary = {}
	for s: Schiff in _abschnitt.schiffe():
		if s.besitzer == besitzer:
			r[s.klasse] = int(r.get(s.klasse, 0)) + 1
	return r


## `wartezeit_kai_s` des [param besitzer] zur Zeit der Sicht (GDD Regel 20); 0 ohne Zähler.
func wartezeit_kai_s(besitzer: int) -> int:
	return WartezeitZaehler.wartezeit_kai_s(_abschnitt, besitzer, gueltig_ab_s)


## Was `schiffszahl_setzen(linie, soll)` auslösen würde (GDD Regeln 4 bis 6), zur Zeit der Sicht.
func zuteilung_vorschau(linie: int, soll: int) -> ZuteilungVorschau:
	return ZuteilungVorschau.lesen(_abschnitt, _welt, _regeldaten, _liniennetz, linie, soll, gueltig_ab_s)


func _sicht_von(s: Schiff) -> SchiffSicht:
	var v: SchiffSicht = SchiffSicht.new()
	v.quelle = s.quelle
	v.besitzer = s.besitzer
	v.klasse = s.klasse
	v.linie = s.linie
	v.zustand = s.zustand
	v.ausscheidend = s.ausscheidend
	v.hafen = s.hafen
	v.richtung = s.richtung
	v.t_start = s.t_start
	v.t_ankunft = s.t_ankunft
	v.t_abfahrt = _t_abfahrt(s)
	v.ladung_teu = s.ladung_teu()
	v.ziel_hafen = _ziel_hafen(s)
	return v


# Voraussichtliche nächste Abfahrt. Am Kai trägt der Zustand nur das Ende der Liegezeit; im Wendehafen reserviert
# [SchiffeLiegezeitEnde] erst dann nach dem Takt der neuen Richtung, die Sicht rechnet das mit `frei_ab_*` voraus.
func _t_abfahrt(s: Schiff) -> int:
	if s.zustand == SchiffZustand.Wert.WARTET_AUF_ABFAHRT:
		return s.t_abfahrt
	if s.zustand != SchiffZustand.Wert.AM_KAI or s.ausscheidend or s.t_abfahrt == Schiff.KEINE_ZEIT:
		return Linie.KEINE
	var ls: LiniennetzLesesicht.LinienSicht = _liniennetz.linie(s.linie) if _liniennetz != null else null
	if ls == null:
		return s.t_abfahrt
	if s.abschnitt == ls.haefen.size() - 1:
		return maxi(s.t_abfahrt, ls.frei_ab_zurueck)
	if s.abschnitt == 0:
		return maxi(s.t_abfahrt, ls.frei_ab_hin)
	return s.t_abfahrt


# Hafen am Ende der laufenden Reise nach der Regel von SchiffeAnkunft: Überführung zum Wendehafen in
# Fahrtrichtung, Fahrt zum nächsten Abschnitt; sonst der aktuelle Hafen.
func _ziel_hafen(s: Schiff) -> int:
	if s.zustand != SchiffZustand.Wert.UEBERFUEHRUNG and s.zustand != SchiffZustand.Wert.FAEHRT:
		return s.hafen
	var ls: LiniennetzLesesicht.LinienSicht = _liniennetz.linie(s.linie) if _liniennetz != null else null
	if ls == null or ls.haefen.is_empty():
		return 0
	var hin: bool = s.richtung == Linie.Richtung.HIN
	var index: int = 0
	if s.zustand == SchiffZustand.Wert.UEBERFUEHRUNG:
		index = ls.haefen.size() - 1 if hin else 0
	else:
		index = s.abschnitt + 1 if hin else s.abschnitt - 1
	return ls.haefen[index] if index >= 0 and index < ls.haefen.size() else 0
