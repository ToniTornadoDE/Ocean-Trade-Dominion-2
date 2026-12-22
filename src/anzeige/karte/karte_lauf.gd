## Zustand des Zeitraffer-Laufs auf der Karte (Karte States „Lauf (Zeitraffer)“, Edge Case „Nah im Lauf“, Formel
## `stauchung_x`; ADR-0007 §1 und §3; Story karte/014).
##
## Reiner Darstellungszustand. Den Ereignisstrom liest der Zeitraffer (16), nicht die Karte: Sie erhält von 16 nur den Ruf
## „Lauf“, je Bild die gezeigte Zeit `t_lauf` und die Meldung „Ende“. Im Lauf steht die Karte in der Übersicht auf
## Petrol-Tief, waagrecht gestaucht für den Streifen von System 16, ohne Bahnen (Prognose, Nachweis), Frachtpunkte, Namen,
## Marken, Abdeckung, Führungsring und Heckwelle. Nach dem Ende gleitet [member anteil] in `lauf_ende_ms` linear auf 0: Die
## Karte fährt auf volle Breite und den Petrol-Grund; bei reduzierter Bewegung sofort.
class_name KarteLauf
extends RefCounted

## Ebenen, die im Lauf nicht gezeichnet werden: Bahnen (6), Frachtpunkte (10), Beschriftung (11), Engpass-Marken (12),
## Abdeckung (13) und Führungsring (14).
const EBENEN_AUS: Array[int] = [Zeichenliste.EBENE_BAHNEN, Zeichenliste.EBENE_FRACHTPUNKTE,
		Zeichenliste.EBENE_BESCHRIFTUNG, Zeichenliste.EBENE_ENGPASS, Zeichenliste.EBENE_ABDECKUNG,
		Zeichenliste.EBENE_FUEHRUNGSRING]

## `true` zwischen dem Ruf `lauf(true)` und dem Ende.
var an: bool = false
## Zuletzt gemeldete Zeit des gezeigten Stands in Spielsekunden; gilt nur mit [member t_gesetzt].
var t_lauf: int = 0
## `true`, sobald 16 in diesem Lauf eine Zeit gemeldet hat.
var t_gesetzt: bool = false
## Anteil der Lauf-Darstellung: 1 im Lauf, nach dem Ende linear auf 0 (Stauchung und Grund folgen ihm).
var anteil: KarteAbdeckung.Wert = KarteAbdeckung.Wert.new()


## Beginnt den Lauf: volle Lauf-Darstellung ohne Übergang, noch keine gemeldete Zeit.
func beginnen() -> void:
	an = true
	t_gesetzt = false
	anteil.setzen(1.0, 0)


## Merkt die gezeigte Zeit [param t] (Spielsekunden); außerhalb eines Laufs ohne Wirkung.
func zeit_setzen(t: int) -> void:
	if not an:
		return
	t_lauf = t
	t_gesetzt = true


## Beendet den Lauf; die Darstellung gleitet in [param dauer_ms] zurück (0: sofort). `false` ohne laufenden Lauf.
func beenden(dauer_ms: int) -> bool:
	if not an:
		return false
	an = false
	t_gesetzt = false
	anteil.setzen(0.0, dauer_ms)
	return true


## `true`, solange das Lauf-Bild gilt (im Lauf und während des Übergangs nach dem Ende).
func sichtbar() -> bool:
	return an or anteil.jetzt() > 0.0


## `true`, solange der Übergang nach dem Ende läuft.
func laeuft() -> bool:
	return anteil.laeuft()


## Zeit für den Ort der Rümpfe (Formel `rumpf_ort`): im Lauf die gemeldete Zeit, sonst [param spielzeit_s].
func zeit_fuer_ruempfe(spielzeit_s: float) -> float:
	return float(t_lauf) if an and t_gesetzt else spielzeit_s


## [param t] mit der Stauchung des Laufs für die Bildbreite [param breite] zum aktuellen [member anteil] (1: volle
## Stauchung `stauchung_x`, 0: keine); neue Transformation, [param t] bleibt unverändert.
func stauchen(t: KarteTransform, breite: float) -> KarteTransform:
	var a: float = anteil.jetzt()
	if a <= 0.0 or breite <= 0.0:
		return t
	var aus: KarteTransform = KarteTransform.neu(t.massstab, t.versatz)
	aus.stauchung_x = lerpf(1.0, KarteTransform.stauchung_faktor(breite), a)
	aus.streifen_b = KarteTransform.STREIFEN_B * a
	return aus


## Grundfarbe des Meers zum aktuellen [member anteil]: [param petrol] ohne Lauf, [param petrol_tief] im Lauf.
func grund(petrol: Color, petrol_tief: Color) -> Color:
	return petrol.lerp(petrol_tief, anteil.jetzt())


## Elemente des Lauf-Bildes aus [param elemente]: ohne die Ebenen [constant EBENEN_AUS]; das Meer (Ebene 1) als Kopie mit
## [param grund_farbe]. Die Eingabe bleibt unverändert.
static func filtern(elemente: Array[Zeichenliste.Element], grund_farbe: Color) -> Array[Zeichenliste.Element]:
	var aus: Array[Zeichenliste.Element] = []
	for el: Zeichenliste.Element in elemente:
		if EBENEN_AUS.has(el.ebene):
			continue
		if el.ebene == Zeichenliste.EBENE_MEER:
			var meer: Zeichenliste.Element = Zeichenliste.Element.new()
			meer.ebene = el.ebene
			meer.quelle = el.quelle
			meer.form = el.form
			meer.punkte = el.punkte
			meer.strich = el.strich
			meer.groesse = el.groesse
			meer.text = el.text
			meer.bildraum = el.bildraum
			meer.farbe = grund_farbe
			aus.append(meer)
			continue
		aus.append(el)
	return aus
