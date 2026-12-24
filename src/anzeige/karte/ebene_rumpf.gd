## Rümpfe in der Zeichenliste (Karte Regeln 2 und 9, Formel `rumpf_ort`; Schiffe und Reisen AC-53; ADR-0007 §1 und §5;
## Story karte/004).
##
## Liest nur Werte aus der Lesesicht von Schiffe und Reisen, als [Rumpf] übergeben, und baut daraus Zeichenelemente:
## stehende Rümpfe auf Ebene 7 (fremde unter eigenen), fahrende fremde auf Ebene 8, fahrende eigene auf Ebene 9 mit
## Heckwelle. Nur fahrende Rümpfe werden zwischen zwei Snapshots auf der Bogenlänge weiterbewegt. Die Heckwelle ist reine
## Darstellung: Ihre Phase hängt nur an `quelle` und der sichtbaren Zeit, sie wird nie in den Kern gerechnet.
## Aussehen (Story 018, Schiffe und Reisen Visual): Kein Rumpf trägt Hausfarbe. Eigene Rümpfe sind Knochenweiß, fremde
## Fremd 1 und immer gefüllt; eigene in Überführung, Unzugeteilt oder `ausscheidend` sind Umriss (Kontur Knochenweiß, innen
## Petrol). Maße und Segmente je Klasse aus `rumpf_klassen`. Unzugeteilte fremde Schiffe zeichnet die Karte nicht. Die
## Heckwelle sind `welle_marken` Marken im Abstand `welle_abstand` hinter dem Heck, die je Periode um `welle_abstand` nach
## hinten wandern und ausblenden: auf der Route Striche in Petrol, auf einer Überführung Punkte in Knochen-Zwei.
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
	## Schiffsklasse (Schlüssel in `rumpf_klassen`; Story 018).
	var klasse: StringName = &""
	## Zustand `Überführung`: fährt ohne Route (Umriss, Heckwelle aus Punkten; Story 018).
	var ueberfuehrung: bool = false
	## Zustand `Unzugeteilt` (eigen: Umriss; fremd: nicht gezeichnet; Story 018).
	var unzugeteilt: bool = false
	## Merkmal `ausscheidend` (eigen: Umriss; Story 018).
	var ausscheidend: bool = false
	## Zustand aus der Lesesicht (`SchiffeLesesicht.ZUSTAND_*`; stehende Rümpfe, Story 018 AC-50); −1 unbekannt.
	var zustand: int = -1
	## Stehender Rumpf: Nachbarhafen der ankommenden bzw. der abgehenden Route (0 unbekannt) und ob die abgehende Route in
	## Hin-Richtung läuft (Seite der Abfahrtsreihe).
	var von: int = 0
	var nach: int = 0
	var hin_ab: bool = true


## Ergebnis eines Aufbaus: Rümpfe und Marken der Heckwellen getrennt (Tests zählen die Marken).
class Ergebnis extends RefCounted:
	var ruempfe: Array[Zeichenliste.Element] = []
	var heckwellen: Array[Zeichenliste.Element] = []
	## Fahrtstrecke je fahrendem Rumpf ab dem Kern des Starthafens in dp.
	var wege: Dictionary[int, float] = {}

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
## (reduzierte Bewegung, Lauf) lässt die Heckwellen weg; [param sicht_ms] ist die sichtbare Zeit für ihre Phase.
## Kurz nach dem Ablegen fehlen die Marken, die noch auf oder hinter dem Hafenpunkt des Starthafens lägen (Karte AC-47);
## [param massstab] rechnet dafür den Weg im Referenzraum in dp um.
static func bauen(ruempfe: Array[Rumpf], t: float, spieler: int, werte: KarteWerte,
		bogen_quelle: Callable, hafen_lage: Callable, heckwelle: bool, sicht_ms: int, massstab: float = 1.0) -> Ergebnis:
	var erg: Ergebnis = Ergebnis.new()
	for r: Rumpf in ruempfe:
		var eigen: bool = r.besitzer == spieler
		if r.unzugeteilt and not eigen:
			continue
		var start: Variant = hafen_lage.call(r.hafen)
		if not (start is Vector2):
			continue
		if not r.faehrt:
			erg.ruempfe.append(_element(Zeichenliste.EBENE_STEHENDE_RUEMPFE,
					r.quelle + (EIGENE_OBEN if eigen else 0), start as Vector2, Vector2.RIGHT, r, eigen, werte))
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
		var rumpf: Zeichenliste.Element = _element(ebene, r.quelle, p, richtung, r, eigen, werte)
		erg.wege[r.quelle] = l * massstab
		if eigen and heckwelle:
			for m: Zeichenliste.Element in welle(r.quelle, p, richtung, rumpf.groesse, r.ueberfuehrung, sicht_ms, werte):
				# Hinteres Ende der Marke, gemessen ab dem Kern des Starthafens entlang der Route in dp.
				if l * massstab - m.punkte[1].length() - m.groesse * 0.5 >= werte.hafen_d * 0.5:
					erg.heckwellen.append(m)
		erg.ruempfe.append(rumpf)
	return erg


## Marken der Heckwelle eines fahrenden eigenen Rumpfs mit Mitte [param p], Bugrichtung [param richtung] und Länge
## [param laenge] (dp): Marke `i` steht `(i + 0,5 + phase) · welle_abstand` dp hinter dem Heck, Deckkraft
## `1 − (i + phase) / welle_marken`. [param ueberfuehrung] wählt Punkte in Knochen-Zwei statt Strichen in Petrol.
static func welle(quelle: int, p: Vector2, richtung: Vector2, laenge: float, ueberfuehrung: bool, sicht_ms: int,
		werte: KarteWerte) -> Array[Zeichenliste.Element]:
	var aus: Array[Zeichenliste.Element] = []
	var r: Vector2 = richtung.normalized() if richtung != Vector2.ZERO else Vector2.RIGHT
	var phase: float = heckwelle_phase(quelle, sicht_ms, int(werte.heckwelle_ms))
	var n: int = int(werte.welle_marken)
	for i: int in n:
		var el: Zeichenliste.Element = Zeichenliste.Element.new()
		el.ebene = Zeichenliste.EBENE_FAHRENDE_EIGENE
		el.quelle = quelle
		var abstand: float = laenge * 0.5 + (float(i) + 0.5 + phase) * werte.welle_abstand
		el.punkte = PackedVector2Array([p, -r * abstand])
		var deckkraft: float = 1.0 - (float(i) + phase) / float(n)
		if ueberfuehrung:
			el.form = Zeichenliste.FORM_WELLE_PUNKT
			el.groesse = werte.welle_punkt_d
			el.farbe = Color(werte.knochen_2, deckkraft)
		else:
			el.form = Zeichenliste.FORM_WELLE_STRICH
			el.groesse = werte.welle_strich_l
			el.strich = werte.welle_strich_b
			el.farbe = Color(werte.petrol, deckkraft)
		aus.append(el)
	return aus


## Rumpf-Element auf Ebene [param ebene] mit Sortierschlüssel [param quelle] an [param p] mit Bugrichtung [param richtung]
## (Maße, Umriss und Farbe nach Klasse, Besitz und Zustand; Story 018). Auch für stehende Rümpfe (Story 018, AC-50).
static func element(ebene: int, quelle: int, p: Vector2, richtung: Vector2, r: Rumpf, eigen: bool,
		werte: KarteWerte) -> Zeichenliste.Element:
	return _element(ebene, quelle, p, richtung, r, eigen, werte)


static func _element(ebene: int, quelle: int, p: Vector2, richtung: Vector2, r: Rumpf, eigen: bool,
		werte: KarteWerte) -> Zeichenliste.Element:
	var mass: Vector3 = werte.rumpf_mass(r.klasse)
	var el: Zeichenliste.Element = Zeichenliste.Element.new()
	el.ebene = ebene
	el.quelle = quelle
	el.form = Zeichenliste.FORM_RUMPF
	el.punkte = PackedVector2Array([p, richtung])
	el.groesse = mass.x
	el.breite = mass.y
	el.segmente = int(mass.z)
	el.strich = werte.rumpf_kontur
	el.umriss = eigen and (r.ueberfuehrung or r.unzugeteilt or r.ausscheidend)
	el.farbe = werte.knochen_1 if eigen else werte.fremd_1
	return el
