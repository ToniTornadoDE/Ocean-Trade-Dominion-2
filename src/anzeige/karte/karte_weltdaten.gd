## Leseweg der Karte zu den Weltdaten der Darstellung (Hafenlagen, Bögen, Namensseite, Hafennamen; Karte Regeln 9 und 10,
## Edge Cases „Daten“; Weltdaten Regel 11; ADR-0004 §4 und §5).
##
## Der Host baut das Objekt aus `Darstellung` und den Weltdaten der Regeldaten und gibt es der Karte über
## [method Karte.weltdaten_setzen]; die Karte kennt weder die Datei noch den Leser. Alle Zugriffe gehen über Callables, in
## der Art des [KarteHostPort]. Ein Hafen ohne Lage fehlt in [member haefen] und liefert in [method hafen_lage] `null`; er wird
## weder gezeichnet noch getroffen. Ein Paar ohne Bögen ergibt eine leere Polylinie, und die Ebenen zeichnen die Gerade.
## Bögen eines Paars werden einmal je Richtung zur Polylinie gerechnet und gemerkt (nie je Bild neu). Land und Küste
## (Ebene 2) kommen nur aus der Küsten-Quelle, die der Host an `Darstellung.kuesten()` bindet (Nachtrag 2026-12-22 zu
## ADR-0004 Abschnitt 1); die Umrisse werden beim ersten Zugriff einmal zu Polygonen gerechnet.
class_name KarteWeltdaten
extends RefCounted

## Besitzer-Kennung des Spielers (eigene Linien und Rümpfe in Hausfarbe, Zeichen einer Entscheidung nur für ihn).
var spieler: int = 1
## Häfen mit gültiger Lage, aufsteigend.
var haefen: PackedInt64Array = PackedInt64Array()

var _lage_quelle: Callable = Callable()
var _boegen_quelle: Callable = Callable()
var _seite_quelle: Callable = Callable()
var _name_quelle: Callable = Callable()
var _polylinien: Dictionary[Vector2i, PackedVector2Array] = {}
var _kuesten_quelle: Callable = Callable()
var _eigenes_land: Dictionary[int, int] = {}
var _land: Array[PackedVector2Array] = []
var _land_fuellbar: Array[bool] = []
var _land_dreiecke: Array[PackedInt32Array] = []
var _land_gerechnet: bool = false


## Baut den Leseweg. [param alle_haefen] sind die Häfen der Welt; übernommen werden nur die mit Lage.
## [param lage_quelle] ist `func(hafen: int) -> Variant` mit `Vector2` (Referenzraum, dp) oder `null` ohne Lage.
## [param boegen_quelle] ist `func(a: int, b: int) -> Array` mit je Bogen `[A, K, B]` (`Vector2i` oder `Vector2`) für das
## ungeordnete Paar, leer ohne Bögen. [param seite_quelle] ist `func(hafen: int) -> StringName` (`land`/`see`),
## [param name_quelle] `func(hafen: int) -> String`. [param kuesten_quelle] ist `func() -> Array` im Format von
## `Darstellung.kuesten()` (je Umriss `name` und `stuecke` mit `[A, K, B]` in dp). Ungültige Callables heißen: keine Daten.
static func neu(alle_haefen: PackedInt64Array, lage_quelle: Callable, boegen_quelle: Callable, seite_quelle: Callable,
		name_quelle: Callable, spieler_kennung: int, kuesten_quelle: Callable = Callable()) -> KarteWeltdaten:
	var w: KarteWeltdaten = KarteWeltdaten.new()
	w._kuesten_quelle = kuesten_quelle
	w.spieler = spieler_kennung
	w._lage_quelle = lage_quelle
	w._boegen_quelle = boegen_quelle
	w._seite_quelle = seite_quelle
	w._name_quelle = name_quelle
	var liste: Array[int] = []
	for h: int in alle_haefen:
		if w.hafen_lage(h) is Vector2:
			liste.append(h)
	liste.sort()
	w.haefen = PackedInt64Array(liste)
	return w


## Lage von [param hafen] im Referenzraum (`Vector2`) oder `null` ohne Lage. Passt als `hafen_lage` der Ebenen.
func hafen_lage(hafen: int) -> Variant:
	if not _lage_quelle.is_valid():
		return null
	var l: Variant = _lage_quelle.call(hafen)
	if l is Vector2i:
		return Vector2(l as Vector2i)
	return l if l is Vector2 else null


## Polylinie der aneinandergesetzten Bögen von [param von] nach [param nach] (Weltdaten Regel 11), so ausgerichtet, dass sie
## bei `von` beginnt. Leer ohne Bögen oder ohne Lage. Passt als `bogen_quelle` der Ebenen.
func bogen(von: int, nach: int) -> PackedVector2Array:
	var schluessel: Vector2i = Vector2i(von, nach)
	if _polylinien.has(schluessel):
		return _polylinien[schluessel]
	var punkte: PackedVector2Array = _bogen_rechnen(von, nach)
	_polylinien[schluessel] = punkte
	return punkte


## Seite des Namens (`land` oder `see`); `land` ohne gültigen Eintrag.
func namen_seite(hafen: int) -> StringName:
	var s: StringName = StringName(_seite_quelle.call(hafen)) if _seite_quelle.is_valid() else &""
	return s if s == PlatzwahlHafen.SEITE_SEE else PlatzwahlHafen.SEITE_LAND


## Landflächen im Referenzraum (dp), je Umriss ein geschlossenes Polygon aus den aneinandergesetzten Bézier-Stücken
## ([method KarteBogen.polylinie]); der Anfangspunkt jedes Stücks nach dem ersten und der Schlusspunkt (gleich dem ersten)
## entfallen, damit kein Punkt doppelt steht. Einmal gerechnet und gemerkt; leer ohne Küsten-Quelle. Nicht ändern.
func land_umrisse() -> Array[PackedVector2Array]:
	_land_rechnen()
	return _land


## Je Landfläche aus [method land_umrisse]: `true`, wenn das Polygon triangulierbar ist und gefüllt werden kann. Eine
## nicht füllbare Fläche zeichnet die Karte nur als Küstenlinie. Nicht ändern.
func land_fuellbar() -> Array[bool]:
	_land_rechnen()
	return _land_fuellbar


## Index in [method land_umrisse] der Landmasse, an deren Küste [param hafen] liegt (kleinster Abstand; bei Gleichstand
## die erste); −1 ohne Land oder Lage. Einmal gerechnet und gemerkt.
func eigenes_land(hafen: int) -> int:
	if _eigenes_land.has(hafen):
		return _eigenes_land[hafen]
	var lage: Variant = hafen_lage(hafen)
	var bester: int = -1
	var wert: float = INF
	if lage != null:
		var p: Vector2 = lage as Vector2
		var land: Array[PackedVector2Array] = land_umrisse()
		for i: int in land.size():
			var u: PackedVector2Array = land[i]
			for k: int in u.size():
				var d: float = Geometry2D.get_closest_point_to_segment(p, u[k], u[(k + 1) % u.size()]).distance_squared_to(p)
				if d < wert:
					wert = d
					bester = i
	_eigenes_land[hafen] = bester
	return bester


## Dreiecke je Landfläche als Indizes in [method land_umrisse], einmal im Referenzraum zerlegt. Sie gelten für jeden
## Ausschnitt; eine Zerlegung der Bildpunkte scheitert je nach Maßstab an Rundung. Nicht ändern.
func land_dreiecke() -> Array[PackedInt32Array]:
	_land_rechnen()
	return _land_dreiecke


## Name von [param hafen] für die Beschriftung; leer ohne Quelle.
func hafen_name(hafen: int) -> String:
	return String(_name_quelle.call(hafen)) if _name_quelle.is_valid() else ""


func _land_rechnen() -> void:
	if _land_gerechnet:
		return
	_land_gerechnet = true
	if not _kuesten_quelle.is_valid():
		return
	for u: Variant in _kuesten_quelle.call() as Array:
		if not (u is Dictionary):
			continue
		var polygon: PackedVector2Array = PackedVector2Array()
		for s: Variant in (u as Dictionary).get(Darstellung.UMRISS_STUECKE, []) as Array:
			var p: Array = s as Array
			if p.size() != 3:
				continue
			var stueck: PackedVector2Array = KarteBogen.polylinie(_v(p[0]), _v(p[1]), _v(p[2]))
			for i: int in stueck.size():
				if polygon.is_empty() or not polygon[polygon.size() - 1].is_equal_approx(stueck[i]):
					polygon.append(stueck[i])
		if polygon.size() > 1 and polygon[0].is_equal_approx(polygon[polygon.size() - 1]):
			polygon.remove_at(polygon.size() - 1)
		if polygon.size() < 3:
			continue
		_land.append(polygon)
		var dreiecke: PackedInt32Array = Geometry2D.triangulate_polygon(polygon)
		_land_dreiecke.append(dreiecke)
		_land_fuellbar.append(not dreiecke.is_empty())


func _bogen_rechnen(von: int, nach: int) -> PackedVector2Array:
	var a: Variant = hafen_lage(von)
	var b: Variant = hafen_lage(nach)
	if not (a is Vector2) or not (b is Vector2) or not _boegen_quelle.is_valid():
		return PackedVector2Array()
	var roh: Array = _boegen_quelle.call(von, nach) as Array
	var stuecke: Array[PackedVector2Array] = []
	for bg: Variant in roh:
		var p: Array = bg as Array
		if p.size() != 3:
			return PackedVector2Array()
		stuecke.append(KarteBogen.polylinie(_v(p[0]), _v(p[1]), _v(p[2])))
	if stuecke.is_empty():
		return PackedVector2Array()
	var kette: PackedVector2Array = stuecke[0]
	if stuecke.size() > 1:
		# Zwei Bögen stoßen am Verbindungspunkt aneinander (Weltdaten Regel 11): erst so drehen, dass beide dort anschließen.
		var erst: PackedVector2Array = stuecke[0]
		var zweit: PackedVector2Array = stuecke[1]
		if _anfang_am_anderen(erst, zweit):
			erst = _umgekehrt(erst)
		var ende: Vector2 = erst[erst.size() - 1]
		if ende.distance_squared_to(zweit[0]) > ende.distance_squared_to(zweit[zweit.size() - 1]):
			zweit = _umgekehrt(zweit)
		kette = erst.duplicate()
		for i: int in range(1, zweit.size()):
			kette.append(zweit[i])
	if kette[0].distance_squared_to(a as Vector2) > kette[kette.size() - 1].distance_squared_to(a as Vector2):
		kette = _umgekehrt(kette)
	return kette


# `true`, wenn der Verbindungspunkt am Anfang von [param erst] liegt (dann ist [param erst] umzudrehen).
static func _anfang_am_anderen(erst: PackedVector2Array, zweit: PackedVector2Array) -> bool:
	var anfang: Vector2 = erst[0]
	var ende: Vector2 = erst[erst.size() - 1]
	var z0: Vector2 = zweit[0]
	var z1: Vector2 = zweit[zweit.size() - 1]
	return minf(anfang.distance_squared_to(z0), anfang.distance_squared_to(z1)) \
			< minf(ende.distance_squared_to(z0), ende.distance_squared_to(z1))


static func _umgekehrt(p: PackedVector2Array) -> PackedVector2Array:
	var aus: PackedVector2Array = p.duplicate()
	aus.reverse()
	return aus


static func _v(p: Variant) -> Vector2:
	return Vector2(p as Vector2i) if p is Vector2i else p as Vector2
