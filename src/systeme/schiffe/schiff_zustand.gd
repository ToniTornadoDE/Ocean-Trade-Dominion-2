## Zustände eines Schiffs (Schiffe und Reisen, States and Transitions; TR-schiffe-001).
##
## Genau sechs Werte; nur [constant Wert.AM_KAI] belegt einen Kai.
class_name SchiffZustand
extends RefCounted

## Zustand des Schiffs.
enum Wert {
	UNZUGETEILT, ## liegt auf Reede
	UEBERFUEHRUNG, ## fährt leer zum Wendehafen
	FAEHRT, ## Abschnitt der Linie
	WARTET_AUF_KAI, ## auf Reede in der Warteschlange
	AM_KAI, ## löscht und lädt
	WARTET_AUF_ABFAHRT, ## auf Reede, Abfahrt reserviert
}


## Wahr, wenn das Schiff in diesem Zustand einen Kai belegt.
static func hat_kai(zustand: Wert) -> bool:
	return zustand == Wert.AM_KAI
