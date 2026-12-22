## Abdeckung, Freistellung und Auto-Versatz der Karte (Karte Regeln 7 und 12; States „Fokus“, „Linienfilter“,
## „Hafenauswahl“, „Hafenwahl“, „Einstieg“, „Auto-Versatz“; Formel `auto_versatz`; Stories karte/011 bis 013).
##
## Reiner Darstellungszustand. Fokus, Linienfilter, Hafenauswahl, Hafenwahl und Einstieg schließen einander aus: Ein neuer
## Ruf ersetzt Art und Freistellung, die Deckkraft gleitet zum neuen Wert. Ein End-Ruf wirkt nur, wenn seine Art gerade
## gilt; dann gleitet die Deckkraft auf 0, und die Freistellung bleibt bis zum Ende des Übergangs stehen. Die Abdeckung
## wirkt nur auf die Ebenen 3 bis 12 (Land und Küste bleiben frei): Jeder nicht freigestellte Eintrag trägt die Deckkraft
## in [member Zeichenliste.Eintrag.abdeckung], die Karte zeichnet ihn um diesen Anteil zum Petrol-Grund gemischt.
## Daneben hält die Klasse den senkrechten Auto-Versatz `dy` mit seinem Übergang. Wann gerechnet wird, legt [Karte] fest.
class_name KarteAbdeckung
extends RefCounted

const ART_KEINE: StringName = &""
const ART_FOKUS: StringName = &"fokus"
const ART_LINIENFILTER: StringName = &"linienfilter"
const ART_HAFENAUSWAHL: StringName = &"hafenauswahl"
const ART_HAFENWAHL: StringName = &"hafenwahl"
const ART_EINSTIEG: StringName = &"einstieg"
## Formen der Hafenwahl (Ruf-Signatur mit der EO abgestimmt, Story 012).
const FORM_WAEHLEN: StringName = &"waehlen"
const FORM_EIN_HAFEN: StringName = &"ein_hafen"
const FORM_NUR_ZEIGEN: StringName = &"nur_zeigen"


## Ein Wert mit Übergang: von [member von] zu [member ziel] über die Dauer, linear oder ease-out (kubisch).
class Wert extends RefCounted:
	var von: float = 0.0
	var ziel: float = 0.0
	var weich: bool = false
	var _dauer_ms: int = 0
	var _vergangen_ms: int = 0

	## Startet den Übergang vom aktuellen Wert zu [param z] über [param dauer_ms]; 0 setzt ihn sofort.
	func setzen(z: float, dauer_ms: int) -> void:
		von = jetzt()
		ziel = z
		_dauer_ms = maxi(0, dauer_ms)
		_vergangen_ms = 0

	## Lässt [param ms] sichtbare Zeit vergehen.
	func fortschreiten(ms: int) -> void:
		if laeuft():
			_vergangen_ms = mini(_dauer_ms, _vergangen_ms + maxi(0, ms))

	## `true`, solange der Übergang läuft.
	func laeuft() -> bool:
		return _vergangen_ms < _dauer_ms

	## Springt ans Ende des Übergangs.
	func ans_ende() -> void:
		_vergangen_ms = _dauer_ms

	## Wert in diesem Moment.
	func jetzt() -> float:
		if not laeuft():
			return ziel
		var a: float = float(_vergangen_ms) / float(_dauer_ms)
		if weich:
			a = 1.0 - pow(1.0 - a, 3.0)
		return lerpf(von, ziel, a)


## Art der geltenden Abdeckung (Konstante `ART_*`); bleibt während des Ausblendens stehen.
var art: StringName = ART_KEINE
## Freigestellte Häfen: Kern, Name, Kennzeichnung, Marke und Frachtpunkte (Ebenen 5, 10, 11, 12).
var frei_haefen: Dictionary[int, bool] = {}
## Freigestellte Häfen nur mit Kern und Name (Ebenen 5 und 11).
var frei_kerne: Dictionary[int, bool] = {}
## Freigestellte Linien: Route (Ebenen 3, 4) und ihre Rümpfe.
var frei_linien: Dictionary[int, bool] = {}
## Freigestellte Routen ohne ihre Rümpfe (Ebenen 3, 4; Hafenauswahl).
var frei_routen: Dictionary[int, bool] = {}
## Freigestellte Rümpfe nach Schiff (Ebenen 7 bis 9).
var frei_ruempfe: Dictionary[int, bool] = {}
## Häfen, deren Frachtpunkte frei bleiben (Ebene 10).
var frei_fracht: Dictionary[int, bool] = {}
## Häfen, deren Engpass-Marke frei bleibt (Ebene 12; Einstieg).
var frei_marken: Dictionary[int, bool] = {}
## Linie des Linienfilters; 0 ohne Filter (Frachtpunkte nur der Linie, Story 020).
var filter_linie: int = 0
## Hafenwahl: Form (`FORM_*`), übergebene Häfen in Reihenfolge und hohl gezeichnete Häfen.
var hafenwahl_form: StringName = &""
var hafenwahl_haefen: PackedInt64Array = PackedInt64Array()
var hafenwahl_hohl: PackedInt64Array = PackedInt64Array()
## Deckkraft, linear (Übergangstabelle „Abdeckung ein oder aus“).
var deckkraft: Wert = Wert.new()
## Auto-Versatz `dy` in dp, ease-out (Regel 7).
var dy: Wert = Wert.new()
## Weicher Rand der Freistellung in dp (Regel 12, `abdeckung_rand` 16 dp; Story 016): Die Deckkraft eines abgedeckten Eintrags
## steigt mit seinem Abstand zum nächsten freigestellten Eintrag über diese Breite weich von 0 auf den vollen Wert. 0: harte
## Kante.
var rand: float = 0.0
## Rand im Zustand „Einstieg“ in dp (`ring_abstand`, Einstieg-GDD Visual): Die Deckkraft steigt linear vom gezeigten
## Element bis zum Führungsring und ist ab dem Ring voll.
var rand_einstieg: float = 0.0

var _endet: bool = false


func _init() -> void:
	dy.weich = true


## Setzt Art [param neue_art] mit leerer Freistellung und lässt die Deckkraft in [param dauer_ms] auf [param ziel]
## gleiten. Die Freistellung trägt der Aufrufer danach ein.
func setzen(neue_art: StringName, ziel: float, dauer_ms: int) -> void:
	art = neue_art
	_endet = false
	frei_haefen.clear()
	frei_kerne.clear()
	frei_linien.clear()
	frei_routen.clear()
	frei_ruempfe.clear()
	frei_fracht.clear()
	frei_marken.clear()
	filter_linie = 0
	hafenwahl_form = &""
	hafenwahl_haefen = PackedInt64Array()
	hafenwahl_hohl = PackedInt64Array()
	deckkraft.setzen(ziel, dauer_ms)


## Beendet die Abdeckung, wenn [param erwartet] gilt (der letzte Ruf gilt); `true`, wenn sie endet.
func beenden(erwartet: StringName, dauer_ms: int) -> bool:
	if art != erwartet or art == ART_KEINE or _endet:
		return false
	_endet = true
	deckkraft.setzen(0.0, dauer_ms)
	if not deckkraft.laeuft():
		_leeren()
	return true


## Beendet jede Abdeckung ohne Übergang, gleich welcher Art (Lauf des Zeitraffers; Story 014). Der Auto-Versatz bleibt.
func leeren_sofort() -> void:
	deckkraft.setzen(0.0, 0)
	_leeren()


## `true`, solange eine Abdeckung gilt und nicht ausblendet.
func aktiv() -> bool:
	return art != ART_KEINE and not _endet


## `true`, solange Deckkraft oder Versatz gleiten.
func laeuft() -> bool:
	return deckkraft.laeuft() or dy.laeuft()


## Lässt [param ms] sichtbare Zeit vergehen; nach dem Ausblenden ist die Art leer.
func fortschreiten(ms: int) -> void:
	deckkraft.fortschreiten(ms)
	dy.fortschreiten(ms)
	if _endet and not deckkraft.laeuft():
		_leeren()


## Springt ans Ende beider Übergänge (Rückkehr nach Pause, Sprung zurück).
func ans_ende() -> void:
	deckkraft.ans_ende()
	dy.ans_ende()
	if _endet:
		_leeren()


## `true`, wenn [param e] freigestellt ist. [param schiff_linie] ist `func(schiff: int) -> int` (0 ohne Linie).
func frei(e: Zeichenliste.Eintrag, schiff_linie: Callable) -> bool:
	match e.ebene:
		Zeichenliste.EBENE_FREMDE_LINIEN, Zeichenliste.EBENE_EIGENE_ROUTEN:
			return frei_linien.has(e.quelle) or frei_routen.has(e.quelle)
		Zeichenliste.EBENE_HAFEN, Zeichenliste.EBENE_BESCHRIFTUNG:
			# Stundenmarken (Ebene 5, Linie mit Quelle = Linie; Story 017) gehören zur Route.
			if e.ebene == Zeichenliste.EBENE_HAFEN and e.form == Zeichenliste.FORM_LINIE:
				return frei_linien.has(e.quelle) or frei_routen.has(e.quelle)
			return frei_haefen.has(e.quelle) or frei_kerne.has(e.quelle)
		Zeichenliste.EBENE_ENGPASS:
			return frei_haefen.has(e.quelle) or frei_marken.has(e.quelle)
		Zeichenliste.EBENE_FRACHTPUNKTE:
			return frei_haefen.has(e.quelle) or frei_fracht.has(e.quelle)
		Zeichenliste.EBENE_STEHENDE_RUEMPFE, Zeichenliste.EBENE_FAHRENDE_FREMDE, Zeichenliste.EBENE_FAHRENDE_EIGENE:
			var schiff: int = e.quelle & (EbeneRumpf.EIGENE_OBEN - 1)
			if frei_ruempfe.has(schiff):
				return true
			var linie: int = schiff_linie.call(schiff) as int if schiff_linie.is_valid() else 0
			return linie != 0 and frei_linien.has(linie)
	return false


## Trägt die Deckkraft in alle nicht freigestellten Einträge der Ebenen 3 bis 12 von [param liste] ein. Mit [member rand]
## (im Einstieg [member rand_einstieg], linear) wird sie nahe der Freistellung weich: Abgedeckte Linien erhalten je Punkt einen Anteil
## ([member Zeichenliste.Eintrag.abdeckung_punkte], dazu verdichtet auf höchstens `rand / 2` dp Abstand), der an der
## Freistellung 0 ist und nach `rand` dp den vollen Wert erreicht. Punktförmige Einträge (Kern, Rumpf, Name, Marke) bleiben
## ganz frei oder ganz abgedeckt, damit die Freistellung der States-Tabelle gilt (etwa Hafenauswahl: Routen frei, ihre Rümpfe
## nicht). Land und Küste (Ebenen 1, 2) bleiben unberührt; es gibt keine Maske und keine Kreiskante.
func anwenden(liste: Zeichenliste, schiff_linie: Callable) -> void:
	var d: float = deckkraft.jetzt()
	if art == ART_KEINE or d <= 0.0:
		return
	var freie: Array[Zeichenliste.Eintrag] = []
	var bedeckte: Array[Zeichenliste.Eintrag] = []
	for e: Zeichenliste.Eintrag in liste.eintraege():
		if e.ebene < Zeichenliste.EBENE_FREMDE_LINIEN or e.ebene > Zeichenliste.EBENE_ENGPASS:
			continue
		if frei(e, schiff_linie):
			e.abdeckung = 0.0
			freie.append(e)
		else:
			e.abdeckung = d
			bedeckte.append(e)
	var einstieg: bool = art == ART_EINSTIEG
	var breite: float = rand_einstieg if einstieg else rand
	if breite <= 0.0 or freie.is_empty():
		return
	for e: Zeichenliste.Eintrag in bedeckte:
		if e.form != Zeichenliste.FORM_LINIE or e.punkte.size() < 2:
			continue
		e.punkte = verdichten(e.punkte, breite * 0.5)
		var anteile: PackedFloat32Array = PackedFloat32Array()
		anteile.resize(e.punkte.size())
		for i: int in e.punkte.size():
			var a: float = abstand_zu(e.punkte[i], freie)
			anteile[i] = d * (minf(a / breite, 1.0) if einstieg else weich(a, breite))
		e.abdeckung_punkte = anteile


## Anteil des weichen Rands bei Abstand [param a] dp und Randbreite [param breite]: 0 an der Freistellung, 1 ab der Breite,
## dazwischen `smoothstep`.
static func weich(a: float, breite: float) -> float:
	if breite <= 0.0:
		return 1.0
	return smoothstep(0.0, breite, a)


## Kleinster Abstand in dp von [param p] zum Rand eines der Einträge [param eintraege] (Linie: Strecke minus halbe
## Strichstärke; Kreis, Ring, Rumpf: Mitte minus halbe Größe; Text: Rechteck ab der Grundlinie; Fläche: Rechteck). Innen 0.
static func abstand_zu(p: Vector2, eintraege: Array[Zeichenliste.Eintrag]) -> float:
	var best: float = INF
	for e: Zeichenliste.Eintrag in eintraege:
		if e.punkte.is_empty():
			continue
		var a: float = INF
		match e.form:
			Zeichenliste.FORM_LINIE:
				for i: int in range(1, e.punkte.size()):
					var q: Vector2 = Geometry2D.get_closest_point_to_segment(p, e.punkte[i - 1], e.punkte[i])
					a = minf(a, p.distance_to(q))
				if e.punkte.size() == 1:
					a = p.distance_to(e.punkte[0])
				a -= e.strich * 0.5
			Zeichenliste.FORM_TEXT:
				var r: Rect2 = Rect2(e.punkte[0] - Vector2(0.0, e.groesse),
						Vector2(float(e.text.length()) * e.groesse * 0.6, e.groesse * 1.2))
				a = _abstand_rechteck(p, r)
			Zeichenliste.FORM_FLAECHE:
				var g: Vector2 = e.punkte[1] if e.punkte.size() > 1 else Vector2.ZERO
				a = _abstand_rechteck(p, Rect2(e.punkte[0], g).abs())
			_:
				a = p.distance_to(e.punkte[0]) - e.groesse * 0.5
		best = minf(best, maxf(0.0, a))
	return best


## [param punkte] mit Zwischenpunkten, sodass zwei Nachbarn höchstens [param schritt] dp auseinanderliegen; die Lage der
## Linie bleibt gleich.
static func verdichten(punkte: PackedVector2Array, schritt: float) -> PackedVector2Array:
	if punkte.size() < 2 or schritt <= 0.0:
		return punkte
	var aus: PackedVector2Array = PackedVector2Array([punkte[0]])
	for i: int in range(1, punkte.size()):
		var a: Vector2 = punkte[i - 1]
		var b: Vector2 = punkte[i]
		var n: int = maxi(1, ceili(a.distance_to(b) / schritt))
		for k: int in range(1, n + 1):
			aus.append(a.lerp(b, float(k) / float(n)))
	return aus


static func _abstand_rechteck(p: Vector2, r: Rect2) -> float:
	var dx: float = maxf(maxf(r.position.x - p.x, 0.0), p.x - r.end.x)
	var dy_: float = maxf(maxf(r.position.y - p.y, 0.0), p.y - r.end.y)
	return Vector2(dx, dy_).length()


func _leeren() -> void:
	art = ART_KEINE
	_endet = false
	frei_haefen.clear()
	frei_kerne.clear()
	frei_linien.clear()
	frei_routen.clear()
	frei_ruempfe.clear()
	frei_fracht.clear()
	frei_marken.clear()
	filter_linie = 0
	hafenwahl_form = &""
	hafenwahl_haefen = PackedInt64Array()
	hafenwahl_hohl = PackedInt64Array()
