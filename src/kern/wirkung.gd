## Wirkung eines angewendeten Kommandos (ADR-0005 Abschnitt 4, kommando_anwenden).
class_name Wirkung
extends RefCounted

## Gezahlter Betrag; 0, wenn das Kommando nichts kostet.
var betrag: int = 0

## Wert des Ziels unmittelbar vor der Wirkung, vom besitzenden System gesetzt (Nachweis Regel 6, ADR-0015 Lücke 1):
## takt_setzen: Takt in s; schiffszahl_setzen: Schiffszahl; grundsatz_setzen: Grundsatz-Code; Käufe und
## linie_aufloesen: Bedeutung laut Nachweis UI Requirements (Satz), sonst 0.
var alter_wert: int = 0
