## Maße der Entscheidungs-Oberfläche (Stories entscheidung/002 und entscheidung/003; GDD `entscheidungs-oberflaeche.md`,
## Formulas `leiste_gesamt`, `pille_b`, `daumen_oben`, `bedien_h`, `sheet_oben`, `bogen_oben`, `zieh_zu`; Regeln 1, 2, 4,
## 6, 7, 10; Edge Cases „N Brennpunkte passt nicht in `pille_b`“ und „Kopf höher als der Platz“). Reine Rechnungen ohne
## Godot-Knoten, alle Längen als `float` in dp.
##
## Der Host liest `assets/data/darstellung/oberflaeche.json` und reicht den Text an [method aus_text]; diese Klasse prüft
## ihn. Fehlt ein Feld oder ist es ungültig, bleibt [method aus_text] bei `null`; es gibt keinen stillen Ersatzwert.
## Bildmaß und Safe Area (`safe_o`, `safe_u` aus der `PlattformLage`, ADR-0009 §4) sowie `kf_oben` (Karte: `safe_o` plus
## `rand_oben` beziehungsweise `rand_oben_band`) sind Eingaben der Funktionen; die Darstellung ruft die Browser-Brücke
## nie selbst.
##
## Schema (alle Werte Zahlen in dp, sofern nicht anders genannt, jeder größer 0):
## `leiste_h` (Leiste ohne Safe Area), `pille_h` (Höhe einer Pille), `pille_innenrand` (Innenrand links und rechts der
## Pille, UX `hauptbildschirm.md`), `bedien_min` (Mindestmaß eines Bedienelements, Regel 1), `rand_ui`, `luecke`,
## `daumen_anteil` (Anteil, kleiner 1), `knopf_h`, `rand_unten`, `griff_h`, `titel_h` (Titelzeile des Kopfs),
## `kopf_min`, `karte_rest`, `sheet_min`, `einsatz_h`, `zieh_zu_max`, `zieh_zu_anteil` (Anteil, kleiner 1),
## `zug_ab` (Weg, ab dem ein Zug auf einem Knopf kein Tipp mehr ist),
## `eintrag_h` (Höhe eines Listeneintrags, UX `investieren.md`: 48),
## `griff_b`, `griff_dicke`, `sheet_radius` (Griff und Ecken des Sheets), `pille_radius`, `pille_kante`, `pille_schrift`,
## `leiste_kante` (Aussehen der Leiste), `farben` (HTML-Hex, deckend; Schlüssel siehe [constant _FARBEN]),
## `rueckfahrt_ms` (ganze Millisekunden der Rückfahrt unter der Schwelle `zieh_zu`, mindestens 0).
class_name OberflaecheMasse
extends RefCounted

## Felder, die größer 0 sein müssen; die Anteile prüft [method aus_text] zusätzlich auf kleiner 1.
const _POSITIVE_FELDER: Array[String] = [
	"leiste_h", "pille_h", "pille_innenrand", "bedien_min", "rand_ui", "luecke", "daumen_anteil", "knopf_h",
	"rand_unten", "griff_h", "titel_h", "kopf_min", "karte_rest", "sheet_min", "einsatz_h", "zieh_zu_max",
	"zieh_zu_anteil", "zug_ab", "eintrag_h", "griff_b", "griff_dicke", "sheet_radius",
	"pille_radius", "pille_kante", "pille_schrift", "leiste_kante",
]
## Pflichtfarben unter `farben` (HTML-Hex), Feldname der Klasse je Schlüssel.
const _FARBEN: Dictionary = {
	"sheet_grund": "sheet_grund", "griff": "griff_farbe", "leiste_grund": "leiste_grund",
	"leiste_kante": "leiste_kante_farbe", "pille_voll": "pille_voll", "pille_voll_schrift": "pille_voll_schrift",
	"pille_umriss": "pille_umriss", "pille_umriss_schrift": "pille_umriss_schrift", "pille_druck": "pille_druck",
}

## Höhe der Leiste ohne Safe Area (GDD `leiste_gesamt`, Startwert 72).
var leiste_h: float = 0.0
## Höhe einer Pille der Leiste (GDD `leiste_h`: 44 dp Pille).
var pille_h: float = 0.0
## Innenrand links und rechts in einer Pille (UX `hauptbildschirm.md`: 2 · 12 dp).
var pille_innenrand: float = 0.0
## Mindestbreite und -höhe eines Bedienelements (GDD Regel 1: 44 × 44 dp).
var bedien_min: float = 0.0
## Seitenrand der Oberfläche (GDD `pille_b`, Startwert 16).
var rand_ui: float = 0.0
## Abstand zwischen Pillen und Zeilen (GDD `pille_b`, Startwert 8).
var luecke: float = 0.0
## Anteil der nutzbaren Höhe für den Daumenbereich (GDD `daumen_oben`, Startwert 1/3).
var daumen_anteil: float = 0.0
## Höhe der Knopfzeile (GDD `bedien_h`, Startwert 48).
var knopf_h: float = 0.0
## Luft unter der Knopfzeile über der Safe Area (GDD `bedien_h`, Startwert 16).
var rand_unten: float = 0.0
## Höhe der Griffzone oben im Sheet (GDD `sheet_oben`, 12).
var griff_h: float = 0.0
## Höhe der festen Titelzeile des Kopfs (GDD `sheet_oben`, `kopf_h`: 44).
var titel_h: float = 0.0
## Mindesthöhe des Kopfs (GDD `sheet_oben`, Startwert 68).
var kopf_min: float = 0.0
## Mindesthöhe der Karte über dem Sheet (GDD `sheet_oben`, Startwert 200).
var karte_rest: float = 0.0
## Mindesthöhe eines Sheets, Höhe in der Hafenwahl (GDD `sheet_oben`, Startwert 240).
var sheet_min: float = 0.0
## Höhe des sichtbaren Karten-Einsatzes über dem Abrechnungsbogen (GDD `bogen_oben`, Startwert 160).
var einsatz_h: float = 0.0
## Größter nötiger Zugweg zum Schließen (GDD `zieh_zu`, Startwert 96).
var zieh_zu_max: float = 0.0
## Anteil der Sheet-Höhe als Zugweg zum Schließen (GDD `zieh_zu`, Startwert 0,3).
var zieh_zu_anteil: float = 0.0
## Weg in dp, ab dem ein auf einem Knopf begonnener Zug am Sheet-Kopf kein Tipp mehr ist (Startwert 8).
var zug_ab: float = 0.0
## Höhe eines Listeneintrags im Sheet, etwa „Neue Linie“ im Investieren-Blatt (UX `investieren.md`: Einträge 48 dp).
var eintrag_h: float = 0.0
## Breite des Griffs in der Griffzone (UX `brennpunkt.md` Sheet: Griff 36 × 5 dp).
var griff_b: float = 0.0
## Dicke des Griffs (UX `brennpunkt.md` Sheet: Griff 36 × 5 dp).
var griff_dicke: float = 0.0
## Eckradius des Sheets oben (UX `brennpunkt.md` Sheet: Radius 12 oben).
var sheet_radius: float = 0.0
## Deckende Fläche des Sheets (UX `brennpunkt.md` Sheet: Petrol-Hoch `#184C58`; `farben.sheet_grund`).
var sheet_grund: Color = Color.BLACK
## Farbe des Griffs (UX `brennpunkt.md` Sheet: Knochen-Zwei `#C8C0B0`; `farben.griff`).
var griff_farbe: Color = Color.BLACK
## Eckradius einer Pille der Leiste (UX `hauptbildschirm.md`: 22).
var pille_radius: float = 0.0
## Umriss einer Pille ohne Füllung (UX `hauptbildschirm.md`: 1,5 dp; [StyleBoxFlat] kennt nur ganze Werte, daher 2).
var pille_kante: float = 0.0
## Schriftgröße der Pillen (UX `hauptbildschirm.md`, Schriftrolle Pille: 13).
var pille_schrift: float = 0.0
## Dicke der Kante oben am Leistenband (UX `hauptbildschirm.md`: 1).
var leiste_kante: float = 0.0
## Grund des Leistenbands (Petrol-Tief; `farben.leiste_grund`).
var leiste_grund: Color = Color.BLACK
## Kante des Leistenbands (Petrol-Hoch; `farben.leiste_kante`).
var leiste_kante_farbe: Color = Color.BLACK
## Fläche der gefüllten Pille (Knochenweiß; `farben.pille_voll`).
var pille_voll: Color = Color.BLACK
## Schrift auf gefüllter und gedrückter Pille (Petrol; `farben.pille_voll_schrift`).
var pille_voll_schrift: Color = Color.BLACK
## Umriss der Pille ohne Füllung (Knochen-Zwei; `farben.pille_umriss`).
var pille_umriss: Color = Color.BLACK
## Schrift der Pille ohne Füllung (Knochenweiß; `farben.pille_umriss_schrift`).
var pille_umriss_schrift: Color = Color.BLACK
## Fläche jeder Pille, solange der Finger liegt (Knochen-Zwei; `farben.pille_druck`).
var pille_druck: Color = Color.BLACK
## Dauer der Rückfahrt, wenn der Zug unter der Schwelle bleibt (GDD `zieh_zu`: 150 ms).
var rueckfahrt_ms: int = 0


## Liest [param roh]; `null` bei leerem Text, ungültigem JSON, fehlendem oder falsch getyptem Feld, einem Wert nicht
## größer 0, einem Anteil nicht kleiner 1, `pille_h` über `leiste_h`, einer nicht ganzzahligen oder negativen `rueckfahrt_ms`
## oder einer fehlenden oder ungültigen Farbe unter `farben` (je HTML-Hex, deckend).
static func aus_text(roh: String) -> OberflaecheMasse:
	var daten: Variant = JSON.parse_string(roh)
	if not (daten is Dictionary):
		return null
	var d: Dictionary = daten
	for feld: String in _POSITIVE_FELDER:
		var wert: Variant = d.get(feld)
		if not (wert is float or wert is int) or float(wert) <= 0.0:
			return null
	if float(d["daumen_anteil"]) >= 1.0 or float(d["zieh_zu_anteil"]) >= 1.0:
		return null
	if float(d["pille_h"]) > float(d["leiste_h"]):
		return null
	var ms: Variant = d.get("rueckfahrt_ms")
	if not (ms is float or ms is int) or float(ms) < 0.0 or not is_equal_approx(float(ms), roundf(float(ms))):
		return null
	var farben: Variant = d.get("farben")
	if not (farben is Dictionary):
		return null
	for schluessel: String in _FARBEN:
		var hex: Variant = (farben as Dictionary).get(schluessel)
		if not (hex is String) or not Color.html_is_valid(hex) or not is_equal_approx(Color.html(hex).a, 1.0):
			return null
	var m: OberflaecheMasse = OberflaecheMasse.new()
	for feld: String in _POSITIVE_FELDER:
		m.set(feld, float(d[feld]))
	for schluessel: String in _FARBEN:
		m.set(_FARBEN[schluessel], Color.html(String((farben as Dictionary)[schluessel])))
	m.rueckfahrt_ms = int(roundf(float(ms)))
	return m


# --- Story 002: Leiste und Daumenbereich ---------------------------------------------------------------------------

## Gesamthöhe der Leiste: `leiste_h + safe_u` (GDD `leiste_gesamt`).
func leiste_gesamt(safe_u: float) -> float:
	return leiste_h + safe_u


## Breite jeder Pille bei gleicher Breite: `(B − 2·rand_ui − 2·luecke) / 3` (GDD `pille_b`).
func pille_b(b: float) -> float:
	return (b - 2.0 * rand_ui - 2.0 * luecke) / 3.0


## Breiten der drei Pillen von links (Brennpunkte, Kontor, Nah/Welt) für die Bildbreite [param b] und die Breite
## [param text_b] des Texts der Brennpunkte-Pille in unveränderter Schriftgröße. Passt der Text samt Innenrand in
## [method pille_b], sind alle drei gleich breit (Regel 2). Sonst nimmt die Brennpunkte-Pille Text plus
## 2 · [member pille_innenrand], und Kontor und Nah/Welt teilen sich den Rest, jede mindestens [member bedien_min]
## (Edge Case „N Brennpunkte passt nicht in `pille_b`“; UX `hauptbildschirm.md`).
## Vorläufig (offene Frage in Story 002, 2026-12-21; das GDD regelt den Fall nicht): Reicht der Platz auch dann nicht,
## bleibt die Brennpunkte-Pille bei `B − 2·rand_ui − 2·luecke − 2·bedien_min`, die Leiste läuft nicht über, und die
## Darstellung kürzt den Text mit Auslassungszeichen (siehe [method brennpunkte_text_gekuerzt]).
func pillen_breiten(b: float, text_b: float) -> PackedFloat64Array:
	var gleich: float = pille_b(b)
	var brennpunkte: float = text_b + 2.0 * pille_innenrand
	if brennpunkte <= gleich:
		return PackedFloat64Array([gleich, gleich, gleich])
	var verfuegbar: float = b - 2.0 * rand_ui - 2.0 * luecke
	brennpunkte = minf(brennpunkte, verfuegbar - 2.0 * bedien_min)
	var rest: float = maxf((verfuegbar - brennpunkte) / 2.0, bedien_min)
	return PackedFloat64Array([brennpunkte, rest, rest])


## `true`, wenn der Text der Brennpunkte-Pille auch in der größten Breite aus [method pillen_breiten] nicht passt und
## die Darstellung ihn mit Auslassungszeichen kürzt (vorläufige Lösung, offene Frage in Story 002).
func brennpunkte_text_gekuerzt(b: float, text_b: float) -> bool:
	return text_b + 2.0 * pille_innenrand > pillen_breiten(b, text_b)[0]


## Höhe des Daumenbereichs einer Oberfläche:
## `max(daumen_anteil · (H − safe_o − safe_u), bedien_h + liste_min)` (GDD `daumen_oben`). [param bedien_h] kommt aus
## [method bedien_h]; [param liste_min] ist die Höhe des Listeneintrags, wenn die Oberfläche Felder und mindestens
## einen Listeneintrag hat, sonst 0.
func daumen_h(h: float, safe_o: float, safe_u: float, bedien_h_wert: float, liste_min: float) -> float:
	return maxf(daumen_anteil * (h - safe_o - safe_u), bedien_h_wert + liste_min)


## Oberkante des Daumenbereichs: `H − safe_u − daumen_h` (GDD `daumen_oben`); Eingaben wie [method daumen_h].
func daumen_oben(h: float, safe_o: float, safe_u: float, bedien_h_wert: float, liste_min: float) -> float:
	return h - safe_u - daumen_h(h, safe_o, safe_u, bedien_h_wert, liste_min)


# --- Story 003: Sheet-Lage, Abrechnungsbogen und Zuziehen ---------------------------------------------------------

## Unterer Abschluss einer Oberfläche für `unten_h`: `knopf_h + rand_unten` mit Knopfzeile, sonst nur `rand_unten`
## (GDD `sheet_oben`, `knopf_zone`).
func knopf_zone(mit_knopfzeile: bool) -> float:
	return knopf_h + rand_unten if mit_knopfzeile else rand_unten


## Höhe des festen Bedienbereichs: `n_felder · zeile_h + knopf_b`, `knopf_b` = [method knopf_zone] mit Knopfzeile,
## sonst 0 (GDD `bedien_h`). Eine Oberfläche ohne Felder und ohne Knopfzeile hat 0 (KO13).
func bedien_h(n_felder: int, zeile_h: float, mit_knopfzeile: bool) -> float:
	return float(n_felder) * zeile_h + (knopf_zone(true) if mit_knopfzeile else 0.0)


## Oberkante des ersten Felds (oder der Knopfzeile ohne Felder): `H − safe_u − bedien_h`. Sie hängt nicht vom Kopf ab;
## Felder und Knopfzeile scrollen nie (GDD `bedien_h`, Aufbau jeder Oberfläche; Edge Case Kopf).
func bedien_oben(h: float, safe_u: float, bedien_h_wert: float) -> float:
	return h - safe_u - bedien_h_wert


## Breite je eines der zwei Knöpfe in der Knopfzeile (Verweis links, Primärknopf rechts):
## `(B − 2·rand_ui − luecke) / 2` (GDD `bedien_h`, Knopfzeile mit halber Breite).
func knopf_halb_b(b: float) -> float:
	return (b - 2.0 * rand_ui - luecke) / 2.0


## Höhe des Kopfs: Titelzeile plus alle Lesezeilen (GDD `sheet_oben`, `kopf_h`). [param lesezeilen_h] sind die Höhen
## der Lesezeilen in der Reihenfolge nach Regel 10; entfallende Zeilen fehlen ohne Lücke.
func kopf_h(lesezeilen_h: PackedFloat64Array) -> float:
	var summe: float = titel_h
	for zeile: float in lesezeilen_h:
		summe += zeile
	return summe


## Höhe des unteren Teils: `min(felder_h + liste_h + knopf_zone, daumen_h)`; Listeneinträge zählen höchstens bis
## `daumen_h` (GDD `sheet_oben`).
func unten_h(felder_h: float, liste_h: float, mit_knopfzeile: bool, daumen_h_wert: float) -> float:
	return minf(felder_h + liste_h + knopf_zone(mit_knopfzeile), daumen_h_wert)


## Höhe des Inhalts: `griff_h + kopf_h + unten_h` (GDD `sheet_oben`).
func inhalt_h(kopf_h_wert: float, unten_h_wert: float) -> float:
	return griff_h + kopf_h_wert + unten_h_wert


## Oberkante eines Sheets:
## `clamp(H − safe_u − inhalt_h, min(kf_oben + karte_rest, daumen_oben − griff_h − kopf_min), H − safe_u − sheet_min)`
## (GDD `sheet_oben`). Ist die untere Grenze größer als die obere, gilt die untere. [param kf_oben] ist die
## Oberkante der Kartenfläche (Karte; mit stehendem Hinweisband tiefer, Regel 21, W3).
func sheet_oben(h: float, safe_u: float, inhalt_h_wert: float, kf_oben: float, daumen_oben_wert: float) -> float:
	var lo: float = sheet_oben_min(kf_oben, daumen_oben_wert)
	var hi: float = h - safe_u - sheet_min
	return maxf(lo, minf(h - safe_u - inhalt_h_wert, hi))


## Höchste erlaubte Oberkante eines Sheets: `min(kf_oben + karte_rest, daumen_oben − griff_h − kopf_min)` (GDD
## `sheet_oben`, untere Grenze). Was darüber hinausragt, scrollt.
func sheet_oben_min(kf_oben: float, daumen_oben_wert: float) -> float:
	return minf(kf_oben + karte_rest, daumen_oben_wert - griff_h - kopf_min)


## Sichtbare Höhe der Lesezeilen zwischen der festen Titelzeile und `daumen_oben`:
## `daumen_oben − sheet_oben − griff_h − titel_h`. Ist der Kopf ohne Titelzeile höher, scrollen nur die Lesezeilen in
## dieser Höhe (Edge Case „Kopf höher als der Platz“).
func lesezeilen_sicht(sheet_oben_wert: float, daumen_oben_wert: float) -> float:
	return daumen_oben_wert - sheet_oben_wert - griff_h - titel_h


## Oberkante des Abrechnungsbogens: `kf_oben + einsatz_h` (GDD `bogen_oben`).
func bogen_oben(kf_oben: float) -> float:
	return kf_oben + einsatz_h


## Schließt ein Zug von [param zug] dp nach unten das Sheet ab [param sheet_oben_wert]:
## `zug ≥ min(zieh_zu_max, zieh_zu_anteil · (H − safe_u − sheet_oben))` (GDD `zieh_zu`). Sonst fährt das Sheet in
## [member rueckfahrt_ms] zurück.
func zieht_zu(zug: float, h: float, safe_u: float, sheet_oben_wert: float) -> bool:
	return zug >= minf(zieh_zu_max, zieh_zu_anteil * (h - safe_u - sheet_oben_wert))
