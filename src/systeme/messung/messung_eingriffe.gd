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
class_name MessungEingriffe
extends RefCounted

## Vergleichscode des Nachweises für „ohne Prognose“.
const VERGLEICH_OHNE_PROGNOSE: int = 9

var _quelle: MessungQuelle = null
var _build_kennung: Callable = Callable()
var _vollstaendig: Callable = Callable()


## [param build_kennung]: `func() -> String` (Versionstext des laufenden Builds, vom Host);
## [param vollstaendig]: `func(eingriffs_id: int) -> int` (1, wenn der Ablage-Eintrag vollständig ist, sonst 0).
func _init(quelle: MessungQuelle, build_kennung: Callable, vollstaendig: Callable) -> void:
	_quelle = quelle
	_build_kennung = build_kennung
	_vollstaendig = vollstaendig


## Übernimmt alle neuen Eingriffe aus den fertigen Fenstern von [param sicht]. Gibt die Zahl der behandelten IDs zurück
## (übernommen oder verworfen); im Zustand Aus 0.
func lesesicht_pruefen(sicht: NachweisLesesicht) -> int:
	var neue: Array[NachweisLesesicht.Zeile] = []
	var letzte: int = _quelle.stand().letzte_id
	for f: NachweisLesesicht.FensterSicht in sicht.fenster:
		if not _fertig(f):
			continue
		for z: NachweisLesesicht.Zeile in f.zeilen:
			if z.art == NachweisLesesicht.ART_REST or z.eingriff_id <= letzte:
				continue
			neue.append(z)
			letzte = z.eingriff_id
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
			s.eingriff_aufnehmen(_satz(z, art, build), g))
	return neue.size() if ok else 0


func _fertig(f: NachweisLesesicht.FensterSicht) -> bool:
	return f.ergebnisse_da and f.zustand in [NachweisZustand.Wert.BEREIT, NachweisZustand.Wert.GESEHEN,
			NachweisZustand.Wert.IM_LOGBUCH]


func _satz(z: NachweisLesesicht.Zeile, art: int, build: int) -> MessungStand.EingriffsSatz:
	var e: MessungStand.EingriffsSatz = MessungStand.EingriffsSatz.new(z.eingriff_id, art)
	e.status = _status(z)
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
