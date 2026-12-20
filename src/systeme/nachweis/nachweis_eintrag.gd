## Eintrag des Nachweises zu einem angenommenen Eingriff (Nachweis Story 006, GDD nachweis.md Regel 6, ADR-0006 §3).
## Reiner Wertträger ohne Logik; der [Nachweis] legt ihn bei [method NachweisPort.kommando_angenommen] an. Er trägt keine
## Kopie der Prognose (die hält die Prognose je Eingriffs-ID). Story 007 ergänzt den alten Wert und `erl_ti`; der Eintrag
## gehört nicht zur Prüfsumme. Nur Ganzzahlen und Namen, damit er später als Wertbaum abgelegt werden kann.
class_name NachweisEintrag
extends RefCounted

## Grund „Grenze erreicht“: Der Eingriff hat in seinem Kontingent (Maßnahmen oder Investitionen) keinen Platz.
const GRUND_GRENZE_ERREICHT: StringName = &"grenze_erreicht"
## Kein Grund: Der Eingriff hat einen Platz und damit einen Kontrollverlauf.
const GRUND_KEIN: StringName = &""

## Eingriffs-ID des Kerns (≠ 0).
var eingriff_id: int = 0
## Kommandoart als Name.
var kommando_art: StringName = &""
## Ziel je Art: Linie (`takt_setzen`, `schiffszahl_setzen`, `linie_kaufen`, `linie_aufloesen`), Fach-Code
## (`grundsatz_setzen`) oder Hafen (`kai_kaufen`).
var ziel: int = 0
## Wert des Ziels vor der Wirkung aus [member Wirkung.alter_wert] (Story 007, ADR-0015 Lücke 1a); 0 ohne Wirkung.
var alter_wert: int = 0
## Neuer Wert aus dem Kommando: Takt in Sekunden, Schiffszahl, Wahl-Code des Grundsatzes oder Kaizahl; 0 bei
## `linie_kaufen` und `linie_aufloesen`.
var neuer_wert: int = 0
## Gezahlter Betrag aus [member Wirkung.betrag] bei der Annahme (nie aus dem Hauptbuch); 0 ohne Kauf.
var betrag: int = 0
## Spielzeit der Annahme in Sekunden.
var t_i: int = 0
## Log-Index des Kommandos.
var log_index: int = 0
## Spielzeit des Zwischenstands des Fensters, zu dem der Eingriff gehört; -1, wenn der Nachweis keinen kennt.
var t_z: int = -1
## Wahr, wenn der Eingriff einen Platz im Kontingent seiner Art hat (also einen Kontrollverlauf).
var platz: bool = true
## [constant GRUND_KEIN] oder [constant GRUND_GRENZE_ERREICHT].
var grund: StringName = GRUND_KEIN
## Kumulierte Erlöse des Spielers in der Sekunde [member t_i] (`erl_ti`, GDD Regel 6), gelesen aus dem Register des
## Hauptverlaufs nach der Wirkung (Story 007; kein Eingriff bucht in seiner eigenen Wirkung Erlös). Rohzahl Geld.
var erl_ti: int = 0
## Wahr, wenn [member erl_ti] belastbar gelesen wurde. Falsch ohne Register oder bei ungültiger Messung (gesättigter Summand,
## fehlende Sicht); [member erl_ti] ist dann 0 und wird nie geschätzt.
var erl_ti_gueltig: bool = false
