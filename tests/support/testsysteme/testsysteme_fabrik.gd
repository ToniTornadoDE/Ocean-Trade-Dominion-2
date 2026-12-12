## Fabrik für einen vollständigen Satz Testsysteme (Story 011, ADR-0008 §3).
class_name TestsystemeFabrik
extends RefCounted


## Liefert je Stelle der [constant Kern.SYSTEMORDNUNG] ein Fachsystem, in Systemordnung.
## [param vorgaben] bildet Schlüssel (StringName) auf ein [Fachsystem] ab und ersetzt dort den
## Leerstub; Vorgaben mit anderem Schlüssel als die Stelle werden nicht angenommen und sind
## ein Testfehler (Abbruch durch [code]assert[/code]).
static func testsysteme_alle(vorgaben: Dictionary = {}) -> Array[Fachsystem]:
	var systeme: Array[Fachsystem] = []
	for schluessel: StringName in Kern.SYSTEMORDNUNG:
		if vorgaben.has(schluessel):
			var vorgabe: Fachsystem = vorgaben[schluessel]
			assert(vorgabe.schluessel() == schluessel, "Vorgabe belegt eine andere Stelle")
			systeme.append(vorgabe)
		else:
			systeme.append(TestSystemBasis.new(schluessel))
	return systeme
