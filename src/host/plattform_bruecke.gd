## Naht zwischen [WebPlattform] und dem Browser-Skript `otdPlattform` (ADR-0009 §1, §2).
##
## Kapselt jeden Zugriff auf `JavaScriptBridge`, damit der Adapter ohne Browser testbar bleibt. Implementierungen:
## [WebBruecke] (Web-Build) und `FakePlattformBruecke` (Tests). Das Skript meldet über den angemeldeten Rückruf
## `ziel(art: StringName, wert: Variant, feld: int)`: `&"text"` (Wert ist der Feldtext), `&"beendet"` (Wert ist der
## Grund) und `&"fokus"` (das Feld hat den Fokus bekommen); ohne Feldbezug (`feld` ist -1) `&"tastatur"` (Rohhöhe in
## CSS-Pixeln), `&"schrift"`, `&"safe"` (vier Werte in CSS-Pixeln), `&"bewegung"` (bool) und `&"zurueck"` (Zurück-Geste).
## Die Konstanten `MELDUNG_*` von [WebPlattform] nennen Art und Wert. `feld` ist die Nummer, mit der [method feld_oeffnen]
## das Feld angelegt hat. Kein `Node`.
@abstract
class_name PlattformBruecke
extends RefCounted


## `true`, wenn das Skript `otdPlattform` erreichbar ist.
@abstract func verfuegbar() -> bool


## Meldet den Rückruf `ziel` an (Signatur siehe Klassenkommentar); ein späterer Aufruf ersetzt den früheren.
@abstract func rueckruf_anmelden(ziel: Callable) -> void


## Legt das Feld [param feld] der [param art] (`&"import_text"` ist ein `<textarea>`, sonst ein `<input>`) mit
## [param vorgabe] an der Stelle [param rechteck_css] an, in CSS-Pixeln relativ zur linken oberen Ecke des Canvas. Ein
## offenes Feld wird ersetzt, ohne dass das Skript dessen Ende meldet.
@abstract func feld_oeffnen(feld: int, art: StringName, vorgabe: String, rechteck_css: Rect2) -> void


## Schreibt [param text] ins offene Feld; das löst keine Meldung `&"text"` aus.
@abstract func feld_setzen(text: String) -> void


## Entfernt das offene Feld und gibt dem Canvas den Fokus; das Skript meldet dabei kein Ende.
@abstract func feld_schliessen() -> void


## Breite des Canvas in CSS-Pixeln (Bezug der Umrechnung nach Godot-Einheiten).
@abstract func fenster_breite_css() -> float


## Liest den Text unter [param schluessel] aus dem Geräte-Speicher (`localStorage`, ADR-0009 §8), synchron; `""`, wenn er
## fehlt, der Speicher nicht erreichbar ist oder `getItem` wirft.
@abstract func geraet_lesen_roh(schluessel: String) -> String


## Schreibt [param wert] unter [param schluessel] in den Geräte-Speicher, synchron; `false`, wenn `setItem` wirft oder
## der Speicher nicht erreichbar ist.
@abstract func geraet_schreiben_roh(schluessel: String, wert: String) -> bool
