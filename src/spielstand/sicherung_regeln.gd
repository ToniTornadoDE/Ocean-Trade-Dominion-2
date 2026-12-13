## Sicherungsformeln des Spielstands (GDD spielstand.md, Formeln `platz_faellig` und
## `platz_frist_abgelaufen`, Regeln 7, 8 und 10; Story 011).
##
## Reine Funktionen auf Ganzzahlen und Wahrheitswerten. Die Uhr (Sekunden) liest der
## Aufrufer über den UhrPort, die Sichtbarkeit meldet der Kern; hier gibt es keine
## Zeitquelle. Alle Schwellen (`platz_takt_s`, `journal_platz_max`, `platz_frist_ms`)
## übergibt der Aufrufer aus `assets/data/spielstand/spielstand_werte.json`.
class_name SicherungRegeln
extends RefCounted

## Sicherungsnummer eines ungültigen Platzes (Regel 8: zählt bei der Nummernwahl als 0).
const UNGUELTIG: int = -1


## Ist ein Platz zu sichern? Formel `platz_faellig`: nur bei sichtbarem Tab, in Live, ohne
## offenen Journal-Eintrag und ohne offene Platztransaktion, und wenn der Takt abgelaufen
## ist oder das Journal voll ist. Springt die Uhr zurück, löst nur das Journal aus.
static func platz_faellig(sichtbar: bool, live: bool, eintrag_offen: bool, schreibt: bool,
		t_uhr_s: int, t_platz_ok_s: int, platz_takt_s: int,
		journal_ungesichert: int, journal_platz_max: int) -> bool:
	if not sichtbar or not live or eintrag_offen or schreibt:
		return false
	var vergangen_s: int = maxi(0, t_uhr_s - t_platz_ok_s)
	return vergangen_s >= platz_takt_s or journal_ungesichert >= journal_platz_max


## Zieht `t_platz_ok` auf die Uhr herunter, wenn die Uhr hinter ihn zurückgesprungen ist
## (AC-08); sonst bleibt er unverändert. Der Aufrufer prüft damit vor `platz_faellig`.
static func platz_ok_nachziehen(t_platz_ok_s: int, t_uhr_s: int) -> int:
	return mini(t_platz_ok_s, t_uhr_s)


## Formel `platz_frist_abgelaufen`: ein offenes Schreiben, dessen sichtbare Zeit seit dem
## Start die Frist erreicht hat. `t_sichtbar_ms` zählt nur bei sichtbarem Tab (ADR-0003 §6).
static func platz_frist_abgelaufen(schreibt: bool, t_sichtbar_ms: int, t_start_ms: int,
		platz_frist_ms: int) -> bool:
	return schreibt and t_sichtbar_ms - t_start_ms >= platz_frist_ms


## Index des Platzes, der als Nächstes geschrieben wird (Regel 8): ein ungültiger zuerst,
## sonst der mit der niedrigeren Sicherungsnummer; bei Gleichstand Platz 0. Ungültig ist
## [constant UNGUELTIG].
static func platz_waehlen(nummern: Array[int]) -> int:
	assert(nummern.size() == 2, "Es gibt genau zwei Plätze.")
	for i: int in 2:
		if nummern[i] == UNGUELTIG:
			return i
	return 0 if nummern[0] <= nummern[1] else 1


## Neue Sicherungsnummer (Regel 8): höchste gültige Nummer plus 1; ein ungültiger Platz
## zählt als 0.
static func naechste_nummer(nummern: Array[int]) -> int:
	var hoechste: int = 0
	for n: int in nummern:
		hoechste = maxi(hoechste, n)
	return hoechste + 1
