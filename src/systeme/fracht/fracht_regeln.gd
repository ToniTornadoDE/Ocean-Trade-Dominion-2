## Regeldaten von Fracht und Nachfrage und ihre Prüfung (Fracht Story 004, GDD Regel 1, Formulas,
## Tuning Knobs, ADR-0005 Abschnitt 5, ADR-0004 Abschnitt 2 und 5, TR-fracht-004, TR-fracht-005).
##
## Das Objekt hält die Stellschrauben als Ganzzahlen, die Wellenpaare und die Startwerte je
## Hafenkennung. Es ist nach dem Bau unveränderlich (nur lesende Zugriffe). `pruefen` und
## `aus_abschnitt` sind reine Funktionen: Ein Wert außerhalb seines Bereichs ist ein Fehler und
## liefert keine Regeldaten, einen stillen Rückfall gibt es nicht. Die Hafenkennungen der Weltdaten
## kommen als Parameter (Lesesicht), nicht über eine konkrete Klasse. Das Lesen der Datei gehört dem
## Lader der Regeldaten.
class_name FrachtRegeln
extends RefCounted

## Schlüssel des Abschnitts in den Regeldaten.
const ABSCHNITT: StringName = &"fracht"

## Skalare Stellschrauben mit erlaubtem Bereich (GDD Tuning Knobs und Formulas): Name -> [min, max].
const BEREICHE: Dictionary[StringName, Vector2i] = {
	&"region_faktor": Vector2i(1, 8),
	&"deckel_teu": Vector2i(120, 3000),
	&"menge_min": Vector2i(10, 100),
	&"menge_max": Vector2i(10, 200),
	&"schritt": Vector2i(1, 50),
	&"streu_pm": Vector2i(0, 900),
	&"T_min_s": Vector2i(600, 7200),
	&"T_max_s": Vector2i(43200, 259200),
	&"wachstum_pm": Vector2i(0, 150),
	&"anz_min": Vector2i(0, 40),
	&"teu_je_punkt": Vector2i(60, 240),
}
## Reihenfolge der Skalare beim Lesen und Melden.
const SKALARE: Array[StringName] = [
	&"region_faktor", &"deckel_teu", &"menge_min", &"menge_max", &"schritt", &"streu_pm",
	&"T_min_s", &"T_max_s", &"wachstum_pm", &"anz_min", &"teu_je_punkt",
]
## Bereich der Startanziehung `basis` je Hafen.
const BASIS_MIN: int = 40
const BASIS_MAX: int = 140
## Summe der Startanziehung über alle Häfen.
const BASIS_SUMME: int = 1000
## Bereich der Periode `P_p` in Tagen (gerade).
const PERIODE_MIN: int = 2
const PERIODE_MAX: int = 365
## Obergrenze `aufkommen_max` ist höchstens dieses Vielfache des Startwerts.
const AUFKOMMEN_MAX_FAKTOR: int = 2

var _skalare: Dictionary[StringName, int] = {}
var _paare: Array[Paar] = []
var _startwerte: Dictionary[int, Start] = {}


## Ein Wellenpaar: Hafen `a` (+1), Hafen `b` (-1), Ausschlag `amp` und Periode in Tagen.
class Paar extends RefCounted:
	var a: int = 0
	var b: int = 0
	var amp: int = 0
	var periode: int = 0

	static func neu(a_: int, b_: int, amp_: int, periode_: int) -> Paar:
		var p: Paar = Paar.new()
		p.a = a_
		p.b = b_
		p.amp = amp_
		p.periode = periode_
		return p


## Startwerte eines Hafens: `aufkommen` (TEU je Tag), `basis` (Startanziehung), `aufkommen_max`.
class Start extends RefCounted:
	var aufkommen: int = 0
	var basis: int = 0
	var aufkommen_max: int = 0

	static func neu(aufkommen_: int, basis_: int, aufkommen_max_: int) -> Start:
		var s: Start = Start.new()
		s.aufkommen = aufkommen_
		s.basis = basis_
		s.aufkommen_max = aufkommen_max_
		return s


## Ergebnis einer Prüfung: `fehler` nennen die Namen der verletzten Werte (bei Hafen und Paar mit
## Kennung, z. B. `startwerte.7`, `paar.3`), in fester Reihenfolge. `regeldaten` ist `null`, sobald
## es einen Fehler gibt.
class Pruefung extends RefCounted:
	var fehler: Array[StringName] = []
	var regeldaten: FrachtRegeln = null

	## Wahr, wenn kein Fehler vorliegt.
	func ok() -> bool:
		return fehler.is_empty()


## Wert der Stellschraube `name` (0, wenn unbekannt).
func wert(name: StringName) -> int:
	return _skalare.get(name, 0)


## Wellenpaare in der Reihenfolge der Regeldaten (Kopie der Liste, gleiche Objekte, nicht ändern).
func paare() -> Array[Paar]:
	return _paare.duplicate()


## Hafenkennungen mit Startwerten, aufsteigend.
func haefen() -> Array[int]:
	var r: Array[int] = []
	for h: int in _startwerte.keys():
		r.append(h)
	r.sort()
	return r


## `aufkommen` (Start) des Hafens, 0 wenn unbekannt.
func start_aufkommen(hafen: int) -> int:
	var s: Start = _startwerte.get(hafen)
	return s.aufkommen if s != null else 0


## `basis` (Startanziehung) des Hafens, 0 wenn unbekannt.
func start_basis(hafen: int) -> int:
	var s: Start = _startwerte.get(hafen)
	return s.basis if s != null else 0


## `aufkommen_max` des Hafens, 0 wenn unbekannt.
func aufkommen_max(hafen: int) -> int:
	var s: Start = _startwerte.get(hafen)
	return s.aufkommen_max if s != null else 0


## Legt `aufkommen` und `anziehung` (= `basis`) je Hafenkennung in den Zustand (AC-18 Startwerte).
func startwerte_laden(zustand: FrachtZustand) -> void:
	for h: int in haefen():
		zustand.aufkommen_setzen(h, start_aufkommen(h))
		zustand.anziehung_setzen(h, start_basis(h))


## Prüft Skalare, Paare und Startwerte. `haefen` sind die Hafenkennungen der Weltdaten.
static func pruefen(skalare: Dictionary[StringName, int], paare: Array[Paar],
		startwerte: Dictionary[int, Start], haefen: Array[int]) -> Pruefung:
	var p: Pruefung = Pruefung.new()
	for name: StringName in SKALARE:
		if not skalare.has(name):
			p.fehler.append(name)
			continue
		var b: Vector2i = BEREICHE[name]
		if skalare[name] < b.x or skalare[name] > b.y:
			p.fehler.append(name)
	# Beziehungen zwischen Skalaren, nur wenn beide einzeln gültig sind.
	if not p.fehler.has(&"menge_max") and not p.fehler.has(&"menge_min") \
			and skalare[&"menge_max"] < skalare[&"menge_min"]:
		p.fehler.append(&"menge_max")
	if not p.fehler.has(&"menge_max") and not p.fehler.has(&"menge_min") \
			and not p.fehler.has(&"schritt") \
			and (skalare[&"menge_max"] - skalare[&"menge_min"]) % skalare[&"schritt"] != 0:
		p.fehler.append(&"schritt")
	if not p.fehler.has(&"T_min_s") and not p.fehler.has(&"T_max_s") \
			and skalare[&"T_min_s"] > skalare[&"T_max_s"]:
		p.fehler.append(&"T_max_s")
	# Startwerte.
	var basis_summe: int = 0
	for h: int in startwerte.keys():
		var s: Start = startwerte[h]
		var name: StringName = StringName("startwerte.%d" % h)
		if not haefen.has(h) or s.aufkommen < 0 or s.basis < BASIS_MIN or s.basis > BASIS_MAX \
				or s.aufkommen_max < s.aufkommen \
				or s.aufkommen_max > AUFKOMMEN_MAX_FAKTOR * s.aufkommen:
			p.fehler.append(name)
		basis_summe += s.basis
	for h: int in haefen:
		if not startwerte.has(h):
			p.fehler.append(StringName("startwerte.%d" % h))
	if basis_summe != BASIS_SUMME:
		p.fehler.append(&"basis_summe")
	# Paare: jeder Hafen in genau einem Paar, Ausschlag begrenzt durch `anz_min`.
	var in_paaren: Dictionary[int, int] = {}
	var anz_min_ok: bool = not p.fehler.has(&"anz_min")
	for i: int in paare.size():
		var q: Paar = paare[i]
		var pname: StringName = StringName("paar.%d" % i)
		var schlecht: bool = q.a == q.b or not haefen.has(q.a) or not haefen.has(q.b) \
				or q.amp < 0 or q.periode < PERIODE_MIN or q.periode > PERIODE_MAX \
				or q.periode % 2 != 0
		if not schlecht and anz_min_ok and startwerte.has(q.a) and startwerte.has(q.b):
			schlecht = q.amp > mini(startwerte[q.a].basis, startwerte[q.b].basis) - skalare[&"anz_min"]
		if schlecht:
			p.fehler.append(pname)
		in_paaren[q.a] = in_paaren.get(q.a, 0) + 1
		in_paaren[q.b] = in_paaren.get(q.b, 0) + 1
	for h: int in haefen:
		if in_paaren.get(h, 0) != 1:
			p.fehler.append(StringName("paarung.%d" % h))
	if p.fehler.is_empty():
		var r: FrachtRegeln = FrachtRegeln.new()
		r._skalare = skalare.duplicate()
		r._paare = paare.duplicate()
		r._startwerte = startwerte.duplicate()
		p.regeldaten = r
	return p


## Liest den Abschnitt `fracht` (Zahlen als Strings, ADR-0004 Abschnitt 2) und prüft ihn. Form:
## Skalare als Text; `paare`: Liste von `{a, b, amp, periode}`; `startwerte`: Dictionary Hafenkennung
## (Text) -> `{aufkommen, basis, aufkommen_max}`. Ein fehlender oder nicht ganzzahliger Wert ist
## ein Fehler mit dem Namen des Werts; alle Verstöße werden gemeldet.
static func aus_abschnitt(abschnitt: Dictionary, haefen: Array[int]) -> Pruefung:
	var lesefehler: Array[StringName] = []
	var skalare: Dictionary[StringName, int] = {}
	for name: StringName in SKALARE:
		var g: GanzzahlErgebnis = Ganzzahl.lesen(abschnitt.get(String(name)))
		if g.ok:
			skalare[name] = g.wert
		else:
			lesefehler.append(name)
	var paare: Array[Paar] = []
	var roh_paare: Variant = abschnitt.get("paare")
	if roh_paare is Array:
		var liste: Array = roh_paare
		for i: int in liste.size():
			var w: Array = _lesen(liste[i], ["a", "b", "amp", "periode"])
			if w.is_empty():
				lesefehler.append(StringName("paar.%d" % i))
			else:
				paare.append(Paar.neu(w[0], w[1], w[2], w[3]))
	else:
		lesefehler.append(&"paare")
	var startwerte: Dictionary[int, Start] = {}
	var roh_start: Variant = abschnitt.get("startwerte")
	if roh_start is Dictionary:
		var d: Dictionary = roh_start
		for k: Variant in d.keys():
			var kg: GanzzahlErgebnis = Ganzzahl.lesen(k)
			var w: Array = _lesen(d[k], ["aufkommen", "basis", "aufkommen_max"]) if kg.ok else []
			if w.is_empty():
				lesefehler.append(StringName("startwerte.%s" % str(k)))
			else:
				startwerte[kg.wert] = Start.neu(w[0], w[1], w[2])
	else:
		lesefehler.append(&"startwerte")
	if not lesefehler.is_empty():
		# Unvollständige Eingabe: nur Lesefehler melden, keine Folgefehler aus fehlenden Werten.
		var p: Pruefung = Pruefung.new()
		p.fehler = lesefehler
		return p
	return pruefen(skalare, paare, startwerte, haefen)


## Liest die Ganzzahlen `schluessel` aus `roh`; leere Liste, wenn `roh` kein Dictionary ist oder ein Wert fehlt.
static func _lesen(roh: Variant, schluessel: Array[String]) -> Array:
	var r: Array = []
	if not roh is Dictionary:
		return r
	var d: Dictionary = roh
	for s: String in schluessel:
		var g: GanzzahlErgebnis = Ganzzahl.lesen(d.get(s))
		if not g.ok:
			return []
		r.append(g.wert)
	return r
