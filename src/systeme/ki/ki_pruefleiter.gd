## Prüfleiter S1 bis S8 der KI (Story ki/006, GDD Regel 5; ADR-0005 §7).
##
## Der Zug geht die Stufen in Reihenfolge durch. Greift eine Stufe, baut sie ihr Kommando, ruft bei Käufen
## [method InvestitionenLesesicht.kauf_vorpruefen] und dann [method KommandoPort.kommando_pruefen]. Besteht beides,
## liefert [method laufen] das Kommando (Besitzer der KI, Eingriffs-ID 0) und der Zug endet; sonst geht er weiter.
## Im Dispo (`kasse` < 0 oder Zustand Im Dispo) greifen nur S1, S2 und S5. Gefüllt sind S1 bis S8: S1 (Zuteilen), S2 (Grundsatz), S3 (Kai), S4 (Schiff), S5 (Takt), S6 (Linie), S7 (Region), S8 (Kredit). Die Leiter sendet nichts selbst.
## Nutzdaten nach Vertrag von Investitionen als Wörterbuch (ADR-0005 §8: keine Klasse eines anderen Systems).
class_name KiPruefleiter
extends RefCounted

## Kommandoart `region_erschliessen` und Nutzdatenschlüssel der Region (Vertrag von Investitionen und Netzstile).
const ART_REGION_ERSCHLIESSEN: StringName = &"region_erschliessen"
const NUTZ_REGION: String = "region"
## Kommandoart `schiffszahl_setzen` und ihre Nutzdatenschlüssel (Vertrag von Schiffe und Reisen).
const ART_SCHIFFSZAHL_SETZEN: StringName = &"schiffszahl_setzen"
const NUTZ_LINIE: String = "linie"
const NUTZ_SOLL: String = "soll"
## Kommandoart `schiff_kaufen`, Nutzdatenschlüssel und die Anforderung eines neuen Stammobjekts (Vertrag von Investitionen
## und Kern: genau eines, sonst vergibt der Kern keine `quelle`).
const ART_SCHIFF_KAUFEN: StringName = &"schiff_kaufen"
const NUTZ_HAFEN: String = "hafen"
const NUTZ_KLASSE: String = "klasse"
const NUTZ_STAMM_NEU: String = "stammobjekte_neu"
## Kommandoart `linie_kaufen` und ihre Nutzdatenschlüssel (Vertrag von Investitionen): Hafenfolge, Taktstufe und der
## Kaufpreis der Linie, den der Sender kennt; dazu [constant NUTZ_STAMM_NEU].
const ART_LINIE_KAUFEN: StringName = &"linie_kaufen"
const NUTZ_HAEFEN: String = "haefen"
const NUTZ_STUFE: String = "stufe"
const NUTZ_KAUFPREIS: String = "kaufpreis"
## Kommandoart `kredit_aufnehmen` und ihr Nutzdatenschlüssel (Vertrag der Wirtschaft): der Betrag in der kleinsten Einheit.
const ART_KREDIT_AUFNEHMEN: StringName = &"kredit_aufnehmen"
const NUTZ_BETRAG: String = "betrag"
## Kommandoart `takt_setzen` und ihre Nutzdatenschlüssel `linie`, `stufe` (Vertrag des Liniennetzes).
const ART_TAKT_SETZEN: StringName = &"takt_setzen"
## Kommandoart `kai_kaufen`; Schlüssel `hafen`, `zahl` (neue absolute Kaizahl), `kaufpreis` (Vertrag von Investitionen).
const ART_KAI_KAUFEN: StringName = &"kai_kaufen"
const NUTZ_ZAHL: String = "zahl"
## Kommandoart `grundsatz_setzen` und Schlüssel `fach`, `wahl` (Vertrag von Engpass und Grundsätze).
const ART_GRUNDSATZ_SETZEN: StringName = &"grundsatz_setzen"
const NUTZ_FACH: String = "fach"
const NUTZ_WAHL: String = "wahl"
## Fächer und Wahlen der Grundsätze.
const FACH_BEI_STAU: StringName = &"bei_stau"
const FACH_BEIM_LADEN: StringName = &"beim_laden"
const WAHL_VOLL_LADEN: StringName = &"voll_laden"
const WAHL_KURZ_LADEN: StringName = &"kurz_laden"
const WAHL_AELTESTE: StringName = &"aelteste"
const WAHL_DIREKT: StringName = &"direkt"
## Fehlaufruf: Kapazität der Bezugsklasse einer Linie fehlt in den Weltdaten (S5).
const FEHLER_KAPAZITAET: StringName = &"ki_kapazitaet_fehlt"
## Fehlaufruf: Zu einem Hafen der Engpassliste fehlt die Kaizahl im Lagebild (S2, S3).
const FEHLER_KAIS: StringName = &"ki_kais_fehlen"
## Aufrufnamen für den Beobachter.
const AUFRUF_KAUF_VORPRUEFEN: StringName = &"kauf_vorpruefen"
const AUFRUF_KOMMANDO_PRUEFEN: StringName = &"kommando_pruefen"
## Höchstzahl von `kauf_vorpruefen` je Zug (GDD Regel 5).
const VORPRUEFEN_MAX: int = 4
## Höchstzahl von `kommando_pruefen` je Zug (TR-ki-004): je ein Aufruf in S1, S2, S5 und S8 und einer je Kauf (höchstens
## [constant VORPRUEFEN_MAX]); darüber liefert [method pruefen] null, ohne den Port zu fragen.
const PRUEFEN_MAX: int = 8
## Fehlaufruf: Schiffsklasse der eigenen Flotte unlesbar oder nicht in den Weltdaten.
const FEHLER_KLASSE: StringName = &"ki_schiffsklasse_ungueltig"
## Fehlaufruf: Zu der Klasse, die S4 oder S6 wählt, gibt es keinen Schiffspreis im Lagebild.
const FEHLER_PREIS: StringName = &"ki_schiffspreis_fehlt"
## `reserve` meldet [constant RESERVE_UNGUELTIG], wenn eine Klasse der Flotte nicht lesbar ist.
const RESERVE_UNGUELTIG: int = -1

## Test-Seam, kein Zustand: hört jeden Aufruf `(name, argumente)`.
var beobachter: Callable = Callable()
## Fehlaufruf `(art, schluessel)`, etwa [method Fachsystem.fehler_melden]; ungültig: keine Meldung.
var fehler: Callable = Callable()
## Der erste Kauf des Zugs, dessen Bedingung bis auf Kasse plus Reserve wahr war (für S8, story-009); sonst null.
var erster_kassenmangel: Kommando = null
## `preis_k + ki_reserve` des Kaufs in [member erster_kassenmangel] (Bedarf an Kasse); sonst 0.
var kassenmangel_bedarf: int = 0
## Höchstzahl eigener Linien (`linien_max` des Liniennetzes) und Taktstufe einer neuen Linie (`start_takt_stufe` von
## Investitionen); der Host reicht beide über [method linienregeln_setzen] herein. 0 als `linien_max`: S6 greift nie.
var linien_max: int = 0
var start_takt_stufe: int = 0
## `kais_max` (Investitionen und Netzstile, Regel 13); der Host reicht ihn über [method kaisregel_setzen] herein. 0: S3 greift nie.
var kais_max: int = 0

var _welt: WeltLeser
var _regeldaten: KiRegeldaten
var _register: LesesichtRegister
var _port: KommandoPort
# Sicht für `kauf_vorpruefen`, die der Zug schon las; null: die Leiter liest sie aus dem Register.
var _investitionen: InvestitionenLesesicht
var _vorpruefungen: int = 0
var _pruefungen: int = 0
# Wahr, wenn S6 in diesem Zug ein Ziel fand (auch ohne Kauf): dann greift S7 nicht (GDD Regel 6, kein Rückfall).
var _s6_hatte_ziel: bool = false


func _init(welt: WeltLeser, regeldaten: KiRegeldaten, register: LesesichtRegister, port: KommandoPort) -> void:
	_welt = welt
	_regeldaten = regeldaten
	_register = register
	_port = port


## Geht die Stufen durch und liefert das angenommene Kommando; null heißt Ruhe. [param zeit] ist der Zeitstempel.
func laufen(lage: KiLage, zeit: int) -> Kommando:
	erster_kassenmangel = null
	kassenmangel_bedarf = 0
	_vorpruefungen = 0
	_pruefungen = 0
	_s6_hatte_ziel = false
	if _welt == null or _regeldaten == null:
		return null
	var k: Kommando = _s1_zuteilen(lage, zeit)
	if k != null:
		return k
	k = _s2_grundsatz(lage, zeit)
	if k != null:
		return k
	# Im Dispo greifen nur S1, S2 und S5; Kauf (S3, S4, S6, S7) und Kredit (S8) sind gesperrt (GDD Regel 10).
	if lage.im_dispo:
		return _s5_takt(lage, zeit)
	k = _s3_kai(lage, zeit)
	if k != null:
		return k
	k = _s4_schiff(lage, zeit)
	if k != null:
		return k
	k = _s5_takt(lage, zeit)
	if k != null:
		return k
	k = _s6_linie(lage, zeit)
	if k != null:
		return k
	# Hatte S6 ein Ziel, das nicht gekauft wurde, folgt S8 und nicht S7.
	if not _s6_hatte_ziel:
		k = _s7_region(lage, zeit)
		if k != null:
			return k
	return _s8_kredit(lage, zeit)


## Setzt `linien_max` und die Taktstufe einer neuen Linie (Regeldaten anderer Systeme, vom Host als Zahlen gereicht).
func linienregeln_setzen(linien_max_: int, start_takt_stufe_: int) -> void:
	linien_max = linien_max_
	start_takt_stufe = start_takt_stufe_


## Setzt `kais_max` (Regeldaten von Investitionen, vom Host als Zahl gereicht).
func kaisregel_setzen(kais_max_: int) -> void:
	kais_max = kais_max_


## Reicht die Lesesicht von Investitionen herein, die derselbe Zug für das Lagebild las; sie gilt nur für diesen Zug.
func investitionen_setzen(investitionen: InvestitionenLesesicht) -> void:
	_investitionen = investitionen


## `ki_reserve` der Flotte vor dem Kauf; [constant RESERVE_UNGUELTIG], wenn eine Klasse unlesbar ist (Meldung über [member fehler]).
func reserve(lage: KiLage) -> int:
	var flotte: Dictionary = {}
	var kosten: Dictionary = {}
	for s: KiLage.SchiffLage in lage.schiffe:
		var name: String = String(s.klasse)
		var klasse: int = name.to_int()
		if not name.is_valid_int() or not _welt.hat_kennung(WeltLeser.ART_KLASSE, klasse):
			if fehler.is_valid():
				fehler.call(FEHLER_KLASSE, s.quelle)
			return RESERVE_UNGUELTIG
		flotte[klasse] = (flotte.get(klasse, 0) as int) + 1
		kosten[klasse] = _welt.betriebskosten_tag(klasse)
	return KiFormeln.ki_reserve(_regeldaten.reserve_tage(), flotte, kosten)


## Hub nach Regel 6: Hafen mit den meisten eigenen Linien, bei Gleichstand der Heimathafen, dann die kleinere Kennung.
## Ohne Linien der Heimathafen.
func hub(lage: KiLage) -> int:
	var heimat: int = _heimathafen(lage)
	var zahl: Dictionary = {}
	for l: KiLage.LinieLage in lage.linien:
		var einmal: Dictionary = {}
		for h: int in l.haefen:
			if einmal.has(h):
				continue
			einmal[h] = true
			zahl[h] = (zahl.get(h, 0) as int) + 1
	var bester: int = heimat
	var beste_zahl: int = zahl.get(heimat, 0)
	for h: int in zahl:
		var n: int = zahl[h]
		if n > beste_zahl or (n == beste_zahl and bester != heimat and (h == heimat or h < bester)):
			bester = h
			beste_zahl = n
	return bester


## Region für S7: kürzester Abstand ihres nächsten Hafens zum Hub, die Heimatregion des Spielers zuletzt, dann die
## kleinere Kennung; 0, wenn keine Region mehr zu erschließen ist.
func s7_region(lage: KiLage) -> int:
	var hub_hafen: int = hub(lage)
	var beste: int = 0
	var beste_abstand: int = 0
	var beste_spieler: bool = false
	for region: int in _welt.regionen():
		if lage.regionen.has(region):
			continue
		var abstand: int = -1
		for h: int in _welt.haefen():
			if _welt.feld(WeltLeser.ART_HAFEN, h, &"region_id") != region:
				continue
			if h != hub_hafen and not _welt.hat_distanz(hub_hafen, h):
				continue
			var d: int = 0 if h == hub_hafen else _welt.distanz(hub_hafen, h)
			if abstand < 0 or d < abstand:
				abstand = d
		if abstand < 0:
			continue
		var spieler: bool = region == lage.heimatregion_spieler
		var besser: bool = beste == 0
		if not besser:
			if spieler != beste_spieler:
				besser = beste_spieler
			elif abstand != beste_abstand:
				besser = abstand < beste_abstand
			else:
				besser = region < beste
		if besser:
			beste = region
			beste_abstand = abstand
			beste_spieler = spieler
	return beste


## Unzugeteilte Schiffe der KI (ohne ausscheidende).
func frei(lage: KiLage) -> int:
	var n: int = 0
	for s: KiLage.SchiffLage in lage.schiffe:
		if s.linie == KiLage.KEINE_LINIE and not s.ausscheidend:
			n += 1
	return n


## Linie mit dem größten Fehlbestand, bei Gleichstand die kleinere `quelle`; null, wenn keine Linie einen hat.
func fehlbestand_linie(lage: KiLage) -> KiLage.LinieLage:
	var beste: KiLage.LinieLage = null
	var bester_fehl: int = 0
	for l: KiLage.LinieLage in lage.linien:
		var f: int = KiFormeln.fehlbestand(l.schiffe_bedarf, l.schiffe_zugeteilt)
		if f > bester_fehl or (f == bester_fehl and f > 0 and l.quelle < beste.quelle):
			beste = l
			bester_fehl = f
	return beste


## `laenge_sm(L)`: Summe der Distanzen der Abschnitte der Hafenfolge; -1, wenn die Linie weniger als zwei Häfen hat
## oder ein Abschnitt keine Distanz.
func laenge_sm(linie: KiLage.LinieLage) -> int:
	if linie.haefen.size() < 2:
		return -1
	var summe: int = 0
	for i: int in range(1, linie.haefen.size()):
		var a: int = linie.haefen[i - 1]
		var b: int = linie.haefen[i]
		if not _welt.hat_distanz(a, b):
			return -1
		summe += _welt.distanz(a, b)
	return summe


# S1: freie Schiffe und eine Linie mit Fehlbestand; `schiffszahl_setzen(linie, ki_soll)`. Kein Kauf, keine Vorprüfung.
func _s1_zuteilen(lage: KiLage, zeit: int) -> Kommando:
	var frei_zahl: int = frei(lage)
	if frei_zahl <= 0:
		return null
	var linie: KiLage.LinieLage = fehlbestand_linie(lage)
	if linie == null:
		return null
	var fehl: int = KiFormeln.fehlbestand(linie.schiffe_bedarf, linie.schiffe_zugeteilt)
	var k: Kommando = _kommando(lage, zeit, ART_SCHIFFSZAHL_SETZEN, {
		NUTZ_LINIE: linie.quelle, NUTZ_SOLL: KiFormeln.ki_soll(linie.schiffe_zugeteilt, frei_zahl, fehl)})
	if _port == null:
		return null
	var e: PruefErgebnis = pruefen(k)
	return k if e != null and e.angenommen else null


# S2: Grundsätze nach Regel 7. Höchstens ein Fach je Zug, Bei Stau vor Beim Laden; Am Kai bleibt `zuerst_da` (nie angefasst).
# Kein Kauf, keine Vorprüfung.
func _s2_grundsatz(lage: KiLage, zeit: int) -> Kommando:
	if _port == null:
		return null
	var wahl_stau: StringName = _wahl_bei_stau(lage, zeit)
	var fach: StringName = FACH_BEI_STAU
	var wahl: StringName = wahl_stau
	if wahl == &"":
		wahl = _wahl_beim_laden(lage, zeit)
		fach = FACH_BEIM_LADEN
	if wahl == &"":
		return null
	var k: Kommando = _kommando(lage, zeit, ART_GRUNDSATZ_SETZEN, {NUTZ_FACH: fach, NUTZ_WAHL: wahl})
	var e: PruefErgebnis = pruefen(k)
	return k if e != null and e.angenommen else null


# Zielwahl Bei Stau oder leer, wenn das Fach bleibt: `kurz_laden` bei einem Kai-Engpass, den S3 nicht lösen kann; zurück auf
# `voll_laden`, wenn kein Engpass mit Grund Kai mehr steht und die Ruhezeit seit der letzten Änderung vorbei ist.
func _wahl_bei_stau(lage: KiLage, zeit: int) -> StringName:
	if _kai_engpass_unloesbar(lage):
		return WAHL_KURZ_LADEN if lage.grundsatz_bei_stau != WAHL_KURZ_LADEN else &""
	if lage.grundsatz_bei_stau != WAHL_VOLL_LADEN and not _hat_grund(lage, KiLage.GRUND_KAI) \
			and KiFormeln.ruhe_vorbei(zeit, lage.seit_bei_stau, _regeldaten.ruhe_s()):
		return WAHL_VOLL_LADEN
	return &""


# Zielwahl Beim Laden: `direkt` bei einem Engpass mit Grund Umstieg; zurück auf `aelteste` nach der Ruhezeit ohne Ursache.
func _wahl_beim_laden(lage: KiLage, zeit: int) -> StringName:
	if _hat_grund(lage, KiLage.GRUND_UMSTIEG):
		return WAHL_DIREKT if lage.grundsatz_beim_laden != WAHL_DIREKT else &""
	if lage.grundsatz_beim_laden != WAHL_AELTESTE \
			and KiFormeln.ruhe_vorbei(zeit, lage.seit_beim_laden, _regeldaten.ruhe_s()):
		return WAHL_AELTESTE
	return &""


func _hat_grund(lage: KiLage, grund: int) -> bool:
	for e: KiLage.EngpassLage in lage.engpaesse:
		if e.gruende.has(grund):
			return true
	return false


# Ob die KI einen Kai-Engpass hat, den S3 nicht lösen kann: `kais_max` erreicht oder die Kasse zu klein (kein Konto: nein).
func _kai_engpass_unloesbar(lage: KiLage) -> bool:
	if kais_max <= 0:
		return false
	var ziel: KiLage.EngpassLage = _s3_ziel(lage, false)
	for e: KiLage.EngpassLage in lage.engpaesse:
		if e.gruende.has(KiLage.GRUND_KAI) and lage.kais.has(e.hafen) and lage.kais[e.hafen] >= kais_max:
			return true
	if ziel == null or not lage.hat_konto or lage.preis_kai == KiLage.KEIN_PREIS:
		return false
	var reserve_wert: int = reserve(lage)
	if reserve_wert == RESERVE_UNGUELTIG:
		return false
	return lage.kasse < lage.preis_kai + reserve_wert


# Schwerster Engpass mit Grund Kai und `kais < kais_max`, bei gleicher Schwere die kleinere Hafenkennung; null, wenn keiner.
# Eine fehlende Kaizahl meldet nur S3 ([param melden]), damit der Fehlaufruf je Zug einmal fällt.
func _s3_ziel(lage: KiLage, melden: bool) -> KiLage.EngpassLage:
	if kais_max <= 0:
		return null
	var bester: KiLage.EngpassLage = null
	for e: KiLage.EngpassLage in lage.engpaesse:
		if not e.gruende.has(KiLage.GRUND_KAI):
			continue
		if not lage.kais.has(e.hafen):
			if melden and fehler.is_valid():
				fehler.call(FEHLER_KAIS, e.hafen)
			continue
		if lage.kais[e.hafen] >= kais_max:
			continue
		if bester == null or e.schwere_pm > bester.schwere_pm or (e.schwere_pm == bester.schwere_pm and e.hafen < bester.hafen):
			bester = e
	return bester


# S3: `kai_kaufen(hafen, kais + 1)` beim schwersten lösbaren Kai-Engpass, wenn `kasse` ≥ `kai_preis` + `ki_reserve`.
func _s3_kai(lage: KiLage, zeit: int) -> Kommando:
	var ziel: KiLage.EngpassLage = _s3_ziel(lage, true)
	if ziel == null or lage.preis_kai == KiLage.KEIN_PREIS:
		return null
	var k: Kommando = _kommando(lage, zeit, ART_KAI_KAUFEN, {
		NUTZ_HAFEN: ziel.hafen, NUTZ_ZAHL: (lage.kais[ziel.hafen] as int) + 1, NUTZ_KAUFPREIS: lage.preis_kai})
	var reserve_wert: int = reserve(lage)
	if reserve_wert == RESERVE_UNGUELTIG:
		return null
	if not lage.hat_konto:
		return null
	if lage.kasse < lage.preis_kai + reserve_wert:
		_kassenmangel_merken(k, lage.preis_kai + reserve_wert)
		return null
	return k if _angenommen(k) else null


# S5: Linie in der Lage `im_takt` mit mindestens `ki_last_teu` wartenden TEU in einer Richtung und einer dichteren Stufe:
# `takt_setzen(linie, stufe + 1)`; die meisten TEU gewinnen, dann die kleinere `quelle`. Kein Kauf, keine Vorprüfung.
func _s5_takt(lage: KiLage, zeit: int) -> Kommando:
	if _port == null:
		return null
	var beste: KiLage.LinieLage = null
	var beste_teu: int = 0
	for l: KiLage.LinieLage in lage.linien:
		if l.lage != KiLage.LAGE_IM_TAKT or l.takt_stufe < 0 or l.takt_stufe + 1 >= l.stufenzahl:
			continue
		var laenge: int = laenge_sm(l)
		if laenge < 0:
			continue
		var klasse: int = KiFormeln.ki_klasse(laenge, _regeldaten.hochsee_sm())
		var kapazitaet: int = _welt.feld(WeltLeser.ART_KLASSE, klasse, &"kapazitaet")
		if kapazitaet <= 0:
			if fehler.is_valid():
				fehler.call(FEHLER_KAPAZITAET, klasse)
			continue
		var teu: int = maxi(l.wartend_hin, l.wartend_zurueck)
		if teu < KiFormeln.ki_last_teu(kapazitaet, _regeldaten.last_pm()):
			continue
		if beste == null or teu > beste_teu or (teu == beste_teu and l.quelle < beste.quelle):
			beste = l
			beste_teu = teu
	if beste == null:
		return null
	var k: Kommando = _kommando(lage, zeit, ART_TAKT_SETZEN, {NUTZ_LINIE: beste.quelle, NUTZ_STUFE: beste.takt_stufe + 1})
	var e: PruefErgebnis = pruefen(k)
	return k if e != null and e.angenommen else null


# S4: Fehlbestand und kein Schiff frei; `schiff_kaufen(erster Hafen, Klasse)`, wenn `kasse` ≥ Kaufpreis + `ki_reserve`.
func _s4_schiff(lage: KiLage, zeit: int) -> Kommando:
	if frei(lage) > 0:
		return null
	var linie: KiLage.LinieLage = fehlbestand_linie(lage)
	if linie == null or linie.haefen.is_empty():
		return null
	var laenge: int = laenge_sm(linie)
	if laenge < 0:
		return null
	var klasse: int = KiFormeln.ki_klasse(laenge, _regeldaten.hochsee_sm())
	if not lage.preis_schiff.has(klasse) or lage.preis_schiff[klasse] == KiLage.KEIN_PREIS:
		if fehler.is_valid():
			fehler.call(FEHLER_PREIS, klasse)
		return null
	var k: Kommando = _kommando(lage, zeit, ART_SCHIFF_KAUFEN, {
		NUTZ_HAFEN: linie.haefen[0], NUTZ_KLASSE: klasse, NUTZ_STAMM_NEU: 1})
	var reserve_wert: int = reserve(lage)
	if reserve_wert == RESERVE_UNGUELTIG:
		return null
	if not lage.hat_konto:
		return null
	if lage.kasse < lage.preis_schiff[klasse] + reserve_wert:
		_kassenmangel_merken(k, lage.preis_schiff[klasse] + reserve_wert)
		return null
	return k if _angenommen(k) else null


# S6: bestes Ziel nach Regel 6; `linie_kaufen([Hub, Ziel], start_takt_stufe)`, wenn `kasse` ≥ `linie_preis` + `kaufpreis` der
# Klasse + `ki_reserve`. Fällt nie auf ein schlechteres Ziel zurück.
func _s6_linie(lage: KiLage, zeit: int) -> Kommando:
	if lage.linien.size() >= linien_max:
		return null
	var hub_hafen: int = hub(lage)
	var ziel: int = s6_ziel(lage, hub_hafen)
	if ziel == 0:
		return null
	_s6_hatte_ziel = true
	if lage.preis_linie == KiLage.KEIN_PREIS:
		return null
	var klasse: int = KiFormeln.ki_klasse(_welt.distanz(hub_hafen, ziel), _regeldaten.hochsee_sm())
	if not lage.preis_schiff.has(klasse) or lage.preis_schiff[klasse] == KiLage.KEIN_PREIS:
		if fehler.is_valid():
			fehler.call(FEHLER_PREIS, klasse)
		return null
	var haefen: Array[int] = [hub_hafen, ziel]
	var k: Kommando = _kommando(lage, zeit, ART_LINIE_KAUFEN, {
		NUTZ_HAEFEN: haefen, NUTZ_STUFE: start_takt_stufe, NUTZ_KAUFPREIS: lage.preis_linie, NUTZ_STAMM_NEU: 1})
	var reserve_wert: int = reserve(lage)
	if reserve_wert == RESERVE_UNGUELTIG:
		return null
	if not lage.hat_konto:
		return null
	if lage.kasse < lage.preis_linie + lage.preis_schiff[klasse] + reserve_wert:
		_kassenmangel_merken(k, lage.preis_linie + lage.preis_schiff[klasse] + reserve_wert)
		return null
	return k if _angenommen(k) else null


## Ziel von S6 für [param hub_hafen]: größtes `offen`, dann die kürzere Distanz, dann die kleinere Kennung; 0, wenn keines
## infrage kommt (Hafen in erschlossener Region, ohne eigene Linie [Hub, Ziel] in einer Richtung, `offen` ≥ `ki_schwelle_teu`).
func s6_ziel(lage: KiLage, hub_hafen: int) -> int:
	var bestes: int = 0
	var bestes_offen: int = 0
	var beste_distanz: int = 0
	for z: int in _welt.haefen():
		if z == hub_hafen or not _welt.hat_distanz(hub_hafen, z):
			continue
		if not lage.regionen.has(_welt.feld(WeltLeser.ART_HAFEN, z, &"region_id")):
			continue
		if _hat_linie(lage, hub_hafen, z):
			continue
		var offen: int = KiFormeln.offen(lage.welt_wartend(z, hub_hafen), lage.welt_wartend(hub_hafen, z))
		if offen < _regeldaten.schwelle_teu():
			continue
		var d: int = _welt.distanz(hub_hafen, z)
		var besser: bool = bestes == 0 or offen > bestes_offen
		if not besser and offen == bestes_offen:
			besser = d < beste_distanz or (d == beste_distanz and z < bestes)
		if besser:
			bestes = z
			bestes_offen = offen
			beste_distanz = d
	return bestes


# Ob die KI eine Linie genau mit den Häfen [a, b] oder [b, a] hat.
func _hat_linie(lage: KiLage, a: int, b: int) -> bool:
	for l: KiLage.LinieLage in lage.linien:
		if l.haefen.size() == 2 and ((l.haefen[0] == a and l.haefen[1] == b) or (l.haefen[0] == b and l.haefen[1] == a)):
			return true
	return false


func _kommando(lage: KiLage, zeit: int, art: StringName, nutzdaten: Dictionary) -> Kommando:
	var k: Kommando = Kommando.new()
	k.zeitstempel = zeit
	k.besitzer = lage.besitzer
	k.art = art
	k.nutzdaten = nutzdaten
	k.eingriff_id = 0
	return k


func _s7_region(lage: KiLage, zeit: int) -> Kommando:
	if lage.preis_naechste_region == InvestitionenLesesicht.KEIN_PREIS:
		return null
	var region: int = s7_region(lage)
	if region == 0:
		return null
	var k: Kommando = Kommando.new()
	k.zeitstempel = zeit
	k.besitzer = lage.besitzer
	k.art = ART_REGION_ERSCHLIESSEN
	k.nutzdaten = {NUTZ_REGION: region}
	k.eingriff_id = 0
	var reserve_wert: int = reserve(lage)
	if reserve_wert == RESERVE_UNGUELTIG:
		return null
	if not lage.hat_konto:
		return null
	if lage.kasse < lage.preis_naechste_region + reserve_wert:
		_kassenmangel_merken(k, lage.preis_naechste_region + reserve_wert)
		return null
	return k if _angenommen(k) else null


# Merkt den ersten Kauf, der nur an Kasse plus Reserve scheiterte, samt Bedarf `preis_k + ki_reserve` (für S8).
func _kassenmangel_merken(k: Kommando, bedarf: int) -> void:
	if erster_kassenmangel == null:
		erster_kassenmangel = k
		kassenmangel_bedarf = bedarf


# S8: `kredit_aufnehmen(lücke)` für den ersten Kauf mit Kassenmangel, wenn das Konto gedeckt ist und der freie Rahmen die
# ganze Lücke deckt. Kein Teilkredit, kein Tilgen; der Kauf selbst kommt im nächsten Zug. Keine Vorprüfung (kein Kauf).
func _s8_kredit(lage: KiLage, zeit: int) -> Kommando:
	if erster_kassenmangel == null or not lage.hat_konto or lage.im_dispo or _port == null:
		return null
	var luecke: int = KiFormeln.kredit_luecke(kassenmangel_bedarf, lage.kasse)
	if not KiFormeln.kredit_greift(lage.kasse, luecke, KiFormeln.frei_rahmen(lage.kreditrahmen, lage.schuld)):
		return null
	var k: Kommando = _kommando(lage, zeit, ART_KREDIT_AUFNEHMEN, {NUTZ_BETRAG: luecke})
	var e: PruefErgebnis = pruefen(k)
	return k if e != null and e.angenommen else null


# Käufe: `kauf_vorpruefen`, dann `kommando_pruefen`; beides muss bestehen.
func _angenommen(k: Kommando) -> bool:
	# Ohne Investitionen-Sicht gibt es keine Vorprüfung: Der Zug bleibt in Ruhe (nie ein Kauf ohne `kauf_vorpruefen`).
	var sicht: InvestitionenLesesicht = _investitionen
	if sicht == null and _register != null:
		sicht = _register.sicht(&"investitionen") as InvestitionenLesesicht
	if sicht == null or _vorpruefungen >= VORPRUEFEN_MAX:
		return false
	_vorpruefungen += 1
	_melden(AUFRUF_KAUF_VORPRUEFEN, [k.art])
	if sicht.kauf_vorpruefen(k.besitzer, k) != InvestitionenLesesicht.GRUND_OK:
		return false
	if _port == null:
		return false
	var e: PruefErgebnis = pruefen(k)
	return e != null and e.angenommen


## Fragt den Port `kommando_pruefen` und meldet den Aufruf; null ohne Port oder nach [constant PRUEFEN_MAX] Aufrufen im Zug.
func pruefen(k: Kommando) -> PruefErgebnis:
	if _port == null or _pruefungen >= PRUEFEN_MAX:
		return null
	_pruefungen += 1
	_melden(AUFRUF_KOMMANDO_PRUEFEN, [k.art])
	return _port.kommando_pruefen(k)


func _melden(name: StringName, argumente: Array) -> void:
	if beobachter.is_valid():
		beobachter.call(name, argumente)


# Heimathafen des Besitzers (Regeldaten); liegt er in der Heimatregion des Spielers, der Ersatzhafen.
func _heimathafen(lage: KiLage) -> int:
	var h: int = _regeldaten.heimathaefen().get(lage.besitzer, 0)
	if h >= 1 and lage.heimatregion_spieler != 0 and _regeldaten.heimathafen_ersatz() >= 1 \
			and _welt.feld(WeltLeser.ART_HAFEN, h, &"region_id") == lage.heimatregion_spieler:
		return _regeldaten.heimathafen_ersatz()
	return h
