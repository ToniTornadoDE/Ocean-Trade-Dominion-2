## Ergebnis des Ladens, vom Spielstand gefüllt, vom Kern gelesen (ADR-0002 Key Interfaces).
##
## Liegt hier, weil [SpeicherPort] es als Signalparameter braucht; Story 006 des
## Simulationskerns führt den Typ weiter.
class_name LadeErgebnis
extends RefCounted

## &"L1" bis &"L12" nach Einstieg Regel 2; L11 `woanders_geoeffnet` und L12 `lesen_gescheitert`
## stehen noch nicht im GDD (Story 045).
var code: StringName = &""
## Bei L4 bis L9 der Grund; bei L10 &"nicht_verfuegbar"; bei L11 &"woanders_geoeffnet"; bei L12
## &"lesen_gescheitert".
var grund: StringName = &""
## Nur Protokoll: &"keine_datenbank", &"beanspruchen_gescheitert" (§17), sonst &"".
var ursache: StringName = &""
## Nur bei L1: Marke ersetzen_offen bestand und der gewählte Platz trägt ihre Generation (§18).
var eintraege_fehlen: bool = false
## Nur bei L1: Marke import_geladen bestand und der gewählte Platz trägt ihre Generation (ADR-0002 §19).
var import_geladen: bool = false
## Aus klein; -1, wenn nicht vorhanden (Kern Regel 17; §9 Schritt 3).
var zuletzt_aktiv: int = -1
## Bestätigte Zielzeit eines endenden Fensters aus klein; -1, wenn keine
## (ADR-0001 Entscheidung 3: zielzeit_bestaetigt nach dem Laden).
var zielzeit: int = -1
