## Schmaler Port zu Schritt 1 der Ladereihenfolge (ADR-0002 §9): Der Lader der Weltdaten
## prüft die Regeldaten der Klasse A und B gemeinsam (ADR-0004). Der Spielstand fragt nur,
## ob Klasse A gültig ist. Diese Grundklasse meldet "gültig"; der echte Lader (Epic
## weltdaten) und Tests überschreiben [method klasse_a_gueltig].
class_name RegeldatenPruefer
extends RefCounted


## true, wenn die Regeldaten der Klasse A gültig sind. Bei false endet das Laden, ohne
## dass etwas geschrieben wird, auch keine Generation.
func klasse_a_gueltig() -> bool:
	return true
