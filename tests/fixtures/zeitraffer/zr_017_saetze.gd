## Datensätze für die Querschnittstests der Zeitraffer-Story 017 (ZR AC-27, AC-33, AC-36): eine Welt mit 10 Besuchen,
## je Besuch ein Nachweis-Fenster, dazu eine Woche Logbuch mit allen Eintragsarten. Nur Testgerüst, kein Spielcode.
extends RefCounted

const TAG: int = 86400
const STUNDE: int = 3600
## Zahl der Besuche (AC-33: „eine Welt mit 10 Besuchen“).
const BESUCHE: int = 10
## Tage im Logbuch (Regel 16, „letzte 7 Tage“).
const TAGE: int = 7
## Weltzeit „jetzt“ für HEUTE/GESTERN.
const JETZT_S: int = TAGE * TAG + 8 * STUNDE
## Montag 19:40 Weltzeit (`neu_ab_s` der Rückkehr).
const KOPF_T_S: int = 4 * 86400 + 19 * 3600 + 40 * 60
## 14 h Abwesenheit.
const ABW_S: int = 14 * 3600
## Abstand der Rückkehr-Einträge in s.
const SCHRITT_S: int = 600


## Daten einer fertigen Ergebniskarte.
static func karte() -> Ergebniskarte.Daten:
	var d: Ergebniskarte.Daten = Ergebniskarte.Daten.new()
	d.stufe = 2
	d.stufe_text = "Plus · mittel"
	d.vergleich_text = "wie prognostiziert"
	d.satz = "Linie Nord · Takt 8 h"
	d.betrag_text = "+6 300,00 Geld"
	return d


## Eine Logbuch-Zeile.
static func zeile(zeit: int, art: int, a: int, b: int) -> LogbuchListe.Eintrag:
	var e: LogbuchListe.Eintrag = LogbuchListe.Eintrag.new()
	e.zeile = LogbuchQuelle.Zeile.new(zeit, art, a, b)
	return e


## Logbuch einer Woche: Hinweis zuerst, dann je Tag Abrechnungen, KI und die drei Ereignis-Phasen, chronologisch.
static func logbuch_verlauf() -> Array[LogbuchListe.Eintrag]:
	var v: Array[LogbuchListe.Eintrag] = []
	var hinweis: LogbuchListe.Eintrag = LogbuchListe.Eintrag.new()
	hinweis.text_schluessel = LogbuchListe.HINWEIS_NICHT_GEHALTEN
	v.append(hinweis)
	for tag: int in TAGE:
		var t0: int = tag * TAG
		v.append(zeile(t0 + 6 * STUNDE, LogbuchUebernahme.ART_ABRECHNUNG, 0, (90000 + tag * 1250) * 100))
		v.append(zeile(t0 + 7 * STUNDE, LogbuchUebernahme.ART_KI, 2,
				(LogbuchUebernahme.KI_REGION_ERSCHLIESSEN << 48) | 5))
		v.append(zeile(t0 + 8 * STUNDE, LogbuchUebernahme.ART_KI, 2,
				(LogbuchUebernahme.KI_LINIE_KAUFEN << 48) | (11 << 24) | 12))
		v.append(zeile(t0 + 10 * STUNDE, LogbuchUebernahme.ART_EREIGNIS, LogbuchUebernahme.PHASE_ANGEKUENDIGT, 7))
		v.append(zeile(t0 + 11 * STUNDE, LogbuchUebernahme.ART_EREIGNIS, LogbuchUebernahme.PHASE_BEGONNEN, 7))
		v.append(zeile(t0 + 15 * STUNDE, LogbuchUebernahme.ART_EREIGNIS, LogbuchUebernahme.PHASE_BEENDET, 8))
		v.append(zeile(t0 + 18 * STUNDE, LogbuchUebernahme.ART_ABRECHNUNG, 0, (-12300 + tag * 100) * 100))
	return v


## Ein Nachweis-Fenster je Besuch für das Logbuch (`{daten, beginn_s, bezug}`).
static func logbuch_fenster() -> Array:
	var f: Array = []
	for i: int in BESUCHE:
		f.append({"daten": karte(), "beginn_s": i * (TAGE * TAG / BESUCHE) + 9 * STUNDE, "bezug": i + 1})
	return f


## Ein Nachweis-Fenster je Besuch für das Halbblatt (`{daten, rechnet}`); das erste rechnet noch.
static func halbblatt_fenster() -> Array:
	var f: Array = [{"daten": null, "rechnet": true}]
	for i: int in BESUCHE - 1:
		f.append({"daten": karte(), "rechnet": false})
	return f


## [param n] VERLAUF-Einträge der Rückkehr im Abstand [constant SCHRITT_S], Arten im Wechsel.
static func halbblatt_verlauf(n: int) -> Array[LogbuchListe.Eintrag]:
	var v: Array[LogbuchListe.Eintrag] = []
	var arten: Array[int] = [LogbuchUebernahme.ART_ABRECHNUNG, LogbuchUebernahme.ART_KI, LogbuchUebernahme.ART_EREIGNIS]
	for i: int in n:
		v.append(zeile(KOPF_T_S + (i + 1) * SCHRITT_S, arten[i % arten.size()], 0, i))
	return v
