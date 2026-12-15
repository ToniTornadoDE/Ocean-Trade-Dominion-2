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
