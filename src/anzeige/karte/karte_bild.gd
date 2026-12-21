## Der Leseausschnitt eines Bildes der Karte: genau ein Snapshot, die daraus gelesenen Werte und die Zeichenliste
## (Karte Regel 1 und 2, ADR-0007 §1). Ein Objekt gilt für ein Bild; die Karte baut es in `_process` neu.
##
## Gerüst: Inhalt und Ordnung der Zeichenliste legt Story 002 fest. Bis dahin gibt es die Ebenen der Ebenenfolge (Regel 8)
## ohne Zeichenelemente; jede trägt die `snapshot_id` des Bildes, damit „alle Ebenen eines Bildes aus einem Stand“ prüfbar ist.
class_name KarteBild
extends RefCounted

## Zahl der Ebenen der Ebenenfolge von unten nach oben (Karte Regel 8).
const EBENEN_ANZAHL: int = 14


## Eine Ebene der Zeichenliste; sie trägt den Stand, aus dem sie gebaut ist.
class Ebene extends RefCounted:
	## 1 (unten) bis [constant KarteBild.EBENEN_ANZAHL] (oben).
	var ordnung: int = 0
	## Kennung des Snapshots, aus dem die Ebene gebaut ist.
	var snapshot_id: int = 0


## Der Snapshot des Bildes; unveränderlich, bis zum Zeichnen gehalten.
var snapshot: Snapshot = null
## Kennung des Snapshots dieses Bildes.
var snapshot_id: int = 0
## Hausfarbe der eigenen Routen, Ringe und Marken (aus der Lesesicht der Identität, sonst der Rückfall Minze).
var hausfarbe: Color = Color.BLACK
## Wirksamer Wert „Bewegung reduzieren“ in diesem Bild.
var bewegung_reduziert: bool = false
## Lage der Plattform in diesem Bild.
var lage: PlattformLage = null
## Zeichenliste: Ebenen von unten nach oben.
var ebenen: Array[Ebene] = []


## Baut die Ebenen der Zeichenliste, alle mit der Kennung von [member snapshot_id].
func ebenen_anlegen() -> void:
	ebenen.clear()
	for ordnung: int in range(1, EBENEN_ANZAHL + 1):
		var ebene: Ebene = Ebene.new()
		ebene.ordnung = ordnung
		ebene.snapshot_id = snapshot_id
		ebenen.append(ebene)
