## Satz, Gründe und Zusätze eines Nachweis-Eintrags als Text (Nachweis Story 016, GDD nachweis.md Regeln 9, 12 und 14, UI
## Requirements „Satz“, „Sonderbausteine“, „Nicht ermittelt“, „Zahlen- und Zeitformat“; ADR-0007).
## Reiner Formatierer ohne Zustand und ohne Kern: Er liest einen [NachweisEintrag] nur lesend und rechnet mit Ganzzahlen
## ([Festkomma.rund_div], kein Fließkomma). Alle Texte stehen in `assets/data/darstellung/nachweis_texte.json` (Schlüssel
## `nachweis.*`) und werden von außen als Zeichenkette gereicht ([method aus_text]); die Klasse liest keine Datei. Fehlt ein
## Pflichtschlüssel, bleibt [method aus_text] bei `null`; es gibt keinen stillen Ersatztext.
## Namen (Linie, Hafen, Grundsatz) und Umläufe kennt der Nachweis nicht; der Aufrufer reicht sie als Text bzw. Sekunden.
class_name NachweisSatz
extends RefCounted

## Kommandoart `takt_setzen`.
const ART_TAKT: StringName = &"takt_setzen"
## Kommandoart `schiffszahl_setzen`.
const ART_SCHIFFSZAHL: StringName = &"schiffszahl_setzen"
## Kommandoart `grundsatz_setzen`.
const ART_GRUNDSATZ: StringName = &"grundsatz_setzen"
## Kommandoart `linie_kaufen`.
const ART_LINIE_KAUFEN: StringName = &"linie_kaufen"
## Kommandoart `kai_kaufen`.
const ART_KAI_KAUFEN: StringName = &"kai_kaufen"
## Kommandoart `linie_aufloesen`.
const ART_LINIE_AUFLOESEN: StringName = &"linie_aufloesen"

const _SEKUNDEN_JE_STUNDE: int = 3_600
const _SEKUNDEN_JE_MINUTE: int = 60
const _CENT_JE_GELD: int = 100
const _GRUPPE: int = 1_000

const _PFLICHT: Array[String] = [
	"nachweis.satz", "nachweis.satz_ohne_warum", "nachweis.satz_nicht_ermittelt",
	"nachweis.was_takt", "nachweis.was_schiffszahl", "nachweis.was_grundsatz", "nachweis.was_linie_kaufen",
	"nachweis.was_kai_kaufen", "nachweis.was_linie_aufloesen", "nachweis.was_rest",
	"nachweis.warum_teu_mehr", "nachweis.warum_teu_weniger", "nachweis.warum_wartezeit_kuerzer",
	"nachweis.warum_wartezeit_laenger", "nachweis.warum_wartend_weniger", "nachweis.warum_wartend_mehr",
	"nachweis.ruecknahme_erster", "nachweis.ruecknahme_zweiter", "nachweis.ruecknahme_zweiter_ohne_warum", "nachweis.ruecknahme_rest",
	"nachweis.ruecknahme_teu_mehr", "nachweis.ruecknahme_teu_weniger", "nachweis.ruecknahme_wartezeit_kuerzer",
	"nachweis.ruecknahme_wartezeit_laenger", "nachweis.ruecknahme_wartend_weniger", "nachweis.ruecknahme_wartend_mehr",
	"nachweis.rest_satz", "nachweis.rest_dabei", "nachweis.zusammen_zeile",
	"nachweis.stufe_plus", "nachweis.stufe_minus", "nachweis.stufe_klein", "nachweis.stufe_mittel", "nachweis.stufe_gross",
	"nachweis.stufe_pille", "nachweis.stufe_kaum",
	"nachweis.grund_grenze_massnahme", "nachweis.grund_grenze_investition", "nachweis.grund_grenze_rest",
	"nachweis.grund_grenze_ohne_namen", "nachweis.grund_zwischenstand_fehlt", "nachweis.grund_versuche_erschoepft",
	"nachweis.grund_regeldaten_geaendert", "nachweis.grund_wert_ungueltig",
	"nachweis.zusatz_kurzes_fenster", "nachweis.zusatz_fenster_hoechst", "nachweis.zusatz_aufgeloest",
	"nachweis.zusatz_ohne_schiff", "nachweis.einmalig_gezahlt", "nachweis.betrag_in_dauer",
	"nachweis.geld", "nachweis.geld_plus", "nachweis.geld_minus", "nachweis.geld_dezimal", "nachweis.geld_tausender",
	"nachweis.dauer_min", "nachweis.dauer_h", "nachweis.hinweis_verdraengt",
]

var _texte: Dictionary[String, String] = {}
var _fehler: Fehlerzaehler = Fehlerzaehler.new()


## Ergebnis der Prüfung: [member satz] bei Erfolg, sonst `null` und der Grund in [member fehler].
class TextPruefung extends RefCounted:
	## Der Formatierer; `null` bei einem Fehler.
	var satz: NachweisSatz = null
	## Grund des Fehlers: `kein_json`, `kein_text` (ein Eintrag ist kein Text) oder `fehlt:<schluessel>` (Pflichtschlüssel
	## fehlt oder ist leer); leer ohne Fehler.
	var fehler: String = ""


## Prüft die Tabelle [param roh] (JSON, flach Schlüssel -> Text) und nennt bei einem Fehler den Grund.
static func pruefen(roh: String) -> TextPruefung:
	var p: TextPruefung = TextPruefung.new()
	var json: JSON = JSON.new()
	if json.parse(roh) != OK or not (json.data is Dictionary):
		p.fehler = "kein_json"
		return p
	var s: NachweisSatz = NachweisSatz.new()
	for k: Variant in (json.data as Dictionary):
		var wert: Variant = (json.data as Dictionary)[k]
		if not (k is String) or not (wert is String):
			p.fehler = "kein_text"
			return p
		s._texte[k as String] = wert as String
	for k: String in _PFLICHT:
		if s._text(k).strip_edges().is_empty():
			p.fehler = "fehlt:" + k
			return p
	p.satz = s
	return p


## Liest die Tabelle [param roh]; `null` bei einem Fehler (den Grund nennt [method pruefen]).
static func aus_text(roh: String) -> NachweisSatz:
	return pruefen(roh).satz


## Dauer im Format der UI: unter 1 h Minuten abgerundet („40 min“), sonst ganze Stunden mit `rund_div` gerundet („8 h“).
func dauer(sekunden: int) -> String:
	var s: int = maxi(sekunden, 0)
	if s < _SEKUNDEN_JE_STUNDE:
		return _fuellen("nachweis.dauer_min", {"n": str(Festkomma.ab_div(s, _SEKUNDEN_JE_MINUTE, _fehler))})
	return _fuellen("nachweis.dauer_h", {"n": str(Festkomma.rund_div(s, _SEKUNDEN_JE_STUNDE, _fehler))})


## Geld im Format der UI: [param roh] geteilt durch [param skala] (`skala_geld`), zwei Nachkommastellen mit `rund_div` auf
## Cent, Tausendertrenner, Dezimalkomma und dahinter „Geld“. Mit [param mit_vorzeichen] steht „+“ oder „−“ davor; null trägt
## nie ein Vorzeichen. Leer bei [param skala] ≤ 0.
func geld(roh: int, skala: int, mit_vorzeichen: bool) -> String:
	if skala <= 0:
		return ""
	var betrag: int = absi(maxi(roh, -Festkomma.GRENZE))
	var ganz: int = Festkomma.ab_div(betrag, skala, _fehler)
	var cent: int = Festkomma.rund_div((betrag - ganz * skala) * _CENT_JE_GELD, skala, _fehler)
	if cent >= _CENT_JE_GELD:
		ganz += 1
		cent -= _CENT_JE_GELD
	var zahl: String = _gruppiert(ganz) + _text("nachweis.geld_dezimal") + ("%02d" % cent)
	var vorzeichen: String = ""
	if mit_vorzeichen and (ganz != 0 or cent != 0):
		vorzeichen = _text("nachweis.geld_plus") if roh > 0 else _text("nachweis.geld_minus")
	return _fuellen("nachweis.geld", {"zahl": vorzeichen + zahl})


## Betragszeile „+6 300,00 Geld in 8 h“: Geld mit Vorzeichen, dahinter die Fensterdauer [param fenster_s].
func betrag_zeile(roh: int, skala: int, fenster_s: int) -> String:
	return _fuellen("nachweis.betrag_in_dauer", {"geld": geld(roh, skala, true), "dauer": dauer(fenster_s)})


## Das Was des Satzes („Takt A von 24 h auf 12 h“). [param ziel_name] ist Linie, Hafen oder Grundsatz-Name; bei
## `grundsatz_setzen` kommen alter und neuer Wert als Namen in [param alt_name] und [param neu_name], bei Takt und Schiffszahl
## liest die Methode sie aus dem [param eintrag]. Bei der Rest-Karte ist es ihr Name (für „nicht ermittelt“, GDD Regel 12).
## Leer bei einer Art ohne Nachweis-Satz.
func was(eintrag: NachweisEintrag, ziel_name: String, alt_name: String = "", neu_name: String = "") -> String:
	match eintrag.kommando_art:
		ART_TAKT:
			return _fuellen("nachweis.was_takt", {"linie": ziel_name, "alt": dauer(eintrag.alter_wert), "neu": dauer(eintrag.neuer_wert)})
		ART_SCHIFFSZAHL:
			return _fuellen("nachweis.was_schiffszahl", {"linie": ziel_name, "alt": str(eintrag.alter_wert), "neu": str(eintrag.neuer_wert)})
		ART_GRUNDSATZ:
			return _fuellen("nachweis.was_grundsatz", {"name": ziel_name, "alt": alt_name, "neu": neu_name})
		ART_LINIE_KAUFEN:
			return _fuellen("nachweis.was_linie_kaufen", {"linie": ziel_name})
		ART_KAI_KAUFEN:
			return _fuellen("nachweis.was_kai_kaufen", {"hafen": ziel_name})
		ART_LINIE_AUFLOESEN:
			return _fuellen("nachweis.was_linie_aufloesen", {"linie": ziel_name})
		NachweisLesesicht.ART_REST:
			return _text("nachweis.was_rest")
	return ""


## Das Warum zu [param ursache] (1 teu, 2 wartezeit, 3 wartend) mit dem Erklärwert [param wert] (`ergebnis_v`, Haupt minus
## Kontrolle). Die Richtung folgt dem Vorzeichen von [param wert], also von Δ (nicht von `c_wz`/`c_wt`, die nach GDD `erklaerwert_rang` entgegengesetzt
## zu Δ laufen): negatives Δ der Wartezeit heißt „kürzer“, negatives Δ der Wartenden „weniger“; bei `sign(c) = sign(ergebnis)` stimmt das mit der Richtung des Ergebnisses überein. Leer bei `ursache` 0 oder unbekannt.
func warum(ursache: int, wert: int) -> String:
	var n: int = absi(wert)
	match ursache:
		NachweisErklaerwert.URSACHE_TEU:
			return _fuellen("nachweis.warum_teu_weniger" if wert < 0 else "nachweis.warum_teu_mehr", {"n": str(n)})
		NachweisErklaerwert.URSACHE_WARTEZEIT:
			return _fuellen("nachweis.warum_wartezeit_kuerzer" if wert < 0 else "nachweis.warum_wartezeit_laenger", {"dauer": dauer(n)})
		NachweisErklaerwert.URSACHE_WARTEND:
			return _fuellen("nachweis.warum_wartend_weniger" if wert < 0 else "nachweis.warum_wartend_mehr", {"n": str(n)})
	return ""


## Der Satz „{Was}: {Warum}.“; bei leerem [param warum_text] nur „{Was}.“.
func satz(was_text: String, warum_text: String) -> String:
	if warum_text.is_empty():
		return _fuellen("nachweis.satz_ohne_warum", {"was": was_text})
	return _fuellen("nachweis.satz", {"was": was_text, "warum": warum_text})


## Der Satz bei „nicht ermittelt“: „{Was}: {Grund}“ (der Grund trägt seinen Schlusspunkt selbst).
func satz_nicht_ermittelt(was_text: String, grund_text: String) -> String:
	return _fuellen("nachweis.satz_nicht_ermittelt", {"was": was_text, "grund": grund_text})


## Satz der Rest-Karte „Zusammenspiel/Markt“: fester Text, bei [param ursache] ≠ 0 dahinter „Dabei {Warum}.“ (kein Vergleich).
func rest_satz(ursache: int, wert: int) -> String:
	var fest: String = _text("nachweis.rest_satz")
	var warum_text: String = warum(ursache, wert)
	if warum_text.is_empty():
		return fest
	return fest + " " + _fuellen("nachweis.rest_dabei", {"warum": warum_text})


## Rücknahme (GDD Edge Cases): [param spaeter] setzt dasselbe Ziel und denselben Parameter (Art `takt_setzen`,
## `schiffszahl_setzen` oder `grundsatz_setzen`) auf den Wert vor [param frueher] zurück. Ein Eingriff ist später, wenn sein `t_i`
## größer ist oder bei gleichem `t_i` sein `log_index`. Rein lesend; ändert keinen Eintrag und keine Zahl.
static func ist_ruecknahme(frueher: NachweisEintrag, spaeter: NachweisEintrag) -> bool:
	var art: StringName = frueher.kommando_art
	if art != ART_TAKT and art != ART_SCHIFFSZAHL and art != ART_GRUNDSATZ:
		return false
	if spaeter.kommando_art != art or spaeter.ziel != frueher.ziel:
		return false
	var spaeter_dran: bool = spaeter.t_i > frueher.t_i or (spaeter.t_i == frueher.t_i and spaeter.log_index > frueher.log_index)
	return spaeter_dran and spaeter.neuer_wert == frueher.alter_wert


## Satz des früher zurückgenommenen Eingriffs: „{Was}: galt nur {Dauer}, dann zurückgenommen.“ [param dauer_s] ist `t_2 − t_1`.
func ruecknahme_erster(was_text: String, dauer_s: int) -> String:
	return _fuellen("nachweis.ruecknahme_erster", {"was": was_text, "dauer": dauer(dauer_s)})


## Satz der Rücknahme: „{Was}, Rücknahme. Ohne sie {Warum im Konjunktiv}.“ Die Richtung folgt dem Vorzeichen von [param wert]
## (Erklärwert der Rücknahme) und ist gegenüber [method warum] umgekehrt. Bei [param ursache] 0 oder [param wert] 0 (keine
## Richtung, kein Konjunktiv) nur „{Was}, Rücknahme.“
func ruecknahme_zweiter(was_text: String, ursache: int, wert: int) -> String:
	var n: int = absi(wert)
	var warum_text: String = ""
	match ursache if wert != 0 else 0:
		NachweisErklaerwert.URSACHE_TEU:
			warum_text = _fuellen("nachweis.ruecknahme_teu_mehr" if wert < 0 else "nachweis.ruecknahme_teu_weniger", {"n": str(n)})
		NachweisErklaerwert.URSACHE_WARTEZEIT:
			warum_text = _fuellen("nachweis.ruecknahme_wartezeit_laenger" if wert < 0 else "nachweis.ruecknahme_wartezeit_kuerzer", {"dauer": dauer(n)})
		NachweisErklaerwert.URSACHE_WARTEND:
			warum_text = _fuellen("nachweis.ruecknahme_wartend_mehr" if wert < 0 else "nachweis.ruecknahme_wartend_weniger", {"n": str(n)})
	if warum_text.is_empty():
		return _fuellen("nachweis.ruecknahme_zweiter_ohne_warum", {"was": was_text})
	return _fuellen("nachweis.ruecknahme_zweiter", {"was": was_text, "warum": warum_text})


## Satz der Rest-Karte bei einer Rücknahme: „Die Rücknahme hob den ersten Eingriff auf.“
func ruecknahme_rest() -> String:
	return _text("nachweis.ruecknahme_rest")


## Stufen-Wort einer Pille: „Plus · mittel“, „Minus · klein“, „kaum Wirkung“ bei [param stufe_idx] 0 (−3 bis +3).
func stufe_wort(stufe_idx: int) -> String:
	if stufe_idx == 0:
		return _text("nachweis.stufe_kaum")
	var groesse_schluessel: String = "nachweis.stufe_klein"
	if absi(stufe_idx) == 2:
		groesse_schluessel = "nachweis.stufe_mittel"
	elif absi(stufe_idx) >= 3:
		groesse_schluessel = "nachweis.stufe_gross"
	var richtung: String = _text("nachweis.stufe_plus" if stufe_idx > 0 else "nachweis.stufe_minus")
	return _fuellen("nachweis.stufe_pille", {"richtung": richtung, "groesse": _text(groesse_schluessel)})


## Zeile „zusammen: {Pille} {Geld}“ der Gesamtwirkung des Fensters (GDD Regel 11).
func zusammen_zeile(stufe_idx: int, betrag: int, skala: int) -> String:
	return _fuellen("nachweis.zusammen_zeile", {"pille": stufe_wort(stufe_idx), "geld": geld(betrag, skala, true)})


## Grund „nicht ermittelt“ des [param eintrag] (GDD Regel 12). [param eingriffe_max] und [param investitionen_max] sind die
## Kontingente, [param versuche_max] ist `kontroll_versuche_max`. Bei „Grenze erreicht“ folgt bei `k` ≥ 2 der Hinweis auf
## Zusammenspiel/Markt, bei `k` = 1 „Ihre Wirkung bleibt ohne Namen.“; bei `k` = 0 (nicht gesetzt) nichts. Leer ohne Grund.
func grund(eintrag: NachweisEintrag, eingriffe_max: int, investitionen_max: int, versuche_max: int) -> String:
	match eintrag.grund:
		NachweisEintrag.GRUND_GRENZE_ERREICHT:
			var investition: bool = KontrollPlaner.INVESTITIONSARTEN.has(eintrag.kommando_art)
			var text: String = _fuellen("nachweis.grund_grenze_investition" if investition else "nachweis.grund_grenze_massnahme",
					{"n": str(investitionen_max if investition else eingriffe_max)})
			if eintrag.k >= 2:
				return text + " " + _text("nachweis.grund_grenze_rest")
			if eintrag.k == 1:
				return text + " " + _text("nachweis.grund_grenze_ohne_namen")
			return text
		NachweisEintrag.GRUND_ZWISCHENSTAND_FEHLT:
			return _text("nachweis.grund_zwischenstand_fehlt")
		NachweisEintrag.GRUND_VERSUCHE_ERSCHOEPFT:
			return _fuellen("nachweis.grund_versuche_erschoepft", {"n": str(versuche_max)})
		NachweisEintrag.GRUND_REGELDATEN_GEAENDERT:
			return _text("nachweis.grund_regeldaten_geaendert")
		NachweisEintrag.GRUND_WERT_UNGUELTIG:
			return _text("nachweis.grund_wert_ungueltig")
	return ""


## Hinweis „kürzer als ein Umlauf“ (GDD AC-42): wenn `x = t_ende − t_i` unter [param umlauf_s] liegt. [param umlauf_s] ist der
## Umlauf der Linie zum Fensterende, bei einer im Fenster aufgelösten Linie zur Auflösung; ≤ 0 heißt „kein Umlauf“. Leer bei
## `grundsatz_setzen`, Kaikauf, ohne Umlauf und bei x ≥ Umlauf.
func kurzes_fenster(eintrag: NachweisEintrag, t_ende: int, umlauf_s: int) -> String:
	if eintrag.kommando_art == ART_GRUNDSATZ or eintrag.kommando_art == ART_KAI_KAUFEN or umlauf_s <= 0:
		return ""
	var x: int = t_ende - eintrag.t_i
	if x >= umlauf_s:
		return ""
	return _fuellen("nachweis.zusatz_kurzes_fenster", {"x": dauer(x), "y": dauer(umlauf_s)})


## Zusatz „Fenster 48 h“, wenn das Fenster [param fenster_s] den Höchstwert [param max_s] erreicht; leer sonst und bei
## [param max_s] ≤ 0.
func fenster_hoechst(fenster_s: int, max_s: int) -> String:
	if max_s <= 0 or fenster_s < max_s:
		return ""
	return _fuellen("nachweis.zusatz_fenster_hoechst", {"dauer": dauer(max_s)})


## Zusatz „aufgelöst“ (die Linie des Eintrags wurde im Fenster aufgelöst).
func aufgeloest() -> String:
	return _text("nachweis.zusatz_aufgeloest")


## Zusatz „noch kein Schiff zugeteilt“ (neue Linie ohne Schiffe).
func ohne_schiff() -> String:
	return _text("nachweis.zusatz_ohne_schiff")


## Zeile „Einmalig gezahlt: {Geld}“ unter dem Betrag bei Linien- und Kaikauf (GDD Regel 14); Betrag aus dem Eintrag, ohne
## Vorzeichen. Leer bei jeder anderen Art.
func einmalig_gezahlt(eintrag: NachweisEintrag, skala: int) -> String:
	if eintrag.kommando_art != ART_LINIE_KAUFEN and eintrag.kommando_art != ART_KAI_KAUFEN:
		return ""
	return _fuellen("nachweis.einmalig_gezahlt", {"geld": geld(eintrag.betrag, skala, false)})


## Hinweis vor dem Bestätigen (GDD Sonderbaustein „Hinweis vor dem Bestätigen“, Story 021): „Damit bleibt der Nachweis ab
## {zeit} ohne Ergebnis.“ [param zeit_text] ist Wochentag und Uhrzeit des Fensterbeginns, wie die Darstellung sie schreibt.
func hinweis_verdraengt(zeit_text: String) -> String:
	return _fuellen("nachweis.hinweis_verdraengt", {"zeit": zeit_text})


func _text(schluessel: String) -> String:
	return _texte.get(schluessel, "")


## Setzt [param werte] in die Vorlage ein. Ein Durchlauf über die Vorlage: Platzhalter werden nur im Original gesucht, eingesetzte
## Werte (zum Beispiel ein Linienname mit `{neu}`) werden nie erneut durchsucht. Unbekannte Platzhalter bleiben stehen.
func _fuellen(schluessel: String, werte: Dictionary) -> String:
	var vorlage: String = _text(schluessel)
	var aus: String = ""
	var pos: int = 0
	while pos < vorlage.length():
		var auf: int = vorlage.find("{", pos)
		if auf < 0:
			break
		var zu: int = vorlage.find("}", auf)
		if zu < 0:
			break
		var name: String = vorlage.substr(auf + 1, zu - auf - 1)
		aus += vorlage.substr(pos, auf - pos)
		if werte.has(name):
			aus += werte[name] as String
		else:
			aus += vorlage.substr(auf, zu - auf + 1)
		pos = zu + 1
	return aus + vorlage.substr(pos)


func _gruppiert(n: int) -> String:
	var rest: int = n
	var gruppen: Array[String] = []
	while rest >= _GRUPPE:
		gruppen.push_front("%03d" % (rest % _GRUPPE))
		rest = Festkomma.ab_div(rest, _GRUPPE, _fehler)
	gruppen.push_front(str(rest))
	return _text("nachweis.geld_tausender").join(gruppen)
