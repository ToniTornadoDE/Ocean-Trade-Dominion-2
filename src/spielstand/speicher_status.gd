## Der Sicherungsstatus, den der Spielstand der Darstellung meldet (Story 022; GDD spielstand.md
## „States and Transitions“, ADR-0002 §4, §17). Reine Aufzählung samt Rangfolge, ohne Zustand.
class_name SpeicherStatus
extends RefCounted

## Die fünf Status. Die Reihenfolge ist die Rangfolge von schwach nach stark.
enum Wert {
	## Alles bestätigt.
	GESICHERT,
	## Ein Platzschreiben ist gescheitert oder hängt über `platz_frist_ms` (Regel 10).
	NICHT_GESICHERT,
	## Ein Schreiben scheiterte am Quota-Fehler; hat Vorrang vor [constant NICHT_GESICHERT].
	SPEICHER_VOLL,
	## „Woanders geöffnet“ oder „Sichern hängt“: der Spielstand schreibt bis zum Neuladen nie.
	GESPERRT,
	## Datenbank fehlt oder Beanspruchen scheiterte zweimal (§17): der Spielstand schreibt bis
	## zum Neuladen nie.
	OHNE_SPEICHER,
}


## Wählt den Status nach Rangfolge: ohne Speicher vor gesperrt vor Speicher voll vor
## nicht gesichert vor gesichert.
static func auswerten(ohne_speicher: bool, gesperrt: bool, speicher_voll: bool,
		nicht_gesichert: bool) -> Wert:
	if ohne_speicher:
		return Wert.OHNE_SPEICHER
	if gesperrt:
		return Wert.GESPERRT
	if speicher_voll:
		return Wert.SPEICHER_VOLL
	if nicht_gesichert:
		return Wert.NICHT_GESICHERT
	return Wert.GESICHERT
