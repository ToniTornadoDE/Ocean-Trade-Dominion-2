## Eingriffssätze der Test-Messung (GDD `test-messung.md` Regeln 5 bis 7, Edge Cases „Übernahme“; ADR-0007 §4;
## ADR-0005 §7).
##
## Die Messung liest den Nachweis nur über seine Lesesicht ([NachweisLesesicht]) und die Prognose-Ablage nur über das
## Flag „vollständig“ je Eingriffs-ID ([param vollstaendig] im Konstruktor). Sie rechnet keine eigene Prognose-Stufe und
## sendet nie Kommandos. Statt auf ein Signal „Bereit“ zu warten, liest der Host die Sicht ([method lesesicht_pruefen]):
## Jedes gehaltene Fenster mit freien Ergebnissen in den Zuständen Bereit, Gesehen oder Im Logbuch wird übernommen, in
## Log-Reihenfolge. Das deckt das erste Bereit und die Übernahme nach dem Laden ab; eine ID ≤ `letzte_id` wird
## übersprungen (Regel 6), auch nach dem Neuladen. Die Zeile „Rest“ und Zeilen ohne Eingriffs-ID erzeugen nie einen
## Satz (KI-Kommandos tragen ID 0).
##
## Status 3 (Regel 7): Hat der Spieler im selben Fenster nach dem Eingriff einen Kauf angenommen, bekommt ein sonst
## bewerteter Eingriff Status 3. Das Log liest die Messung nur über [method LesesichtPort.log_lesen] in Blöcken von
## [constant LOG_BLOCK] ab dem ersten Eintrag des Fensters (gefunden per Suche über die Spielzeit), nie als ganze Kopie.
class_name MessungEingriffe
extends RefCounted

## Vergleichscode des Nachweises für „ohne Prognose“.
const VERGLEICH_OHNE_PROGNOSE: int = 9
## Kommandoarten, die als Kauf gelten (Regel 7).
const KAUFARTEN: Array[StringName] = [&"schiff_kaufen", &"linie_kaufen", &"kai_kaufen", &"region_erschliessen",
		&"linie_aufloesen"]
## Einträge je Aufruf von `log_lesen`.
const LOG_BLOCK: int = 64

var _quelle: MessungQuelle = null
var _build_kennung: Callable = Callable()
var _vollstaendig: Callable = Callable()
var _log_lesen: Callable = Callable()


## [param build_kennung]: `func() -> String` (Versionstext des laufenden Builds, vom Host);
## [param vollstaendig]: `func(eingriffs_id: int) -> int` (1, wenn der Ablage-Eintrag vollständig ist, sonst 0);
## [param log_lesen]: `func(ab_index: int, max_n: int) -> Array[LogEintrag]` ([method LesesichtPort.log_lesen]); ohne
## ihn gibt es keinen Status 3.
func _init(quelle: MessungQuelle, build_kennung: Callable, vollstaendig: Callable,
		log_lesen: Callable = Callable()) -> void:
	_quelle = quelle
	_build_kennung = build_kennung
	_vollstaendig = vollstaendig
	_log_lesen = log_lesen


## Übernimmt alle neuen Eingriffe aus den fertigen Fenstern von [param sicht]. Gibt die Zahl der behandelten IDs zurück
## (übernommen oder verworfen); im Zustand Aus 0.
func lesesicht_pruefen(sicht: NachweisLesesicht) -> int:
	var neue: Array[NachweisLesesicht.Zeile] = []
	var mit_kauf: Dictionary = {}
	var letzte: int = _quelle.stand().letzte_id
	for f: NachweisLesesicht.FensterSicht in sicht.fenster:
		if not _fertig(f):
			continue
		var vorher: int = neue.size()
		for z: NachweisLesesicht.Zeile in f.zeilen:
			if z.art == NachweisLesesicht.ART_REST or z.eingriff_id <= letzte:
				continue
			neue.append(z)
			letzte = z.eingriff_id
		if neue.size() > vorher and _log_lesen.is_valid():
			_kaeufe_markieren(f, neue.slice(vorher), mit_kauf)
	if neue.is_empty():
		return 0
	var kennung: String = _build_kennung.call() as String
	var g: MessungGrenzen = _quelle.grenzen()
	var ok: bool = _quelle.aendern(func(s: MessungStand) -> void:
		var build: int = s.build_index(kennung, g.builds_max)
		for z: NachweisLesesicht.Zeile in neue:
			s.letzte_id = z.eingriff_id
			var art: int = MessungStand.ARTEN.find(z.art)
			if art < 0:
				continue
			s.eingriff_aufnehmen(_satz(z, art, build, mit_kauf.has(z.eingriff_id)), g))
	return neue.size() if ok else 0


func _fertig(f: NachweisLesesicht.FensterSicht) -> bool:
	return f.ergebnisse_da and f.zustand in [NachweisZustand.Wert.BEREIT, NachweisZustand.Wert.GESEHEN,
			NachweisZustand.Wert.IM_LOGBUCH]


func _satz(z: NachweisLesesicht.Zeile, art: int, build: int, kauf: bool) -> MessungStand.EingriffsSatz:
	var e: MessungStand.EingriffsSatz = MessungStand.EingriffsSatz.new(z.eingriff_id, art)
	e.status = _status(z)
	if kauf and e.status == MessungStand.STATUS_BEWERTET:
		e.status = MessungStand.STATUS_MIT_KAUF
	if e.status == MessungStand.STATUS_BEWERTET or e.status == MessungStand.STATUS_MIT_KAUF:
		e.sp = z.sp
		e.se = z.se
		e.vergleich = z.vergleich
		e.abstand = z.abstand
	e.vollstaendig = _vollstaendig.call(z.eingriff_id) as int
	e.build = build
	return e


# Status nach Regeln 5 und 7: „nicht ermittelt“ vor „ohne Prognose“.
func _status(z: NachweisLesesicht.Zeile) -> int:
	if not z.ermittelt:
		return MessungStand.STATUS_NICHT_ERMITTELT
	if z.vergleich == VERGLEICH_OHNE_PROGNOSE or not z.abstand_da:
		return MessungStand.STATUS_OHNE_PROGNOSE
	return MessungStand.STATUS_BEWERTET


# Trägt in [param mit_kauf] die IDs aus [param zeilen] ein, nach denen der Spieler im Fenster [param f] einen Kauf
# angenommen hat (Log-Reihenfolge, derselbe Besitzer, vor dem Fensterende).
func _kaeufe_markieren(f: NachweisLesesicht.FensterSicht, zeilen: Array[NachweisLesesicht.Zeile],
		mit_kauf: Dictionary) -> void:
	var gesucht: Dictionary = {}
	for z: NachweisLesesicht.Zeile in zeilen:
		gesucht[z.eingriff_id] = true
	var ende: int = f.beginn_s + f.laenge_s if f.laenge_s > 0 else -1
	# Eingriffs-ID -> [Log-Index, Besitzer] der gesuchten Eingriffe, die schon gelesen sind.
	var offen: Dictionary = {}
	var i: int = _erster_index_ab(f.beginn_s)
	while true:
		var block: Array[LogEintrag] = _log_lesen.call(i, LOG_BLOCK)
		for e: LogEintrag in block:
			if ende >= 0 and e.zeit >= ende:
				return
			if e.art in KAUFARTEN:
				for id: int in offen.keys():
					if (offen[id] as Array)[1] == e.besitzer:
						mit_kauf[id] = true
						offen.erase(id)
			if gesucht.has(e.eingriff_id) and not mit_kauf.has(e.eingriff_id):
				offen[e.eingriff_id] = [e.log_index, e.besitzer]
		if block.size() < LOG_BLOCK:
			return
		i += block.size()


# Erster Log-Index mit Spielzeit ≥ [param t] (die Spielzeit im Log steigt nicht ab); die Größe des Logs findet eine
# Verdopplung, den Index eine Halbierung, je Schritt ein Eintrag.
func _erster_index_ab(t: int) -> int:
	var hoch: int = 1
	while _eintrag(hoch - 1) != null and (_eintrag(hoch - 1) as LogEintrag).zeit < t:
		hoch *= 2
	var tief: int = 0
	while tief < hoch:
		var mitte: int = (tief + hoch) / 2
		var e: LogEintrag = _eintrag(mitte)
		if e != null and e.zeit < t:
			tief = mitte + 1
		else:
			hoch = mitte
	return tief


func _eintrag(index: int) -> LogEintrag:
	var a: Array[LogEintrag] = _log_lesen.call(index, 1)
	return a[0] if not a.is_empty() else null
