## [LesesichtPort] des Hauptverlaufs (ADR-0005 §7, Nachtrag 2026-12-15).
##
## Liest über den [Kern] und das [LesesichtRegister] des Hauptverlaufs; ändert nichts. [method Kern.lesesicht_port]
## liefert eine neue Instanz je Aufruf, damit Kern und Sicht sich nicht gegenseitig halten.
class_name KernLesesichtPort
extends LesesichtPort

var _kern: Kern
var _register: LesesichtRegister


## [param kern] liefert Status, Zeit und Snapshot-ID; [param register] Log und Besuchsgrenze.
func _init(kern: Kern, register: LesesichtRegister) -> void:
	_kern = kern
	_register = register


## Neuer Snapshot mit streng steigender ID und der Spielzeit des Kerns.
func snapshot() -> Snapshot:
	var s: Snapshot = Snapshot.new()
	s.snapshot_id = _kern.snapshot_id_vergeben()
	s.spielzeit_s = _kern.lesesicht_spielzeit_s()
	return s


## Status des Kerns.
func kern_status() -> KernStatus:
	return _kern.kern_status()


## Kopien der Log-Einträge ab [param ab_index], höchstens [param max_n].
func log_lesen(ab_index: int, max_n: int) -> Array[LogEintrag]:
	return _register.log_lesen(ab_index, max_n)


## Log-Index des ersten Eintrags des laufenden Besuchs.
func besuch_log_beginn() -> int:
	return _register.besuch_log_beginn()


## Die Lesesicht der Prognose, gestempelt mit Snapshot-ID und Spielzeit von [param snapshot]; null ohne Prognose.
func prognose_lesen(snapshot: Snapshot) -> Lesesicht:
	if _kern.prognose == null:
		return null
	var sicht: Lesesicht = _kern.prognose.lesesicht()
	if sicht != null:
		sicht.snapshot_id = snapshot.snapshot_id
		sicht.gueltig_ab_s = snapshot.spielzeit_s
	return sicht


## Die Lesesicht des Nachweises, gestempelt mit Snapshot-ID und Spielzeit von [param snapshot]; null ohne angemeldeten Nachweis.
## Der Kern hält den Nachweis nur als Port; die Sicht kommt über den Hook `lesesicht`, den der Nachweis anbietet.
## SCHULD: Die Reflexion auf das private Feld `_nachweis` entfällt, sobald `kern.gd` einen Getter `nachweis_angemeldet()` hat (nach
## Abschluss von simulationskern/071); `kern.gd` war bei dieser Story gesperrt.
func nachweis_lesen(snapshot: Snapshot) -> Lesesicht:
	var port: Variant = _kern.get(&"_nachweis")
	if port == null or not (port as Object).has_method(&"lesesicht"):
		return null
	var sicht: Lesesicht = (port as Object).call(&"lesesicht") as Lesesicht
	if sicht != null:
		sicht.snapshot_id = snapshot.snapshot_id
		sicht.gueltig_ab_s = snapshot.spielzeit_s
	return sicht
