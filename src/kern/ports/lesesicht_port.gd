## Lesezugriff der Darstellung auf den Kern (ADR-0007 §3, ADR-0001 Entscheidung 2).
##
## Alle Rückgaben sind unveränderlich oder Kopien; Lesen ändert nichts.
@abstract
class_name LesesichtPort
extends RefCounted


## Liefert den letzten Snapshot; unveränderlich, [member Snapshot.snapshot_id] streng steigend.
@abstract func snapshot() -> Snapshot

## Liefert den Status des Kerns: Zustand, Grund, arbeit_offen, oeffnen_seit, Fortschritt.
@abstract func kern_status() -> KernStatus

## Liefert Kopien der Log-Einträge ab [param ab_index], höchstens [param max_n].
@abstract func log_lesen(ab_index: int, max_n: int) -> Array[LogEintrag]


## Log-Index des ersten Eintrags des laufenden Besuchs (ADR-0005 §7, Nachtrag 2026-12-15). Nicht abstrakt, damit
## ältere Ableitungen weiter gelten; die Standardantwort 0 heißt „kein Öffnen bekannt“.
func besuch_log_beginn() -> int:
	return 0
