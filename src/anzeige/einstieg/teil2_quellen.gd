## Lesende Quellen der Startbedingung von Teil 2 (einstieg/009; GDD Einstieg Regel 9, ADR-0007 §2).
##
## Die Darstellung von 16 (Zeitraffer, Rückkehr, Logbuch) und 17 (Entscheidungs-Oberfläche) und die Lesesicht der
## Brennpunkte haben noch keine Epics. Diese Basisklasse ist die Naht: Der Host baut später einen Adapter (Kern-Status
## über `LesesichtPort.kern_status()`, Brennpunktliste über die Lesesicht), Tests nutzen einen Fake. Alle Antworten
## sind reine Lesungen; die Standardantworten sind die verneinende Seite der Bedingung, damit eine fehlende
## Verdrahtung Teil 2 nie auslöst. Brennpunkte werden über ihren Index in der Reihenfolge der Liste angesprochen
## (Brennpunkte und Maßnahmen Regel 7).
class_name Teil2Quellen
extends RefCounted


## 17 steht in Ruhe: kein Sheet, keine Folge, keine Rückkehr-Ansicht, kein Logbuch von 16.
func entscheidung_in_ruhe() -> bool:
	return false


## 16 hat einen Lauf (Zeitraffer) laufen.
func lauf_aktiv() -> bool:
	return false


## Mindestens ein Nachweis steht in Bereit (seine Folge läuft zuerst).
func nachweis_bereit() -> bool:
	return false


## Der Kern ist in Live (nicht in Nachholen).
func kern_ist_live() -> bool:
	return false


## Anzahl der Brennpunkte der Liste, in Listenreihenfolge.
func brennpunkte_anzahl() -> int:
	return 0


## Der Brennpunkt an [param index] ist bearbeitet (Brennpunkte und Maßnahmen Regel 11).
func ist_bearbeitet(_index: int) -> bool:
	return true


## Der Brennpunkt an [param index] hat mindestens eine annehmbare Maßnahme (Regel 3).
func hat_annehmbare_massnahme(_index: int) -> bool:
	return false


## Geräte-Einstellung „reduzierte Bewegung“ (ADR-0007 §8).
func bewegung_reduziert() -> bool:
	return false


## Sichtbare Zeit der Darstellung in Millisekunden (monoton, nicht Spielzeit).
func jetzt_ms() -> int:
	return 0
