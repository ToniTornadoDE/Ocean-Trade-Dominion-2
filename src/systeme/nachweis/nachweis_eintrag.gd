## Eintrag des Nachweises zu einem angenommenen Eingriff (Nachweis Story 006, GDD nachweis.md Regel 6, ADR-0006 §3).
## Reiner Wertträger ohne Logik (Story 012: er trägt auch die festgeschriebenen Werte nach dem Fertigstellen); der [Nachweis] legt ihn bei [method NachweisPort.kommando_angenommen] an. Er trägt keine
## Kopie der Prognose (die hält die Prognose je Eingriffs-ID). Story 007 ergänzt den alten Wert und `erl_ti`; der Eintrag
## gehört nicht zur Prüfsumme. Nur Ganzzahlen und Namen, damit er später als Wertbaum abgelegt werden kann.
class_name NachweisEintrag
extends RefCounted

## Grund „Grenze erreicht“: Der Eingriff hat in seinem Kontingent (Maßnahmen oder Investitionen) keinen Platz.
const GRUND_GRENZE_ERREICHT: StringName = &"grenze_erreicht"
## Grund „Zwischenstand fehlt“ (Story 009): Der Zwischenstand fehlt oder wurde verdrängt; kommt vom Kern.
const GRUND_ZWISCHENSTAND_FEHLT: StringName = &"zwischenstand_fehlt"
## Grund „Versuche erschöpft“ (Story 009): `kontroll_versuche_max` Versuche brachen ab; kommt vom Kern.
const GRUND_VERSUCHE_ERSCHOEPFT: StringName = &"versuche_erschoepft"
## Grund „Regeldaten geändert“ (Story 009): Die Regeldaten wechselten vor dem Halt; kommt vom Kern.
const GRUND_REGELDATEN_GEAENDERT: StringName = &"regeldaten_geaendert"
## Grund „Wert ungültig“: Die Messung ist ungültig (Story 014 setzt ihn; er entsteht im Nachweis, nie im Kern).
const GRUND_WERT_UNGUELTIG: StringName = &"wert_ungueltig"
## Die fünf Gründe für „nicht ermittelt“ (GDD Regel 12).
const GRUENDE: Array[StringName] = [
	GRUND_GRENZE_ERREICHT, GRUND_ZWISCHENSTAND_FEHLT, GRUND_VERSUCHE_ERSCHOEPFT, GRUND_REGELDATEN_GEAENDERT, GRUND_WERT_UNGUELTIG,
]
## Die drei Gründe, die der Kern über `kontrolle_nicht_ermittelt` melden darf.
const GRUENDE_KERN: Array[StringName] = [GRUND_ZWISCHENSTAND_FEHLT, GRUND_VERSUCHE_ERSCHOEPFT, GRUND_REGELDATEN_GEAENDERT]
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
## [constant GRUND_KEIN] oder einer der Gründe in [constant GRUENDE]; bei Gründen des Kerns erst mit der Freigabe des Fensters.
var grund: StringName = GRUND_KEIN
## Kumulierte Erlöse des Spielers in der Sekunde [member t_i] (`erl_ti`, GDD Regel 6), gelesen aus dem Register des
## Hauptverlaufs nach der Wirkung (Story 007; kein Eingriff bucht in seiner eigenen Wirkung Erlös). Rohzahl Geld.
var erl_ti: int = 0
## Wahr, wenn [member erl_ti] belastbar gelesen wurde. Falsch ohne Register oder bei ungültiger Messung (gesättigter Summand,
## fehlende Sicht); [member erl_ti] ist dann 0 und wird nie geschätzt.
var erl_ti_gueltig: bool = false

## Wahr, sobald der Eintrag fertiggestellt ist (Story 012): die folgenden Festwerte gelten und ändern sich nicht mehr.
var fertig: bool = false
## Wahr, wenn eine Prognose für den benötigten Messpunkt vorlag (sonst „ohne Prognose“).
var hat_prognose: bool = false
## Stufen-Index der Prognose `sp` am gewählten Messpunkt (−3 bis +3); 0 ohne Prognose. Feldname ohne „stufe“ wegen des
## Architektur-Scans (Story nachweis/004 AC-3).
var sp: int = 0
## Stufen-Index des Ergebnisses `se` (`stufe_idx`, −3 bis +3), mit den Schwellen beim Fertigstellen gerechnet.
var se: int = 0
## `ergebnis` des Eingriffs (Rohzahl), beim Fertigstellen festgeschrieben.
var ergebnis: int = 0
## `basis` des Eingriffs (> 0), beim Fertigstellen festgeschrieben.
var basis: int = 1
## Vergleichscode (`NachweisVergleich`: −1 schwächer, 0 wie, +1 stärker, 2 anders, 9 ohne Prognose).
var vergleich: int = 9
## `abstand = se − sp`; nur gültig, wenn [member hat_prognose] wahr ist.
var abstand: int = 0
## Wahr, wenn der Eintrag für die Trefferquote zählt (nur mit Prognose).
var fuer_trefferquote: bool = false
## Dominanter Erklärwert (`ursache`, 0 bis 3: 0 keine, 1 teu, 2 wartezeit, 3 wartend), beim Fertigstellen festgeschrieben (Story 015).
var ursache: int = 0
## Beiträge `c_v` der drei Erklärwerte in der Reihenfolge teu, wartezeit, wartend; ein ungültiger Erklärwert steht auf 0 (GDD AC-28).
## Leer, solange der Eintrag nicht fertig ist.
var beitraege: Array[int] = []
## Zahl der Eingriffe mit Kontrollverlauf im Fenster (Plätze), gesetzt beim Fertigstellen des Fensters (Story 015, GDD AC-41):
## Bei k = 1 gibt es keinen Rest, und die Wirkung eines Eingriffs ohne Platz bleibt unbenannt. 0, solange nicht gesetzt.
var k: int = 0
