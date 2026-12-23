## Wegplan eines Besitzers (Fracht Story 014, GDD Regel 8, TR-fracht-006, ADR-0005 §2 und §3,
## ADR-0001 Ganzzahl-Pflicht).
##
## Reine, ganzzahlige Rechnung: für jeden Hafen und jedes Ziel die erste Linie, ihre Richtung und
## den Ausstiegshafen. Eingabe sind die aktiven, bedienten Linien eines Besitzers als
## [LiniennetzLesesicht.LinienSicht] (aus der Lesesicht des Liniennetzes; der Aufrufer filtert nach
## Besitzer, Status und Bedienung) und die Distanzen des [WeltLeser]. Kriterien in dieser
## Reihenfolge: wenigste Linien, kürzeste Summe der Distanzen entlang der Hafenfolgen der genutzten
## Abschnitte, kleinere `quelle` der ersten Linie, kleinere Kennung des Ausstiegshafens. Der
## Ausstiegshafen legt die Richtung fest, weil eine Pendellinie keinen Hafen zweimal anläuft.
##
## Der Plan ist abgeleiteter Cache: er hält Werte, keine Referenz auf Zustand, und gehört nicht in
## den Abschnitt `fracht`. Die Rechnung hängt nicht von der Reihenfolge der Eingabe ab; es zählen
## nur `quelle`, Hafenfolge und Distanzen. Kein Zufall, keine Zeit, kein gemeinsamer Zustand.
class_name Wegplan
extends RefCounted


## Erste Etappe eines Weges: Linie (`quelle`), Richtung, Ausstiegshafen sowie Linienzahl und
## Distanzsumme des ganzen Weges.
class Eintrag:
	extends RefCounted

	## `quelle` der ersten Linie.
	var linie: int = 0
	## Richtung der ersten Linie.
	var richtung: LiniennetzApi.Richtung = LiniennetzApi.Richtung.HIN
	## Hafen, an dem die erste Linie verlassen wird (das Ziel oder der Umstieghafen).
	var ausstieg: int = 0
	## Zahl der Linien des ganzen Weges.
	var linien: int = 0
	## Summe der Distanzen des ganzen Weges in sm.
	var distanz_sm: int = 0


	## Kopie des Eintrags.
	func kopieren() -> Eintrag:
		var k: Eintrag = Eintrag.new()
		k.linie = linie
		k.richtung = richtung
		k.ausstieg = ausstieg
		k.linien = linien
		k.distanz_sm = distanz_sm
		return k


# Eine Etappe: von `von` nach `nach` auf Linie `linie` in `richtung`, `sm` lang.
class _Kante:
	extends RefCounted

	var linie: int = 0
	var richtung: LiniennetzApi.Richtung = LiniennetzApi.Richtung.HIN
	var von: int = 0
	var nach: int = 0
	var sm: int = 0


# Schlüssel (hafen, ziel) -> Eintrag; fehlt der Schlüssel, gibt es keinen Weg. Nach [method rechnen] schreibgeschützt.
var _eintraege: Dictionary[Vector2i, Eintrag] = {}


## Rechnet den Wegplan über [param linien] mit den Distanzen aus [param welt]. Linien mit weniger
## als zwei Häfen tragen keine Etappe bei.
static func rechnen(linien: Array[LiniennetzLesesicht.LinienSicht], welt: WeltLeser) -> Wegplan:
	var plan: Wegplan = Wegplan.new()
	var kanten: Array[_Kante] = _kanten(linien, welt)
	var haefen: Array[int] = []
	for k: _Kante in kanten:
		if not haefen.has(k.von):
			haefen.append(k.von)
	haefen.sort()
	for ziel: int in haefen:
		plan._ziel_rechnen(ziel, kanten)
	plan._eintraege.make_read_only()
	return plan


## Erste Linie des Weges von [param hafen] nach [param ziel] als neue Kopie; `null` bei „kein Weg“
## (gleicher Hafen, unbekannter Hafen oder keine Verbindung).
func erste_linie(hafen: int, ziel: int) -> Eintrag:
	var schluessel: Vector2i = Vector2i(hafen, ziel)
	if not _eintraege.has(schluessel):
		return null
	return _eintraege[schluessel].kopieren()


## Linie und Richtung der ersten Etappe von [param hafen] nach [param ziel] als (`quelle`, Richtung), ohne den Eintrag zu
## kopieren; `Vector2i.ZERO` bei „kein Weg“.
func erste_etappe(hafen: int, ziel: int) -> Vector2i:
	var e: Eintrag = _eintraege.get(Vector2i(hafen, ziel))
	return Vector2i(e.linie, e.richtung) if e != null else Vector2i.ZERO


## Unabhängige Kopie. Ein gerechneter Plan ist unveränderlich, und Einträge verlassen ihn nur als Kopie: Seine Kopie teilt
## die Einträge. Jeder andere Plan wird tief kopiert.
func kopieren() -> Wegplan:
	var k: Wegplan = Wegplan.new()
	if _eintraege.is_read_only():
		k._eintraege = _eintraege
		return k
	for schluessel: Vector2i in _eintraege:
		k._eintraege[schluessel] = _eintraege[schluessel].kopieren()
	return k


## Zahl der Paare (Hafen, Ziel), für die ein Weg besteht.
func anzahl() -> int:
	return _eintraege.size()


# Alle Etappen aller Linien, nach `quelle` geordnet; je Linie jedes Paar (i < j) in beiden Richtungen.
# Ein Abschnitt über ein Hafenpaar ohne Distanz entfällt; die Linie bleibt in den bekannten Teilen nutzbar.
static func _kanten(linien: Array[LiniennetzLesesicht.LinienSicht], welt: WeltLeser) -> Array[_Kante]:
	var sortiert: Array[LiniennetzLesesicht.LinienSicht] = linien.duplicate()
	sortiert.sort_custom(func(a: LiniennetzLesesicht.LinienSicht, b: LiniennetzLesesicht.LinienSicht) -> bool:
		return a.quelle < b.quelle)
	var kanten: Array[_Kante] = []
	for l: LiniennetzLesesicht.LinienSicht in sortiert:
		var h: Array[int] = l.haefen
		for i: int in h.size():
			var summe: int = 0
			for j: int in range(i + 1, h.size()):
				# Unbekannte Distanz (TD 2026-12-14): jeder Abschnitt über das Paar entfällt.
				if not welt.hat_distanz(h[j - 1], h[j]):
					break
				summe += welt.distanz(h[j - 1], h[j])
				kanten.append(_kante(l.quelle, LiniennetzApi.Richtung.HIN, h[i], h[j], summe))
				kanten.append(_kante(l.quelle, LiniennetzApi.Richtung.ZURUECK, h[j], h[i], summe))
	return kanten


static func _kante(linie: int, richtung: LiniennetzApi.Richtung, von: int, nach: int, sm: int) -> _Kante:
	var k: _Kante = _Kante.new()
	k.linie = linie
	k.richtung = richtung
	k.von = von
	k.nach = nach
	k.sm = sm
	return k


# Kosten (Linien, sm) lexikografisch: ist `a` kleiner als `b`?
static func _kleiner(a: Vector2i, b: Vector2i) -> bool:
	return a.x < b.x or (a.x == b.x and a.y < b.y)


# Rechnet die Einträge aller Häfen nach `ziel`: erst die Kosten je Hafen bis zum Ziel (Relaxierung
# bis zum Stillstand; alle Kosten wachsen, es gibt keine Schleife), dann je Hafen die beste erste
# Etappe nach (Kosten, quelle, Ausstieg).
func _ziel_rechnen(ziel: int, kanten: Array[_Kante]) -> void:
	var kosten: Dictionary[int, Vector2i] = {ziel: Vector2i.ZERO}
	var geaendert: bool = true
	while geaendert:
		geaendert = false
		for k: _Kante in kanten:
			if not kosten.has(k.nach) or k.von == ziel:
				continue
			var weiter: Vector2i = kosten[k.nach]
			var neu: Vector2i = Vector2i(weiter.x + 1, weiter.y + k.sm)
			if not kosten.has(k.von) or _kleiner(neu, kosten[k.von]):
				kosten[k.von] = neu
				geaendert = true
	var beste: Dictionary[int, _Kante] = {}
	var beste_kosten: Dictionary[int, Vector2i] = {}
	for k: _Kante in kanten:
		if k.von == ziel or not kosten.has(k.nach):
			continue
		var weiter: Vector2i = kosten[k.nach]
		var neu: Vector2i = Vector2i(weiter.x + 1, weiter.y + k.sm)
		if not beste.has(k.von) or _besser(neu, k, beste_kosten[k.von], beste[k.von]):
			beste[k.von] = k
			beste_kosten[k.von] = neu
	for hafen: int in beste:
		var k: _Kante = beste[hafen]
		var e: Eintrag = Eintrag.new()
		e.linie = k.linie
		e.richtung = k.richtung
		e.ausstieg = k.nach
		e.linien = beste_kosten[hafen].x
		e.distanz_sm = beste_kosten[hafen].y
		_eintraege[Vector2i(hafen, ziel)] = e


# Ist (kosten_a, a) besser als (kosten_b, b)? Kosten, dann `quelle`, dann Ausstiegshafen.
static func _besser(kosten_a: Vector2i, a: _Kante, kosten_b: Vector2i, b: _Kante) -> bool:
	if kosten_a != kosten_b:
		return _kleiner(kosten_a, kosten_b)
	if a.linie != b.linie:
		return a.linie < b.linie
	return a.nach < b.nach
