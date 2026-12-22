## Stehende Rümpfe am Hafen (Karte Ebene 7 und 11; Schiffe und Reisen Visual/Audio „Zustände auf der Karte“ und „Dichte“,
## AC-50; Story karte/018).
##
## Reine Darstellung aus der Lesesicht von Schiffe und Reisen und dem Ergebnis der Platzwahl (Dichte-Stufe, Reede-Sektor):
## [br]- Am Kai: auf der ankommenden Route, Bug `kai_bug_luft` 2 dp vor dem Hafenkern, über den Ringen; höchstens ein Rumpf je
##   Route, ab zwei die Ziffer der Gruppe daneben.
## [br]- Wartet auf Kai: Kette auf der ankommenden Route ab dem Kai-Bereich (`korridor_start` 31 dp), Bug zum Hafen,
##   `RUMPF_LUFT` 2 dp Petrol zwischen den Körpern; in jeder Stufe 3 Rümpfe, ab 4 plus Ziffer am Kettenende.
## [br]- Wartet auf Abfahrt: Reihe im Korridor der Platzwahl ([method PlatzwahlHafen.korridor_normale]), Mittelachse
##   `korridor_achse` 9 dp neben der abgehenden Route auf der Seite der Stundenmarken, gegenüber dem Bahnenband (Frage 8b),
##   Bug vom Hafen weg; Stufe 1: 3 Rümpfe, ab 4 plus Ziffer; Stufe 2:
##   1 Rumpf plus Ziffer; Stufe 3: in der Sammelziffer.
## [br]- Unzugeteilt (nur eigene; unzugeteilte fremde zeichnet die Karte nicht): Reede-Feld im Sektor der Platzwahl,
##   waagerecht; Stufe 1: 3 Rümpfe untereinander, ab 4 plus Ziffer; Stufe 2: 1 Rumpf plus Ziffer; Stufe 3: Sammelziffer.
## [br]- Fremde Schiffe folgen denselben Ortsregeln, sind gefüllt; ihre Reede (Wartet auf Abfahrt) zeigt höchstens einen
##   Rumpf plus Ziffer, hinter den eigenen in der Reihe.
## Die Ziffer nennt immer die Gesamtzahl der Gruppe; gezeigt werden die Rümpfe mit der kleinsten `quelle`.
class_name EbeneStehend
extends RefCounted

## Höchstens so viele Rümpfe je Gruppe in Stufe 1 (Schiffe und Reisen, Tabelle Dichte).
const GRUPPE_MAX: int = 3
## Höchstens so viele 1-dp-Schritte rückt eine Ziffer der Reihe aus, um `ziffer_luft` zu halten.
const ZIFFER_SCHRITTE_MAX: int = 40


## Ergebnis eines Hafens: Rümpfe (Ebene 7) und Ziffern (Ebene 11), beide in Bild-dp.
class Ergebnis extends RefCounted:
	var ruempfe: Array[Zeichenliste.Element] = []
	var ziffern: Array[Zeichenliste.Element] = []


## Mitte eines Rumpfs der Länge [param laenge] am Kai: auf der ankommenden Route in Richtung [param d] (vom Kern weg), Bug
## `RUMPF_LUFT` 2 dp vor dem Rand des Hafenkerns.
static func kai_mitte(kern: Vector2, d: Vector2, laenge: float, w: KarteWerte) -> Vector2:
	return kern + d * (w.hafen_d * 0.5 + PlatzwahlHafen.RUMPF_LUFT + laenge * 0.5)


## Mitte des Platzes [param i] (0 innen) der Kette „Wartet auf Kai“ in Richtung [param d]: ab `korridor_start`, Teilung
## `RUMPF_L_MAX + RUMPF_LUFT`.
static func kette_mitte(kern: Vector2, d: Vector2, i: int, w: KarteWerte) -> Vector2:
	return kern + d * (w.korridor_start + PlatzwahlHafen.RUMPF_L_MAX * 0.5
			+ float(i) * (PlatzwahlHafen.RUMPF_L_MAX + PlatzwahlHafen.RUMPF_LUFT))


## Mitte des Platzes [param i] der Abfahrtsreihe an der abgehenden Route [param d]; [param hin] `true`, wenn die Route ab
## dem Hafen in Hin-Richtung läuft (Seite: [method PlatzwahlHafen.korridor_normale]).
static func reihe_mitte(kern: Vector2, d: Vector2, hin: bool, i: int, w: KarteWerte) -> Vector2:
	return kette_mitte(kern, d, i, w) + PlatzwahlHafen.korridor_normale(d, hin) * w.korridor_achse


## Mitte von Zeile [param i] im Reede-Feld des Sektors [param sektor]: Feldmitte im Abstand `platz_abstand`, der Rumpf
## links im Feld (rechts steht die Ziffer), weitere waagerechte Rümpfe untereinander, vom Hafen weg (nach unten, wenn der
## Sektor unter dem Kern liegt, sonst nach oben).
static func reede_mitte(kern: Vector2, sektor: int, i: int, w: KarteWerte) -> Vector2:
	var m: Vector2 = PlatzwahlHafen.mitte(sektor)
	var feld: Vector2 = kern + m * w.platz_abstand
	var unten: float = 1.0 if m.y >= 0.0 else -1.0
	return feld + Vector2(-w.zeile_h * 0.5, unten * float(i) * (_breite_max(w) + PlatzwahlHafen.RUMPF_LUFT))


## Baut die stehenden Rümpfe des Hafens [param hafen] am Kern [param kern] (Bild-dp). [param stufe] ist die Dichte-Stufe
## (1 bis 3), [param reede_sektor] der Sektor des Reede-Felds (−1: keiner, dann steht die Reede am Kern).
## [param richtung_zu] ist `func(nachbar: int) -> Vector2` (Richtung der Route vom Kern zum Nachbarhafen, `ZERO` unbekannt);
## [param frei] die Richtung der größten Lücke zwischen den Routen (Rückfall ohne bekannte Route, Ort der Sammelziffer).
static func bauen(hafen: int, kern: Vector2, stufe: int, reede_sektor: int, ruempfe: Array[EbeneRumpf.Rumpf],
		spieler: int, richtung_zu: Callable, frei: Vector2, w: KarteWerte) -> Ergebnis:
	var erg: Ergebnis = Ergebnis.new()
	var liste: Array[EbeneRumpf.Rumpf] = ruempfe.duplicate()
	liste.sort_custom(func(a: EbeneRumpf.Rumpf, b: EbeneRumpf.Rumpf) -> bool: return a.quelle < b.quelle)
	var kai: Dictionary[int, Array] = {}
	var kette: Dictionary[int, Array] = {}
	var reihe: Dictionary[int, Array] = {}
	var reede_eigen: Array[EbeneRumpf.Rumpf] = []
	for r: EbeneRumpf.Rumpf in liste:
		var eigen: bool = r.besitzer == spieler
		match r.zustand:
			SchiffeLesesicht.ZUSTAND_AM_KAI:
				_dazu(kai, r.von, r)
			SchiffeLesesicht.ZUSTAND_WARTET_AUF_KAI:
				_dazu(kette, r.von, r)
			SchiffeLesesicht.ZUSTAND_WARTET_AUF_ABFAHRT:
				_dazu(reihe, r.nach * (1 if r.hin_ab else -1), r)
			_:
				# Unzugeteilte fremde Schiffe zeichnet die Karte nicht.
				if eigen:
					reede_eigen.append(r)
	var d_von: Callable = func(nachbar: int) -> Vector2:
		var d: Vector2 = richtung_zu.call(absi(nachbar)) as Vector2 if nachbar != 0 else Vector2.ZERO
		return d if d != Vector2.ZERO else frei
	for k: int in _sortiert(kai):
		var g: Array = kai[k]
		var d: Vector2 = d_von.call(k)
		var r0: EbeneRumpf.Rumpf = g[0]
		var l: float = w.rumpf_mass(r0.klasse).x
		var p: Vector2 = kai_mitte(kern, d, l, w)
		erg.ruempfe.append(_rumpf(r0, p, -d, spieler, w))
		if g.size() > 1:
			erg.ziffern.append(ziffer(hafen, p + d.orthogonal() * (_breite_max(w) * 0.5 + w.zeile_h * 0.5), g.size(), w))
	for k: int in _sortiert(kette):
		var g: Array = kette[k]
		var d: Vector2 = d_von.call(k)
		_gruppe(erg, hafen, g, GRUPPE_MAX, func(i: int) -> Vector2: return kette_mitte(kern, d, i, w), -d, spieler, w)
	var sammel: int = 0
	var wege: Dictionary[int, Vector2] = {}
	for k: int in _sortiert(reihe):
		var g: Array = reihe[k]
		if stufe >= 3:
			sammel += g.size()
			continue
		var d: Vector2 = d_von.call(k)
		var hin: bool = k > 0
		var eigene: Array = g.filter(func(r: EbeneRumpf.Rumpf) -> bool: return r.besitzer == spieler)
		var fremde: Array = g.filter(func(r: EbeneRumpf.Rumpf) -> bool: return r.besitzer != spieler)
		var ort: Callable = func(i: int) -> Vector2: return reihe_mitte(kern, d, hin, i, w)
		var vorher: int = erg.ziffern.size()
		var belegt: int = _gruppe(erg, hafen, eigene, GRUPPE_MAX if stufe <= 1 else 1, ort, d, spieler, w)
		# Fremde auf Reede (Wartet auf Abfahrt): höchstens ein Rumpf plus Ziffer, hinter den eigenen.
		_gruppe(erg, hafen, fremde, 1, func(i: int) -> Vector2: return ort.call(belegt + i), d, spieler, w)
		# Ziffern der Reihe weichen von der Route weg aus, wenn sie einer anderen Ziffer zu nahe stehen.
		for z: int in range(vorher, erg.ziffern.size()):
			wege[z] = PlatzwahlHafen.korridor_normale(d, hin)
	if stufe >= 3:
		sammel += reede_eigen.size()
		if sammel > 0:
			erg.ziffern.append(ziffer(hafen, kern + frei * (KarteFormeln.R_STAPEL + w.platz_luft + w.zeile_h * 0.5), sammel, w))
		_ziffern_entzerren(erg.ziffern, wege, w)
		return erg
	var bug: Vector2 = Vector2.RIGHT
	var teilung: float = _breite_max(w) + PlatzwahlHafen.RUMPF_LUFT
	var ort_reede: Callable = func(i: int) -> Vector2: return kern + frei * (w.platz_abstand + float(i) * teilung)
	if reede_sektor >= 0:
		bug = Vector2(-1.0 if PlatzwahlHafen.mitte(reede_sektor).x < 0.0 else 1.0, 0.0)
		ort_reede = func(i: int) -> Vector2: return reede_mitte(kern, reede_sektor, i, w)
	_gruppe(erg, hafen, reede_eigen, GRUPPE_MAX if stufe <= 1 else 1, ort_reede, bug, spieler, w)
	_ziffern_entzerren(erg.ziffern, wege, w)
	return erg


## Ziffer (Ebene 11, Bild-dp, Knochen-Zwei, Quelle = [param hafen]) mit Mitte [param mitte].
static func ziffer(hafen: int, mitte: Vector2, n: int, w: KarteWerte) -> Zeichenliste.Element:
	var el: Zeichenliste.Element = Zeichenliste.Element.new()
	el.ebene = Zeichenliste.EBENE_BESCHRIFTUNG
	el.quelle = hafen
	el.form = Zeichenliste.FORM_TEXT
	el.bildraum = true
	el.text = str(n)
	el.groesse = w.zeile_h
	el.farbe = w.knochen_2
	var breite: float = float(el.text.length()) * w.zeile_h * EbeneHafen.ZIFFER_BREITE
	el.punkte = PackedVector2Array([Vector2(mitte.x - breite * 0.5, mitte.y + w.zeile_h * 0.35)])
	return el


## Rechteck einer Ziffer aus [method ziffer] (Bild-dp): Breite je Stelle `zeile_h · ZIFFER_BREITE`, Höhe `zeile_h`.
static func ziffer_rechteck(el: Zeichenliste.Element, w: KarteWerte) -> Rect2:
	var breite: float = float(el.text.length()) * w.zeile_h * EbeneHafen.ZIFFER_BREITE
	return Rect2(el.punkte[0] - Vector2(0.0, w.zeile_h * 0.85), Vector2(breite, w.zeile_h))


# Hält zwischen zwei Ziffern eines Hafens `ziffer_luft` Ziffernbreiten frei (eigene Entscheidung, Story 018): In der Folge
# der Liste rückt jede Ziffer mit einer Richtung in [param wege] (Reihe: von der Route weg) in 1-dp-Schritten, bis sie den
# Abstand zu allen früheren hält; Ziffern ohne Richtung (Kai, Kette, Reede, Sammelziffer) bleiben stehen.
static func _ziffern_entzerren(ziffern: Array[Zeichenliste.Element], wege: Dictionary[int, Vector2], w: KarteWerte) -> void:
	var luft: float = w.zeile_h * EbeneHafen.ZIFFER_BREITE * w.ziffer_luft
	for i: int in ziffern.size():
		var weg: Vector2 = wege.get(i, Vector2.ZERO)
		if weg == Vector2.ZERO:
			continue
		for _schritt: int in ZIFFER_SCHRITTE_MAX:
			var r: Rect2 = ziffer_rechteck(ziffern[i], w).grow(luft)
			var frei: bool = true
			for j: int in i:
				if r.intersects(ziffer_rechteck(ziffern[j], w)):
					frei = false
					break
			if frei:
				break
			ziffern[i].punkte[0] += weg.normalized()


# Zeichnet bis zu [param max_n] Rümpfe der Gruppe [param g] an den Plätzen `ort.call(i)`; hat die Gruppe mehr als [param
# max_n] (Stufe 1: ab 4), steht die Ziffer der Gesamtzahl auf dem nächsten Platz. Liefert die Zahl der belegten Plätze.
static func _gruppe(erg: Ergebnis, hafen: int, g: Array, max_n: int, ort: Callable, bug: Vector2, spieler: int,
		w: KarteWerte) -> int:
	if g.is_empty():
		return 0
	var zeigen: int = g.size() if g.size() <= max_n else max_n
	if max_n == 1 and g.size() > 1:
		zeigen = 1
	for i: int in zeigen:
		erg.ruempfe.append(_rumpf(g[i] as EbeneRumpf.Rumpf, ort.call(i) as Vector2, bug, spieler, w))
	if g.size() > zeigen:
		erg.ziffern.append(ziffer(hafen, ort.call(zeigen) as Vector2, g.size(), w))
		return zeigen + 1
	return zeigen


static func _rumpf(r: EbeneRumpf.Rumpf, p: Vector2, bug: Vector2, spieler: int, w: KarteWerte) -> Zeichenliste.Element:
	var eigen: bool = r.besitzer == spieler
	var el: Zeichenliste.Element = EbeneRumpf.element(Zeichenliste.EBENE_STEHENDE_RUEMPFE,
			r.quelle + (EbeneRumpf.EIGENE_OBEN if eigen else 0), p, bug, r, eigen, w)
	el.bildraum = true
	return el


static func _dazu(d: Dictionary[int, Array], k: int, r: EbeneRumpf.Rumpf) -> void:
	if not d.has(k):
		d[k] = []
	d[k].append(r)


static func _sortiert(d: Dictionary[int, Array]) -> Array[int]:
	var ks: Array[int] = d.keys()
	ks.sort()
	return ks


static func _breite_max(w: KarteWerte) -> float:
	var b: float = 0.0
	for m: Vector3 in w.rumpf_klassen.values():
		b = maxf(b, m.y)
	return b
