## Auswertung der Leistungsmessungen der Karte (Story karte/023): KN AC-33 (Bildrate im Leerlauf und beim Ziehen), Schiffe
## AC-62 (150 eigene fahrende Rümpfe mit und ohne Heckwelle) und KN OQ-1 (Dauer eines Platzwahl-Laufs). Reine Logik ohne
## Engine-Zugriff, nach dem Muster von [GeraetebudgetMessung]. Die Schwellen von AC-62 sind ein Vorschlag des GDD.
## Ein Urteil gilt nur für den Lauf am Referenzgerät (iPhone 18 Pro, Safari); Werte aus Chromium sind ein Vorwert.
class_name KarteLeistungMessung
extends RefCounted

## AC-62: mindestens so viele Bilder in [constant AC62_DAUER_S] s mit Heckwelle (99 % von 60 × 60).
const AC62_BILDER_MIN: int = 3564
## AC-62: höchstens so viele Intervalle von [constant LANGSAM_MS] ms oder mehr.
const AC62_LANGSAM_MAX: int = 36
## AC-62: höchstens so viele Bilder weniger als ohne Heckwelle.
const AC62_VERLUST_MAX: int = 36
## AC-62: Draw-Calls je Bild steigen mit Heckwelle um höchstens so viel.
const AC62_DRAW_CALLS_PLUS_MAX: int = 1
## AC-62: Messdauer je Lauf in s und Zahl der Läufe je Bedingung nach einem Warmlauf.
const AC62_DAUER_S: int = 60
const AC62_LAEUFE: int = 5
## Grenze eines langsamen Bildintervalls in ms.
const LANGSAM_MS: float = 33.0
## AC-33: Ruhe-Bildrate mit fahrenden eigenen Rümpfen (10 ± 1), ohne (höchstens 1), beim Ziehen (mindestens 55).
const AC33_RUHE_SOLL: float = 10.0
const AC33_RUHE_TOL: float = 1.0
const AC33_OHNE_MAX: float = 1.0
const AC33_ZIEHEN_MIN: float = 55.0
## OQ-1: vorläufige Grenze eines Platzwahl-Laufs am Referenzgerät in µs (16 ms) und Darstellungsverzug, über dem der Nutzer
## über eine einfachere Platzwahl entscheidet (150 ms).
const OQ1_LAUF_MAX_US: int = 16000
const OQ1_VERZUG_MAX_MS: int = 150


## Zahl der Intervalle (ms) mit mindestens [constant LANGSAM_MS].
static func langsame(intervalle_ms: Array[float]) -> int:
	var n: int = 0
	for ms: float in intervalle_ms:
		if ms >= LANGSAM_MS:
			n += 1
	return n


## Bilder je Sekunde aus [param bilder] in [param dauer_ms]; 0 bei Dauer 0.
static func fps(bilder: int, dauer_ms: float) -> float:
	return 0.0 if dauer_ms <= 0.0 else float(bilder) * 1000.0 / dauer_ms


## Ein Lauf von AC-62 als Dictionary: Bilder, langsame Intervalle, Draw-Calls (Median je Bild).
static func ac62_lauf(nummer: int, welle: bool, prognose: bool, intervalle_ms: Array[float], draw_calls: Array[int]) -> Dictionary:
	var calls: Array[float] = []
	for c: int in draw_calls:
		calls.append(float(c))
	return {"lauf": nummer, "welle": welle, "prognose": prognose, "bilder": intervalle_ms.size(),
			"langsam": langsame(intervalle_ms), "draw_calls_median": median(calls)}


## Urteil von AC-62 für eine Bedingung (Ruhe oder Prognose): je Lauf mit Heckwelle mindestens
## [constant AC62_BILDER_MIN] Bilder und höchstens [constant AC62_LANGSAM_MAX] langsame; der Median mit Welle höchstens
## [constant AC62_VERLUST_MAX] Bilder unter dem ohne; Draw-Calls höchstens [constant AC62_DRAW_CALLS_PLUS_MAX] mehr.
## [param dauer_s] skaliert die Bild-Schwellen für kürzere Vorläufe (Chromium); 60 s ist der Wert des GDD.
static func ac62_urteil(mit: Array[Dictionary], ohne: Array[Dictionary], dauer_s: int = AC62_DAUER_S) -> Dictionary:
	var faktor: float = float(dauer_s) / float(AC62_DAUER_S)
	var bilder_min: int = int(ceil(AC62_BILDER_MIN * faktor))
	var langsam_max: int = int(floor(AC62_LANGSAM_MAX * faktor))
	var verlust_max: int = int(floor(AC62_VERLUST_MAX * faktor))
	if mit.is_empty() or ohne.is_empty():
		return {"urteil": "KEINE WERTE"}
	var bilder_ok: bool = true
	var langsam_ok: bool = true
	var b_mit: Array[float] = []
	var b_ohne: Array[float] = []
	var c_mit: Array[float] = []
	var c_ohne: Array[float] = []
	for l: Dictionary in mit:
		bilder_ok = bilder_ok and int(l["bilder"]) >= bilder_min
		langsam_ok = langsam_ok and int(l["langsam"]) <= langsam_max
		b_mit.append(float(l["bilder"]))
		c_mit.append(float(l["draw_calls_median"]))
	for l: Dictionary in ohne:
		b_ohne.append(float(l["bilder"]))
		c_ohne.append(float(l["draw_calls_median"]))
	var verlust: float = median(b_ohne) - median(b_mit)
	var plus: float = median(c_mit) - median(c_ohne)
	var verlust_ok: bool = verlust <= float(verlust_max)
	var calls_ok: bool = plus <= float(AC62_DRAW_CALLS_PLUS_MAX)
	return {"urteil": "BESTANDEN" if bilder_ok and langsam_ok and verlust_ok and calls_ok else "NICHT BESTANDEN",
			"bilder_min": bilder_min, "langsam_max": langsam_max, "verlust_max": verlust_max,
			"bilder_median_mit": median(b_mit), "bilder_median_ohne": median(b_ohne), "verlust": verlust,
			"draw_calls_plus": plus, "bilder_ok": bilder_ok, "langsam_ok": langsam_ok, "verlust_ok": verlust_ok,
			"draw_calls_ok": calls_ok}


## Urteil von AC-33 aus drei gemessenen Bildraten (Bilder je Sekunde der Karte).
static func ac33_urteil(ruhe_mit: float, ruhe_ohne: float, ziehen: float) -> Dictionary:
	var a: bool = absf(ruhe_mit - AC33_RUHE_SOLL) <= AC33_RUHE_TOL
	var b: bool = ruhe_ohne <= AC33_OHNE_MAX
	var c: bool = ziehen >= AC33_ZIEHEN_MIN
	return {"urteil": "BESTANDEN" if a and b and c else "NICHT BESTANDEN", "ruhe_mit": snappedf(ruhe_mit, 0.01),
			"ruhe_ohne": snappedf(ruhe_ohne, 0.01), "ziehen": snappedf(ziehen, 0.1), "ruhe_mit_ok": a,
			"ruhe_ohne_ok": b, "ziehen_ok": c}


## OQ-1: Median und Maximum der Laufdauer (µs) und Hinweis gegen die vorläufige Grenze; kein Bestehen oder Scheitern,
## weil die Grenze offen ist (KN Open Questions).
static func oq1(lauf_us: Array[float]) -> Dictionary:
	var groesster: float = 0.0
	for v: float in lauf_us:
		groesster = maxf(groesster, v)
	return {"median_us": median(lauf_us), "max_us": groesster, "laeufe": lauf_us.size(),
			"unter_16_ms": groesster <= float(OQ1_LAUF_MAX_US)}


## Median einer Zahlenfolge; 0.0 bei leerer Folge.
static func median(werte: Array[float]) -> float:
	if werte.is_empty():
		return 0.0
	var s: Array[float] = werte.duplicate()
	s.sort()
	var m: int = s.size() / 2
	return s[m] if s.size() % 2 == 1 else (s[m - 1] + s[m]) * 0.5
