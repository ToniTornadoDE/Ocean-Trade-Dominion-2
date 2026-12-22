## Schema der Regeldaten der Weltdaten (ADR-0004 Abschnitt 1, Weltdaten GDD Regeln 1 und 15).
## Reine Daten, keine Logik: die einzige Quelle der Feldliste. Lader und Bauwerkzeug lesen sie.
## Enthält nur Regeldaten (Klasse A) und den Kopf des Abschnitts (`abdruck`; `regeldaten_version` steht im Mantel des Bündels, ADR-0004 Abschnitt 1). Darstellungsdaten, Besitz-, Wegpunkt- und
## Kartenfelder gehören nicht hierher (Schema der Darstellung: Story 012).
class_name WeltSchema
extends RefCounted

## Schlüssel eines Felds: Art des Werts (eine der ART_-Konstanten).
const ART: StringName = &"art"
## Schlüssel eines Felds: Einheit als Text.
const EINHEIT: StringName = &"einheit"
## Schlüssel eines Felds: Skala (Ganzzahl). Fehlt bei Geldfeldern, die Skala legt Wirtschaft fest.
const SKALA: StringName = &"skala"
## Schlüssel eines Felds: kleinster erlaubter Wert, einschließlich. Fehlt ohne Bereich.
const MIN: StringName = &"min"
## Schlüssel eines Felds: größter erlaubter Wert, einschließlich. Fehlt ohne Bereich.
const MAX: StringName = &"max"
## Schlüssel eines Felds: wer Skala und Bereich festlegt, wenn sie hier fehlen.
const FESTGELEGT_VON: StringName = &"festgelegt_von"
## Wert von FESTGELEGT_VON für Geldfelder (GDD Regel 10).
const WIRTSCHAFT_ABRECHNUNG: StringName = &"wirtschaft_abrechnung"

## Art: ganzzahlige Kennung ab 1.
const ART_KENNUNG: StringName = &"kennung"
## Art: Textschlüssel nach dem Muster `[a-z][a-z0-9_.]*`.
const ART_TEXTSCHLUESSEL: StringName = &"textschluessel"
## Art: Verweis auf die Kennung eines anderen Eintrags.
const ART_VERWEIS: StringName = &"verweis"
## Art: Ganzzahl mit Einheit und Skala.
const ART_ZAHL: StringName = &"zahl"
## Art: Geld, Skala und Bereich durch Wirtschaft und Abrechnung.
const ART_GELD: StringName = &"geld"
## Art: Text (Abdruck, 64 Hex-Zeichen).
const ART_TEXT: StringName = &"text"

## Felder je Eintrag. Eintrag -> Feldname -> Felddefinition (Schlüssel siehe oben).
## Reihenfolge der Felder entspricht der Feldtabelle des GDD.
const EINTRAEGE: Dictionary = {
	&"welt": {
		&"abdruck": {ART: ART_TEXT, EINHEIT: "Text"},
	},
	&"region": {
		&"id": {ART: ART_KENNUNG, EINHEIT: "Kennung"},
		&"name_key": {ART: ART_TEXTSCHLUESSEL, EINHEIT: "Textschlüssel"},
	},
	&"hafen": {
		&"id": {ART: ART_KENNUNG, EINHEIT: "Kennung"},
		&"name_key": {ART: ART_TEXTSCHLUESSEL, EINHEIT: "Textschlüssel"},
		&"region_id": {ART: ART_VERWEIS, EINHEIT: "Verweis"},
		&"start_kais": {ART: ART_ZAHL, EINHEIT: "Anzahl", SKALA: 1, MIN: 1, MAX: 4},
	},
	&"distanz": {
		&"hafen_a": {ART: ART_VERWEIS, EINHEIT: "Verweis"},
		&"hafen_b": {ART: ART_VERWEIS, EINHEIT: "Verweis"},
		&"distanz": {ART: ART_ZAHL, EINHEIT: "sm", SKALA: 1, MIN: 30, MAX: 1000},
	},
	&"schiffsklasse": {
		&"id": {ART: ART_KENNUNG, EINHEIT: "Kennung"},
		&"name_key": {ART: ART_TEXTSCHLUESSEL, EINHEIT: "Textschlüssel"},
		&"kapazitaet": {ART: ART_ZAHL, EINHEIT: "TEU", SKALA: 1, MIN: 20, MAX: 2000},
		&"geschwindigkeit": {ART: ART_ZAHL, EINHEIT: "Knoten", SKALA: 100, MIN: 300, MAX: 3000},
		&"kaufpreis": {ART: ART_GELD, EINHEIT: "Geld", FESTGELEGT_VON: WIRTSCHAFT_ABRECHNUNG},
		&"betriebskosten_tag": {ART: ART_GELD, EINHEIT: "Geld", FESTGELEGT_VON: WIRTSCHAFT_ABRECHNUNG},
	},
}

## Schlüssel der Stellschrauben der Klasse B von Brennpunkte und Maßnahmen (ADR-0004 Abschnitt 1, Brennpunkte GDD
## Tuning Knobs). Ein Wert je Feld in `vorgaben.json` und `stellschrauben.json`, Zahlen als Text.
## Feldschlüssel wie bei `EINTRAEGE`; eine fehlende Obergrenze prüft die Invariante unten.
const BRENNPUNKTE_STELLSCHRAUBEN: Dictionary = {
	&"brennpunkt_max": {ART: ART_ZAHL, EINHEIT: "Anzahl", SKALA: 1, MIN: 1},
	&"massnahmen_je_brennpunkt": {ART: ART_ZAHL, EINHEIT: "Anzahl", SKALA: 1, MIN: 2, MAX: 3},
	&"frachtberg_pm": {ART: ART_ZAHL, EINHEIT: "Promille", SKALA: 1, MIN: 1000},
	&"leer_schwelle_pm": {ART: ART_ZAHL, EINHEIT: "Promille", SKALA: 1, MIN: 100, MAX: 400},
	&"leer_min_schiffe": {ART: ART_ZAHL, EINHEIT: "Anzahl", SKALA: 1, MIN: 2, MAX: 4},
}
## Abschnitt des Simulationskerns im Bündel der Regeldaten (Klasse A, ADR-0004 Abschnitt 1).
const KERN_ABSCHNITT: StringName = &"kern"
## Höchstzahl der Ereignisse je Spielsekunde im Abschnitt [constant KERN_ABSCHNITT].
const KERN_EREIGNISSE_JE_SEKUNDE_MAX: StringName = &"ereignisse_je_sekunde_max"
## Werte des Abschnitts [constant KERN_ABSCHNITT] (GDD simulationskern, Tuning Knobs: gerechnet höchstens 68 400).
const KERN_WERTE: Dictionary = {
	KERN_EREIGNISSE_JE_SEKUNDE_MAX: {ART: ART_ZAHL, EINHEIT: "Ereignisse je Spielsekunde", SKALA: 1, MIN: 1, MAX: 68_400},
}
## Schlüssel der Stellschrauben der Klasse B von Reederei-Identität (GDD Formel `name_live`, „Grenzen geprüft“):
## `name_max` in Unicode-Codepunkten, 16 bis 32, Start 24. Eigene Gruppe der Klasse B mit eigenem Rückfall (Lader), in beiden Dateien.
const IDENTITAET_STELLSCHRAUBEN: Dictionary = {
	&"name_max": {ART: ART_ZAHL, EINHEIT: "Zeichen", SKALA: 1, MIN: 16, MAX: 32},
}
## Schlüssel der skalaren Stellschrauben der Klasse B der Prognose (GDD Tuning Knobs): Zahlen als Text. Die Liste
## `messpunkte_s` und die Sprachschlüssel `messpunkte_lohnt` prüft der Lader gesondert. `horizont_s` hat keine feste
## Spanne: Er gleicht `fenster_max_s` (Invariante unten). `stufe_*_pm` und `abschluesse_max` haben zusätzlich Querbedingungen.
const PROGNOSE_STELLSCHRAUBEN: Dictionary = {
	&"horizont_s": {ART: ART_ZAHL, EINHEIT: "s", SKALA: 1, MIN: 1},
	&"stufe_klein_pm": {ART: ART_ZAHL, EINHEIT: "Promille", SKALA: 1, MIN: 10, MAX: 50},
	&"stufe_mittel_pm": {ART: ART_ZAHL, EINHEIT: "Promille", SKALA: 1, MIN: 50, MAX: 150},
	&"stufe_gross_pm": {ART: ART_ZAHL, EINHEIT: "Promille", SKALA: 1, MIN: 120, MAX: 400},
	&"ablage_max": {ART: ART_ZAHL, EINHEIT: "Anzahl", SKALA: 1, MIN: 128, MAX: 512},
	&"abschluesse_max": {ART: ART_ZAHL, EINHEIT: "Anzahl", SKALA: 1, MIN: 1, MAX: 6},
}
## Liste der Messpunkte in Sekunden (Text je Zahl) und der Sprachschlüssel „lohnt …“ je Messpunkt, in der Klasse-B-Datei.
const PROGNOSE_MESSPUNKTE: StringName = &"messpunkte_s"
const PROGNOSE_MESSPUNKTE_LOHNT: StringName = &"messpunkte_lohnt"
## Zahl der Messpunkte: 2 bis 5. Der erste Messpunkt ist mindestens 900 s.
const MESSPUNKTE_MIN: int = 2
const MESSPUNKTE_MAX: int = 5
const MESSPUNKT_ERSTER_MIN_S: int = 900
## Vorgaben der gelesenen Werte `fenster_max_s` und `eingriffe_nachweis_max` des Kerns (Klasse B, Simulationskern Tuning
## Knobs), bis der Host sie dem Lader gibt.
const FENSTER_MAX_S_VORGABE: int = 172800
const EINGRIFFE_NACHWEIS_MAX_VORGABE: int = 3
## Namen der Querbedingungen der Prognose im Protokoll.
const INV_SCHWELLEN: StringName = &"schwellen_steigend"
const INV_ABSCHLUESSE: StringName = &"abschluesse_max>=eingriffe_nachweis_max"
const INV_MESSPUNKTE_ZAHL: StringName = &"messpunkte_zahl"
const INV_MESSPUNKTE_STEIGEND: StringName = &"messpunkte_steigend"
const INV_MESSPUNKT_ERSTER: StringName = &"messpunkt_erster"
const INV_MESSPUNKT_LETZTER: StringName = &"messpunkt_letzter"
const INV_HORIZONT_FENSTER: StringName = &"horizont_s=fenster_max_s"
## Klasse-B-Werte der Schließzeiten des Nachweises (ADR-0013 Entscheidung 1, GDD Nachweis Tuning Knobs): `schliessen_halten_ms` als
## Skalar (250 bis 600 ms) und die Liste `schliessen_max_ms` aus genau zwei Texten. Eigene Gruppe der Klasse B mit eigenem Rückfall.
const NACHWEIS_SCHLIESSZEITEN: Dictionary = {
	&"schliessen_halten_ms": {ART: ART_ZAHL, EINHEIT: "ms", SKALA: 1, MIN: 250, MAX: 600},
}
## Liste der Höchstzeiten: Index 0 gilt für ein Fenster (700 bis 1 600 ms), Index 1 für zwei Fenster (1 200 bis 2 400 ms).
const NACHWEIS_SCHLIESSEN_MAX: StringName = &"schliessen_max_ms"
const NACHWEIS_MAX_EIN_FENSTER: Dictionary = {MIN: 700, MAX: 1600}
const NACHWEIS_MAX_ZWEI_FENSTER: Dictionary = {MIN: 1200, MAX: 2400}
## Name der Querbedingung `schliessen_max_ms[1]` >= `schliessen_max_ms[0]` im Protokoll.
const INV_SCHLIESSEN_MAX: StringName = &"schliessen_max_zwei>=ein"
## Klasse-B-Werte des Nachweises ohne die Schließzeiten (Story nachweis/004, GDD Nachweis Tuning Knobs, „Sichere Spanne“):
## `ursache_min_pm` 100 bis 500, `gew_wz_pm` und `gew_wt_pm` 0 bis 2000, `nachweis_fenster_max` 7 bis 60 (Anzahl gehaltener Fenster). Eigene Gruppe
## (`nachweis_stellschrauben`) neben den Schließzeiten, mit eigenem Rückfall. Die Stufen-Schwellen gehören der Prognose.
const NACHWEIS_STELLSCHRAUBEN: Dictionary = {
	&"ursache_min_pm": {ART: ART_ZAHL, EINHEIT: "Promille", SKALA: 1, MIN: 100, MAX: 500},
	&"gew_wz_pm": {ART: ART_ZAHL, EINHEIT: "Promille", SKALA: 1, MIN: 0, MAX: 2000},
	&"gew_wt_pm": {ART: ART_ZAHL, EINHEIT: "Promille", SKALA: 1, MIN: 0, MAX: 2000},
	&"nachweis_fenster_max": {ART: ART_ZAHL, EINHEIT: "Fenster", SKALA: 1, MIN: 7, MAX: 60},
}
## Klasse-B-Werte der Test-Messung (GDD `test-messung.md`, Regel 2 und Tuning Knobs, „Sichere Spanne“): `messung_aktiv` als
## 0 oder 1, `besuche_max` und `eingriffe_max` 128 bis 2048, `builds_max` und `weltwechsel_max` 4 bis 64, `test_tage` 2 bis
## 60. Eigene Gruppe (`messung`) mit eigenem Rückfall.
const MESSUNG_STELLSCHRAUBEN: Dictionary = {
	&"messung_aktiv": {ART: ART_ZAHL, EINHEIT: "Schalter", SKALA: 1, MIN: 0, MAX: 1},
	&"besuche_max": {ART: ART_ZAHL, EINHEIT: "Sätze", SKALA: 1, MIN: 128, MAX: 2048},
	&"eingriffe_max": {ART: ART_ZAHL, EINHEIT: "Sätze", SKALA: 1, MIN: 128, MAX: 2048},
	&"builds_max": {ART: ART_ZAHL, EINHEIT: "Builds", SKALA: 1, MIN: 4, MAX: 64},
	&"weltwechsel_max": {ART: ART_ZAHL, EINHEIT: "Wechsel", SKALA: 1, MIN: 4, MAX: 64},
	&"test_tage": {ART: ART_ZAHL, EINHEIT: "Tage", SKALA: 1, MIN: 2, MAX: 60},
}
## Invariante: `frachtberg_pm` ist höchstens so groß (Brennpunkte GDD Formulas `frachtberg_teu`, Ladeprüfung).
const FRACHTBERG_PM_MAX: int = 2000
## Name der Invariante `brennpunkt_max` <= `engpass_max` im Protokoll.
const INV_BRENNPUNKT_MAX: StringName = &"brennpunkt_max<=engpass_max"
## Name der Invariante `frachtberg_pm` <= 2000 im Protokoll.
const INV_FRACHTBERG_PM: StringName = &"frachtberg_pm<=2000"

## Kopffelder des Abschnitts `ereignisse` der Regeldaten (Ereignisse GDD, Startliste und Prüfung beim Laden). Zahlen als Text.
## Der Abschnitt ist optional; fehlt er, bleiben die übrigen Regeldaten gültig. Feldschlüssel wie bei `EINTRAEGE`.
const EREIGNISSE_KOPF: Dictionary = {
	&"vorlauf_s": {ART: ART_ZAHL, EINHEIT: "s", SKALA: 1},
	&"nachlauf_s": {ART: ART_ZAHL, EINHEIT: "s", SKALA: 1},
	&"ereignis_takt_s": {ART: ART_ZAHL, EINHEIT: "s", SKALA: 1},
	&"streu_pm": {ART: ART_ZAHL, EINHEIT: "Promille", SKALA: 1},
}
## Schlüssel der Liste der Anlässe im Abschnitt `ereignisse`.
const EREIGNISSE_ANLASS_LISTE: StringName = &"anlaesse"
## Felder je Anlass. Schritte und Bereiche gelten je Anlass (GDD AC-23 prüft sie einzeln).
const EREIGNISSE_ANLASS: Dictionary = {
	&"schluessel": {ART: ART_TEXTSCHLUESSEL, EINHEIT: "Textschlüssel"},
	&"name_key": {ART: ART_TEXTSCHLUESSEL, EINHEIT: "Textschlüssel"},
	&"richtung": {ART: ART_TEXT, EINHEIT: "Text"},
	&"f_min": {ART: ART_ZAHL, EINHEIT: "Promille", SKALA: 1},
	&"f_max": {ART: ART_ZAHL, EINHEIT: "Promille", SKALA: 1},
	&"f_schritt": {ART: ART_ZAHL, EINHEIT: "Promille", SKALA: 1},
	&"d_min": {ART: ART_ZAHL, EINHEIT: "s", SKALA: 1},
	&"d_max": {ART: ART_ZAHL, EINHEIT: "s", SKALA: 1},
	&"d_schritt": {ART: ART_ZAHL, EINHEIT: "s", SKALA: 1},
	&"gewicht": {ART: ART_ZAHL, EINHEIT: "Gewicht", SKALA: 1},
}
## Richtung eines Anlasses: Schub (Faktor über 1000).
const RICHTUNG_SCHUB: String = "schub"
## Richtung eines Anlasses: Flaute (Faktor unter 1000).
const RICHTUNG_FLAUTE: String = "flaute"
## Vorgabe von `horizont_s` der Prognose in Sekunden (Ereignisse GDD Regel 6), bis die Klasse B der Prognose sie führt.
const HORIZONT_S_VORGABE: int = 172800
## Name der Invariante `vorlauf_s` > `horizont_s` im Protokoll (ADR-0004 INV-2).
const INV_VORLAUF: StringName = &"vorlauf_s>horizont_s"
## Schlüssel der Liste der Ereignisarten im Abschnitt `ereignisse` (ADR-0005 Abschnitt 5). Die Liste ist optional;
## fehlt sie, tragen die Regeldaten keine Phasen. Ist sie da, prüft der Lader sie bei jedem Start.
const EREIGNISSE_ARTEN_LISTE: StringName = &"ereignisarten"
## Felder je Ereignisart: Name, ID (0 bis 65534, 65535 ist reserviert) und Phase (0 bis 254, 255 gehört den Kommandos).
const EREIGNISSE_ART: Dictionary = {
	&"name": {ART: ART_TEXT, EINHEIT: "Text"},
	&"id": {ART: ART_ZAHL, EINHEIT: "Kennung", SKALA: 1},
	&"phase": {ART: ART_ZAHL, EINHEIT: "Phase", SKALA: 1},
}
## Schlüssel der Liste der Kommandoarten im Abschnitt `ereignisse` (ADR-0005 Abschnitt 4, Kommandoart-Nummern; Klasse A).
## Optional wie [constant EREIGNISSE_ARTEN_LISTE]; fehlt sie, ist die Tabelle leer. Felder je Eintrag: `nummer`, `name`.
const EREIGNISSE_KOMMANDO_LISTE: StringName = &"kommandoarten"
## Größte Kommandoart-Nummer; im Ereignisstrom steht die Art als 65 536 + Nummer (ADR-0007 §3).
const KOMMANDOART_NUMMER_MAX: int = 65535
## Größte vergebbare Ereignisart-ID; 65535 (`ART_PROGNOSE_SEED`) ist dem Kern vorbehalten.
const EREIGNISART_ID_MAX: int = 65534
## Größte Phase einer Ereignisart; 255 ist für Kommandos reserviert (Kern AC-46).
const EREIGNISART_PHASE_MAX: int = 254
