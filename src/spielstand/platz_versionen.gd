## Versionen der Platz-Abschnitte für die Produktions-Brücke zwischen Kern und Speicher-Port (Story 055, AC-B2, AC-B5,
## AC-B9). Die Brücke baut aus den Abschnitten des Kerns ([method Kern.abschnitte_schreiben] plus `log` und
## `fenster`) die [PlatzFormat.Abschnitt]e; diese Klasse nennt die Version je Schlüssel.
class_name PlatzVersionen
extends RefCounted


## Die Version des Abschnitts [param schluessel]: `kern` mit [constant KernAbschnitt.VERSION], `log` mit
## [constant Kern.LOG_VERSION], `fenster` mit [constant Kern.FENSTER_VERSION], sonst die Version des Fachsystems aus
## [param module] (leer: 1). [param eigene] bildet weitere Schlüssel (Eigenabschnitte) auf ihre Version ab.
static func fuer(schluessel: StringName, module: Array[Fachsystem], eigene: Dictionary = {}) -> int:
	if schluessel == KernAbschnitt.SCHLUESSEL:
		return KernAbschnitt.VERSION
	if schluessel == Kern.LOG_SCHLUESSEL:
		return Kern.LOG_VERSION
	if schluessel == Kern.FENSTER_SCHLUESSEL:
		return Kern.FENSTER_VERSION
	for modul: Fachsystem in module:
		if modul.schluessel() == schluessel:
			return modul.version()
	return eigene.get(schluessel, eigene.get(String(schluessel), 1)) as int


## Baut den Platz aus der Abschnittstabelle des Kerns (Schlüssel Text oder StringName, Wert Wertbaum).
static func platz_bauen(abschnitte: Dictionary, module: Array[Fachsystem], eigene: Dictionary = {}) -> Dictionary:
	var platz: Dictionary = {}
	for schluessel: Variant in abschnitte.keys():
		platz[schluessel] = PlatzFormat.Abschnitt.new(
				fuer(StringName(schluessel as String), module, eigene), abschnitte[schluessel])
	return platz
