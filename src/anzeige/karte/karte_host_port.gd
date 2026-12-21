## Schmale Schnittstelle der Karte zum Host (ADR-0007 §2, §5, §6, Key Interfaces „Darstellung → Host“).
##
## Der Host baut sie mit Callables auf seine drei Methoden; die Karte kennt weder den Host-Knoten noch den Nachweis. Ohne
## gebundenen Callable ist jeder Aufruf ohne Wirkung. Die Liste ist abgeschlossen: `nachweis_folge_begonnen` ist die einzige
## Meldung der Karte mit Wirkung außerhalb der Darstellung (Story 015).
class_name KarteHostPort
extends RefCounted

## `func(t_z: int) -> void`: Schritt 0 der Schließ-Folge für das Fenster `t_z` hat begonnen.
var nachweis_folge_begonnen_ziel: Callable = Callable()
## `func(ja: bool) -> void`: Die Karte zeichnet im nächsten Bild.
var zeichnen_angekuendigt_ziel: Callable = Callable()
## `func(us: int) -> void`: Zusatzkosten in Mikrosekunden für das nächste Bild (Platzwahl-Schritt).
var bildkosten_anmelden_ziel: Callable = Callable()


## Meldet den Beginn der Schließ-Folge für [param t_z] (idempotent, Wirkung beim Nachweis).
func nachweis_folge_begonnen(t_z: int) -> void:
	if nachweis_folge_begonnen_ziel.is_valid():
		nachweis_folge_begonnen_ziel.call(t_z)


## Meldet, ob die Karte im nächsten Bild zeichnet.
func zeichnen_angekuendigt(ja: bool) -> void:
	if zeichnen_angekuendigt_ziel.is_valid():
		zeichnen_angekuendigt_ziel.call(ja)


## Meldet [param us] Mikrosekunden Zusatzkosten für das nächste Bild.
func bildkosten_anmelden(us: int) -> void:
	if bildkosten_anmelden_ziel.is_valid():
		bildkosten_anmelden_ziel.call(us)
