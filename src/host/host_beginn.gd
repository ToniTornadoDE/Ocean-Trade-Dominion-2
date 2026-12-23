## Gemeinsame Wartebedingung für alles, was von selbst über der freien Karte beginnt: Teil 1 der Führung und „Was ist neu“
## (GDD Einstieg Regeln 9 und 14). Ruhe, kein Lauf, kein Nachweis bereit oder im Schließen, Kern Live, Hochformat und ein
## Kartenbild, das nicht älter ist als der Beginn dieser Lage.
class_name HostBeginn
extends RefCounted

var _ruhe: HostTeil2Quellen
var _teil2: Teil2Bedingung
var _plattform: PlattformPort
var _lesesicht: LesesichtPort
var _karte: Karte
var _in_ruhe: Callable
var _ab_snapshot: int = -1


## [param in_ruhe] ist `func() -> bool`: [method HostTeil2Quellen.entscheidung_in_ruhe] oder
## [method HostTeil2Quellen.oberflaeche_in_ruhe].
func _init(ruhe: HostTeil2Quellen, teil2: Teil2Bedingung, plattform: PlattformPort, lesesicht: LesesichtPort, karte: Karte,
		in_ruhe: Callable) -> void:
	_ruhe = ruhe
	_teil2 = teil2
	_plattform = plattform
	_lesesicht = lesesicht
	_karte = karte
	_in_ruhe = in_ruhe


## Je Bild zu rufen; `true`, wenn jetzt begonnen werden darf. [param steht_an] false setzt das Warten zurück.
func darf(steht_an: bool) -> bool:
	if not steht_an or not _ruhe.kern_ist_live() or _ruhe.lauf_aktiv() or not _in_ruhe.call() \
			or _plattform.lage().querformat or _teil2.ist_schliessen_aktiv() or _ruhe.nachweis_bereit():
		_ab_snapshot = -1
		return false
	if _ab_snapshot < 0:
		_ab_snapshot = _lesesicht.snapshot().snapshot_id
		return false
	return _karte.bild() != null and _karte.bild().snapshot_id > _ab_snapshot
