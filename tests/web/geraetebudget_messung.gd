## Auswertung des Geraetebudgets fuer 7000 Ereignisse (Schiffe-Story 033, GDD AC-61, ADR-0008 §7/§8). Reine Logik
## ohne Engine-Zugriff: Urteil je Lauf, Median und Maximum ueber die Laeufe, Zaehlung des Szenarios `SR`.
## Alle Schwellen sind ein Vorschlag, nicht entschieden (GDD Open Questions).
class_name GeraetebudgetMessung
extends RefCounted

## Vorschlag: alle Ereignisse nach hoechstens 1000 ms Wanduhr abgearbeitet.
const WAND_MAX_MS: int = 1000
## Vorschlag: im Messfenster hoechstens 3 Bildintervalle von 33 ms oder mehr.
const LANGSAM_MS: int = 33
const LANGSAM_MAX: int = 3
## Vorschlag: Rueckstand unter `live_rueckstand_max_s` 5.
const RUECKSTAND_MAX_S: int = 5
## Anzahl der Messlaeufe nach dem Warmlauf.
const LAEUFE: int = 5
## Zeitscheibe je Bild in Mikrosekunden (Wert der Nachhol-Scheibe aus `planung_eingaben.json`).
const SCHEIBE_US: int = 8667
## Ereignisarten, die zu `anteil_schiffe_pm` zaehlen.
const ARTEN_PM: Array[String] = ["liegezeit_ende", "abfahrt", "ankunft"]
## Urteil, wenn ein Lauf keine Ereignisse oder keine Bilder gemessen hat (leeres Ergebnis ist kein Bestehen).
const URTEIL_KEINE_WERTE: String = "KEINE WERTE"
## Rechnung des GDD (Platzhalter), neben den Messwert zu stellen.
const GDD_RECHNUNG: Dictionary = {"kosten_us": 266000, "scheiben": 31, "dauer_us": 516677}
## Platzhalter des GDD fuer die offenen Werte.
const PLATZHALTER_EREIGNISSE_PRO_TAG: int = 26000
const PLATZHALTER_ANTEIL_PM: int = 700


## Zaehlt die Bildintervalle (ms) mit mindestens [constant LANGSAM_MS].
static func langsame_intervalle(intervalle_ms: Array[float]) -> int:
	var n: int = 0
	for ms: float in intervalle_ms:
		if ms >= float(LANGSAM_MS):
			n += 1
	return n


## Ein Lauf als Dictionary mit Urteil. `rueckstand_s` ist -1, wenn der Aufbau keinen Kern hat (nicht gemessen).
static func lauf_ergebnis(nummer: int, ereignisse: int, wand_ms: float, intervalle_ms: Array[float], rueckstand_s: int) -> Dictionary:
	var langsam: int = langsame_intervalle(intervalle_ms)
	var groesstes: float = 0.0
	for ms: float in intervalle_ms:
		groesstes = maxf(groesstes, ms)
	return {
		"lauf": nummer,
		"ereignisse": ereignisse,
		"wand_ms": snappedf(wand_ms, 0.1),
		"bilder": intervalle_ms.size(),
		"langsame_bilder": langsam,
		"groesstes_bild_ms": snappedf(groesstes, 0.1),
		"rueckstand_s": rueckstand_s,
		"keine_werte": ereignisse <= 0 or intervalle_ms.is_empty(),
		"wand_ok": wand_ms <= float(WAND_MAX_MS),
		"bilder_ok": langsam <= LANGSAM_MAX,
		"rueckstand_ok": rueckstand_s < RUECKSTAND_MAX_S,
	}


## Median einer Zahlenfolge; 0.0 bei leerer Folge.
static func median(werte: Array[float]) -> float:
	if werte.is_empty():
		return 0.0
	var sortiert: Array[float] = werte.duplicate()
	sortiert.sort()
	var n: int = sortiert.size()
	if n % 2 == 1:
		return sortiert[n / 2]
	return (sortiert[n / 2 - 1] + sortiert[n / 2]) / 2.0


## Groesster Wert; 0.0 bei leerer Folge.
static func maximum(werte: Array[float]) -> float:
	var m: float = 0.0
	for w: float in werte:
		m = maxf(m, w)
	return m


## Fasst die Laeufe (Ergebnisse aus [method lauf_ergebnis]) zusammen: Median und Maximum der Wanduhr,
## Summe der langsamen Bilder, Urteil. Ein Lauf ohne Ereignisse oder ohne Bilder (oder gar kein Lauf) ergibt [constant URTEIL_KEINE_WERTE]. Der Rueckstand zaehlt als erfuellt, solange kein Lauf einen gemessenen
## Wert ueber der Grenze hat; "nicht gemessen" steht in `rueckstand_gemessen`.
static func zusammenfassen(laeufe: Array[Dictionary], erwartet: int) -> Dictionary:
	var wand: Array[float] = []
	var langsam: Array[float] = []
	var alle_ok: bool = true
	var alle_ereignisse: bool = true
	var rueckstand_gemessen: bool = true
	var keine_werte: bool = laeufe.is_empty()
	for l: Dictionary in laeufe:
		keine_werte = keine_werte or (l["keine_werte"] as bool)
		wand.append(l["wand_ms"] as float)
		langsam.append(float(l["langsame_bilder"] as int))
		alle_ok = alle_ok and (l["wand_ok"] as bool) and (l["bilder_ok"] as bool) and (l["rueckstand_ok"] as bool)
		alle_ereignisse = alle_ereignisse and (l["ereignisse"] as int) == erwartet
		if (l["rueckstand_s"] as int) < 0:
			rueckstand_gemessen = false
	return {
		"laeufe": laeufe.size(),
		"wand_median_ms": snappedf(median(wand), 0.1),
		"wand_max_ms": snappedf(maximum(wand), 0.1),
		"langsame_bilder_max": int(maximum(langsam)),
		"alle_ereignisse_gelaufen": alle_ereignisse,
		"rueckstand_gemessen": rueckstand_gemessen,
		"keine_werte": keine_werte,
		"urteil": URTEIL_KEINE_WERTE if keine_werte else "innerhalb der Vorschlagsschwellen" if (alle_ok and alle_ereignisse and laeufe.size() == LAEUFE) else "ausserhalb der Vorschlagsschwellen oder unvollstaendig",
		"schwellen_status": "Vorschlag, nicht entschieden",
	}


## Zaehlt die Ereignisse eines `SR`-Protokolls (Zeilen `zeit|art|quelle|nummer`, Kommandos tragen `kommando` als Art)
## je Spieltag und Art. [param start_s] ist die Sekunde von Tag 0, [param tage] die Zahl der Tage.
static func sr_zaehlung(protokoll: Array[String], start_s: int, tage: int) -> Dictionary:
	var je_tag: Array[int] = []
	je_tag.resize(tage)
	je_tag.fill(0)
	var je_art: Dictionary = {}
	var gesamt: int = 0
	var pm: int = 0
	for zeile: String in protokoll:
		var teile: PackedStringArray = zeile.split("|")
		if teile.size() < 3 or teile[1] == "kommando":
			continue
		var tag: int = (int(teile[0]) - start_s) / 86400
		if tag < 0 or tag >= tage:
			continue
		je_tag[tag] += 1
		je_art[teile[1]] = (je_art.get(teile[1], 0) as int) + 1
		gesamt += 1
		if ARTEN_PM.has(teile[1]):
			pm += 1
	return {
		"tage": tage,
		"ereignisse_gesamt": gesamt,
		"ereignisse_pro_tag": je_tag,
		"ereignisse_pro_tag_mittel": snappedf(float(gesamt) / float(maxi(tage, 1)), 0.1),
		"je_art": je_art,
		"anteil_schiffe_pm": (pm * 1000) / maxi(gesamt, 1),
		"platzhalter": {"ereignisse_pro_tag": PLATZHALTER_EREIGNISSE_PRO_TAG, "anteil_schiffe_pm": PLATZHALTER_ANTEIL_PM},
		"gdd_rechnung": GDD_RECHNUNG,
		"schwellen_status": "Vorschlag, nicht entschieden",
	}
