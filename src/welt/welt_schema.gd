## Schema der Regeldaten der Weltdaten (ADR-0004 Abschnitt 1, Weltdaten GDD Regeln 1 und 15).
## Reine Daten, keine Logik: die einzige Quelle der Feldliste. Lader und Bauwerkzeug lesen sie.
## Enthält nur Regeldaten (Klasse A) und den Kopf des Abschnitts (`abdruck`; `regeldaten_version` steht im Mantel des Bündels, ADR-0004 Abschnitt 1). Darstellungsdaten, Besitz-, Wegpunkt- und
## Kartenfelder gehören nicht hierher (Schema der Darstellung: Story 012).
class_name WeltSchema
extends RefCounted

## Schlüssel eines Felds: Art des Werts (eine der ART_-Konstanten).
const ART: StringName = &"art"
## Schlüssel eines Felds: Einheit als Text.
const EINHEIT: StringName = &"einheit"
## Schlüssel eines Felds: Skala (Ganzzahl). Fehlt bei Geldfeldern, die Skala legt Wirtschaft fest.
const SKALA: StringName = &"skala"
## Schlüssel eines Felds: kleinster erlaubter Wert, einschließlich. Fehlt ohne Bereich.
const MIN: StringName = &"min"
## Schlüssel eines Felds: größter erlaubter Wert, einschließlich. Fehlt ohne Bereich.
const MAX: StringName = &"max"
## Schlüssel eines Felds: wer Skala und Bereich festlegt, wenn sie hier fehlen.
const FESTGELEGT_VON: StringName = &"festgelegt_von"
## Wert von FESTGELEGT_VON für Geldfelder (GDD Regel 10).
const WIRTSCHAFT_ABRECHNUNG: StringName = &"wirtschaft_abrechnung"

## Art: ganzzahlige Kennung ab 1.
const ART_KENNUNG: StringName = &"kennung"
## Art: Textschlüssel nach dem Muster `[a-z][a-z0-9_.]*`.
const ART_TEXTSCHLUESSEL: StringName = &"textschluessel"
## Art: Verweis auf die Kennung eines anderen Eintrags.
const ART_VERWEIS: StringName = &"verweis"
## Art: Ganzzahl mit Einheit und Skala.
const ART_ZAHL: StringName = &"zahl"
## Art: Geld, Skala und Bereich durch Wirtschaft und Abrechnung.
const ART_GELD: StringName = &"geld"
## Art: Text (Abdruck, 64 Hex-Zeichen).
const ART_TEXT: StringName = &"text"

## Felder je Eintrag. Eintrag -> Feldname -> Felddefinition (Schlüssel siehe oben).
## Reihenfolge der Felder entspricht der Feldtabelle des GDD.
const EINTRAEGE: Dictionary = {
	&"welt": {
		&"abdruck": {ART: ART_TEXT, EINHEIT: "Text"},
	},
	&"region": {
		&"id": {ART: ART_KENNUNG, EINHEIT: "Kennung"},
		&"name_key": {ART: ART_TEXTSCHLUESSEL, EINHEIT: "Textschlüssel"},
	},
	&"hafen": {
		&"id": {ART: ART_KENNUNG, EINHEIT: "Kennung"},
		&"name_key": {ART: ART_TEXTSCHLUESSEL, EINHEIT: "Textschlüssel"},
		&"region_id": {ART: ART_VERWEIS, EINHEIT: "Verweis"},
		&"start_kais": {ART: ART_ZAHL, EINHEIT: "Anzahl", SKALA: 1, MIN: 1, MAX: 4},
	},
	&"distanz": {
		&"hafen_a": {ART: ART_VERWEIS, EINHEIT: "Verweis"},
		&"hafen_b": {ART: ART_VERWEIS, EINHEIT: "Verweis"},
		&"distanz": {ART: ART_ZAHL, EINHEIT: "sm", SKALA: 1, MIN: 30, MAX: 1000},
	},
	&"schiffsklasse": {
		&"id": {ART: ART_KENNUNG, EINHEIT: "Kennung"},
		&"name_key": {ART: ART_TEXTSCHLUESSEL, EINHEIT: "Textschlüssel"},
		&"kapazitaet": {ART: ART_ZAHL, EINHEIT: "TEU", SKALA: 1, MIN: 20, MAX: 2000},
		&"geschwindigkeit": {ART: ART_ZAHL, EINHEIT: "Knoten", SKALA: 100, MIN: 300, MAX: 3000},
		&"kaufpreis": {ART: ART_GELD, EINHEIT: "Geld", FESTGELEGT_VON: WIRTSCHAFT_ABRECHNUNG},
		&"betriebskosten_tag": {ART: ART_GELD, EINHEIT: "Geld", FESTGELEGT_VON: WIRTSCHAFT_ABRECHNUNG},
	},
}
