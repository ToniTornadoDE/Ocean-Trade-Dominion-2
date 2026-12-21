## Die eine Transformation der Karte vom Referenzraum der Weltdaten (390 × 844 dp) in Bild-dp (Karte Regel 6, Formel
## `stauchung_x`; Story karte/002).
##
## Sie wirkt nur auf Positionen: Maßstab, Versatz und im Lauf die waagrechte Stauchung. Strichstärken, Zeichengrößen und
## Schrift bleiben in dp (Art Bible: „Die Schriftgröße schrumpft nicht“); die [Zeichenliste] übernimmt sie unverändert.
## Die Werte für Maßstab und Versatz rechnet [KarteFormeln] (Story 003); wann die Stauchung gilt, legt Story 014 fest.
class_name KarteTransform
extends RefCounted

## Breite des Logstreifens im Lauf in dp (Art Bible, Zeitraffer). Gehört System 16; eine Konstante, kein Datenwert der Karte.
const STREIFEN_B: float = 56.0

## Maßstab Referenz → Bild (Übersicht `massstab_ue`, Nahsicht `nah_faktor · massstab_ue`).
var massstab: float = 1.0
## Bildlage der Referenz-Ecke (0, 0) in dp, ohne Stauchung.
var versatz: Vector2 = Vector2.ZERO
## Waagrechter Faktor der Stauchung im Lauf; 1 ohne Stauchung.
var stauchung_x: float = 1.0
## Linker Rand der gestauchten Fläche in dp; 0 ohne Stauchung.
var streifen_b: float = 0.0


## Baut eine Transformation mit [param m] als Maßstab und [param v] als Versatz, ohne Stauchung.
static func neu(m: float, v: Vector2) -> KarteTransform:
	var t: KarteTransform = KarteTransform.new()
	t.massstab = m
	t.versatz = v
	return t


## `stauchung_x = (B − streifen_b) / B` für die Bildbreite [param b]; 1 bei einer Breite bis 0.
static func stauchung_faktor(b: float, streifen: float = STREIFEN_B) -> float:
	if b <= 0.0:
		return 1.0
	return (b - streifen) / b


## Bildlage des Referenzpunkts [param p] in dp.
func nach_bild(p: Vector2) -> Vector2:
	return bild_aus_uebersicht(versatz + p * massstab)


## Bildlage eines Punkts, der ohne Stauchung bei [param p_ue] stünde: `streifen_b + x_ue · stauchung_x`, senkrecht gleich.
func bild_aus_uebersicht(p_ue: Vector2) -> Vector2:
	return Vector2(streifen_b + p_ue.x * stauchung_x, p_ue.y)


## Referenzlage des Bildpunkts [param p] in dp (Umkehrung von [method nach_bild]); Maßstab 0 liefert den Versatz-Ursprung.
func nach_referenz(p: Vector2) -> Vector2:
	var x_ue: float = (p.x - streifen_b) / stauchung_x if stauchung_x != 0.0 else p.x
	if massstab == 0.0:
		return Vector2.ZERO
	return (Vector2(x_ue, p.y) - versatz) / massstab


## Alle Punkte von [param punkte] nach [method nach_bild]; neue Liste.
func punkte_nach_bild(punkte: PackedVector2Array) -> PackedVector2Array:
	var aus: PackedVector2Array = PackedVector2Array()
	aus.resize(punkte.size())
	for i: int in punkte.size():
		aus[i] = nach_bild(punkte[i])
	return aus


## Kopie mit dem Maßstab mal [param faktor] (Nahsicht); Versatz und Stauchung bleiben.
func mit_faktor(faktor: float) -> KarteTransform:
	var t: KarteTransform = _kopie()
	t.massstab = massstab * faktor
	return t


## Kopie mit der Stauchung des Laufs für die Bildbreite [param b] (der ganze Bildschirm wird gestaucht).
func gestaucht(b: float) -> KarteTransform:
	var t: KarteTransform = _kopie()
	t.stauchung_x = stauchung_faktor(b)
	t.streifen_b = STREIFEN_B
	return t


func _kopie() -> KarteTransform:
	var t: KarteTransform = KarteTransform.neu(massstab, versatz)
	t.stauchung_x = stauchung_x
	t.streifen_b = streifen_b
	return t
