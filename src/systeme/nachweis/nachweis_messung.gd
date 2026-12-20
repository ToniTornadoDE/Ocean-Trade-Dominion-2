## Messen des Nachweises (Story nachweis/005, GDD nachweis.md Regeln 3 und 4, ADR-0006 §3 „Messen am Zwischenstand und
## am Fensterende“, TR-nachweis-003): eine einzige Funktion für Haupt- und Kontrollverlauf. Sie liest die fünf Werte
## nur für Besitzer 1 über das [LesesichtRegister] des gemessenen Verlaufs, aus dem aktuellen Stand und ohne Snapshot.
## Die Sekunde wird übergeben und nie aus der Laufzeit genommen. Der Nachweis schätzt nie einen Wert, legt keine Sicht
## ab (das Register baut sie je Aufruf neu) und schreibt nichts. Reine Ganzzahlrechnung.
class_name NachweisMessung
extends RefCounted

## Der gemessene Besitzer (Spieler).
const BESITZER: int = KommandoDienst.BESITZER_SPIELER
## Zustandsschlüssel der gelesenen Systeme im Register (nur die Namen; der Scan verbietet fremde Klassen, ADR-0005 §8).
const SCHLUESSEL_WIRTSCHAFT: StringName = &"wirtschaft"
const SCHLUESSEL_SCHIFFE: StringName = &"schiffe"
const SCHLUESSEL_FRACHT: StringName = &"fracht"
const SCHLUESSEL_LINIENNETZ: StringName = &"liniennetz"
## Zahl der Fahrtrichtungen einer Linie (HIN = 0, ZURUECK = 1; Liniennetz `Linie.Richtung`).
const RICHTUNGEN: int = 2


## Liest die fünf Messwerte des Besitzers 1 aus [param sichten] zur Sekunde [param t_s].
## `gueltig` ist falsch bei gesättigtem Summanden von `erloes` oder `betrieb` (GDD Formel `wert_gueltig`, nur diese
## beiden werden geprüft), bei fehlender Wirtschaftssicht oder bei `t_s` außerhalb des Zeitfensters der Wirtschaftssicht.
## `teu` hat eine eigene Gültigkeit ([member Messwerte.teu_gueltig]). Fehlt die Schiffe-Sicht oder liest sie nicht zur
## Sekunde `t_s`, ist `gueltig` falsch (Abweichung von der GDD-Formel: Die Schiffe-Sicht nimmt keine Sekunde an, ein Wert
## zur falschen Sekunde wäre geschätzt; der Nachweis schätzt nie). Fehlt die Fracht-Sicht, bleibt der Bestand 0 und
## `gueltig` unberührt (GDD).
## `fracht_wartend_teu` ist die Summe von [method FrachtLesesicht.linie_wartend] über die eigenen Linien (Besitzer 1,
## aus dem Liniennetz), beide Richtungen und alle Häfen der Fracht-Sicht (GDD Regel 3: „auf den eigenen Linien“).
## `wartezeit_kai_s` liest [method SchiffeLesesicht.wartezeit_kai_s] zur Laufzeit der Sicht.
static func messwerte_lesen(sichten: LesesichtRegister, t_s: int) -> Messwerte:
	var m: Messwerte = Messwerte.new()
	m.t_s = t_s
	var wirtschaft: WirtschaftLesesicht = sichten.sicht(SCHLUESSEL_WIRTSCHAFT) as WirtschaftLesesicht
	if wirtschaft == null:
		m.gueltig = false
		m.teu_gueltig = false
	else:
		m.erloes = wirtschaft.wert_kumuliert(WirtschaftLesesicht.ART_ERLOES, t_s)
		m.betriebskosten = wirtschaft.wert_kumuliert(WirtschaftLesesicht.ART_BETRIEB, t_s)
		m.teu_abgeliefert = wirtschaft.wert_kumuliert(WirtschaftLesesicht.ART_TEU, t_s)
		m.gueltig = wirtschaft.wert_gueltig(WirtschaftLesesicht.ART_ERLOES, t_s) \
				and wirtschaft.wert_gueltig(WirtschaftLesesicht.ART_BETRIEB, t_s)
		m.teu_gueltig = wirtschaft.wert_gueltig(WirtschaftLesesicht.ART_TEU, t_s)
	var schiffe: SchiffeLesesicht = sichten.sicht(SCHLUESSEL_SCHIFFE) as SchiffeLesesicht
	if schiffe == null:
		m.wartezeit_zur_sekunde = false
	else:
		m.wartezeit_kai_s = schiffe.wartezeit_kai_s(BESITZER)
		m.wartezeit_zur_sekunde = schiffe.gueltig_ab_s == t_s
	if not m.wartezeit_zur_sekunde:
		m.gueltig = false
	var fracht: FrachtLesesicht = sichten.sicht(SCHLUESSEL_FRACHT) as FrachtLesesicht
	var netz: LiniennetzLesesicht = sichten.sicht(SCHLUESSEL_LINIENNETZ) as LiniennetzLesesicht
	if fracht != null and netz != null:
		var haefen: Array[int] = fracht.haefen()
		for linie: LiniennetzLesesicht.LinienSicht in netz.linien():
			if linie.besitzer != BESITZER:
				continue
			for richtung: int in RICHTUNGEN:
				for hafen: int in haefen:
					m.fracht_wartend_teu += fracht.linie_wartend(linie.quelle, richtung, hafen)
	return m
