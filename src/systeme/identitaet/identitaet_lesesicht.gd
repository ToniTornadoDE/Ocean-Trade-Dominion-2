## Lesesicht der Reederei-Identität (Story 001, AC-4; GDD Regel 10, ADR-0005 §3 und §7).
##
## Die Sicht trägt nur Werte, keine Referenz auf Zustandsobjekte. Jeder Aufruf von
## [method IdentitaetApi.identitaet_lesen] liefert ein neues Objekt; ein Schreibversuch darauf ändert den
## Zustand nicht. `hausfarbe_hex` entsteht nur beim Lesen aus dem Schlüssel (ADR-0004 §4) und steht nie im Zustand; den Rückfall
## Minze [constant Identitaet.HAUSFARBE_RUECKFALL_HEX] hält die Modulhülle. Der Heimathafen-Text ist eine
## Ableitung, siehe [IdentitaetHeimathafen].
class_name IdentitaetLesesicht
extends Lesesicht

## Name der Reederei, so wie eingegeben.
var name: String = ""
## Schlüssel der Hausfarbe, zum Beispiel `violett`.
var hausfarbe_schluessel: StringName = &""
## Hex-Wert der Hausfarbe, `#RRGGBB`; bei unbekanntem Schlüssel, ungültigem Eintrag, fehlender Datei und vor der
## Anlage der Rückfall Minze. Leer nur im frisch gebauten Objekt.
var hausfarbe_hex: String = ""
## Kennung des Heimathafens.
var heimathafen: int = 0
## Region des Heimathafens aus den Weltdaten; 0, wenn der Hafen dort nicht mehr steht.
var heimatregion: int = 0
