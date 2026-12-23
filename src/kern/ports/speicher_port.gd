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

var _scheibenweg_gemeldet: bool = false


## Beansprucht die nächste Generation und lädt (Schritte 2 bis 6 der Ladereihenfolge).
## Das Ergebnis kommt über [signal geladen].
@abstract func laden_starten(regeln: Regeldaten) -> void

## Schreibt einen Platz; der Spielstand wählt A oder B nach Regel 8.
## Liefert die Auftrags-ID.
@abstract func platz_schreiben(abschnitte: Dictionary, kopf: PlatzKopf) -> int

## Schreibt einen Platz mit dem Kodieren in Scheiben (ADR-0002 §10, Story spielstand/048): Der Port nimmt die Abschnitte
## am Aufruf (dem Ereignisrand) tief in Besitz, kodiert danach in Scheiben von höchstens [param c_max_us] und liefert die
## Auftrags-ID oder -1, wenn nichts beginnt. [param log_ende] ist der erste Log-Index, den der Platz nicht mehr enthält.
## Das Ergebnis kommt wie bei [method platz_schreiben] über [signal geschrieben]. Der Standard schreibt in einem Zug
## (Rückfall für Fakes und Ports ohne Scheibenweg) und warnt einmal je Port. Mit [param c_max_us] 0 ist ein Zug verlangt.
func platz_schreiben_in_scheiben(abschnitte: Dictionary, kopf: PlatzKopf, c_max_us: int, _log_ende: int) -> int:
	if c_max_us > 0 and not _scheibenweg_gemeldet:
		_scheibenweg_gemeldet = true
		push_warning("SpeicherPort: kein Scheibenweg, schreibt in einem Zug (c_max_us %d wird nicht eingehalten)" % c_max_us)
	return platz_schreiben(abschnitte, kopf)


## Schreibt einen Zwischenstand einmal als eigenen Datensatz unter `zwischenstand/<t_z>` im Store `plaetze` (ADR-0015
## Lücke 4a), mit Wächterprüfung in derselben Transaktion (ADR-0002 §4). [param abschnitte] und [param kopf] wie bei
## [method platz_schreiben], ohne Eigenabschnitte. Das Kodieren läuft in Scheiben von höchstens [param c_max_us] wie bei
## [method platz_schreiben_in_scheiben]. Die Plätze A und B bleiben unberührt. Liefert die Auftrags-ID oder -1, wenn nichts
## beginnt; das Ergebnis kommt über [signal geschrieben]. Der Standard hat keine Wirkung und liefert -1.
func zwischenstand_schreiben_in_scheiben(_t_z: int, _abschnitte: Dictionary, _kopf: PlatzKopf, _c_max_us: int) -> int:
	return -1


## Löscht den Datensatz `zwischenstand/<t_z>`; ohne Datensatz bleibt der Speicher unverändert und das Ergebnis ist &"ok".
## Liefert die Auftrags-ID oder -1; das Ergebnis kommt über [signal geschrieben]. Der Standard hat keine Wirkung und
## liefert -1.
func zwischenstand_loeschen(_t_z: int) -> int:
	return -1


## Schreibt die Versuchsmarken aller Aufträge nach `klein`, je Auftrag ein Satz `[t_z, eingriff_id, versuche]`, die ganze
## Liste in einer Transaktion; eine zweite Liste ersetzt die erste, eine leere löscht den Eintrag (ADR-0015 Regel 3,
## Nachtrag 2026-12-23). Liefert die
## Auftrags-ID oder -1; das Ergebnis kommt über [signal geschrieben]. Der Standard hat keine Wirkung und liefert -1.
func kontroll_versuche_schreiben(_marken: Array[PackedInt64Array]) -> int:
	return -1


## Ist ein Platz in Scheiben in Arbeit? Der Standard sagt nein.
func kodieren_offen() -> bool:
	return false


## Verwirft ein laufendes Kodieren, damit der Kern den aktuellen Stand in einem Zug schreiben kann (beim Verstecken).
## Liefert true, wenn eines verworfen wurde. Der Standard tut nichts.
func kodieren_verwerfen() -> bool:
	return false


## Eine Scheibe des Kodierens aus [param budget_us], nach Live und vor der Prognose. Liefert true, wenn das Kodieren
## damit endete. Der Standard tut nichts.
func kodieren_scheibe(_scheiben: ScheibenPort, _budget_us: int) -> bool:
	return false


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
