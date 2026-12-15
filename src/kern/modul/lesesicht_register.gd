## Lesesichten aller Fachsysteme eines Verlaufs (ADR-0005 Abschnitt 3 und 8).
##
## Ein Register gehört zu genau einem Verlauf (Hauptverlauf oder [KernFork]) und kennt dessen Module und dessen
## Spielzeit. [method sicht] fragt das Modul mit dem Zustandsschlüssel über den Hook [method Fachsystem.lesesicht]
## und baut die Sicht beim Aufruf neu: kein Snapshot, kein Zwischenspeicher, keine Wirkung auf E, Prüfsumme und
## Zufallsindex. Fragt der Bau einer Sicht denselben Schlüssel noch einmal an (direkter oder indirekter Zyklus),
## liefert die innere Anfrage null.
class_name LesesichtRegister
extends RefCounted

var _spielzeit: Spielzeit
var _systeme: Array[Fachsystem]
# Schlüssel der Sichten im Bau (Zyklus-Sperre); je Register-Instanz.
var _im_bau: Dictionary[StringName, bool] = {}
# Log des Verlaufs; null, solange keines gebunden ist.
var _log: KommandoLog
# Log-Index des ersten Eintrags des laufenden Besuchs (ADR-0005 §7, Nachtrag 2026-12-15).
var _besuch_log_beginn: int = 0


## [param spielzeit] ist die Spielzeit des Verlaufs; [param systeme] die Module des Verlaufs. Das Register
## hält beide als Verweis: später angemeldete Module und eine Gründung sind sofort sichtbar.
func _init(spielzeit: Spielzeit = null, systeme: Array[Fachsystem] = []) -> void:
	_spielzeit = spielzeit
	_systeme = systeme


## Lesesicht des Fachsystems mit diesem Zustandsschlüssel zum aktuellen Stand des Verlaufs, mit `snapshot_id` −1
## und `gueltig_ab_s` gleich [method laufzeit_s]. Null ohne Modul, ohne Hook oder im Zyklus.
func sicht(schluessel: StringName) -> Lesesicht:
	if _im_bau.has(schluessel):
		return null
	for system: Fachsystem in _systeme:
		if system.schluessel() != schluessel:
			continue
		_im_bau[schluessel] = true
		var ergebnis: Lesesicht = system.lesesicht(self)
		_im_bau.erase(schluessel)
		if ergebnis != null:
			ergebnis.snapshot_id = -1
			ergebnis.gueltig_ab_s = laufzeit_s()
		return ergebnis
	return null


## Laufzeit des Verlaufs in Spielsekunden; 0 ohne Spielzeit.
func laufzeit_s() -> int:
	return _spielzeit.sekunden() if _spielzeit != null else 0


## Bindet das Log des Verlaufs. Hauptverlauf: bei jedem Neubau der Maschine; Fork: beim Erzeugen.
func log_binden(log: KommandoLog) -> void:
	_log = log


## Setzt den Log-Index, ab dem der laufende Besuch beginnt. Nur der Kern und [KernFork] rufen das.
func besuch_log_beginn_setzen(index: int) -> void:
	_besuch_log_beginn = index


## Kopien der Log-Einträge des Verlaufs ab [param ab_index], höchstens [param max_n]; ohne Log oder außerhalb des
## Logs leer. Liest nur. Die KI nutzt diesen Weg nicht (ADR-0005 §7, Tabelle Lesewege).
func log_lesen(ab_index: int, max_n: int) -> Array[LogEintrag]:
	if _log == null:
		return []
	return _log.lesen(ab_index, max_n)


## Log-Index des ersten Eintrags des laufenden Besuchs; 0 ohne Öffnen und ohne Log. Im Fork der Wert des
## Hauptverlaufs beim Erzeugen.
func besuch_log_beginn() -> int:
	return _besuch_log_beginn
