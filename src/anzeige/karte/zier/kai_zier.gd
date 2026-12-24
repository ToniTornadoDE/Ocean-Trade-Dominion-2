## Container und Kran am Kai (Karte Regeln 17 und 19, AC-52; Story karte/027).
##
## Zier in der Nahsicht an Häfen eigener Linien, über dem Land und unter allen Zeichen: ein Kran als Portal aus geraden
## Strichen und daneben bis zu `kisten_max` Kisten, eine je `teu_je_kiste` wartende TEU mit Weg. Der Kran steht und trägt keine
## Kiste. Der Platz wird erst nach dem ganzen Platzwahl-Lauf gewählt, immer mit der Ausdehnung des vollen Stapels
## ([method ausdehnung]); ohne freien Platz entfallen Kran und Kisten zusammen. Nie in der [Zeichenliste], ohne Treffer.
class_name KarteKaiZier
extends RefCounted

## Sektoren in der Reihenfolge ihrer Wahl: zuerst neben dem Hafen, zuletzt darüber und darunter.
const SEKTOR_FOLGE: Array[int] = [0, 11, 5, 6, 1, 10, 4, 7, 2, 9, 3, 8]
## Zeilen des Reede-Felds, die frei bleiben (Dichte-Stufe 1 zeigt drei Rümpfe untereinander).
const REEDE_ZEILEN: int = 3
## Schritt nach außen in dp, wenn direkt am Ringstapel kein Sektor frei ist.
const SCHRITT: float = 4.0


## Kran und Stapel eines Hafens in Bild-dp.
class Kai extends RefCounted:
	var hafen: int = 0
	## Mitte der Ausdehnung.
	var mitte: Vector2 = Vector2.ZERO
	## Zahl der Kisten.
	var kisten: int = 0
	## 1: Stapel rechts vom Kran (Hafen liegt links), −1: gespiegelt. Der Kran steht immer auf der Seite des Hafens.
	var seite: float = 1.0


## Platzsuche nach einem fertigen Platzwahl-Lauf, in Schritten über mehrere Bilder wie der Lauf selbst (ADR-0007 §6): je
## Schritt ganze Häfen, bis die gemessenen Kosten das Budget erreichen. Das Ergebnis hängt nicht von der Aufteilung ab.
class Suche extends RefCounted:
	## Hafen → Versatz der Mitte vom Hafenkern in dp, nur für Häfen einer eigenen Linie mit freiem Platz.
	var plaetze: Dictionary[int, Vector2] = {}
	var _offen: Array[PlatzwahlHafen.Eingabe] = []
	var _belegt: Array[Rect2] = []
	var _index: int = 0

	## Beginnt die Suche. [param folge] sind die Eingaben des Laufs in seiner Reihenfolge, [param p] sein Ergebnis; beide
	## bleiben unverändert. Belegt sind die Plätze aller Häfen und ihre Reede-Felder.
	static func starten(p: Platzwahl, folge: Array[PlatzwahlHafen.Eingabe], w: KarteWerte) -> Suche:
		var s: Suche = Suche.new()
		for e: PlatzwahlHafen.Eingabe in folge:
			var erg: PlatzwahlHafen.Ergebnis = p.ergebnisse[e.kennung]
			for r: Rect2 in erg.plaetze:
				s._belegt.append(Rect2(r.position + e.ort, r.size))
			if erg.reede_sektor >= 0:
				s._belegt.append(PlatzwahlHafen.reede_feld(e.ort, erg.reede_sektor, w, REEDE_ZEILEN))
			if not e.eigene_routen.is_empty():
				s._offen.append(e)
		return s

	## Rechnet Häfen, bis [param budget_us] erreicht ist, mindestens einen. [param messgeraet] ist `func() -> int` in µs.
	func schritt(w: KarteWerte, budget_us: int, messgeraet: Callable) -> void:
		var mass: Vector2 = KarteKaiZier.ausdehnung(w)
		var beginn: int = messgeraet.call() as int
		while not fertig():
			var e: PlatzwahlHafen.Eingabe = _offen[_index]
			_index += 1
			var versatz: Vector2 = KarteKaiZier._platz(e, _belegt, mass, w)
			if versatz != Vector2.ZERO:
				plaetze[e.kennung] = versatz
				_belegt.append(Rect2(e.ort + versatz - mass * 0.5, mass))
			if (messgeraet.call() as int) - beginn >= budget_us:
				return

	## `true`, wenn alle Häfen gerechnet sind.
	func fertig() -> bool:
		return _index >= _offen.size()


## `kisten = min(kisten_max, ab_div(teu_mit_weg, teu_je_kiste))`; nie negativ.
static func kisten(teu_mit_weg: int, w: KarteWerte) -> int:
	return clampi(maxi(0, teu_mit_weg) / int(w.teu_je_kiste), 0, int(w.kisten_max))


## Breite und Höhe von Kran und vollem Stapel in dp.
static func ausdehnung(w: KarteWerte) -> Vector2:
	return Vector2(_stapel_x(w) + w.kiste_reihe * (w.kiste_b + w.kiste_luft) - w.kiste_luft,
			maxf(w.kran_h, ceilf(w.kisten_max / w.kiste_reihe) * (w.kiste_h + w.kiste_luft) - w.kiste_luft))


# Beginn des Stapels ab der Hafenseite: Ausleger, Portal, Luft.
static func _stapel_x(w: KarteWerte) -> float:
	return w.kran_ausleger + w.kran_b + w.kran_luft


# Nächster freier Platz am Hafen: je Schritt nach außen (bis `kai_ruecken`) alle Sektoren in [constant SEKTOR_FOLGE]; `ZERO`
# ohne freien Platz. Neben Name, Frachtpunkten, Reede-Feld und Route bleibt direkt am Ringstapel meist nichts frei.
static func _platz(e: PlatzwahlHafen.Eingabe, belegt: Array[Rect2], mass: Vector2, w: KarteWerte) -> Vector2:
	for i: int in int(w.kai_ruecken / SCHRITT) + 1:
		for s: int in SEKTOR_FOLGE:
			var versatz: Vector2 = PlatzwahlHafen.mitte(s) * (PlatzwahlHafen.r_aussen(s, mass, w) + float(i) * SCHRITT)
			if PlatzwahlHafen.feld_frei(e, w, Rect2(e.ort + versatz - mass * 0.5, mass), belegt):
				return versatz
	return Vector2.ZERO


## Geometrie aller [param alle] in Bild-dp: Kisten abwechselnd in [param hausfarbe] und Knochen-Zwei, der Kran in
## Knochen-Zwei, je `kai_deckkraft`; [param deckkraft] ist der Anteil unter einer Abdeckung.
static func netz(alle: Array[Kai], hausfarbe: Color, deckkraft: float, w: KarteWerte) -> KarteZierNetz:
	var g: KarteZierNetz = KarteZierNetz.new()
	var mass: Vector2 = ausdehnung(w)
	var hell: Color = Color(w.knochen_2, w.kai_deckkraft * deckkraft)
	var haus: Color = Color(hausfarbe, w.kai_deckkraft * deckkraft)
	var reihe: int = int(w.kiste_reihe)
	var halb: float = w.kran_strich * 0.5
	for k: Kai in alle:
		# Eigene Achsen: x ab der Hafenseite, y nach oben ab dem Boden.
		var ort: Callable = func(x: float, y: float) -> Vector2:
			return k.mitte + Vector2((x - mass.x * 0.5) * k.seite, mass.y * 0.5 - y)
		for i: int in k.kisten:
			var spalte: int = i % reihe
			var zeile: int = i / reihe
			var a: Vector2 = ort.call(_stapel_x(w) + float(spalte) * (w.kiste_b + w.kiste_luft),
					float(zeile) * (w.kiste_h + w.kiste_luft))
			g.rechteck(Rect2(a, Vector2(w.kiste_b * k.seite, -w.kiste_h)).abs(), haus if (spalte + zeile) % 2 == 0 else hell)
		var oben: float = w.kran_h - halb
		for x: float in [w.kran_ausleger + halb, w.kran_ausleger + w.kran_b - halb]:
			g.strich(ort.call(x, 0.0), ort.call(x, oben - halb), w.kran_strich, hell)
		g.strich(ort.call(0.0, oben), ort.call(mass.x, oben), w.kran_strich, hell)
		# Seil in Ruhe am Ausleger über dem Wasser, ohne Kiste.
		var seil_x: float = w.kran_ausleger * 0.4
		g.strich(ort.call(seil_x, oben - halb), ort.call(seil_x, oben - halb - w.kran_seil), w.kran_strich * 0.5, hell)
	return g
