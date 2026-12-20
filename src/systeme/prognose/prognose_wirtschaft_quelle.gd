## Wert-Quelle der Prognose über die echte Lesesicht der Wirtschaft im Fork (Story 020, GDD prognose.md Regel 5, ADR-0005 §7,
## ADR-0006 §3). Eine Quelle gehört zu genau einem Fork. Eine [WirtschaftLesesicht] gilt nur für ihre Bausekunde
## (`gueltig_ab_s`); die Quelle hält deshalb die Sicht der Startsekunde, die der Konstruktor baut, und die Sicht der
## jeweils letzten Lesesekunde des Forks. Sie muss gebaut werden, solange der Fork noch in der Startsekunde steht.
## Jede andere Sekunde ist nicht lesbar: [method wert_gueltig] ist dort falsch und der Wert 0. Sie ändert den Fork nicht.
class_name PrognoseWirtschaftQuelle
extends PrognoseWertQuelle

## Schlüssel der Wirtschaft im Register des Forks.
const SCHLUESSEL_WIRTSCHAFT: StringName = &"wirtschaft"

var _fork: KernFork
var _start: WirtschaftLesesicht
var _jetzt: WirtschaftLesesicht


## Bindet die Quelle an [param fork] und liest die Sicht der Startsekunde (aktuelle Spielzeit des Forks).
func _init(fork: KernFork) -> void:
	_fork = fork
	_start = _bauen()


func wert_kumuliert(art: StringName, t: int) -> int:
	var sicht: WirtschaftLesesicht = _sicht(t)
	return sicht.wert_kumuliert(art, t) if sicht != null else 0


func wert_gueltig(art: StringName, t: int) -> bool:
	var sicht: WirtschaftLesesicht = _sicht(t)
	return sicht != null and sicht.wert_gueltig(art, t)


# Die Sicht, die zur Sekunde t gebaut wurde oder jetzt gebaut werden kann (t ist die Spielzeit des Forks); sonst null.
func _sicht(t: int) -> WirtschaftLesesicht:
	if _start != null and _start.gueltig_ab_s == t:
		return _start
	if _fork == null or _fork.spielzeit_s() != t:
		return null
	if _jetzt == null or _jetzt.gueltig_ab_s != t:
		_jetzt = _bauen()
	return _jetzt


func _bauen() -> WirtschaftLesesicht:
	if _fork == null:
		return null
	return LesesichtRegisterLesend.new(_fork.register).sicht(SCHLUESSEL_WIRTSCHAFT) as WirtschaftLesesicht
