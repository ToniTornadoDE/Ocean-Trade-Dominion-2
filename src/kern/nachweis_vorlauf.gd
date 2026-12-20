## Nachweis-Vorlauf im Zustand Nachholen (GDD Regel 25, ADR-0001 Entscheidung 3).
##
## Rechnet die Kontrollverläufe fälliger Fenster, während der Kern nachholt, damit ihr Ergebnis beim
## Übergang nach Live schon feststeht. Ein Kontrollauftrag ist fällig, sobald die Zielzeit seines Fensters
## feststeht, also sein [member KontrollAuftrag.halt] gesetzt ist. Die Aufträge laufen nacheinander in der
## Rechenfolge der [KontrollVerwaltung]: ältestes Fenster zuerst.
##
## Der Vorlauf bekommt je Öffnen höchstens [member kontingent_us] Wanduhr-Mikrosekunden. Ein Kontrollverlauf
## rechnet ohne Unterbrechung bis zum Halt; das Budget wird nur zwischen zwei Verläufen geprüft, ein Verlauf
## kann es also überschreiten. Das Gemessene zählt voll gegen das Kontingent. Ist es verbraucht oder
## sind alle fälligen Aufträge fertig, meldet [method hat_arbeit] false, und der [RechenPlaner] gibt das
## ganze Budget an den Hauptverlauf zurück. Mit Kontingent 0 ist der Vorlauf abgeschaltet.
##
## Der Anteil je Durchlauf ([code]vorlauf_anteil[/code]) gehört dem Planer, nicht dieser Klasse. Die Klasse
## liest weder Uhr noch Datei: Die Dauer misst der [ScheibenPort].
class_name NachweisVorlauf
extends RechenPlaner.Rechner

## Höchste Rechenzeit je Öffnen in Mikrosekunden (Regeldaten [code]nachweis_vorlauf_us[/code]).
var kontingent_us: int

var _verwaltung: KontrollVerwaltung
var _haupt_log: KommandoLog
var _scheibe: ScheibenPort
var _verbraucht_us: int = 0
var _fertig: int = 0


## [param verwaltung] hält die Aufträge, [param haupt_log] ist das Log des Hauptverlaufs (nur gelesen),
## [param scheibe] misst die Dauer eines Verlaufs. [param kontingent_us_] unter 0 zählt als 0.
func _init(verwaltung: KontrollVerwaltung, haupt_log: KommandoLog, scheibe: ScheibenPort,
		kontingent_us_: int) -> void:
	_verwaltung = verwaltung
	_haupt_log = haupt_log
	_scheibe = scheibe
	kontingent_us = maxi(0, kontingent_us_)


## Beginnt ein neues Öffnen: Das Kontingent steht wieder voll zur Verfügung.
func oeffnen() -> void:
	_verbraucht_us = 0
	_fertig = 0


## Bisher verbrauchte Mikrosekunden seit [method oeffnen].
func verbraucht_us() -> int:
	return _verbraucht_us


## Noch verfügbares Kontingent in Mikrosekunden.
func rest_us() -> int:
	return maxi(0, kontingent_us - _verbraucht_us)


## Zahl der Verläufe, die der Vorlauf seit [method oeffnen] zu Ende gerechnet hat.
func fertige() -> int:
	return _fertig


## Wahr, solange Kontingent bleibt und ein fälliger Auftrag offen ist.
func hat_arbeit() -> bool:
	return rest_us() > 0 and _naechster() != null


## Rechnet fällige Verläufe, bis [param budget_us] (höchstens der Rest des Kontingents) erreicht oder
## nichts Fälliges mehr offen ist. Gibt die gemessenen Mikrosekunden zurück.
func rechnen(budget_us: int) -> int:
	var erlaubt: int = mini(budget_us, rest_us())
	var summe: int = 0
	while summe < erlaubt:
		var auftrag: KontrollAuftrag = _naechster()
		if auftrag == null:
			break
		var anfang_us: int = _scheibe.messen_us()
		var verlauf: Kontrollverlauf = _verwaltung.versuch_starten(auftrag.t_z, auftrag.eingriff_id, _haupt_log)
		if verlauf == null and auftrag.status == KontrollVerwaltung.STATUS_OFFEN:
			# Marke ausstehend oder Schreiben gescheitert (ADR-0015 Lücke 4): im nächsten Bild erneut.
			summe += maxi(0, _scheibe.messen_us() - anfang_us)
			break
		if verlauf != null:
			if verlauf.rechnen(auftrag.halt):
				_verwaltung.versuch_beendet(auftrag.t_z, auftrag.eingriff_id)
				_fertig += 1
			else:
				# Der Halt liegt vor dem Zwischenstand: zählt als abgebrochener Versuch, endet nach der Versuchsgrenze.
				_verwaltung.versuch_abgebrochen(auftrag.t_z, auftrag.eingriff_id)
		summe += maxi(0, _scheibe.messen_us() - anfang_us)
	_verbraucht_us += summe
	return summe


# Ältester offener Auftrag mit bekanntem Halt, null ohne.
func _naechster() -> KontrollAuftrag:
	for auftrag: KontrollAuftrag in _verwaltung.offene_in_reihenfolge():
		if auftrag.halt != null:
			return auftrag
	return null
