## Darstellungswerte der Karte (Karte und Netzdarstellung, Stories karte/001 bis 007; ADR-0004 §4). Der Host liest
## `assets/data/darstellung/karte.json` und reicht den Text weiter; diese Klasse prüft ihn. Fehlt ein Feld oder ist es
## ungültig, bleibt [method aus_text] bei `null`, und es gibt keinen stillen Ersatzwert. Spätere Stories der Karte ergänzen
## hier ihre Darstellungswerte.
class_name KarteWerte
extends RefCounted

## Zahlenfelder, die größer als 0 sein müssen (Tuning Knobs der Karte).
const ZAHLEN_POSITIV: Array[String] = ["nah_faktor", "rand_seite", "rand_oben", "rand_oben_band", "fokus_luft",
		"fremd_strich", "eigene_strich", "rumpf_kontur", "rumpf_rand", "welle_marken", "welle_abstand", "welle_strich_l",
		"welle_strich_b", "welle_punkt_d", "teu_je_punkt", "fracht_d", "fracht_abstand", "fracht_ring_luft",
		"fracht_kontur", "heckwelle_ms",
		"bahnenband", "vorzug_r", "dichte_puffer", "platz_rand", "platz_abstand", "marke_mass", "fracht_b", "fracht_klein_b",
		"zeile_h", "korridor_start", "korridor_b", "tipp_weg", "tipp_dauer", "tipp_bild_max_ms", "doppeltipp_ms", "hafen_d", "platzwahl_wechsel_ms", "r_hafen", "r_linie", "welle_fps", "rumpf_fps_milli", "pause_ms",
		"ausschnitt_ms", "abdeckung_ms", "versatz_ms", "abdeckung_deckkraft",
		"hohl_strich", "wahl_ring_d", "wahl_ring_strich",
		"einstieg_deckkraft", "ring_strich", "ring_abstand", "ring_luecke_grad", "lauf_ende_ms",
		"einsetzen_ms", "schliessen_bahn_ms", "kerbe_ms", "bahn_versatz_ms", "nachweis_strich", "bahn_abstand",
		"abdeckung_rand", "bahn_strich", "bahn_luecke", "bahn_punkt", "bahn_punkt_luft", "staerke_klein", "staerke_mittel",
		"staerke_gross", "kerbe_b", "kerbe_h", "kerbe_luft", "bogen_luft", "marke_rand", "marke_kerbe", "marke_start", "marke_luft", "marke_luft_platz",
		"schwinden_ms", "taktring_strich", "taktring_luft", "kern_ring_luft", "stundenmarke_l", "stundenmarke_strich",
		"stundenmarke_min", "fracht_zahl_stellen", "kueste_strich", "ziffer_luft",
		"zier_luft", "zier_abdeckung", "kiel_striche", "kiel_strich_l", "kiel_strich_b", "kiel_neben", "kiel_hinten",
		"kiel_deckkraft", "teu_je_kiste", "kisten_max", "kiste_reihe", "kiste_b", "kiste_h", "kiste_luft", "kran_b", "kran_h",
		"kran_strich", "kran_ausleger", "kran_luft", "kran_seil", "kai_deckkraft", "kai_ruecken", "text_kontur",
		"text_kontur_deckkraft", "zier_fps", "zier_ruhe_ms", "wellen_zahl", "wellen_laenge", "wellen_drift", "wellen_hub",
		"wellen_strich", "wellen_ms", "wellen_deckkraft", "brandung_b", "brandung_ms", "brandung_max",
		"wolken_klein", "wolken_gross", "wolken_ms_min", "wolken_ms_max"]
## Farbfelder (HTML-Hex).
const FARBEN: Array[String] = ["hausfarbe_rueckfall", "petrol", "fremd_1", "knochen_2", "knochen_1", "petrol_tief", "messing",
		"zinnober", "petrol_hoch", "kueste", "wolken_farbe"]
## Zulässiger Bereich von `bahnenband` in dp (Karte und Netzdarstellung, Tuning Knobs: 18 bis 24).
const BAHNENBAND_MIN: float = 18.0
const BAHNENBAND_MAX: float = 24.0
## Bereich von `doppeltipp_ms` in ms (Tuning Knobs; Nutzerentscheid 8d, 2026-12-22).
const DOPPELTIPP_MS_MIN: float = 200.0
const DOPPELTIPP_MS_MAX: float = 500.0
## Zahlenfelder, die 0 oder größer sein müssen.
const ZAHLEN_NICHT_NEGATIV: Array[String] = ["ring_luft", "platz_luft", "korridor_achse", "kiel_luft", "wolken_zahl", "wolken_hell", "wolken_schatten"]

## Hausfarbe, wenn die Lesesicht der Reederei-Identität fehlt oder leer ist (Minze, Reederei-Identität Edge Cases).
var hausfarbe_rueckfall: Color = Color.BLACK
## Petrol-Grund, Farbe des Meers (Ebene 1, Art Bible).
var petrol: Color = Color.BLACK
## Vergrößerung der Positionen in der Nahsicht (Tuning Knob `nah_faktor`, Startwert 2).
var nah_faktor: float = 0.0
## Gesperrter Seitenrand in dp (Regel 14, Startwert 20).
var rand_seite: float = 0.0
## Gesperrter Rand unter der Safe Area oben in dp (Regel 14, Startwert 24).
var rand_oben: float = 0.0
## Gesperrter Rand oben, solange ein Hinweisband steht, in dp (Regel 14, W3, Startwert 44).
var rand_oben_band: float = 0.0
## Abstand des Fokus-Rechtecks zur Sheet-Kante in dp (Formel `auto_versatz`, Startwert 16).
var fokus_luft: float = 0.0
## Mindestluft zwischen zwei Ringstapeln in dp (Formel `ringe_ueberlappen`, Startwert 2).
var ring_luft: float = 0.0
## Fremd 1: Farbe fremder Linien und Rümpfe, auch der KI-Reederei (Art Bible, KI-Reederei OQ-6; Story 004).
var fremd_1: Color = Color.BLACK
## Strichstärke fremder Linien in dp (Regel 8, Ebene 3: 2 dp).
var fremd_strich: float = 0.0
## Strichstärke eigener Routen in dp (Regel 8, Ebene 4: 3 bis 5 dp; Startwert 3).
var eigene_strich: float = 0.0
## Rumpfmaße je Schiffsklasse (Schlüssel = Klassenkennung als Text) als `Vector3(länge, breite, segmente)` in dp
## (Schiffe und Reisen, Visual: Küstenfrachter 14 × 6 dp mit 1, Hochseefrachter 22 × 8 dp mit 2 Laderaum-Segmenten;
## Story 018). In `karte.json` als `{"<klasse>": [länge, breite, segmente]}`; mindestens ein Eintrag.
var rumpf_klassen: Dictionary[StringName, Vector3] = {}
## Kontur des Umriss-Rumpfs in dp (Schiffe und Reisen: 1,5 dp Knochenweiß; Story 018).
var rumpf_kontur: float = 0.0
## Petrol-Rand außen um den Umriss-Rumpf in dp (Schiffe und Reisen: 2 dp; Story 018).
var rumpf_rand: float = 0.0
## Zahl der Marken der Heckwelle (Schiffe und Reisen: 3; Story 018).
var welle_marken: float = 0.0
## Abstand der Marken der Heckwelle und Weg je Periode in dp (Schiffe und Reisen: 8 dp; Story 018).
var welle_abstand: float = 0.0
## Länge eines Strichs der Heckwelle auf der Route in dp (Schiffe und Reisen: 2 × 4 dp; Story 018).
var welle_strich_l: float = 0.0
## Breite eines Strichs der Heckwelle auf der Route in dp (Schiffe und Reisen: 2 × 4 dp; Story 018).
var welle_strich_b: float = 0.0
## Durchmesser eines Punkts der Heckwelle auf einer Überführung in dp (Schiffe und Reisen: 2 dp; Story 018).
var welle_punkt_d: float = 0.0
## TEU je Frachtpunkt (Stellschraube der Karte, Fracht und Nachfrage Skala: 120; Story 019). Ganzzahl.
var teu_je_punkt: float = 0.0
## Durchmesser eines Frachtpunkts in dp (Fracht und Nachfrage: 5 dp; Story 019).
var fracht_d: float = 0.0
## Abstand der Frachtpunkte auf dem Bogen in dp (Fracht und Nachfrage: 2 dp; Story 019).
var fracht_abstand: float = 0.0
## Mindestabstand der Frachtpunkte vom äußersten Ring in dp (Fracht und Nachfrage: 3 dp; Story 019).
var fracht_ring_luft: float = 0.0
## Kontur eines Umriss-Frachtpunkts in dp (Fracht und Nachfrage: 1,5 dp; Story 019).
var fracht_kontur: float = 0.0
## Periode der Heckwelle in ms (Schiffe AC-53: Phase `quelle mod 1600`).
var heckwelle_ms: float = 0.0
## Breite des Bahnenbands neben jeder eigenen Route in dp (Regel 10, Startwert 18, Bereich 18 bis 24).
var bahnenband: float = 0.0
## Abstand des Sektormittelpunkts für den Vorzug des Namens in dp (Formel `platz_kosten`, Startwert 24).
var vorzug_r: float = 0.0
## Zusatzabstand für den Abstieg der Dichte-Stufe in dp (Formel `dichte_stufe`, Startwert 6).
var dichte_puffer: float = 0.0
## Mindestabstand zum Bildrand in dp; der Rand zählt als ein Element (Formel `platz_kosten`, 12).
var platz_rand: float = 0.0
## Mindestabstand zwischen Elementen in dp (Art Bible „Beschriftung und Freiraum“, 4).
var platz_luft: float = 0.0
## Abstand der Kandidaten vom Hafenkern auf der Winkelhalbierenden in dp (außerhalb des Ringstapels).
var platz_abstand: float = 0.0
## Kantenlänge der Engpass-Marke in dp (Platzhalter bis Story 025).
var marke_mass: float = 0.0
## Breite der Frachtpunkte mit 5 Punkten plus Zahl und mit 1 Punkt plus Zahl in dp.
var fracht_b: float = 0.0
var fracht_klein_b: float = 0.0
## Zeilenhöhe der Beschriftung in dp.
var zeile_h: float = 0.0
## Beginn des Korridors der Abfahrtsreihe ab dem Hafenkern (Kai-Bereich, 31 dp), Abstand seiner Mittelachse zur Route
## (9 dp) und seine Breite in dp (Formel `dichte_stufe`).
var korridor_start: float = 0.0
var korridor_achse: float = 0.0
var korridor_b: float = 0.0
## Ein Tipp bewegt sich weniger als `tipp_weg` dp (Regel 14, 12); ab diesem Weg beginnt in der Nahsicht das Ziehen.
var tipp_weg: float = 0.0
## Ein Tipp dauert weniger als `tipp_dauer` ms (Regel 14, 500).
var tipp_dauer: float = 0.0
## Höchste Zeit je Bild in ms, die zur Dauer eines Tipps zählt: Ein langes Bild macht aus einem Tipp keinen Langdruck.
var tipp_bild_max_ms: float = 0.0
## Ein zweiter Tipp innerhalb von `doppeltipp_ms` ms nach dem gezählten und weniger als `tipp_weg` von ihm entfernt wird
## verworfen; der erste zählt sofort (Regel 14, AC-35; Nutzerentscheid 8d: 300, Bereich 200 bis 500).
var doppeltipp_ms: float = 0.0
## Durchmesser des Hafenkerns in dp (Art Bible „Hafenkern“, etwa 10 dp).
var hafen_d: float = 0.0
## Knochen-Zwei `#C8C0B0`: Hafenkern und Beschriftung (Art Bible).
var knochen_2: Color = Color.BLACK
## Dauer des Platzwahl-Wechsels der Namen in ms (Übergangstabelle „Platzwahl-Wechsel 150 ms“, Story 006).
var platzwahl_wechsel_ms: float = 0.0
## Trefferradius von Hafen, Marke und Kerbe in dp (Formel `treffer`, Story 008).
var r_hafen: float = 0.0
## Trefferradius einer Linie in dp (Formel `treffer`).
var r_linie: float = 0.0
## Bildrate der Heckwelle je Sekunde (Formel `bildrate`, Story 009).
var welle_fps: float = 0.0
## Bildrate fahrender Rümpfe in Milli-Bildern je Sekunde (Ganzzahl, 1000 = 1/s; Bereich 200 bis 2 000).
var rumpf_fps_milli: float = 0.0
## Ab dieser Bilddauer in ms gilt ein Bild als Rückkehr nach einer Pause (Schleife stand): Schlussbild ohne Übergang.
var pause_ms: float = 0.0
## Dauer des Wechsels zwischen Übersicht und Nahsicht in ms (Regel 5, 250 ms; Story 010).
var ausschnitt_ms: float = 0.0
## Dauer des Ein- und Ausblendens der Abdeckung in ms (Regel 12, 200 ms, linear; Story 011).
var abdeckung_ms: float = 0.0
## Dauer des Auto-Versatzes in ms (Regel 7, 200 ms, ease-out; Story 011).
var versatz_ms: float = 0.0
## Deckkraft der Abdeckung bei Fokus, Linienfilter, Hafenauswahl und Hafenwahl (Regel 12, 0,7; Brennpunkte und Maßnahmen).
var abdeckung_deckkraft: float = 0.0
## Strich des hohlen Hafenkerns in der Hafenwahl in dp (States „Hafenwahl“; Story 012).
var hohl_strich: float = 0.0
## Durchmesser und Strich des Rings am gewählten Hafen in der Form „ein Hafen“ in dp (Story 012).
var wahl_ring_d: float = 0.0
var wahl_ring_strich: float = 0.0
## Deckkraft der Abdeckung im Einstieg (Einstieg-GDD Visual, 82 %, höher als Fokus; Story 013).
var einstieg_deckkraft: float = 0.0
## Knochenweiß `#ECE4D4`: Führungsring des Einstiegs (Einstieg-GDD Visual).
var knochen_1: Color = Color.BLACK
## Führungsring (Einstieg-GDD Visual): Strich 2 dp, Abstand 6 dp zum Rechteck, Lücke 60° oben rechts.
var ring_strich: float = 0.0
var ring_abstand: float = 0.0
var ring_luecke_grad: float = 0.0
## Petrol-Tief `#082C38`: Grund der Karte im Zeitraffer-Lauf (States „Lauf“; Story 014).
var petrol_tief: Color = Color.BLACK
## Petrol-Hoch: Fläche des Landes (Ebene 2, Regel 8; Art Bible Primärpalette `#184C58`; Story 016).
var petrol_hoch: Color = Color.BLACK
## Küstenlinie: Umriss des Landes (Ebene 2, Regel 8; Art Bible `#648084`; Story 016).
var kueste: Color = Color.BLACK
## Strichstärke der Küstenlinie in dp (Art Bible „dünne Kurve“; Mockup-Grundlage `mockup-base.js` 1 dp; Story 016).
var kueste_strich: float = 0.0
## Freier Raum zwischen zwei Ziffern stehender Rümpfe desselben Hafens auf gleicher Höhe, in Ziffernbreiten (eigene
## Entscheidung 2026-12-22, ohne Regel in GDD und Art Bible: „4“ neben „5“ las sich als „45“; Story 018).
var ziffer_luft: float = 0.0
## Dauer, in der die Karte nach dem Ende des Laufs auf volle Breite und Petrol-Grund fährt, in ms (States „Lauf“, 150 ms).
var lauf_ende_ms: float = 0.0
## Dauer des Einsetzens von Marken und Frachtpunkten nach „Ende“ von 16 in ms (States „Rückkehr-Einsetzen“, 200 ms; Story 015).
var einsetzen_ms: float = 0.0
## Messing `#D4A848`: Prognose-Strich vor dem Schließen (Nachweis Visual/Audio; Story 015, Aussehen Story 021).
var messing: Color = Color.BLACK
## Schließ-Folge je Fenster (Nachweis Visual/Audio „Schließen der Striche“): Schließen einer Bahn 280 ms, Kerbe 120 ms, Versatz
## der Bahnen 150 ms. Die Obergrenzen und das Halten kommen aus `NachweisSchliesszeiten` (ADR-0013), nicht von hier.
var schliessen_bahn_ms: float = 0.0
var kerbe_ms: float = 0.0
var bahn_versatz_ms: float = 0.0
## Strich der Nachweislinie in dp (3 dp) und ihr Abstand neben der eigenen Route in dp (4 dp; Nachweis Visual/Audio;
## Nutzerentscheidung 8a, 2026-12-22).
var nachweis_strich: float = 0.0
var bahn_abstand: float = 0.0
## Weicher Rand der Freistellung in dp (Regel 12, 16 dp; Story 016).
var abdeckung_rand: float = 0.0
## Muster der Prognose-Strichelung in dp (Prognose Visual/Audio; Story 021): Plus `bahn_strich`/`bahn_luecke` (6/4), Minus
## Strich-Punkt `bahn_strich`/`bahn_punkt_luft`/`bahn_punkt`/`bahn_punkt_luft` (6/2/2/2).
var bahn_strich: float = 0.0
var bahn_luecke: float = 0.0
var bahn_punkt: float = 0.0
var bahn_punkt_luft: float = 0.0
## Stärken der Prognose-Strichelung je Stärke der Stufe (klein, mittel, groß: 1,5, 2, 3 dp; Story 021;
## Nutzerentscheidung 8a).
var staerke_klein: float = 0.0
var staerke_mittel: float = 0.0
var staerke_gross: float = 0.0
## V-Kerbe der Nachweislinie (Nachweis Visual/Audio; Story 021/022): Breite 10 dp, Tiefe 6 dp, Abstand zweier Kerben 16 dp.
var kerbe_b: float = 0.0
var kerbe_h: float = 0.0
var kerbe_luft: float = 0.0
## Abstand des Grundsatz-Bogens außerhalb des äußersten Taktrings in dp (Prognose Visual/Audio, 4 dp; Story 021).
var bogen_luft: float = 0.0
## Zinnober `#EC4C20`: nur die Engpass-Marke (Art Bible Abschnitt 4; Story 025).
var zinnober: Color = Color.BLACK
## Engpass-Marke (Engpass Visual/Audio; Story 025): Rand 2 dp Knochenweiß, Tiefe der Kerbe an der abgewandten Spitze in dp;
## Größe beim Einsetzen am Anfang (70 %, Story 026). Die Größe 16 dp ist `marke_mass`.
var marke_rand: float = 0.0
var marke_kerbe: float = 0.0
var marke_start: float = 0.0
## Mindestabstand der Engpass-Marke zu Ring und Route in dp (4) und zu Name und Frachtpunkten (6), Kante zu Kante
## (Engpass Visual/Audio „Platzwahl“, AC-37; Story 026).
var marke_luft: float = 0.0
var marke_luft_platz: float = 0.0
## Schwinden der Frachtpunkte, wenn ein eigenes Schiff lädt, in ms (Fracht AC-62, 200 ms; Story 020).
var schwinden_ms: float = 0.0
## Taktringe (Liniennetz Visual, Art Bible „Taktring“; Story 017): Strich 1,5 dp, Luft zwischen zwei Ringen 2 dp, Luft vom
## Hafenkern zum innersten Ring 2 dp. Mit `hafen_d` 10 liegt die Außenkante des vierten Rings bei 19 dp (`R_STAPEL`).
var taktring_strich: float = 0.0
var taktring_luft: float = 0.0
var kern_ring_luft: float = 0.0
## Stundenmarken (Liniennetz Visual, Art Bible „Stundenmarke“; Story 017): Querstrich `stundenmarke_l` 6 dp über die
## Routenkante hinaus, Strich 1,5 dp; unter `stundenmarke_min` 8 dp Abstand entfallen alle Marken einer Route.
var stundenmarke_l: float = 0.0
var stundenmarke_strich: float = 0.0
var stundenmarke_min: float = 0.0
## Stellen der Zahl hinter den Frachtpunkten, mit denen die Platzwahl den Bogen reserviert (Story 005/026: Bogen statt
## Rechteck; 4 Stellen reichen bis 9 990 TEU).
var fracht_zahl_stellen: float = 0.0
## Zier (Regel 17): Abstand zu Namen, Zahlen, Frachtpunkten, Marken und Kerben in dp; Deckkraft-Anteil unter einer vollen
## Abdeckung (30 %).
var zier_luft: float = 0.0
var zier_abdeckung: float = 0.0
## Kielwasser (Regel 20; Story 028): Striche je Seite, ihre Länge und Breite in dp, Luft zwischen Rumpfkante und Strich am Bug,
## Grenze neben der Rumpfkante und hinter dem Heck in dp, Deckkraft am Bug.
var kiel_striche: float = 0.0
var kiel_strich_l: float = 0.0
var kiel_strich_b: float = 0.0
var kiel_luft: float = 0.0
var kiel_neben: float = 0.0
var kiel_hinten: float = 0.0
var kiel_deckkraft: float = 0.0
## Container am Kai (Regel 19; Story 027): wartende TEU mit Weg je Kiste, höchstens gezeigte Kisten, Kisten je Reihe, Maße
## einer Kiste und Luft dazwischen in dp.
var teu_je_kiste: float = 0.0
var kisten_max: float = 0.0
var kiste_reihe: float = 0.0
var kiste_b: float = 0.0
var kiste_h: float = 0.0
var kiste_luft: float = 0.0
## Kran am Kai: Breite des Portals, Höhe, Strich, Überstand des Auslegers zum Hafen, Luft zum Stapel und Seil in dp;
## Deckkraft von Kran und Kisten.
var kran_b: float = 0.0
var kran_h: float = 0.0
var kran_strich: float = 0.0
var kran_ausleger: float = 0.0
var kran_luft: float = 0.0
var kran_seil: float = 0.0
var kai_deckkraft: float = 0.0
## Weitester Weg nach außen in dp, den Kran und Container auf der Suche nach einem freien Platz rücken.
var kai_ruecken: float = 0.0
## Kontur der Kartentexte (Regel 24; Story 038): Breite in dp neben dem Zeichen und Deckkraft in Petrol-Grund.
var text_kontur: float = 0.0
var text_kontur_deckkraft: float = 0.0
## Bilder je Sekunde für die Belebung (Regel 16, Formel `bildrate`); am iPhone nicht gemessen (OQ-11).
var zier_fps: float = 0.0
## Phase in ms, in der die Belebung bei reduzierter Bewegung steht.
var zier_ruhe_ms: float = 0.0
## Wellen (Regel 18; Story 029): Zahl in der Welt, Länge, Drift je Hebung und Hub in Einheiten des Referenzraums, Strich in
## dp, mittlere Dauer einer Hebung in ms, höchste Deckkraft im Ton der Küstenlinie.
var wellen_zahl: float = 0.0
var wellen_laenge: float = 0.0
var wellen_drift: float = 0.0
var wellen_hub: float = 0.0
var wellen_strich: float = 0.0
var wellen_ms: float = 0.0
var wellen_deckkraft: float = 0.0
## Brandung (Regel 18; Story 029): Breite des Saums weit vor der Küste in Einheiten (halb davon liegt unter Land), Dauer eines
## Zulaufs in ms und höchste Deckkraft.
var brandung_b: float = 0.0
var brandung_ms: float = 0.0
var brandung_max: float = 0.0
## Wolken (Regel 18; Story 030): Zahl, höchste Aufhellung in der Übersicht (Nahsicht die Hälfte) und höchster Schatten, Größe
## in Einheiten des Referenzraums, Dauer eines Zugs über die Karte in ms.
var wolken_farbe: Color = Color.BLACK
var wolken_zahl: float = 0.0
var wolken_hell: float = 0.0
var wolken_schatten: float = 0.0
var wolken_klein: float = 0.0
var wolken_gross: float = 0.0
var wolken_ms_min: float = 0.0
var wolken_ms_max: float = 0.0


## Liest [param roh]; `null` bei leerem Text, ungültigem JSON oder fehlendem bzw. ungültigem Feld.
static func aus_text(roh: String) -> KarteWerte:
	var daten: Variant = JSON.parse_string(roh)
	if not (daten is Dictionary):
		return null
	var d: Dictionary = daten
	var w: KarteWerte = KarteWerte.new()
	for feld: String in FARBEN:
		var farbe: Variant = d.get(feld)
		if not (farbe is String) or not Color.html_is_valid(farbe as String):
			return null
		w.set(feld, Color.html(farbe as String))
	for feld: String in ZAHLEN_POSITIV + ZAHLEN_NICHT_NEGATIV:
		var zahl: Variant = d.get(feld)
		if not (zahl is float or zahl is int) or not is_finite(float(zahl)):
			return null
		var untergrenze_offen: bool = ZAHLEN_POSITIV.has(feld)
		if float(zahl) < 0.0 or (untergrenze_offen and float(zahl) == 0.0):
			return null
		w.set(feld, float(zahl))
	if w.abdeckung_deckkraft > 1.0 or w.einstieg_deckkraft > 1.0 or w.marke_start > 1.0 or w.ring_luecke_grad >= 360.0:
		return null
	if w.zier_abdeckung > 1.0 or w.kiel_deckkraft > 1.0 or w.kai_deckkraft > 1.0 or w.text_kontur_deckkraft > 1.0 \
			or w.wellen_deckkraft > 1.0 or w.brandung_max > 1.0 \
			or w.wolken_hell > 1.0 or w.wolken_schatten > 1.0:
		return null
	for ganz: float in [w.zier_fps, w.wellen_zahl, w.wolken_zahl, w.kiel_striche, w.teu_je_kiste, w.kisten_max, w.kiste_reihe]:
		if ganz != floorf(ganz):
			return null
	if w.welle_marken != floorf(w.welle_marken) or w.teu_je_punkt != floorf(w.teu_je_punkt) or not _rumpf_klassen_lesen(d.get("rumpf_klassen"), w):
		return null
	# `bahnenband` 18 bis 24 dp: darunter hat die vierte Bahn keinen Platz (Tuning Knobs; Nutzerentscheidung 8a, 2026-12-22).
	if w.bahnenband < BAHNENBAND_MIN or w.bahnenband > BAHNENBAND_MAX:
		return null
	if w.doppeltipp_ms < DOPPELTIPP_MS_MIN or w.doppeltipp_ms > DOPPELTIPP_MS_MAX:
		return null
	# `rumpf_fps_milli` ist eine Ganzzahl im Bereich 200 bis 2 000 (Control Manifest, Story 009).
	if w.rumpf_fps_milli < 200.0 or w.rumpf_fps_milli > 2000.0 or w.rumpf_fps_milli != floorf(w.rumpf_fps_milli):
		return null
	return w


## Rumpfmaße der Klasse [param klasse] als `Vector3(länge, breite, segmente)`; eine unbekannte Klasse erhält das kürzeste
## Maß (Küstenfrachter), damit ein Rumpf nie entfällt (Story 018).
func rumpf_mass(klasse: StringName) -> Vector3:
	if rumpf_klassen.has(klasse):
		return rumpf_klassen[klasse]
	var kurz: Vector3 = Vector3.ZERO
	for m: Vector3 in rumpf_klassen.values():
		if kurz == Vector3.ZERO or m.x < kurz.x:
			kurz = m
	return kurz


# `rumpf_klassen`: Objekt mit mindestens einem Eintrag `[länge > 0, breite > 0, segmente ganzzahlig ≥ 1]`.
static func _rumpf_klassen_lesen(roh: Variant, w: KarteWerte) -> bool:
	if not (roh is Dictionary) or (roh as Dictionary).is_empty():
		return false
	for k: Variant in (roh as Dictionary).keys():
		var m: Variant = (roh as Dictionary)[k]
		if not (k is String) or not (m is Array) or (m as Array).size() != 3:
			return false
		var z: Array = m as Array
		for v: Variant in z:
			if not (v is float or v is int) or not is_finite(float(v)) or float(v) <= 0.0:
				return false
		if float(z[2]) != floorf(float(z[2])):
			return false
		w.rumpf_klassen[StringName(k as String)] = Vector3(float(z[0]), float(z[1]), float(z[2]))
	return true
