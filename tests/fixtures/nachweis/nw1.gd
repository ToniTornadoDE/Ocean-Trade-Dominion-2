## Fixture des Nachweises: Netz NW-1 und die benannten Testwerte (GDD nachweis.md, Testvoraussetzungen;
## Story nachweis/002, TR-nachweis-011). Nur Ganzzahlen, kein Zufall, keine Uhr, keine Datei. Tests lesen jeden
## benannten Wert hier und nie als Literal. Ausnahme sind Grenzwerttests, bei denen die Zahl der Prüfpunkt ist.
## Wird per `preload` geladen; die Datei hat bewusst keinen `class_name`.
extends RefCounted

## Besitzer 1 ist der Spieler.
const BESITZER_SPIELER: int = 1
## Besitzer 2 ist die KI-Reederei.
const BESITZER_KI: int = 2

## Verlaufsschlüssel: Hauptverlauf.
const VERLAUF_HAUPT: int = -1
## Verlaufsschlüssel: Verlauf ohne alle Eingriffe (gleich `ohne_eingriff` 0 des Kerns).
const VERLAUF_OHNE_ALLE: int = 0
## Ab 1 steht der Verlaufsschlüssel für `Kontrolle_i` und ist die Eingriffs-ID des weggelassenen Eingriffs.

## Linie A des Spielers.
const LINIE_A: int = 1
## Linie B des Spielers.
const LINIE_B: int = 2
## Umlauf der Linie A in Sekunden (12 h).
const UMLAUF_A_S: int = 43_200
## Das GDD nennt keinen Umlauf für Linie B; 0 heißt „nicht festgelegt“.
const UMLAUF_B_S: int = 0

## Schiffsklasse K (Küstenfrachter).
const KLASSE_K: StringName = &"K"
## Schiffsklasse H; das GDD verlangt nur einen höheren Wert als K, die Zahl ist hier festgelegt.
const KLASSE_H: StringName = &"H"
## `betriebskosten_tag` der Klasse K.
const BETRIEBSKOSTEN_TAG_K: int = 800_000
## `betriebskosten_tag` der Klasse H (höher als K).
const BETRIEBSKOSTEN_TAG_H: int = 1_600_000

## Region R: für Besitzer 1 nicht erschlossen.
const REGION_R: int = 1
## Häfen der Region R (das GDD nennt keine; ein Hafen jenseits von Linie A und B).
const HAFEN_REGION_R: int = 4

## Größter Wert eines Summanden (2^63 − 1).
const INT_MAX: int = 9_223_372_036_854_775_807

## Prognose-Messpunkte in Sekunden (Prognose Regel 6).
const MESSPUNKTE_S: Array[int] = [3_600, 14_400, 43_200, 86_400, 172_800]

## Regeldaten laut GDD (design/gdd/nachweis.md, Abschnitt „Testvoraussetzungen“, Zeile „Regeldaten“, ca. Z. 569).
## Unabhängige Sollwerte: [method regeldaten] wird in der Fixture-Prüfung gegen diese Tabelle verglichen.
const REGELDATEN_GDD: Dictionary[StringName, int] = {
	&"skala_geld": 100, &"stufe_klein_pm": 20, &"stufe_mittel_pm": 80, &"stufe_gross_pm": 200,
	&"fenster_min_s": 21_600, &"fenster_max_s": 172_800, &"nachweis_fenster_max": 21,
	&"ursache_min_pm": 200, &"gew_wz_pm": 1000, &"gew_wt_pm": 500, &"eingriffe_nachweis_max": 3,
	&"investitionen_nachweis_max": 2, &"kontroll_versuche_max": 3, &"perioden_max": 14,
	&"erloes_grund": 2_000, &"deckel": 9_000_000_000_000_000,
}

## Rechenbeispiele des GDD (nachweis.md, AC-1 und AC-2 der Logik-Tests), von den Tests wiederverwendet.
## Fensterlänge des Beispiels in Sekunden (8 h).
const BEISPIEL_FENSTER_S: int = 28_800
## Laufende Erlöse im Beispiel.
const BEISPIEL_ERLOES_LAUFEND: int = 1_575_000
## `S` der Erlöse in AC-2.
const BEISPIEL_S_ERLOES: int = 500_000
## Gehaltene Zeilen der Erlöse in AC-2.
const BEISPIEL_Z_ERLOES: Array[int] = [300_000, 200_000]
## Erwarteter kumulierter Erlös in AC-2.
const BEISPIEL_ERLOES_KUMULIERT: int = 2_575_000
## Betrieb nach AC-1 bei 28 800 s.
const BEISPIEL_BETRIEB: int = 266_667
## Wartende TEU Haupt und Kontrolle am Fensterende (AC-8).
const BEISPIEL_WARTEND_HAUPT: int = 10
const BEISPIEL_WARTEND_KONTROLLE: int = 6
## Wartezeit Haupt im Beispiel (AC-7).
const BEISPIEL_WARTEZEIT_S: int = 14_400
## TEU Haupt und Kontrolle_1 (AC-9).
const BEISPIEL_TEU_HAUPT: int = 420
const BEISPIEL_TEU_KONTROLLE: int = 300


## Benannte Regeldaten (GDD nachweis.md, Testvoraussetzungen).
const SKALA_GELD: int = 100
const STUFE_KLEIN_PM: int = 20
const STUFE_MITTEL_PM: int = 80
const STUFE_GROSS_PM: int = 200
const FENSTER_MIN_S: int = 21_600
const FENSTER_MAX_S: int = 172_800
const NACHWEIS_FENSTER_MAX: int = 21
const URSACHE_MIN_PM: int = 200
const GEW_WZ_PM: int = 1000
const GEW_WT_PM: int = 500
const EINGRIFFE_NACHWEIS_MAX: int = 3
const INVESTITIONEN_NACHWEIS_MAX: int = 2
const KONTROLL_VERSUCHE_MAX: int = 3
const PERIODEN_MAX: int = 14
const ERLOES_GRUND: int = 2_000
const DECKEL: int = 9_000_000_000_000_000


## Regeldaten der Tests als Name auf Ganzzahl (neue Kopie).
static func regeldaten() -> Dictionary[StringName, int]:
	return {
		&"skala_geld": SKALA_GELD,
		&"stufe_klein_pm": STUFE_KLEIN_PM,
		&"stufe_mittel_pm": STUFE_MITTEL_PM,
		&"stufe_gross_pm": STUFE_GROSS_PM,
		&"fenster_min_s": FENSTER_MIN_S,
		&"fenster_max_s": FENSTER_MAX_S,
		&"nachweis_fenster_max": NACHWEIS_FENSTER_MAX,
		&"ursache_min_pm": URSACHE_MIN_PM,
		&"gew_wz_pm": GEW_WZ_PM,
		&"gew_wt_pm": GEW_WT_PM,
		&"eingriffe_nachweis_max": EINGRIFFE_NACHWEIS_MAX,
		&"investitionen_nachweis_max": INVESTITIONEN_NACHWEIS_MAX,
		&"kontroll_versuche_max": KONTROLL_VERSUCHE_MAX,
		&"perioden_max": PERIODEN_MAX,
		&"erloes_grund": ERLOES_GRUND,
		&"deckel": DECKEL,
	}


## Ein benannter Regeldatenwert; schlägt der Name fehl, ist es ein Fehler im Test (Rückgabe −1).
static func regel(name: StringName) -> int:
	return regeldaten().get(name, -1)


## Betriebskosten je Tag und Klasse (neue Kopie).
static func betriebskosten_tag() -> Dictionary[StringName, int]:
	return {KLASSE_K: BETRIEBSKOSTEN_TAG_K, KLASSE_H: BETRIEBSKOSTEN_TAG_H}


## Kleinste `betriebskosten_tag` aller Klassen (`bk_min`).
static func bk_min() -> int:
	var kleinster: int = INT_MAX
	for wert: int in betriebskosten_tag().values():
		kleinster = mini(kleinster, wert)
	return kleinster


## Häfen (Bahn) der Linie; leer für eine unbekannte Linie.
static func bahn(linie: int) -> Array[int]:
	match linie:
		LINIE_A:
			return [1, 2]
		LINIE_B:
			return [2, 3]
	return []


## Umlauf der Linie in Sekunden; 0 für Linie B und unbekannte Linien.
static func umlauf_s(linie: int) -> int:
	return UMLAUF_A_S if linie == LINIE_A else UMLAUF_B_S


## Linien des Besitzers; nur der Spieler hat welche.
static func linien_von(besitzer: int) -> Array[int]:
	return [LINIE_A, LINIE_B] if besitzer == BESITZER_SPIELER else []


## Ob die Region für den Besitzer erschlossen ist; Region R für Besitzer 1 nicht.
static func erschlossen(besitzer: int, region: int) -> bool:
	return not (besitzer == BESITZER_SPIELER and region == REGION_R)


## Ergänzung für nachweis/005 (Messwerte lesen), nur Testwerte ohne GDD-Bezug außer AC-4 (Besitzer 2).
## Erlöse von Besitzer 2 im selben Verlauf (GDD AC-4).
const BEISPIEL_ERLOES_KI: int = 900_000
## Wartezeit von Besitzer 2 in Schiffssekunden.
const BEISPIEL_WARTEZEIT_KI_S: int = 99_999
## Wartende TEU von Besitzer 2 beziehungsweise Welt-Ladung auf einer fremden Linie.
const BEISPIEL_WARTEND_KI: int = 55
## Linie von Besitzer 2 (keine Linie des Spielers).
const LINIE_KI: int = 3
## Hafen ohne Linie des Spielers.
const HAFEN_OHNE_LINIE: int = 9
## Eine Sekunde mitten in einer Periode (4 h).
const SEKUNDE_MITTE_PERIODE_S: int = 14_400
## Runde Testwerte für Summanden.
const TESTWERT_KLEIN: int = 5
const TESTWERT_GROSS: int = 1_000
## Betriebskosten je Tag und Sekunden je Tag für die Betriebsformel (800 000 · 28 800 / 86 400).
const SEKUNDEN_JE_TAG: int = 86_400

