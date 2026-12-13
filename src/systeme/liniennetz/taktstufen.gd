## Auflösung des Stufen-Index zu Takt und Abfahrten sowie die Netzformel der Planung
## (Liniennetz Story 002, GDD Core Rules 6, Formulas `abfahrten_je_tag` und
## `abfahrten_pro_tag_netz`, TR-liniennetz-010).
##
## Eine Linie speichert nur den Stufen-Index; die Sekunden kommen aus `takt_stufen_s` der
## Regeldaten. Ein Index außerhalb der Stufenliste liefert ein Ergebnis mit `ok == false`,
## nie einen Standardwert. Die Netzformel ist Klasse B (nur Planung) und schreibt nie in den
## Zustand; `e_etappe` und `ereignisse_pro_tag` kommen als Parameter.
class_name Taktstufen
extends RefCounted

## Wert eines Fehlers in einem Ergebnis (`KEINE` des Kerns).
const KEINE: int = -1

var _regeldaten: LiniennetzRegeldaten


## Ergebnis einer Auflösung: `wert` ist bei `ok == false` gleich `KEINE`.
class Ergebnis extends RefCounted:
	## Wahr, wenn die Eingabe gültig war.
	var ok: bool = false
	## Das Ergebnis in Ganzzahlen; `KEINE` bei einem Fehler.
	var wert: int = KEINE

	## Gültiges Ergebnis mit dem Wert [param w].
	static func gut(w: int) -> Ergebnis:
		var e: Ergebnis = Ergebnis.new()
		e.ok = true
		e.wert = w
		return e

	## Fehlerergebnis: `ok` ist falsch, `wert` ist `KEINE`.
	static func fehler() -> Ergebnis:
		return Ergebnis.new()


## Baut die Auflösung über gültige Regeldaten (aus `LiniennetzRegeldaten.pruefen`).
func _init(regeldaten: LiniennetzRegeldaten) -> void:
	_regeldaten = regeldaten


## Zahl der Taktstufen.
func stufenzahl() -> int:
	return _regeldaten.takt_stufen_s().size()


## Takt in Sekunden zum Stufen-Index; Fehler bei einem Index außerhalb von 0 bis Stufenzahl − 1.
func takt_s(index: int) -> Ergebnis:
	var stufen: Array[int] = _regeldaten.takt_stufen_s()
	if index < 0 or index >= stufen.size():
		return Ergebnis.fehler()
	return Ergebnis.gut(stufen[index])


## Abfahrten je Tag und Richtung: `86400 / takt_s` (jede Stufe teilt den Tag ohne Rest).
func abfahrten_je_tag(index: int) -> Ergebnis:
	var t: Ergebnis = takt_s(index)
	if not t.ok:
		return t
	@warning_ignore("integer_division")
	return Ergebnis.gut(LiniennetzRegeldaten.SEKUNDEN_24H / t.wert)


## `abfahrten_pro_tag_netz = Σ 2 · (86400 / takt_s) · (haefen − 1)`. Jede Linie ist ein
## `Vector2i(haefen, stufen_index)`. Fehler bei ungültigem Index oder weniger als 2 Häfen.
func abfahrten_pro_tag_netz(linien: Array[Vector2i]) -> Ergebnis:
	var summe: int = 0
	for linie: Vector2i in linien:
		var a: Ergebnis = abfahrten_je_tag(linie.y)
		if not a.ok or linie.x < LiniennetzRegeldaten.HAEFEN_MIN:
			return Ergebnis.fehler()
		summe += 2 * a.wert * (linie.x - 1)
	return Ergebnis.gut(summe)


## `anteil_pm = rund_div(abfahrten_pro_tag_netz · e_etappe · 1000, ereignisse_pro_tag)`.
## `ereignisse_pro_tag == 0` ergibt 0 und erhöht `fehler` (Verhalten von `rund_div`).
func anteil_pm(linien: Array[Vector2i], e_etappe: int, ereignisse_pro_tag: int,
		fehler: Fehlerzaehler) -> Ergebnis:
	var n: Ergebnis = abfahrten_pro_tag_netz(linien)
	if not n.ok:
		return n
	return Ergebnis.gut(Festkomma.rund_div(n.wert * e_etappe * 1000, ereignisse_pro_tag, fehler))
