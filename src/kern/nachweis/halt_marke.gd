## Grenze eines Fork-Laufs (ADR-0006 §3, Halt auf der Sekundengrenze).
class_name HaltMarke
extends RefCounted

## t_ende bzw. Messpunkt in Sekunden.
var t_s: int = 0
## -1: Sekundenende (Form a); sonst Log-Index des neuen Eingriffs im Hauptverlauf (Form b).
var vor_log_index: int = -1
