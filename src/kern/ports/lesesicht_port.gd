## Lesezugriff der Darstellung auf den Kern (ADR-0007 §3, ADR-0001 Entscheidung 2).
##
## Alle Rückgaben sind unveränderlich oder Kopien; Lesen ändert nichts.
@abstract
class_name LesesichtPort
extends RefCounted


## Liefert den letzten Snapshot; unveränderlich, [member Snapshot.snapshot_id] streng steigend.
@abstract func snapshot() -> Snapshot

## Meldet die Zustandsschlüssel an, deren Lesesichten jeder folgende [method snapshot] baut und hält ([method Snapshot.sicht],
## simulationskern/073). Ersetzt eine frühere Anmeldung; eine leere Liste meldet alles ab. Nicht abstrakt, damit Doubles und
## Fork-Ports weiter gelten: Der Standard tut nichts, ihr [method Snapshot.sicht] liefert dann null.
func sichten_anmelden(_schluessel: Array[StringName]) -> void:
	pass

## Liefert den Status des Kerns: Zustand, Grund, arbeit_offen, oeffnen_seit, Fortschritt.
@abstract func kern_status() -> KernStatus

## Liefert Kopien der Log-Einträge ab [param ab_index], höchstens [param max_n].
@abstract func log_lesen(ab_index: int, max_n: int) -> Array[LogEintrag]

## Kopien der Logbuch-Zusammenfassungen ab Folgenummer [param ab_folge], höchstens [param max_n] Einträge zu je 6 Werten
## wie im Ereignisstrom; bei `stichtag` ist Wert 4 der Saldo der Periode und Wert 5 gleich 0 (ADR-0007 §3a Punkte 4 und 6,
## Nachtrag 2026-12-21). Liegt [param ab_folge] vor dem ältesten gehaltenen Eintrag, beginnt die Kopie beim ältesten.
## Lesen löscht nichts. Nur der Hauptverlauf führt Zusammenfassungen; ein Fork liefert ein leeres Array.
@abstract func zusammenfassungen_lesen(ab_folge: int, max_n: int) -> PackedInt64Array

## Folgenummer hinter dem neuesten Eintrag der Zusammenfassungen; streng steigend je Hauptverlauf, nach einer Gründung
## ab 0. Ein Fork liefert 0.
@abstract func zusammenfassungen_ende() -> int

## Zahl der Zusammenfassungen, die der volle Ring überschrieben hat (ADR-0007 §3a Punkt 7). Ein Fork liefert 0.
@abstract func zusammenfassungen_verworfen() -> int


## Log-Index des ersten Eintrags des laufenden Besuchs (ADR-0005 §7, Nachtrag 2026-12-15). Nicht abstrakt, damit
## ältere Ableitungen weiter gelten; die Standardantwort 0 heißt „kein Öffnen bekannt“.
func besuch_log_beginn() -> int:
	return 0


## Lesesicht der Prognose für den Snapshot [param snapshot] (ADR-0006 §2, ADR-0005 §7 Zeile Prognose), mit dessen
## `snapshot_id` und Spielzeit; null ohne Prognose. Nicht abstrakt wie [method besuch_log_beginn]. Das [LesesichtRegister]
## liefert sie nicht: Die Prognose hat keinen Zustandsabschnitt, und KI und andere Systeme dürfen sie nicht lesen.
func prognose_lesen(_snapshot: Snapshot) -> Lesesicht:
	return null


## Lesesicht des Nachweises für den Snapshot [param snapshot] (ADR-0005 §7 Zeilen Karte, Zeitraffer/Logbuch, Test-Messung), mit
## dessen `snapshot_id` und Spielzeit; null ohne angemeldeten Nachweis. Nicht abstrakt wie [method prognose_lesen]. Lesen ändert
## weder Prüfsumme noch Fehlerzähler.
func nachweis_lesen(_snapshot: Snapshot) -> Lesesicht:
	return null


## Lesesicht `verdraengt_bei_naechstem_eingriff` (ADR-0006 §3 „Verdrängung (S2-a)“, TR-nachweis-017): `t_z` des Fensters, dessen
## offene Kontrollaufträge der nächste Eingriff verdrängen würde; -1, wenn nichts verdrängt würde (weniger als
## `zwischenstand_max` Zwischenstände oder das älteste Fenster ohne offenen Auftrag). Nicht abstrakt wie [method nachweis_lesen];
## Lesen ändert weder Prüfsumme noch Fehlerzähler.
func verdraengt_bei_naechstem_eingriff() -> int:
	return -1
