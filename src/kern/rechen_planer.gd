## Rangfolge der Rechenarbeit je Durchlauf (GDD Regel 25, ADR-0001 Entscheidung 3).
##
## Der Planer verteilt das Scheibenbudget eines Durchlaufs von [code]bild()[/code] auf die Rechner.
## In Live gilt: zuerst die Live-Ereignisse (Hauptverlauf), dann die Prognose und die Kontrollverläufe.
## Bis zur ersten Anzeige der Prognose erhält sie das ganze Restbudget; danach hat der Kontrollverlauf
## in jedem Durchlauf Anspruch auf mindestens [member kontroll_anteil_min] Prozent des Restbudgets und
## die Prognose bekommt den Rest. Ohne laufende Prognose erhält der Kontrollverlauf das ganze Restbudget.
## Was ein Rechner nicht verbraucht, geht an den nächsten weiter.
##
## Kontrollverläufe rechnen nur bei sichtbarem Tab und nicht bei [code]gedrosselt[/code]; dann ruft der
## Planer den Kontrollrechner gar nicht auf, es zählt also kein Versuch. Es gibt höchstens einen
## Kontrollrechner: Er arbeitet die Aufträge nacheinander ab, den ältesten zuerst.
##
## Der Planer misst keine Zeit; er verteilt die Zahl [code]budget_us[/code] des [ScheibenPort]. Die
## Verdrahtung in den Kern ist nicht Teil dieser Klasse.
class_name RechenPlaner
extends RefCounted


## Ein Rechner, der Budget in Mikrosekunden verbraucht.
class Rechner extends RefCounted:
	## Wahr, wenn der Rechner Arbeit hat. Ohne Arbeit ruft der Planer ihn nicht auf.
	func hat_arbeit() -> bool:
		return false

	## Rechnet mit höchstens [param budget_us] und gibt die verbrauchten Mikrosekunden zurück.
	func rechnen(_budget_us: int) -> int:
		return 0


## Rechner der Prognose: ein Fork mit Meldung der ersten Anzeige.
class PrognoseRechner extends Rechner:
	## Wahr, sobald die Prognose zum ersten Mal angezeigt wurde.
	func erstanzeige() -> bool:
		return false

	## Der Planer ruft das beim Verwerfen der Prognose (Rückfall nach Nachholen) auf.
	func verwerfen() -> void:
		return


## Anteil des Restbudgets in Prozent (0 bis 100), den der Kontrollverlauf nach der Erstanzeige mindestens
## erhält (Regeldaten [code]kontroll_anteil_min[/code]).
var kontroll_anteil_min: int

var _scheibe: ScheibenPort
var _live: Rechner
var _prognose: PrognoseRechner
var _kontrolle: Rechner


## [param scheibe] liefert Budget und Drosselzustand. [param kontroll_anteil_min_] ist der Anteil in
## Prozent und wird auf 0 bis 100 begrenzt.
func _init(scheibe: ScheibenPort, kontroll_anteil_min_: int) -> void:
	_scheibe = scheibe
	kontroll_anteil_min = clampi(kontroll_anteil_min_, 0, 100)


## Setzt den Rechner des Hauptverlaufs (Live-Ereignisse, im Nachholen die Scheiben).
func live_setzen(rechner: Rechner) -> void:
	_live = rechner


## Setzt den Prognoserechner. Eine neue Prognose beginnt vor ihrer ersten Anzeige.
func prognose_setzen(rechner: PrognoseRechner) -> void:
	_prognose = rechner


## Setzt den einen Kontrollrechner.
func kontrolle_setzen(rechner: Rechner) -> void:
	_kontrolle = rechner


## Der gesetzte Prognoserechner, null ohne Prognose.
func prognose() -> PrognoseRechner:
	return _prognose


## Rückfall Live nach Nachholen: Die laufende Prognose wird verworfen.
func prognose_verwerfen() -> void:
	if _prognose != null:
		_prognose.verwerfen()
		_prognose = null


## Verteilt das Budget eines Durchlaufs. [param zustand] ist [constant KernZustand.LIVE] oder
## [constant KernZustand.NACHHOLEN]; [param sichtbar] ist die Sichtbarkeit des Tabs. Im Nachholen
## rechnet nur der Hauptverlauf mit dem ganzen Budget und eine Prognose wird verworfen
## (der Nachweis-Vorlauf ist Sache von Story 040).
func durchlauf(zustand: StringName, sichtbar: bool) -> void:
	var rest: int = maxi(0, _scheibe.budget_us())
	if _live != null and _live.hat_arbeit():
		rest -= _verbrauch(_live, rest)
	if zustand != KernZustand.LIVE:
		prognose_verwerfen()
		return
	var kontrolle_darf: bool = sichtbar and not _scheibe.gedrosselt() \
			and _kontrolle != null and _kontrolle.hat_arbeit()
	var prognose_laeuft: bool = _prognose != null and _prognose.hat_arbeit()
	if not prognose_laeuft:
		if kontrolle_darf:
			_verbrauch(_kontrolle, rest)
		return
	var reserve: int = 0
	if kontrolle_darf and _prognose.erstanzeige():
		reserve = mini(rest, ceili(rest * kontroll_anteil_min / 100.0))
	rest -= reserve
	rest -= _verbrauch(_prognose, rest)
	if kontrolle_darf:
		_verbrauch(_kontrolle, reserve + rest)


# Ruft den Rechner mit dem Budget auf und begrenzt den gemeldeten Verbrauch auf 0 bis Budget.
func _verbrauch(rechner: Rechner, budget_us: int) -> int:
	if budget_us <= 0:
		return 0
	return clampi(rechner.rechnen(budget_us), 0, budget_us)
