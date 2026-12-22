## Zeichenliste eines Bildes der Karte (Karte Regel 6 und 8, TR-karte-012; Story karte/002).
##
## Die Karte sammelt je Bild [Element]e im Referenzraum und baut daraus mit genau einer [KarteTransform] die Liste der
## [Eintrag]e in Bild-dp. Die Liste ist nach Ebene 1 bis 14 und innerhalb einer Ebene stabil nach `quelle` geordnet, damit
## nichts flackert (Schiffe und Reisen). `Karte._draw` zeichnet nur aus ihr; Tests lesen sie über `Karte.bild().zeichenliste`.
## Nur Positionen werden transformiert; Strichstärke, Zeichengröße und Schrift bleiben in dp (Regel 6).
class_name Zeichenliste
extends RefCounted

## Ebenen von unten nach oben (Regel 8).
const EBENE_MEER: int = 1
const EBENE_LAND: int = 2
const EBENE_FREMDE_LINIEN: int = 3
const EBENE_EIGENE_ROUTEN: int = 4
const EBENE_HAFEN: int = 5
const EBENE_BAHNEN: int = 6
const EBENE_STEHENDE_RUEMPFE: int = 7
const EBENE_FAHRENDE_FREMDE: int = 8
const EBENE_FAHRENDE_EIGENE: int = 9
const EBENE_FRACHTPUNKTE: int = 10
const EBENE_BESCHRIFTUNG: int = 11
const EBENE_ENGPASS: int = 12
const EBENE_ABDECKUNG: int = 13
const EBENE_FUEHRUNGSRING: int = 14

## Formen. `flaeche`: Rechteck aus `punkte[0]` (Ecke) und `punkte[1]` (Größe, nicht transformiert); `linie`: Polylinie mit
## `strich`; `kreis`: gefüllter Kreis um `punkte[0]` mit Durchmesser `groesse`; `ring`: Kreislinie mit Durchmesser `groesse`
## und Stärke `strich`; `rumpf`: Strich der Länge `groesse` von `punkte[0]` in Richtung `punkte[1]` (Richtung, nicht
## transformiert) mit Stärke `strich`; `text`: Text mit Schriftgröße `groesse` an `punkte[0]`.
const FORM_FLAECHE: StringName = &"flaeche"
const FORM_LINIE: StringName = &"linie"
const FORM_KREIS: StringName = &"kreis"
const FORM_RING: StringName = &"ring"
const FORM_RUMPF: StringName = &"rumpf"
## Strich der Heckwelle (Story 018): `punkte` = [Anker im Referenzraum, Versatz in Bild-dp]; Länge `groesse`, Breite
## `strich`, ausgerichtet am Versatz. Nur der Anker skaliert (Regel 6).
const FORM_WELLE_STRICH: StringName = &"welle_strich"
## Punkt der Heckwelle (Story 018): `punkte` wie [constant FORM_WELLE_STRICH]; Durchmesser `groesse`.
const FORM_WELLE_PUNKT: StringName = &"welle_punkt"
const FORM_TEXT: StringName = &"text"
## Führungsring (Ebene 14): offener Bogen um die Mitte `punkte[0]` mit den Halbachsen `punkte[1]` (nicht transformiert),
## Stärke `strich`, Lücke `groesse` Grad oben rechts (Einstieg-GDD Visual; Story 013).
const FORM_FUEHRUNGSRING: StringName = &"fuehrungsring"
## Engpass-Marke (Ebene 12; Story 025): geschlossener Umriss `punkte` (Bild-dp), gefüllt in `farbe`, Rand `strich` in
## Knochenweiß.
const FORM_MARKE: StringName = &"marke"
## Landfläche (Ebene 2; Story 016): geschlossenes Polygon `punkte` (ohne wiederholten Schlusspunkt), gefüllt in `farbe`.
## Die Küstenlinie darüber ist eine eigene geschlossene [constant FORM_LINIE].
const FORM_LAND: StringName = &"land"


## Ein Zeichenelement im Referenzraum, wie die Karte es aus dem Snapshot liest.
class Element extends RefCounted:
	## Ebene 1 bis 14 (Regel 8).
	var ebene: int = 0
	## Sortierschlüssel innerhalb der Ebene (ADR-0005).
	var quelle: int = 0
	## Eine der Konstanten `FORM_*`.
	var form: StringName = &""
	## Lagen im Referenzraum; bei [member bildraum] schon in Bild-dp.
	var punkte: PackedVector2Array = PackedVector2Array()
	## Strichstärke in dp.
	var strich: float = 0.0
	## Zeichengröße in dp (Durchmesser, Rumpflänge oder Schriftgröße).
	var groesse: float = 0.0
	var farbe: Color = Color.WHITE
	var text: String = ""
	## `true`: [member punkte] liegen schon in Bild-dp (etwa das Meer über dem ganzen Bild).
	var bildraum: bool = false
	## Rumpf (Story 018): Breite in dp; 0 zeichnet einen Strich der Länge [member groesse] und Stärke [member strich].
	var breite: float = 0.0
	## Rumpf (Story 018): Zahl der Laderaum-Segmente (1 Küstenfrachter, 2 Hochseefrachter mit Querstrich).
	var segmente: int = 1
	## Rumpf (Story 018): `true` zeichnet den Umriss (Kontur [member strich] in [member farbe], innen Petrol, außen
	## Petrol-Rand), `false` den gefüllten Rumpf.
	var umriss: bool = false


## Ein Eintrag der Liste in Bild-dp.
class Eintrag extends RefCounted:
	var ebene: int = 0
	var quelle: int = 0
	## Kennung des Snapshots des Bildes.
	var snapshot_id: int = 0
	var form: StringName = &""
	## Bildlage in dp.
	var punkte: PackedVector2Array = PackedVector2Array()
	## Strichstärke in dp, unabhängig vom Maßstab.
	var strich: float = 0.0
	## Zeichengröße in dp, unabhängig vom Maßstab.
	var groesse: float = 0.0
	var farbe: Color = Color.WHITE
	var text: String = ""
	## Rumpf: Breite in dp (siehe [member Element.breite]).
	var breite: float = 0.0
	## Rumpf: Laderaum-Segmente (siehe [member Element.segmente]).
	var segmente: int = 1
	## Rumpf: Umriss statt gefüllt (siehe [member Element.umriss]).
	var umriss: bool = false
	## Anteil der Abdeckung in [code][0, 1][/code] (Regel 12; Story 011): Die Karte mischt [member farbe] um diesen Anteil
	## zum Petrol-Grund. 0 heißt frei oder ohne Abdeckung.
	var abdeckung: float = 0.0
	## Anteil der Abdeckung je Punkt einer Linie (weicher Rand der Freistellung, Regel 12; Story 016); leer: [member abdeckung]
	## gilt für die ganze Linie.
	var abdeckung_punkte: PackedFloat32Array = PackedFloat32Array()


var _eintraege: Array[Eintrag] = []


## Baut die Liste aus [param elemente] mit [param transform] für das Bild des Snapshots [param snapshot_id]. Elemente mit
## einer Ebene außerhalb 1 bis 14 fallen weg.
static func bauen(elemente: Array[Element], transform: KarteTransform, snapshot_id: int) -> Zeichenliste:
	var liste: Zeichenliste = Zeichenliste.new()
	var folge: Array[Array] = []
	for i: int in elemente.size():
		var el: Element = elemente[i]
		if el.ebene < EBENE_MEER or el.ebene > EBENE_FUEHRUNGSRING:
			push_error("Zeichenliste: Ebene %d außerhalb 1 bis 14" % el.ebene)
			continue
		folge.append([el.ebene, el.quelle, i, _eintrag(el, transform, snapshot_id)])
	# sort_custom ist nicht stabil: der Index des Elements entscheidet bei gleicher Ebene und Quelle.
	folge.sort_custom(func(a: Array, b: Array) -> bool:
		if a[0] != b[0]:
			return a[0] < b[0]
		if a[1] != b[1]:
			return a[1] < b[1]
		return a[2] < b[2])
	for f: Array in folge:
		liste._eintraege.append(f[3] as Eintrag)
	return liste


## Die Einträge in Zeichenfolge (unten zuerst). Die Liste gehört der Zeichenliste; nicht ändern.
func eintraege() -> Array[Eintrag]:
	return _eintraege


## Hängt [param e] hinten an; nur für Einträge, deren Ebene nicht unter der des letzten liegt (Abdeckung und Führungsring,
## die die Karte nach dem Bau aus dem fertigen Bild ableitet). Sonst `false`, nichts geändert.
func dazu(e: Eintrag) -> bool:
	if not _eintraege.is_empty() and e.ebene < _eintraege.back().ebene:
		push_error("Zeichenliste.dazu: Ebene %d unter der letzten" % e.ebene)
		return false
	_eintraege.append(e)
	return true


## Zahl der Einträge.
func anzahl() -> int:
	return _eintraege.size()


static func _eintrag(el: Element, transform: KarteTransform, snapshot_id: int) -> Eintrag:
	var e: Eintrag = Eintrag.new()
	e.ebene = el.ebene
	e.quelle = el.quelle
	e.snapshot_id = snapshot_id
	e.form = el.form
	e.strich = el.strich
	e.groesse = el.groesse
	e.farbe = el.farbe
	e.text = el.text
	e.breite = el.breite
	e.segmente = el.segmente
	e.umriss = el.umriss
	if el.bildraum:
		e.punkte = el.punkte.duplicate()
	elif el.form == FORM_FLAECHE or el.form == FORM_RUMPF or el.form == FORM_FUEHRUNGSRING or el.form == FORM_WELLE_STRICH \
			or el.form == FORM_WELLE_PUNKT:
		# Zweiter Punkt ist Größe bzw. Richtung: nur der erste ist eine Lage.
		e.punkte = el.punkte.duplicate()
		if e.punkte.size() > 0:
			e.punkte[0] = transform.nach_bild(el.punkte[0])
		if el.form == FORM_FLAECHE and e.punkte.size() > 1:
			e.punkte[1] = el.punkte[1] * Vector2(transform.massstab * transform.stauchung_x, transform.massstab)
	else:
		e.punkte = transform.punkte_nach_bild(el.punkte)
	return e
