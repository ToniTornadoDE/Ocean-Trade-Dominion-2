## Rümpfe in der Zeichenliste (Karte Regeln 2 und 9, Formel `rumpf_ort`; Schiffe und Reisen AC-53; ADR-0007 §1 und §5;
## Story karte/004).
##
## Liest nur Werte aus der Lesesicht von Schiffe und Reisen, als [Rumpf] übergeben, und baut daraus Zeichenelemente:
## stehende Rümpfe auf Ebene 7 (fremde unter eigenen), fahrende fremde auf Ebene 8, fahrende eigene auf Ebene 9 mit
## Heckwelle. Nur fahrende Rümpfe werden zwischen zwei Snapshots auf der Bogenlänge weiterbewegt. Die Heckwelle ist reine
## Darstellung: Ihre Phase hängt nur an `quelle` und der sichtbaren Zeit, sie wird nie in den Kern gerechnet.
## Aussehen je Zustand und Form der Heckwelle legt Story 018 fest; hier nur Lage, Ebene, Farbe und Phase.
class_name EbeneRumpf
extends RefCounted

## Abstand der Sortierschlüssel eigener stehender Rümpfe auf Ebene 7, damit fremde darunter liegen (Regel 8).
const EIGENE_OBEN: int = 1 << 48


## Ein Rumpf, wie die Karte ihn aus der Lesesicht liest.
class Rumpf extends RefCounted:
	## Kennung des Schiffs (Sortierschlüssel und Phase der Heckwelle).
	var quelle: int = 0
	var besitzer: int = 0
	## `true` für einen fahrenden Rumpf (Abschnitt der Linie oder Überführung).
	var faehrt: bool = false
	## Starthafen des Abschnitts bzw. aktueller Hafen eines stehenden Rumpfs.
	var hafen: int = 0
	## Zielhafen des Abschnitts; bei stehenden Rümpfen ohne Bedeutung.
	var ziel_hafen: int = 0
	## Abfahrt und Ankunft des Abschnitts in Spielsekunden.
	var t_start: int = 0
	var t_ankunft: int = 0


## Ergebnis eines Aufbaus: Rümpfe und Heckwellen getrennt (Tests zählen die Heckwellen).
class Ergebnis extends RefCounted:
	var ruempfe: Array[Zeichenliste.Element] = []
	var heckwellen: Array[Zeichenliste.Element] = []

	## Heckwellen und Rümpfe in Zeichenfolge (die Heckwelle unter ihrem Rumpf).
	func elemente() -> Array[Zeichenliste.Element]:
		var aus: Array[Zeichenliste.Element] = []
		aus.append_array(heckwellen)
		aus.append_array(ruempfe)
		return aus


## Anteil `a` der Formel `rumpf_ort`: `clamp((t − t_start) / (t_ankunft − t_start), 0, 1)`, falls `t_ankunft > t_start`,
## sonst 1. [param t] darf Bruchteile tragen (sichtbare Zeit seit dem Snapshot).
static func anteil(t: float, t_start: int, t_ankunft: int) -> float:
	if t_ankunft <= t_start:
		return 1.0
	return clampf((t - float(t_start)) / float(t_ankunft - t_start), 0.0, 1.0)


## `rumpf_ort`: Punkt des Bogens [param bogen] bei Bogenlänge `a · laenge(bogen)`.
static func ort(t: float, t_start: int, t_ankunft: int, bogen: PackedVector2Array) -> Vector2:
	return KarteBogen.punkt_bei(bogen, anteil(t, t_start, t_ankunft) * KarteBogen.laenge(bogen))


## Versatz der Heckwelle je Rumpf in ms: `quelle mod periode` (Schiffe AC-53; Periode `heckwelle_ms` 1600).
static func heckwelle_versatz_ms(quelle: int, periode_ms: int) -> int:
	return posmod(quelle, maxi(1, periode_ms))


## Phase der Heckwelle in [code][0, 1)[/code] zur sichtbaren Zeit [param sicht_ms]; nur Darstellung.
static func heckwelle_phase(quelle: int, sicht_ms: int, periode_ms: int) -> float:
	var p: int = maxi(1, periode_ms)
	return float(posmod(sicht_ms + heckwelle_versatz_ms(quelle, p), p)) / float(p)


## Baut die Elemente aller [param ruempfe] zur Zeit [param t] (Spielzeit des Snapshots plus sichtbare Zeit, in s) für den
## Spieler [param spieler]. [param bogen_quelle] ist `func(von: int, nach: int) -> PackedVector2Array` im Referenzraum (leer,
## wenn die Darstellungsdaten fehlen), [param hafen_lage] ist `func(hafen: int) -> Variant` mit `Vector2` oder `null`.
## Ohne Bogen fährt der Rumpf auf der Geraden zwischen den Häfen; ohne Hafenlage entfällt er. [param heckwelle] `false`
## (reduzierte Bewegung) lässt die Heckwellen weg; [param sicht_ms] ist die sichtbare Zeit für ihre Phase.
static func bauen(ruempfe: Array[Rumpf], t: float, spieler: int, hausfarbe: Color, werte: KarteWerte,
		bogen_quelle: Callable, hafen_lage: Callable, heckwelle: bool, sicht_ms: int) -> Ergebnis:
	var erg: Ergebnis = Ergebnis.new()
	for r: Rumpf in ruempfe:
		var eigen: bool = r.besitzer == spieler
		var farbe: Color = hausfarbe if eigen else werte.fremd_1
		var start: Variant = hafen_lage.call(r.hafen)
		if not (start is Vector2):
			continue
		if not r.faehrt:
			erg.ruempfe.append(_element(Zeichenliste.EBENE_STEHENDE_RUEMPFE,
					r.quelle + (EIGENE_OBEN if eigen else 0), start as Vector2, Vector2.RIGHT, farbe, werte))
			continue
		var bogen: PackedVector2Array = bogen_quelle.call(r.hafen, r.ziel_hafen) as PackedVector2Array
		if bogen.size() < 2:
			var ziel: Variant = hafen_lage.call(r.ziel_hafen)
			if not (ziel is Vector2):
				continue
			bogen = KarteBogen.gerade(start as Vector2, ziel as Vector2)
		var l: float = anteil(t, r.t_start, r.t_ankunft) * KarteBogen.laenge(bogen)
		var p: Vector2 = KarteBogen.punkt_bei(bogen, l)
		var richtung: Vector2 = KarteBogen.richtung_bei(bogen, l)
		var ebene: int = Zeichenliste.EBENE_FAHRENDE_EIGENE if eigen else Zeichenliste.EBENE_FAHRENDE_FREMDE
		if eigen and heckwelle:
			var welle: Zeichenliste.Element = _element(ebene, r.quelle, p, -richtung, farbe, werte)
			welle.groesse = werte.heckwelle_l * (0.5 + 0.5 * heckwelle_phase(r.quelle, sicht_ms, int(werte.heckwelle_ms)))
			welle.strich = maxf(1.0, werte.rumpf_strich * 0.5)
			welle.farbe = Color(farbe, 0.5)
			erg.heckwellen.append(welle)
		erg.ruempfe.append(_element(ebene, r.quelle, p, richtung, farbe, werte))
	return erg


static func _element(ebene: int, quelle: int, p: Vector2, richtung: Vector2, farbe: Color,
		werte: KarteWerte) -> Zeichenliste.Element:
	var el: Zeichenliste.Element = Zeichenliste.Element.new()
	el.ebene = ebene
	el.quelle = quelle
	el.form = Zeichenliste.FORM_RUMPF
	el.punkte = PackedVector2Array([p, richtung])
	el.groesse = werte.rumpf_l
	el.strich = werte.rumpf_strich
	el.farbe = farbe
	return el
