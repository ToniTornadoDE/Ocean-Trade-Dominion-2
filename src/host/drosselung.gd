## Erkennung des Zustands `gedrosselt` über Durchsatz-Proxy und 30-Hz-Deckel (ADR-0003 §7, Punkte 1 und 2).
##
## Der Host meldet je Iteration die Wanduhr der Kern-Scheibe, die Zahl der dabei gerechneten Ereignisse
## und `frame_us` mit [method scheibe_melden]. Die Klasse summiert über ein Fenster von `drossel_fenster_s`
## (gemessen als Summe der gemeldeten `frame_us`, nie über Einzelscheiben, ADR-0003 §4) und wertet es
## am Fensterende aus:
## [br]- Proxy: `us_je_ereignis` des Fensters liegt bei mindestens `drossel_faktor_pm` Promille der
## Referenz. Die Referenz ist der kleinste Fensterwert dieses Besuchs; sie wird nicht gespeichert.
## [br]- Deckel: `frame_us` lag über das ganze Fenster bei mindestens `drossel_deckel_us`.
## [br]Ein Fenster ohne gerechnetes Ereignis (oder ohne messbare Scheibenzeit) ändert weder Referenz
## noch Zustand. Der Vergleich rechnet kreuzweise in Ganzzahlen, ohne Teilen und ohne Rundung.
## [br]Überlaufgrenze (int64): Die Produkte `us * ref_n * 1000` und `faktor_pm * ref_us * n` bleiben unter 2^63,
## solange `us` höchstens [constant MAX_US] (2^30), `n` höchstens [constant MAX_EREIGNISSE] (2^20) und
## `faktor_pm` höchstens [constant MAX_FAKTOR_PM] (8000) beträgt. Die Klasse begrenzt `us` und `n` je Meldung und
## je Fenster auf diese Höchstwerte; ein Fenster darüber zählt wie eines an der Grenze. Ein größeres
## `drossel_faktor_pm` lehnt [method Drosselung.Werte.aus_dictionary] ab. Die Grenzen liegen weit über echten Fenstern
## (2^30 µs sind rund 18 Minuten Scheibenzeit, 2^20 über eine Million Ereignisse).
## [br]Story 017: Mit `drossel_pause_s` über 0 hält der Proxy-Zustand `gedrosselt` für die Pause (Summe der gemeldeten
## `frame_us`, ohne Wanduhr); Fenster in der Pause zählen nicht. Danach läuft ein Probefenster ([method probefenster_aktiv]):
## Trifft es Proxy und Deckel nicht mehr, endet der Zustand, sonst beginnt die nächste Pause. Ohne `drossel_pause_s`
## wertet jedes Fenster neu. Die Battery API wirkt davon getrennt über [method akku_setzen] und [method akku_fehlt].
class_name Drosselung
extends RefCounted

## Klasse-B-Werte der Drosselung, unveränderlich nach dem Bau.
class Werte extends RefCounted:
	## Länge des Messfensters in Sekunden (`drossel_fenster_s`).
	var fenster_s: int = 0
	## Schwelle in Promille der Referenz (`drossel_faktor_pm`).
	var faktor_pm: int = 0
	## Untergrenze von `frame_us` für den 30-Hz-Deckel (`drossel_deckel_us`).
	var deckel_us: int = 0
	## Pause bis zum Probefenster in Sekunden (`drossel_pause_s`); 0 heißt: kein Halten, jedes Fenster wertet neu.
	var pause_s: int = 0
	## Akku-Grenze in Promille (`akku_min_pm`); 0 heißt: Battery API ohne Wirkung.
	var akku_min_pm: int = 0

	## Namen der Pflichtfelder in der Reihenfolge der Prüfung.
	const SCHLUESSEL: Array[StringName] = [&"drossel_fenster_s", &"drossel_faktor_pm", &"drossel_deckel_us"]


	## Baut die Werte aus [param d] (Schlüssel als [StringName] auf Ganzzahl, geprüft vom Lader).
	## Liefert `null`, wenn ein Feld fehlt, keine Ganzzahl ist, nicht über 0 liegt oder `faktor_pm` über
	## [constant Drosselung.MAX_FAKTOR_PM] liegt. Optional sind `drossel_pause_s` (über 0) und `akku_min_pm`
	## (1 bis 1000); ein vorhandener Wert, der nicht passt, ergibt ebenfalls `null`.
	static func aus_dictionary(d: Dictionary) -> Werte:
		for schluessel: StringName in SCHLUESSEL:
			var wert: Variant = d.get(schluessel)
			if not (wert is int) or (wert as int) <= 0:
				return null
		if (d[&"drossel_faktor_pm"] as int) > MAX_FAKTOR_PM:
			return null
		for opt: StringName in [&"drossel_pause_s", &"akku_min_pm"]:
			if d.has(opt) and not (d[opt] is int and (d[opt] as int) > 0):
				return null
		if d.get(&"akku_min_pm", 0) > PROMILLE:
			return null
		var w: Werte = Werte.new()
		w.pause_s = d.get(&"drossel_pause_s", 0)
		w.akku_min_pm = d.get(&"akku_min_pm", 0)
		w.fenster_s = d[&"drossel_fenster_s"]
		w.faktor_pm = d[&"drossel_faktor_pm"]
		w.deckel_us = d[&"drossel_deckel_us"]
		return w


## Mikrosekunden je Sekunde.
const US_JE_S: int = 1000000
## Promille-Nenner.
const PROMILLE: int = 1000
## Höchste Scheibenzeit je Meldung und Fenster in µs (Überlaufgrenze).
const MAX_US: int = 1 << 30
## Höchste Ereigniszahl je Meldung und Fenster (Überlaufgrenze).
const MAX_EREIGNISSE: int = 1 << 20
## Höchster `faktor_pm` (Überlaufgrenze); 2^30 * 2^20 * 8000 liegt unter 2^63.
const MAX_FAKTOR_PM: int = 8000
## Obergrenze des Pausenzählers in µs (Überlaufschutz).
const MAX_PAUSE_US: int = 1 << 50

## Phasen des Aufhebens: Normal (Fenster werten), Pause (Zustand hält), Probe (ein Fenster entscheidet).
enum Phase { NORMAL, PAUSE, PROBE }

var _werte: Werte
## Zustand aus Proxy und Deckel (ohne Akku).
var _gedrosselt: bool = false
## Phase des Aufhebens (nur mit `pause_s` über 0).
var _phase: int = Phase.NORMAL
## Bisher gezählte Pause in µs (Summe der `frame_us`).
var _pause_us: int = 0
## Akkustand in Promille; -1 heißt: Battery API fehlt.
var _akku_pm: int = -1
var _akku_laedt: bool = false
## Summe der gemeldeten `frame_us` im laufenden Fenster.
var _fenster_us: int = 0
var _scheiben_us: int = 0
var _ereignisse: int = 0
## Kleinstes `frame_us` im laufenden Fenster; -1 ohne Meldung.
var _frame_min_us: int = -1
## Referenz des Besuchs als Paar (Scheibenzeit, Ereignisse); `_ref_ereignisse` 0 heißt: keine.
var _ref_us: int = 0
var _ref_ereignisse: int = 0


## [param werte] kommt aus der Klasse-B-Datei und darf nicht `null` sein.
func _init(werte: Werte) -> void:
	assert(werte != null, "Drosselung braucht Werte aus der Klasse-B-Datei")
	_werte = werte


## Meldet eine Iteration: [param scheibe_us] Wanduhr der Kern-Scheibe, [param ereignisse] dabei gerechnete
## Ereignisse, [param frame_us] aktueller Bildabstand (Median des Hosts). Negative Werte zählen als 0.
## Am Ende des Fensters wertet die Klasse aus und beginnt ein neues.
func scheibe_melden(scheibe_us: int, ereignisse: int, frame_us: int) -> void:
	var f: int = maxi(frame_us, 0)
	_scheiben_us = mini(_scheiben_us + clampi(scheibe_us, 0, MAX_US), MAX_US)
	_ereignisse = mini(_ereignisse + clampi(ereignisse, 0, MAX_EREIGNISSE), MAX_EREIGNISSE)
	_fenster_us += f
	_frame_min_us = f if _frame_min_us < 0 else mini(_frame_min_us, f)
	if _phase == Phase.PAUSE:
		_pause_us = mini(_pause_us + f, MAX_PAUSE_US)
		if _pause_us >= _werte.pause_s * US_JE_S:
			_phase = Phase.PROBE
			_fenster_zuruecksetzen()
			return
	if _fenster_us >= _werte.fenster_s * US_JE_S:
		_fenster_auswerten()


## `true`, wenn das zuletzt ausgewertete Fenster Proxy oder Deckel traf. Vor dem ersten Fenster `false`.
## Mit Akku: auch `true` unter `akku_min_pm` ohne Laden.
func gedrosselt() -> bool:
	return _gedrosselt or _akku_gedrosselt()


## `true`, solange das Probefenster nach der Pause läuft; der Host darf dann Kontrollverläufe freigeben.
func probefenster_aktiv() -> bool:
	return _phase == Phase.PROBE


## Setzt den Akkustand [param pm] (Promille) und ob geladen wird. Ohne `akku_min_pm` ohne Wirkung.
func akku_setzen(pm: int, laedt: bool) -> void:
	_akku_pm = clampi(pm, 0, PROMILLE)
	_akku_laedt = laedt


## Die Battery API fehlt: Der Akku-Weg hat keine Wirkung mehr.
func akku_fehlt() -> void:
	_akku_pm = -1
	_akku_laedt = false


func _akku_gedrosselt() -> bool:
	return _werte.akku_min_pm > 0 and _akku_pm >= 0 and not _akku_laedt and _akku_pm < _werte.akku_min_pm


func _fenster_zuruecksetzen() -> void:
	_fenster_us = 0
	_scheiben_us = 0
	_ereignisse = 0
	_frame_min_us = -1


## Wertet das Fenster aus und beginnt das nächste. Ohne Ereignis oder ohne Scheibenzeit bleibt alles
## unverändert (kein Teilen durch 0, keine Referenz von 0 µs).
func _fenster_auswerten() -> void:
	var us: int = _scheiben_us
	var n: int = _ereignisse
	var frame_min: int = _frame_min_us
	_fenster_zuruecksetzen()
	if _phase == Phase.PAUSE or n <= 0 or us <= 0:
		return
	# Referenz = kleinster Fensterwert us/n; Vergleich kreuzweise: us * ref_n < ref_us * n.
	if _ref_ereignisse == 0 or us * _ref_ereignisse < _ref_us * n:
		_ref_us = us
		_ref_ereignisse = n
	# Proxy: us/n >= faktor_pm/1000 * ref_us/ref_n.
	var proxy: bool = us * _ref_ereignisse * PROMILLE >= _werte.faktor_pm * _ref_us * n
	var deckel: bool = frame_min >= _werte.deckel_us
	var treffer: bool = proxy or deckel
	if _werte.pause_s <= 0:
		_gedrosselt = treffer
	elif treffer:
		_gedrosselt = true
		_phase = Phase.PAUSE
		_pause_us = 0
	else:
		_gedrosselt = false
		_phase = Phase.NORMAL
