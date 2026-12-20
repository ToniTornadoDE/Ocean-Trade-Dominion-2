## Port zur Plattform (ADR-0009 §2, Key Interfaces): der einzige Weg, auf dem Browser-Wissen ins Spiel kommt.
##
## Liefert eine unveränderliche [PlattformLage], Geräte-Speicher, ein Texteingabefeld über dem Canvas und Ansagen.
## Die Darstellung erreicht den Port nur über `Host.plattform()`. Implementierungen: [DesktopPlattform] (neutral),
## `WebPlattform` (Web-Build, Story 003) und `FestePlattform` (Tests). Kein `Node`.
@abstract
class_name PlattformPort
extends RefCounted

## Die Lage hat sich geändert; [param lage] ist ein neues Objekt.
signal lage_geaendert(lage: PlattformLage)
## Die Systemgeste Zurück wurde ausgelöst.
signal zurueck_geste()
## Der Text im geöffneten Eingabefeld hat sich geändert.
signal texteingabe_geaendert(text: String)
## Der Spieler hat die Texteingabe beendet (ADR-0009 §9, Nachtrag 2026-12-20). [param grund] ist `&"bestaetigt"` (Enter
## bzw. Return im einzeiligen Feld) oder `&"verlassen"` (das Feld hat den Fokus verloren). Der Port entfernt das Feld
## dabei nicht; ob und wann es verschwindet, entscheidet die Oberfläche über [method texteingabe_schliessen].
signal texteingabe_beendet(grund: StringName)


## Die aktuelle Lage.
@abstract func lage() -> PlattformLage


## Liest einen Geräte-Wert; `""`, wenn er fehlt.
@abstract func geraet_lesen(schluessel: String) -> String


## Schreibt einen Geräte-Wert; `true`, wenn er gespeichert wurde.
@abstract func geraet_schreiben(schluessel: String, wert: String) -> bool


## Öffnet ein Texteingabefeld der [param art] mit [param vorgabe] an der Stelle [param rechteck] (Godot-Bildeinheiten).
@abstract func texteingabe_oeffnen(art: StringName, vorgabe: String, rechteck: Rect2) -> void


## Ersetzt den Text des offenen Eingabefelds.
@abstract func texteingabe_setzen(text: String) -> void


## Schließt das Eingabefeld.
@abstract func texteingabe_schliessen() -> void


## Sagt [param text] an; wirkt nur, wenn `lage().ansage_ueber_host` gilt (ADR-0009 §10).
@abstract func live_ansage(text: String) -> void
