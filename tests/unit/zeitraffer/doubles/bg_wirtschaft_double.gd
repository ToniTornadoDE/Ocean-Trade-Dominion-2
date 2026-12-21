## Fake-Leser der Lesesicht von Wirtschaft und Abrechnung für die Besuchsgrenze (Zeitraffer-Story 008). Liefert zu jedem
## Snapshot eine [WirtschaftLesesicht] mit [member kasse] für Besitzer 1, ohne Konto oder `null`. Per `preload` laden; kein
## `class_name`, weil parallele Stories im selben Ordner eigene Doubles anlegen.
extends RefCounted

## Kasse von Besitzer 1, die die nächste Sicht trägt.
var kasse: int = 0
## false: die Sicht trägt kein Konto für Besitzer 1.
var hat_konto: bool = true
## false: es gibt keine Sicht (`null`).
var hat_sicht: bool = true
## Spielzeit des zuletzt übergebenen Snapshots; -1 vor dem ersten Lesen.
var zuletzt_gelesen_s: int = -1


## Der Leser als Callable `func(snapshot: Snapshot) -> Lesesicht`.
func leser() -> Callable:
	return lesen


## Lesesicht zum [param snapshot] nach den Feldern oben.
func lesen(snapshot: Snapshot) -> Lesesicht:
	zuletzt_gelesen_s = snapshot.spielzeit_s
	if not hat_sicht:
		return null
	var sicht: WirtschaftLesesicht = WirtschaftLesesicht.new()
	sicht.gueltig_ab_s = snapshot.spielzeit_s
	if hat_konto:
		sicht.besitzer = 1
		sicht.kasse = kasse
		sicht.kassen[1] = kasse
	return sicht
