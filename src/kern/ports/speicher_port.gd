## Port zum Speicher des Spielstands (ADR-0001 Entscheidung 1, ADR-0002 Key Interfaces).
##
## Der Kern definiert ihn und hängt nur von dieser Schnittstelle ab; der Spielstand
## implementiert ihn. Schreibaufrufe sind asynchron: Sie liefern eine Auftrags-ID
## (Zähler unter 2^31), und das Ergebnis kommt erst bei der Bestätigung der
## Transaktion (oncomplete) über [signal geschrieben] bzw. [signal welt_angelegt].
@abstract
class_name SpeicherPort
extends RefCounted

## Ergebnis eines Schreibauftrags: &"ok", &"gescheitert", &"woanders_geoeffnet"
## oder &"speicher_voll".
signal geschrieben(auftrag_id: int, ergebnis: StringName)

## Ergebnis des Ladens (L1 bis L10 nach Einstieg Regel 2). L10 "Speichern nicht
## möglich" (IndexedDB fehlt) heißt im Port &"nicht_verfuegbar" (Vorschlag der ADR).
signal geladen(ergebnis: LadeErgebnis)

## Ergebnis der Gründung einer neuen Welt (ADR-0002 §16): &"ok", &"gescheitert",
## &"woanders_geoeffnet" oder &"nicht_verfuegbar".
signal welt_angelegt(auftrag_id: int, ergebnis: StringName)


## Beansprucht die nächste Generation und lädt (Schritte 2 bis 6 der Ladereihenfolge).
## Das Ergebnis kommt über [signal geladen].
@abstract func laden_starten(regeln: Regeldaten) -> void

## Schreibt einen Platz; der Spielstand wählt A oder B nach Regel 8.
## Liefert die Auftrags-ID.
@abstract func platz_schreiben(abschnitte: Dictionary, kopf: PlatzKopf) -> int

## Hängt einen Journal-Eintrag an; Wächterprüfung in derselben Transaktion.
## Liefert die Auftrags-ID.
@abstract func journal_anhaengen(log_index: int, kommando: Kommando) -> int

## Entfernt Einträge bis [param log_ende], wenn beide Plätze sie bestätigt
## enthalten (Regel 9). Liefert die Auftrags-ID.
@abstract func journal_kuerzen(log_ende: int) -> int

## Schreibt einen Wert in den Store klein (zuletzt_aktiv, zielzeit).
## Liefert die Auftrags-ID.
@abstract func klein_schreiben(schluessel: StringName, wert: int) -> int

## Liefert true, solange eine Platztransaktion offen ist.
@abstract func schreibt() -> bool

## Liefert die beanspruchte Generation dieser Sitzung.
@abstract func generation() -> int

## Gründung einer neuen Welt (ADR-0002 §16): neue Generation, Platz A und B
## nacheinander bestätigt. Liefert die Auftrags-ID, oder -1, wenn schon eine
## Gründung läuft oder eine gescheitert ist (bis zum Neuladen). Das Ergebnis
## kommt über [signal welt_angelegt].
@abstract func welt_anlegen(abschnitte: Dictionary, kopf: PlatzKopf) -> int
