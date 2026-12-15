## Startstelle der Fachsysteme (host/024, ADR-0003, ADR-0005): meldet eine fertige Liste von Systemen beim Kern an,
## ruft `Kern.starten` und danach den [Startweg]. Die Stelle baut keine Systeme und hält keinen Zustand; wer die
## Systeme baut (und aus welchen Regeldaten), entscheidet der Aufrufer.
## Reihenfolge: [method Startweg.vor_start], Anmeldung, `Kern.starten`, [method Startweg.nach_start].
## Scheitert ein Schritt, setzt die Stelle [member Host.Ergebnis.fehler] und ruft die späteren Schritte nicht.
class_name HostStart
extends RefCounted

## Fehlerart: `Kern.starten` lehnte den Start ab (zum Beispiel doppelte Arten oder eine unbesetzte Stelle).
const FEHLER_KERN_START: StringName = &"kern_start"
## Fehlerart: Der Startweg nach dem Kernstart konnte nicht laufen (Weltdaten fehlen).
const FEHLER_STARTWEG: StringName = &"startweg"


## Startet den Kern von [param e] mit [param systeme] und übergibt [param welt] über den Startweg.
## Liefert `true`, wenn alles lief. Trägt [param e] schon einen Fehler oder hat keinen Kern, geschieht nichts
## (`false`, ohne neue Fehlerart). [param fehler_senke] (`func(art: StringName) -> void`) erhält jede neue
## Fehlerart genau einmal; ungültig heißt `push_error`. Die Fehlerart geht nie an den FehlerPort (E bleibt).
static func starten(e: Host.Ergebnis, systeme: Array[Fachsystem], welt: WeltLeser, fehler_senke: Callable) -> bool:
	if e == null or e.kern == null or e.fehler != &"":
		return false
	Startweg.vor_start(e.kern)
	for system: Fachsystem in systeme:
		e.kern.modul_registrieren(system)
	if not e.kern.starten():
		_fehler_setzen(e, FEHLER_KERN_START, fehler_senke)
		return false
	if not Startweg.nach_start(e.kern, welt):
		_fehler_setzen(e, FEHLER_STARTWEG, fehler_senke)
		return false
	return true


static func _fehler_setzen(e: Host.Ergebnis, art: StringName, senke: Callable) -> void:
	e.fehler = art
	if senke.is_valid():
		senke.call(art)
	else:
		push_error("Host-Startfehler: %s" % art)
