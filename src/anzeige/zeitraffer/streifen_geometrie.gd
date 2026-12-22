## Geometrie des Logstreifens als reine Ganzzahl-Funktionen (GDD `zeitraffer-rueckkehr-logbuch.md`,
## Regel 6, Formulas F3 und F4, Edge Cases „mehr als zwei Ereignisse“ und „Stichtag auf Höhe einer
## Ankunft“, UI Requirements Wortlaute; Zeitraffer-Story 003, TR-zeitraffer-004).
##
## Rechnet Zeitstriche (F3), die Lage `y(t)`, das Verschmelzen naher Ankunftspunkte und die
## Stichtags-Marken (F4), die Spuren der Ereignis-Klammern und die Kurzform der Gesamtzeit. Gezeichnet
## wird in Story 011; dort werden auch die Strom-Einträge (nur Wert 3 = 1, ADR-0007 §3) in Zeiten
## übersetzt. Alles ganzzahlig über [method Festkomma.ab_div], kein Fließkomma. Die Bildhöhe geht in
## jeden Aufruf ein und wird nicht gemerkt, damit eine Drehung einfach neu rechnet.
class_name StreifenGeometrie
extends RefCounted

## Erste Zeile des Streifens unter der Gesamtzeit in dp (F3, `y_oben`, Konstante laut GDD).
const Y_OBEN: int = 70
## Abstand der letzten Zeile vom unteren Bildrand in dp (F3, `y_unten` = Bildhöhe − 44, Konstante laut GDD).
const Y_UNTEN_RAND: int = 44
## Höchstzahl der Ereignis-Spuren im Streifen (Regel 6, Edge Case „mehr als zwei Ereignisse“).
const SPUREN_MAX: int = 2
## Spur eines Ereignisses, das nur in der Liste steht (Rückgabe von [method klammer_spuren]).
const NUR_LISTE: int = -1

## Abwesenheit, unter der es keinen Strich gibt, in s (F3, feste Regel).
const STRICHE_AB_S: int = 3600
## Größte Abwesenheit mit Stundenstrichen in s (F3).
const STUNDEN_BIS_S: int = 86400
## Größte Abwesenheit mit 6-Stunden-Strichen in s (F3); zugleich Grenze der Stichtags-Marken (F4).
const SECHS_STUNDEN_BIS_S: int = 604800
## Teiler der Tagesstufe in s (F3, `ceil(abw_s / 2419200)` Tage je Strich).
const TAGE_TEILER_S: int = 2419200
## Sekunden je Minute.
const MINUTE_S: int = 60
## Sekunden je Stunde.
const STUNDE_S: int = 3600
## Sekunden je 6 Stunden.
const SECHS_STUNDEN_S: int = 21600
## Sekunden je Tag.
const TAG_S: int = 86400
## Grenze der Kurzform „h“ zur Kurzform „Tage“ in s (UI Requirements: „bis 48 h“).
const KURZ_STUNDEN_BIS_S: int = 172800

## Textschlüssel der Gesamtzeit im Streifen (UI Requirements, Sprachschlüssel `zr.*`, vorläufig):
## Minuten, Stunden, Tage und Tage kurz.
const SCHLUESSEL_MIN: StringName = &"zr.gesamt_kurz_min"
const SCHLUESSEL_H: StringName = &"zr.gesamt_kurz_h"
const SCHLUESSEL_TAGE: StringName = &"zr.gesamt_kurz_tage"
const SCHLUESSEL_T: StringName = &"zr.gesamt_kurz_t"


## Abstand der Zeitstriche in s nach F3: 3 600 bis 86 400 s, 21 600 bis 604 800 s,
## sonst `86400 · ceil(abw_s / 2419200)`.
static func schritt_s(abw_s: int, fehler: Fehlerzaehler) -> int:
	if abw_s <= STUNDEN_BIS_S:
		return STUNDE_S
	if abw_s <= SECHS_STUNDEN_BIS_S:
		return SECHS_STUNDEN_S
	# ceil(a / d) = −ab_div(−a, d) für d > 0.
	return TAG_S * -Festkomma.ab_div(-abw_s, TAGE_TEILER_S, fehler)


## Zahl der Zeitstriche nach F3 im halboffenen Intervall (`t0`, `t0 + abw_s`]:
## `ab_div(t0 + abw_s, schritt_s) − ab_div(t0, schritt_s)`; unter 3 600 s fest 0. Nicht gekappt,
## höchstens [constant ZeitrafferRegeln.STRICHE_MAX] folgt aus der Formel.
static func striche(t0: int, abw_s: int, fehler: Fehlerzaehler) -> int:
	if abw_s < STRICHE_AB_S:
		return 0
	var schritt: int = schritt_s(abw_s, fehler)
	return Festkomma.ab_div(t0 + abw_s, schritt, fehler) - Festkomma.ab_div(t0, schritt, fehler)


## Zeitstriche als Liste von Paaren [`t` in s Weltzeit, `lang`] in zeitlicher Folge (F3, Visual).
## `lang` ist wahr für den Strich um 00:00 Ortszeit, wenn `schritt_s` kleiner als ein Tag ist. Die Striche stehen auf
## vollen Vielfachen der Ortszeit; [param versatz_s] ist ihr Versatz gegen UTC ([member Ortszeit.versatz_s]).
static func strich_liste(t0: int, abw_s: int, fehler: Fehlerzaehler, versatz_s: int = 0) -> Array:
	var liste: Array = []
	var lokal_t0: int = t0 + versatz_s
	var anzahl: int = striche(lokal_t0, abw_s, fehler)
	if anzahl == 0:
		return liste
	var schritt: int = schritt_s(abw_s, fehler)
	var erstes_k: int = Festkomma.ab_div(lokal_t0, schritt, fehler) + 1
	for i: int in anzahl:
		var t: int = (erstes_k + i) * schritt
		var lang: bool = schritt < TAG_S and Festkomma.ab_div(t, TAG_S, fehler) * TAG_S == t
		liste.append([t - versatz_s, lang])
	return liste


## Unterste Zeile des Streifens in dp für [param bild_hoehe] dp (F3, `y_unten` = Bildhöhe − 44).
static func y_unten(bild_hoehe: int) -> int:
	return bild_hoehe - Y_UNTEN_RAND


## Lage `y(t)` in dp nach F3: `y_oben + ab_div((y_unten − y_oben) · (t − t0), abw_s)`.
## Nicht gekappt; Zeiten außerhalb (`t0`, `t0 + abw_s`] liegen außerhalb des Streifens.
## `abw_s` = 0 ergibt `y_oben` und erhöht [param fehler] (es gibt dann keinen Lauf).
static func y_von(t: int, t0: int, abw_s: int, bild_hoehe: int, fehler: Fehlerzaehler) -> int:
	return Y_OBEN + Festkomma.ab_div((y_unten(bild_hoehe) - Y_OBEN) * (t - t0), abw_s, fehler)


## F4: Ein Ankunftspunkt auf [param y] wird gezeichnet, wenn er mindestens [param punkt_abstand_dp]
## unter dem zuletzt gezeichneten Punkt [param y_letzter_punkt] liegt; sonst verschmilzt er mit ihm.
static func punkt_zeigen(y: int, y_letzter_punkt: int, punkt_abstand_dp: int) -> bool:
	return y - y_letzter_punkt >= punkt_abstand_dp


## Lagen der gezeichneten Ankunftspunkte in dp nach F4 für die zeitlich aufsteigenden
## [param ankuenfte] (s Weltzeit). Der erste Punkt wird immer gezeichnet; jeder weitere wird gegen
## den zuletzt gezeichneten geprüft, nicht gegen die letzte Ankunft.
static func punkt_lagen(ankuenfte: PackedInt64Array, t0: int, abw_s: int, bild_hoehe: int,
		punkt_abstand_dp: int, fehler: Fehlerzaehler) -> PackedInt64Array:
	var lagen: PackedInt64Array = PackedInt64Array()
	for t: int in ankuenfte:
		var y: int = y_von(t, t0, abw_s, bild_hoehe, fehler)
		if lagen.is_empty() or punkt_zeigen(y, lagen[lagen.size() - 1], punkt_abstand_dp):
			lagen.append(y)
	return lagen


## F4: Stichtags-Marken erscheinen nur bis 7 Tage Abwesenheit (`abw_s` ≤ 604 800).
static func marke_zeigen(abw_s: int) -> bool:
	return abw_s <= SECHS_STUNDEN_BIS_S


## Lagen der Stichtags-Marken in dp für [param stichtage] (s Weltzeit); leer, wenn
## [method marke_zeigen] falsch ist. Marken verschmelzen nie mit Ankunftspunkten: Liegen beide auf
## derselben Höhe, werden beide gezeichnet (Marke links, Punkt Mitte; Edge Case).
static func marken_lagen(stichtage: PackedInt64Array, t0: int, abw_s: int, bild_hoehe: int,
		fehler: Fehlerzaehler) -> PackedInt64Array:
	var lagen: PackedInt64Array = PackedInt64Array()
	if not marke_zeigen(abw_s):
		return lagen
	for t: int in stichtage:
		lagen.append(y_von(t, t0, abw_s, bild_hoehe, fehler))
	return lagen


## Spur je Ereignis-Klammer (Regel 6, Edge Case „mehr als zwei Ereignisse“): 0 oder 1, oder
## [constant NUR_LISTE], wenn das Ereignis nur in der Liste steht. [param beginne] und [param enden]
## sind gleich lang (s Weltzeit); ein noch offenes Ereignis übergibt `t0 + abw_s` als Ende.
## Vergabe nach frühestem Beginn, bei gleichem Beginn nach Eingabefolge; eine Spur ist frei, wenn das
## Ende ihres letzten Ereignisses nicht nach dem neuen Beginn liegt. Bei drei gleichzeitig aktiven
## Ereignissen erhalten so die zwei frühesten Beginne die Spuren.
static func klammer_spuren(beginne: PackedInt64Array, enden: PackedInt64Array) -> PackedInt32Array:
	var spuren: PackedInt32Array = PackedInt32Array()
	spuren.resize(beginne.size())
	spuren.fill(NUR_LISTE)
	var folge: Array[int] = []
	for i: int in beginne.size():
		folge.append(i)
	folge.sort_custom(func(a: int, b: int) -> bool:
		return beginne[a] < beginne[b] or (beginne[a] == beginne[b] and a < b))
	var spur_frei_ab: Array[int] = []
	var spur_belegt: Array[bool] = []
	for s: int in SPUREN_MAX:
		spur_frei_ab.append(0)
		spur_belegt.append(false)
	for i: int in folge:
		for s: int in SPUREN_MAX:
			if not spur_belegt[s] or spur_frei_ab[s] <= beginne[i]:
				spuren[i] = s
				spur_belegt[s] = true
				spur_frei_ab[s] = enden[i]
				break
	return spuren


## Gesamtzeit im Streifen in Kurzform (F4 Output Range, UI Requirements): [Textschlüssel, Zahl].
## Unter 1 h Minuten („42 min“), bis 48 h Stunden („14 h“), unter 7 Tagen Tage („3 Tage“), ab 7 Tagen
## Tage kurz („40 T“). Die Zahl ist abgerundet. Den Text setzt der Aufrufer über den Schlüssel.
static func gesamtzeit_kurz(abw_s: int, fehler: Fehlerzaehler) -> Array:
	if abw_s < STUNDE_S:
		return [SCHLUESSEL_MIN, Festkomma.ab_div(abw_s, MINUTE_S, fehler)]
	if abw_s <= KURZ_STUNDEN_BIS_S:
		return [SCHLUESSEL_H, Festkomma.ab_div(abw_s, STUNDE_S, fehler)]
	if abw_s < SECHS_STUNDEN_BIS_S:
		return [SCHLUESSEL_TAGE, Festkomma.ab_div(abw_s, TAG_S, fehler)]
	return [SCHLUESSEL_T, Festkomma.ab_div(abw_s, TAG_S, fehler)]
