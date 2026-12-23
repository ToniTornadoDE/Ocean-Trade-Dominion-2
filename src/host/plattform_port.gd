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
## Der Bildfaktor hat sich geändert (Browser-Zoom, anderer Bildschirm); siehe [method bildfaktor].
signal bildfaktor_geaendert(faktor: float)
## Die Systemgeste Zurück wurde ausgelöst.
signal zurueck_geste()
## Der Text im geöffneten Eingabefeld hat sich geändert.
signal texteingabe_geaendert(text: String)
## Der Spieler hat die Texteingabe beendet (ADR-0009 §9, Nachtrag 2026-12-20). [param grund] ist `&"bestaetigt"` (Enter
## bzw. Return im einzeiligen Feld) oder `&"verlassen"` (das Feld hat den Fokus verloren). Der Port entfernt das Feld
## dabei nicht; ob und wann es verschwindet, entscheidet die Oberfläche über [method texteingabe_schliessen].
signal texteingabe_beendet(grund: StringName)
## Der Finger liegt auf der Tippfläche [param kennung] oder hat sie verlassen (ADR-0009 §13); für den Druckzustand.
signal tippflaeche_gedrueckt(kennung: int, gedrueckt: bool)
## Ergebnis eines Tipps auf die Tippfläche [param kennung], je Tipp genau einmal: [constant TIPP_OK],
## [constant TIPP_ABGEBROCHEN], [constant TIPP_GESCHEITERT] oder [constant TIPP_ZU_GROSS]. [param daten] trägt nur bei
## [constant TIPP_DATEI_WAEHLEN] den Inhalt der Datei. Ein begonnener Tipp meldet sein Ergebnis auch dann, wenn die
## Fläche inzwischen entfernt oder neu gesetzt ist. Beim Download heißt „ok“ nur, dass er angestoßen wurde.
signal tippflaeche_ergebnis(kennung: int, ergebnis: StringName, daten: PackedByteArray)

## Art einer Tippfläche: Inhalt als Datei teilen, ersatzweise herunterladen.
const TIPP_DATEI_SICHERN: StringName = &"datei_sichern"
## Art einer Tippfläche: Inhalt (UTF-8) in die Zwischenablage kopieren.
const TIPP_TEXT_KOPIEREN: StringName = &"text_kopieren"
## Art einer Tippfläche: eine Datei wählen und lesen; ohne Inhalt.
const TIPP_DATEI_WAEHLEN: StringName = &"datei_waehlen"
## Ergebnis: ausgeführt.
const TIPP_OK: StringName = &"ok"
## Ergebnis: Der Spieler hat abgebrochen; kein Fehler.
const TIPP_ABGEBROCHEN: StringName = &"abgebrochen"
## Ergebnis: vom Browser abgelehnt oder nicht möglich.
const TIPP_GESCHEITERT: StringName = &"gescheitert"
## Ergebnis: Die gewählte Datei ist größer als die Grenze aus den Daten und wurde nicht gelesen.
const TIPP_ZU_GROSS: StringName = &"zu_gross"
## Kennung der Tippfläche „Datei sichern / teilen“ und „Rohexport sichern / teilen“.
const TIPPFLAECHE_EXPORT_DATEI: int = 1
## Kennung der Tippfläche „Als Text kopieren“.
const TIPPFLAECHE_EXPORT_TEXT: int = 2
## Kennung der Tippfläche „Datei wählen“.
const TIPPFLAECHE_IMPORT_DATEI: int = 3
## Kennung der Tippfläche „Als Text kopieren“ im Sheet „Messung teilen“.
const TIPPFLAECHE_MESSUNG_TEXT: int = 4
## Kennung der Tippfläche „Datei teilen“ im Sheet „Messung teilen“.
const TIPPFLAECHE_MESSUNG_DATEI: int = 5


## Die aktuelle Lage.
@abstract func lage() -> PlattformLage


## Bildpixel je CSS-Pixel (ADR-0009 §2), größer 0. Der Host setzt ihn als Inhaltsskalierung des Fensters; damit ist eine
## Godot-Bildeinheit (1 dp) ein CSS-Pixel. Ohne Browser immer 1.
func bildfaktor() -> float:
	return 1.0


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


## Legt die Tippfläche [param kennung] der [param art] über das Bild (ADR-0009 §13) oder ersetzt sie. Der Tipp läuft
## im Browser, nicht über Godot: Alles Nötige muss vorher hier stehen. [param rechteck] in Godot-Bildeinheiten;
## [param name] ist die Beschriftung für Vorleseprogramme und bei [constant TIPP_DATEI_SICHERN] der Dateiname;
## [param inhalt] sind die Bytes der Datei bzw. der Text als UTF-8. Falsch, wenn keine Fläche liegt (Desktop, Skript
## fehlt); dann liegt auch keine frühere mehr, und der Eintrag meldet beim Tipp „nicht geklappt“.
@abstract func tippflaeche_setzen(kennung: int, art: StringName, rechteck: Rect2, name: String, inhalt: PackedByteArray) -> bool


## Rückt die Tippfläche [param kennung] an [param rechteck]; ohne Fläche ohne Wirkung.
@abstract func tippflaeche_bewegen(kennung: int, rechteck: Rect2) -> void


## Entfernt die Tippfläche [param kennung]; ohne Fläche ohne Wirkung.
@abstract func tippflaeche_entfernen(kennung: int) -> void
