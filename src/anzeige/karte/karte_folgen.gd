## Folgen der Karte nach dem Zeitraffer und im Besuch (Karte States „Rückkehr-Einsetzen“ und „Nachweis-Folge (im Besuch)“;
## Nachweis Visual/Audio „Schließen der Striche“; ADR-0013, ADR-0007 §2; Story karte/015).
##
## Reiner Darstellungszustand mit sichtbarer Zeit in ms; wann eine Phase beginnt, legt [Karte] fest. Phasen:
## [br]- [constant PHASE_LAUF_ENDE]: Nach einem Lauf fährt die Karte auf volle Breite (Story 014); die Marken stehen noch nicht.
## [br]- [constant PHASE_EINSETZEN]: Marken und Frachtpunkte setzen in `einsetzen_ms` ein ([method marken_anteil]).
## [br]- [constant PHASE_NACHWEIS]: Schließ-Folge der bereiten Fenster. Schritt 0 ist der Beginn ([method nachweis_planen]).
##   Halten `halten_ms()` für alle animierten Fenster gemeinsam, danach schließt das älteste, das zweite direkt danach.
##   Je Fenster dauert das Schließen `schliessen_bahn_ms + kerbe_ms + (n − 1) · bahn_versatz_ms` für n Bahnen; die Summe ist
##   auf `max_ein_fenster_ms()` (ein Fenster) bzw. `max_zwei_fenster_ms()` (zwei Fenster) begrenzt, sonst schrumpft sie
##   anteilig. Ab dem dritten Fenster, bei reduzierter Bewegung, nach einem Tipp und für Fenster ohne Bahn im Ausschnitt
##   gilt sofort das Schlussbild.
## Die Schließzeiten kommen nur aus [NachweisSchliesszeiten] (ADR-0013); die Klasse hält keine Referenz auf den Nachweis.
class_name KarteFolgen
extends RefCounted

const PHASE_KEINE: int = 0
const PHASE_LAUF_ENDE: int = 1
const PHASE_EINSETZEN: int = 2
const PHASE_NACHWEIS: int = 3


## Ein Fenster der laufenden Schließ-Folge.
class FolgeFenster extends RefCounted:
	## Beginn des Fensters (`t_z`), Kennung beim Host.
	var t_z: int = 0
	## Beginn des Schließens in ms ab Schritt 1 (Halten beginnt bei 0).
	var start_ms: int = 0
	## Dauer des Schließens in ms; 0 heißt Schlussbild ab Schritt 0.
	var dauer_ms: int = 0


## Aktuelle Phase (Konstante `PHASE_*`).
var phase: int = PHASE_KEINE
## `true` für die Einsetz-Folge nach „Ende“ von 16: Ihr Ende meldet die Karte genau einmal.
var rueckkehr: bool = false
## Anteil der eingesetzten Marken und Frachtpunkte (0 bis 1, linear).
var einsetzen: KarteAbdeckung.Wert = KarteAbdeckung.Wert.new()
## Fenster der laufenden oder letzten Schließ-Folge, das älteste zuerst.
var fenster: Array[FolgeFenster] = []

var _t_ms: int = 0
var _ende_ms: int = 0


## Beginnt die Einsetz-Folge nach „Ende“ von 16: nach einem Lauf ([param nach_lauf]) zuerst [constant PHASE_LAUF_ENDE], sonst
## gleich [constant PHASE_EINSETZEN] mit [param einsetzen_ms]. Eine laufende Folge steht vorher am Schlussbild.
func rueckkehr_beginnen(nach_lauf: bool, einsetzen_ms: int) -> void:
	ans_ende()
	rueckkehr = true
	fenster.clear()
	einsetzen.setzen(0.0, 0)
	if nach_lauf:
		phase = PHASE_LAUF_ENDE
	else:
		einsetzen_beginnen(einsetzen_ms)


## Wechselt nach [constant PHASE_EINSETZEN]; die Marken gleiten in [param ms] von 0 auf 1 (0: sofort).
func einsetzen_beginnen(ms: int) -> void:
	phase = PHASE_EINSETZEN
	einsetzen.setzen(0.0, 0)
	einsetzen.setzen(1.0, ms)


## Plant die Schließ-Folge für die Fenster [param t_zs] (das älteste zuerst) und wechselt nach [constant PHASE_NACHWEIS].
## [param bahnen] ist je Fenster die Zahl der Bahnen im Ausschnitt (0: Schlussbild ohne Animation). [param schluss] `true`
## (reduzierte Bewegung, Tipp, Abdeckungs-Ruf) zeigt alle Fenster sofort im Schlussbild. [param werte] liefert
## `schliessen_bahn_ms`, `kerbe_ms` und `bahn_versatz_ms`.
func nachweis_planen(t_zs: Array[int], bahnen: Array[int], schluss: bool, zeiten: NachweisSchliesszeiten,
		werte: KarteWerte) -> void:
	phase = PHASE_NACHWEIS
	fenster.clear()
	_t_ms = 0
	_ende_ms = 0
	var animiert: Array[FolgeFenster] = []
	var natuerlich: Array[int] = []
	for i: int in t_zs.size():
		var f: FolgeFenster = FolgeFenster.new()
		f.t_z = t_zs[i]
		fenster.append(f)
		var n: int = bahnen[i] if i < bahnen.size() else 0
		if schluss or zeiten == null or i >= 2 or n <= 0:
			continue
		animiert.append(f)
		natuerlich.append(int(werte.schliessen_bahn_ms + werte.kerbe_ms + float(n - 1) * werte.bahn_versatz_ms))
	if animiert.is_empty():
		return
	var summe: int = 0
	for d: int in natuerlich:
		summe += d
	var grenze: int = zeiten.max_ein_fenster_ms() if animiert.size() == 1 else zeiten.max_zwei_fenster_ms()
	var faktor: float = 1.0 if summe <= grenze or summe <= 0 else float(grenze) / float(summe)
	var t: int = zeiten.halten_ms()
	for i: int in animiert.size():
		animiert[i].start_ms = t
		animiert[i].dauer_ms = maxi(1, int(floorf(float(natuerlich[i]) * faktor)))
		t += animiert[i].dauer_ms
	_ende_ms = t


## Lässt [param ms] sichtbare Zeit vergehen (Einsetzen und Schließ-Folge).
func fortschreiten(ms: int) -> void:
	einsetzen.fortschreiten(ms)
	if phase == PHASE_NACHWEIS:
		_t_ms = mini(_ende_ms, _t_ms + maxi(0, ms))


## `true`, solange das Einsetzen gleitet oder die Schließ-Folge läuft.
func laeuft() -> bool:
	return einsetzen.laeuft() or (phase == PHASE_NACHWEIS and _t_ms < _ende_ms)


## Springt ans Schlussbild von Einsetzen und Schließ-Folge; die Phase bleibt, bis [Karte] weiterschaltet.
func ans_ende() -> void:
	einsetzen.ans_ende()
	_t_ms = _ende_ms


## Fortschritt des Fensters [param t_z] in der Folge: 0 im Halten, 1 im Schlussbild; −1, wenn das Fenster nicht in der
## letzten Folge war.
func fortschritt(t_z: int) -> float:
	for f: FolgeFenster in fenster:
		if f.t_z != t_z:
			continue
		if f.dauer_ms <= 0 or _t_ms >= f.start_ms + f.dauer_ms:
			return 1.0
		if _t_ms <= f.start_ms:
			return 0.0
		var a: float = float(_t_ms - f.start_ms) / float(f.dauer_ms)
		return 1.0 - pow(1.0 - a, 3.0)
	return -1.0


## Sichtbare Zeit seit Schritt 1 der laufenden Schließ-Folge in ms.
func zeit_ms() -> int:
	return _t_ms


## Ende der laufenden Schließ-Folge in ms ab Schritt 1 (0 ohne Animation).
func ende_ms() -> int:
	return _ende_ms


## Anteil der Marken und Frachtpunkte (Ebenen 10 und 12): 0 bis zum Einsetzen, dann gleitend, sonst 1.
func marken_anteil() -> float:
	match phase:
		PHASE_LAUF_ENDE:
			return 0.0
		PHASE_EINSETZEN:
			return einsetzen.jetzt()
	return 1.0
