## Lesesicht je Konto von Wirtschaft und Abrechnung (Story 024, GDD Regel 13, AC-40,
## TR-wirtschaft-009, ADR-0005 §3 und §7).
##
## Die Sicht trägt nur Werte und tiefe Kopien (Hauptbuch-Zeilen und Summe sind eigene Objekte),
## keine Referenz auf Zustandsobjekte. Sie ist eine reine Funktion des Kontos, der Flotte zur
## Laufzeit und der Regeldaten; der Bau schreibt nichts und meldet nichts an den Fehlerzähler des
## Kerns. Eine Sicht gilt nur für den Zeitpunkt `gueltig_ab_s`; der Aufrufer legt sie nicht ab.
## Die Kassenänderung seit der Besuchsgrenze bildet der Zeitraffer aus `kasse`.
class_name WirtschaftLesesicht
extends Lesesicht

## Besitzer des Kontos.
var besitzer: int = 0
## Bargeld (Rohzahl Geld); unter 0 steht das Konto im Dispo.
var kasse: int = 0
## Offene Schuld.
var schuld: int = 0
## Kreditrahmen aus dem Flottenwert zur Laufzeit.
var rahmen: int = 0
## Gedeckt oder im Dispo.
var zustand: Konto.Zustand = Konto.Zustand.GEDECKT
## Erlöse der laufenden Periode.
var erloese: int = 0
## Abgelieferte TEU der laufenden Periode.
var teu: int = 0
## Bisher aufgelaufene Betriebskosten der laufenden Periode bis `gueltig_ab_s`.
var betrieb_aufgelaufen: int = 0
## Sekunde des nächsten Stichtags; 0, solange keiner geplant ist.
var naechster_stichtag_s: int = 0
## Hauptbuch-Zeilen der letzten Perioden (Kopien).
var hauptbuch: Array[HauptbuchZeile] = []
## Summen seit Spielbeginn je Art (Kopie).
var summe: SummeSeitBeginn = SummeSeitBeginn.new()
## Je Schiffsklasse: deckt die Kasse den `kaufpreis`? Schlüssel ist die Klassenkennung.
var deckung: Dictionary[int, bool] = {}


## Ob die Kasse den `kaufpreis` der Klasse deckt; false für eine unbekannte Klasse und im Dispo.
func deckt(klasse: int) -> bool:
	return deckung.get(klasse, false)
