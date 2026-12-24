## Der Leseausschnitt eines Bildes der Karte: genau ein Snapshot, die daraus gelesenen Werte und die Zeichenliste
## (Karte Regel 1 und 2, ADR-0007 §1). Ein Objekt gilt für ein Bild; die Karte baut es in `_process` neu.
##
## Die Ebenen der Ebenenfolge (Regel 8) tragen je die `snapshot_id` des Bildes, damit „alle Ebenen eines Bildes aus einem
## Stand“ prüfbar ist. Die Zeichenelemente stehen in [member zeichenliste] (Story 002), gebaut mit [member transform].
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
## Ebenen von unten nach oben.
var ebenen: Array[Ebene] = []
## Kartenfläche dieses Bildes in dp (Regel 3, Story 003).
var kartenflaeche: Rect2 = Rect2()
## Maßstab der Übersicht `massstab_ue` dieses Bildes (Story 003); 1 ohne Bildgröße.
var massstab: float = 1.0
## Ruhe-Transformation des Ausschnitt-Ziels ohne Übergang und ohne Auto-Versatz; die Platzwahl rechnet nur mit ihr
## (Regel 11, Story 010). `null` ohne Bildgröße.
var transform_ruhe: KarteTransform = null
## Auto-Versatz `dy` in dp, der in [member transform] steckt (Regel 7; Story 011).
var versatz_dy: float = 0.0
## Transformation Referenz → Bild dieses Bildes (Story 002, Werte aus Story 003).
var transform: KarteTransform = null
## Zeichenliste dieses Bildes in Zeichenfolge; Test-Seam „Zeichenliste lesen“ (TR-karte-012).
var zeichenliste: Zeichenliste = null

## Sichtbare Zeit in ms, zu der Heckwelle und Kielwasser dieses Bildes stehen (nur Darstellung).
var sicht_ms: int = 0
## Fahrtstrecke je fahrendem Schiff ab dem Kern seines Starthafens in dp (Kielwasser, Story 028).
var rumpf_wege: Dictionary[int, float] = {}
## Kran und Container dieses Bildes (Zier, Story 027); nie in der Zeichenliste.
var kai: Array[KarteKaiZier.Kai] = []


## Baut die Ebenen der Zeichenliste, alle mit der Kennung von [member snapshot_id].
func ebenen_anlegen() -> void:
	ebenen.clear()
	for ordnung: int in range(1, EBENEN_ANZAHL + 1):
		var ebene: Ebene = Ebene.new()
		ebene.ordnung = ordnung
		ebene.snapshot_id = snapshot_id
		ebenen.append(ebene)
