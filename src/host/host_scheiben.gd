## Scheibenbudget und Zeitmessung des Hosts (ADR-0003 §4; implementiert ScheibenPort aus ADR-0001).
##
## Alle `*_us`-Werte sind Wanduhr-Mikrosekunden des Hauptthreads. `budget_us()` rechnet die
## Kern-Formel `clamp(frame_us - render_us - reserve_us, budget_min_us, budget_max_us)` und zieht
## angemeldete Bildkosten ab, nie unter `budget_min_us`. Alle Werte kommen aus der Klasse-B-Datei
## über [HostScheiben.Werte]; im Code steht kein Zahlenwert dafür.
##
## Im Zustand Nachholen (der Host meldet ihn mit [method nachholen_melden]) erhält der Kern mindestens den Teil
## `min(frame_us / nachhol_bild_teiler, nachhol_bild_max_us)` (ADR-0003 §4, Nachtrag 2026-12-22). Bildkosten und
## Überzugsregel mindern diesen Teil nicht: Die gemessene Bildzeit enthält sie schon.
##
## Die Klasse liest keine Uhr für die Bildabstände: der Host-Knoten meldet sie mit
## [method abstand_melden]. Sie meldet keine Einzelscheibe als Messwert (ADR-0003 §4: Scheiben
## unter 10 ms gelten als nicht gemessen); sie liefert nur Zeitstempel und Budget.
## Überzugsregel (ADR-0003 §4): Alle [constant UEBERZUG_FENSTER] Bildabstände wertet die Klasse
## den Median des Fensters aus. Liegt er mehr als `reserve_us` über dem Soll-Takt `frame_us`, sinkt
## das Budget um eine Stufe zu `reserve_us`, bis `budget_min_us`; hält ein Fenster, steigt es um
## eine Stufe zurück, nie über die Formel. Der Zustand ändert sich nur durch gemeldete Abstände.
## Ob ein Bild zeichnet und welche Zusatzkosten anfallen, gilt je Bild und endet mit
## [method bild_abschliessen].
class_name HostScheiben
extends ScheibenPort

## Anzahl der Abstände, aus denen `frame_us` den Median bildet.
const MEDIAN_FENSTER: int = 30

## Anzahl der Bildabstände je Auswertung der Überzugsregel.
const UEBERZUG_FENSTER: int = 60

## Kleinstes erlaubtes `reserve_us` (Safari-Auflösung 1 ms, ADR-0003 §4).
const RESERVE_MIN_US: int = 1000

## Klasse-B-Werte des Scheibenbudgets, unveränderlich nach dem Bau.
class Werte extends RefCounted:
	## Soll-Takt des Zielgeräts; zugleich Platzhalter, solange kein Abstand gemeldet ist.
	var frame_us: int = 0
	## Bildkosten eines Bildes mit Zeichnen.
	var render_us: int = 0
	## Bildkosten eines Bildes ohne Zeichnen.
	var render_leer_us: int = 0
	## Sicherheitsabstand je Scheibe.
	var reserve_us: int = 0
	## Untergrenze des Budgets.
	var budget_min_us: int = 0
	## Obergrenze des Budgets.
	var budget_max_us: int = 0
	## Teil der Bildzeit für Rechnen im Zustand Nachholen: 1 durch diesen Wert, mindestens 1.
	var nachhol_bild_teiler: int = 1
	## Obergrenze dieses Teils; 0 schaltet ihn ab.
	var nachhol_bild_max_us: int = 0

	## Namen der Pflichtfelder in der Reihenfolge der Prüfung.
	const SCHLUESSEL: Array[StringName] = [&"frame_us", &"render_us", &"render_leer_us", &"reserve_us", &"budget_min_us", &"budget_max_us",
			&"nachhol_bild_teiler", &"nachhol_bild_max_us"]


	## Pfad der Klasse-B-Datei des Scheibenbudgets (Block `klasse_b`, Zahlen als Text, ADR-0004 §2).
	const PFAD: String = "res://assets/data/host/scheiben_werte.json"


	## Liest [constant PFAD]; `null`, wenn die Datei fehlt oder ungültig ist. Der Host meldet das als Startfehler.
	static func laden() -> Werte:
		if not FileAccess.file_exists(PFAD):
			return null
		return aus_text(FileAccess.get_file_as_string(PFAD))


	## Baut die Werte aus dem Text der Datei; `null` bei ungültigem JSON, fehlendem Block `klasse_b` oder
	## ungültigem Wert (siehe [method aus_dictionary]). Ganzzahlen stehen als Text und gehen über [Ganzzahl].
	static func aus_text(roh: String) -> Werte:
		var json: JSON = JSON.new()
		if json.parse(roh) != OK or not (json.data is Dictionary):
			return null
		var block: Variant = (json.data as Dictionary).get("klasse_b")
		if not (block is Dictionary):
			return null
		var d: Dictionary = {}
		for schluessel: StringName in SCHLUESSEL:
			var g: GanzzahlErgebnis = Ganzzahl.lesen((block as Dictionary).get(String(schluessel)))
			if not g.ok:
				return null
			d[schluessel] = g.wert
		return aus_dictionary(d)


	## Baut die Werte aus [param d] (Schlüssel als [StringName] auf Ganzzahl, geprüft vom Lader).
	## Liefert `null`, wenn ein Feld fehlt, keine Ganzzahl ist, negativ ist, `reserve_us`
	## unter [constant HostScheiben.RESERVE_MIN_US] liegt, `nachhol_bild_teiler` unter 1 oder
	## `budget_min_us` über `budget_max_us`.
	static func aus_dictionary(d: Dictionary) -> Werte:
		for schluessel: StringName in SCHLUESSEL:
			var wert: Variant = d.get(schluessel)
			if not (wert is int) or (wert as int) < 0:
				return null
		if (d[&"reserve_us"] as int) < RESERVE_MIN_US:
			return null
		if (d[&"nachhol_bild_teiler"] as int) < 1:
			return null
		if (d[&"budget_min_us"] as int) > (d[&"budget_max_us"] as int):
			return null
		var w: Werte = Werte.new()
		w.frame_us = d[&"frame_us"]
		w.render_us = d[&"render_us"]
		w.render_leer_us = d[&"render_leer_us"]
		w.reserve_us = d[&"reserve_us"]
		w.budget_min_us = d[&"budget_min_us"]
		w.budget_max_us = d[&"budget_max_us"]
		w.nachhol_bild_teiler = d[&"nachhol_bild_teiler"]
		w.nachhol_bild_max_us = d[&"nachhol_bild_max_us"]
		return w


var _werte: Werte
var _zeit: Callable
## Letzte gemeldete Bildabstände, höchstens [constant UEBERZUG_FENSTER].
var _abstaende: Array[int] = []
## Abstände seit der letzten Auswertung der Überzugsregel.
var _seit_auswertung: int = 0
## Stufen der Überzugsregel; jede senkt das Budget um `reserve_us`.
var _stufen: int = 0
var _zeichnet: bool = true
var _bildkosten_us: int = 0
var _nachholen: bool = false
var _drosselung: Drosselung = null


## [param werte] kommt aus der Klasse-B-Datei und darf nicht `null` sein. [param zeit] ersetzt
## `Time.get_ticks_usec()` (Tests); ungültig oder weggelassen gilt die Systemuhr.
func _init(werte: Werte, zeit: Callable = Callable()) -> void:
	assert(werte != null, "HostScheiben braucht Werte aus der Klasse-B-Datei")
	_werte = werte
	_zeit = zeit if zeit.is_valid() else _systemzeit_us


## Monotone Wanduhr in Mikrosekunden (ADR-0003 §4).
func messen_us() -> int:
	return _zeit.call()


## Rechenbudget dieses Bildes: Kern-Formel minus angemeldete Bildkosten, nie unter `budget_min_us`; im Zustand
## Nachholen mindestens der Teil der Bildzeit ([method Planung.scheiben_budget_nachholen]).
func budget_us() -> int:
	var render_us: int = _werte.render_us if _zeichnet else _werte.render_leer_us
	var formel: int = Planung.scheiben_budget(frame_us(), render_us, _werte.reserve_us, _werte.budget_min_us, _werte.budget_max_us)
	var budget: int = maxi(_werte.budget_min_us, formel - _stufen * _werte.reserve_us - _bildkosten_us)
	if not _nachholen:
		return budget
	return Planung.scheiben_budget_nachholen(budget, frame_us(), _werte.nachhol_bild_teiler, _werte.nachhol_bild_max_us)


## Meldet vor jeder Scheibe, ob der Kern im Zustand Nachholen ist; gilt bis zur nächsten Meldung.
func nachholen_melden(ja: bool) -> void:
	_nachholen = ja


## Drosselzustand des Hosts (ADR-0003 §7). Ohne [method drosselung_setzen] immer `false`; Battery API
## und Aufheben ergänzt Story 017.
func gedrosselt() -> bool:
	return _drosselung != null and _drosselung.gedrosselt()


## Verbindet die [Drosselung], die [method gedrosselt] auswertet. `null` löst sie wieder.
func drosselung_setzen(drosselung: Drosselung) -> void:
	_drosselung = drosselung


## Reicht die Messung einer Iteration an die [Drosselung] weiter: Wanduhr der Kern-Scheibe in
## Mikrosekunden und Zahl der dabei gerechneten Ereignisse; `frame_us` liefert [method frame_us].
## Ohne verbundene [Drosselung] ohne Wirkung. Einzelscheiben werden nicht ausgewertet, nur summiert.
func scheibe_gemessen(scheibe_us: int, ereignisse: int) -> void:
	if _drosselung != null:
		_drosselung.scheibe_melden(scheibe_us, ereignisse, frame_us())


## Median der letzten [constant MEDIAN_FENSTER] gemeldeten Abstände; bei weniger Werten der
## Median der vorhandenen, ohne Werte der Soll-Takt `frame_us` aus der Datei. Bei gerader
## Anzahl gilt der abgerundete Mittelwert der beiden mittleren Werte.
func frame_us() -> int:
	var anfang: int = maxi(0, _abstaende.size() - MEDIAN_FENSTER)
	return _median(_abstaende.slice(anfang), _werte.frame_us)


## Aktuelle Stufe der Überzugsregel (0 = keine Absenkung).
func ueberzug_stufen() -> int:
	return _stufen


## Meldet den Abstand des eben beendeten Bildes in Mikrosekunden (Host-Knoten, einmal je Bild).
## Werte unter 0 werden ignoriert.
func abstand_melden(abstand_us: int) -> void:
	if abstand_us < 0:
		return
	_abstaende.append(abstand_us)
	if _abstaende.size() > UEBERZUG_FENSTER:
		_abstaende.pop_front()
	_seit_auswertung += 1
	if _seit_auswertung >= UEBERZUG_FENSTER:
		_seit_auswertung = 0
		_ueberzug_auswerten()


## Meldet, ob das nächste Bild zeichnet (`true`) oder nicht (`false`); gilt bis [method bild_abschliessen].
func zeichnen_angekuendigt(ja: bool) -> void:
	_zeichnet = ja


## Meldet Zusatzkosten in Mikrosekunden für das nächste Bild; mehrere Meldungen summieren sich.
## Negative Werte werden ignoriert: Kosten erhöhen das Budget nie.
func bildkosten_anmelden(us: int) -> void:
	if us > 0:
		_bildkosten_us += us


## Beendet das Bild: setzt die angemeldeten Bildkosten zurück und das Zeichnen auf `true`.
func bild_abschliessen() -> void:
	_bildkosten_us = 0
	_zeichnet = true


## Wertet das Fenster aus: Median über `frame_us + reserve_us` senkt um eine Stufe (höchstens bis
## `budget_min_us`), sonst steigt das Budget um eine Stufe zurück.
func _ueberzug_auswerten() -> void:
	var median_us: int = _median(_abstaende, _werte.frame_us)
	if median_us > _werte.frame_us + _werte.reserve_us:
		_stufen = mini(_stufen + 1, _stufen_max())
	else:
		_stufen = maxi(_stufen - 1, 0)


## Höchste Stufe, die das Budget noch senkt: `ceil((budget_max_us - budget_min_us) / reserve_us)`.
func _stufen_max() -> int:
	var spanne: int = maxi(0, _werte.budget_max_us - _werte.budget_min_us)
	return (spanne + _werte.reserve_us - 1) / _werte.reserve_us


## Median von [param werte]; [param leer] gilt, wenn die Liste leer ist.
static func _median(werte: Array[int], leer: int) -> int:
	if werte.is_empty():
		return leer
	var sortiert: Array[int] = werte.duplicate()
	sortiert.sort()
	var n: int = sortiert.size()
	if n % 2 == 1:
		return sortiert[n / 2]
	return (sortiert[n / 2 - 1] + sortiert[n / 2]) / 2


## Standardquelle und einzige Stelle mit Time.get_ticks_usec().
func _systemzeit_us() -> int:
	return Time.get_ticks_usec()
