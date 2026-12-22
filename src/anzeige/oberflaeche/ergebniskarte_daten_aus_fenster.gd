## Baut aus einem Fenster der Nachweis-Lesesicht die Daten seiner Ergebniskarten (GDD nachweis.md Regeln 7 bis 12 und 14, UI
## Requirements „Reihenfolge in der Liste“, „Stufen- und Vergleichswörter“, „Sonderbausteine“, „Zahlen- und Zeitformat“;
## GDD entscheidungs-oberflaeche.md, Ergebniskarte; Form der Karte in [Ergebniskarte]). Reine statische Funktionen ohne
## Zustand, ohne Kern, ohne Datei: Sie lesen nur die übergebene Sicht und rechnen keine Stufe und keinen Vergleich neu.
##
## Ein Fenster hat so viele Karten, wie es Zeilen hat: die Eingriffe in Log-Reihenfolge, „nicht ermittelt“ an ihrem Platz,
## der Rest „Zusammenspiel/Markt“ zuletzt (GDD Reihenfolge in der Liste, Punkt 3). Ein Fenster, dessen Ergebnisse nicht
## freiliegen, ergibt keine Karte (leeres Array, [method rechnet] wahr); die Blätter von Zeitraffer und Logbuch zeigen es als
## „Nachweis wird gerechnet“, wenn ihr Eintrag `daten` null trägt.
##
## Texte: Stufenwort, Geld, Dauer und die Zusätze „aufgelöst“ und „Fenster 48 h“ formatiert [NachweisSatz] aus der Tabelle
## `nachweis.*`; die Wörter für den Vergleich, „nicht ermittelt“ und „zusammen:“ kommen über die Callable [code]texte[/code]
## (`func(schluessel: StringName) -> String`, Schlüssel unten, Datei `assets/data/darstellung/oberflaeche_texte.json`).
## Den Satz baut der Adapter aus den Bausteinen der Zeile (ADR-0015 Nachtrag 2026-12-22): Was aus Art, Ziel, altem und
## neuem Wert ([method NachweisSatz.was]), Warum aus `ursache` und `ergebnis_v` nur bei `ergebnis_v_da`, bei der Rest-Karte
## „Dabei …“ unter derselben Bedingung, bei „nicht ermittelt“ der Grund ([method NachweisSatz.grund]). Die Namen der Ziele,
## den Takt einer Linie und die Kontingente reicht der Aufrufer in [Bausteine]; ohne Namen gilt ein Ersatz mit Kennung
## (`bm_linie_vorlaeufig`, `eo_nw_hafen_vorlaeufig`). Zwei Teile gibt die Lesesicht nicht her: `k` des Eintrags wird aus
## dem Fenster abgeleitet (mit Rest-Zeile k ≥ 2, ohne k = 1, [member NachweisEintrag.k]), und der Satz „galt nur {Dauer},
## dann zurückgenommen“ fehlt, weil `t_i` nicht in der Sicht steht; der zurückgenommene Eingriff trägt den einfachen Satz.
class_name ErgebniskarteDatenAusFenster
extends RefCounted

## Textschlüssel des Vergleichs −1 („schwächer als prognostiziert“).
const T_VERGLEICH_SCHWAECHER: StringName = &"eo_nw_vergleich_schwaecher"
## Textschlüssel des Vergleichs 0 („wie prognostiziert“).
const T_VERGLEICH_WIE: StringName = &"eo_nw_vergleich_wie"
## Textschlüssel des Vergleichs +1 („stärker als prognostiziert“).
const T_VERGLEICH_STAERKER: StringName = &"eo_nw_vergleich_staerker"
## Textschlüssel des Vergleichs 2 („anders als prognostiziert“).
const T_VERGLEICH_ANDERS: StringName = &"eo_nw_vergleich_anders"
## Textschlüssel des Vergleichs 9 („ohne Prognose“).
const T_VERGLEICH_OHNE: StringName = &"eo_nw_vergleich_ohne"
## Textschlüssel des Worts „nicht ermittelt“ an der Stelle der Pille.
const T_NICHT_ERMITTELT: StringName = &"eo_nw_nicht_ermittelt"
## Textschlüssel des Worts der Zeile „zusammen“ der Rest-Karte.
const T_ZUSAMMEN: StringName = &"eo_nw_zusammen"

## Textschlüssel des Fensterkopfs mit Dauer („Fenster ab {zeit} · {dauer}“).
const T_FENSTER_KOPF: StringName = &"eo_nw_fenster_kopf"
## Textschlüssel des Fensterkopfs, solange das Fenster rechnet („Fenster ab {zeit}“).
const T_FENSTER_KOPF_RECHNET: StringName = &"eo_nw_fenster_kopf_rechnet"

## Textschlüssel des Ersatznamens einer Linie ohne Namen („Linie {kennung}“).
const T_LINIE_VORLAEUFIG: StringName = &"bm_linie_vorlaeufig"
## Textschlüssel des Ersatznamens eines Hafens ohne Namen („Hafen {kennung}“).
const T_HAFEN_VORLAEUFIG: StringName = &"eo_nw_hafen_vorlaeufig"
## Textschlüssel der Kartenzeile mit Takt („{linie} · Takt {takt}“, Mockup zeitraffer.html).
const T_BEZUG_TAKT: StringName = &"eo_nw_bezug_takt"

## Kommandoarten, deren Ziel eine Linie ist.
const _LINIEN_ARTEN: Array[StringName] = [NachweisSatz.ART_TAKT, NachweisSatz.ART_SCHIFFSZAHL, NachweisSatz.ART_LINIE_KAUFEN,
		NachweisSatz.ART_LINIE_AUFLOESEN]

## Vergleichscode (GDD Formel `vergleich`) zu Textschlüssel.
const _VERGLEICH: Dictionary[int, StringName] = {
	-1: T_VERGLEICH_SCHWAECHER, 0: T_VERGLEICH_WIE, 1: T_VERGLEICH_STAERKER, 2: T_VERGLEICH_ANDERS, 9: T_VERGLEICH_OHNE,
}


## Was der Aufrufer zu den Bausteinen beisteuert, weil die Nachweis-Lesesicht es nicht trägt.
class Bausteine extends RefCounted:
	## Namen zur Zeile: `func(zeile: NachweisLesesicht.Zeile) -> PackedStringArray` mit [Ziel, alter Wert, neuer Wert];
	## alter und neuer Wert nur bei `grundsatz_setzen`. Ein leerer Eintrag oder eine ungültige Callable nimmt den Ersatz.
	var namen: Callable = Callable()
	## Takt einer Linie in Sekunden: `func(linie: int) -> int`, ≤ 0 unbekannt (aus `LinienSicht.takt_s`).
	var linien_takt_s: Callable = Callable()
	## Kontingente für den Grund „Grenze erreicht“ (Klasse B `eingriffe_nachweis_max`, `investitionen_nachweis_max`) und
	## `kontroll_versuche_max` für „Versuche erschöpft“.
	var eingriffe_max: int = 0
	var investitionen_max: int = 0
	var versuche_max: int = 0


## Kopf des Fensters [param fenster] (GDD Reihenfolge in der Liste, Punkt 2): „Fenster ab {Wochentag} {Uhrzeit} · {Dauer}“,
## etwa „Fenster ab Mo 18:40 · 8 h“; rechnet das Fenster noch oder steht keine Länge fest, entfällt die Dauer.
## [param zeit_text] (`func(t_s: int) -> String`) schreibt Wochentag und Uhrzeit des Beginns, wie die Darstellung sie
## schreibt (Muster [method NachweisLesesicht.hinweis]); [param satz] formatiert die Dauer; [param texte] liefert die
## Vorlagen `T_FENSTER_KOPF*`. Leer ohne Fenster oder ohne gültige Zeitquelle.
static func kopf(fenster: NachweisLesesicht.FensterSicht, satz: NachweisSatz, zeit_text: Callable, texte: Callable) -> String:
	if fenster == null or not zeit_text.is_valid():
		return ""
	var zeit: String = String(zeit_text.call(fenster.beginn_s))
	if rechnet(fenster) or fenster.laenge_s <= 0 or satz == null:
		return _text(texte, T_FENSTER_KOPF_RECHNET).replace("{zeit}", zeit)
	return _text(texte, T_FENSTER_KOPF).replace("{zeit}", zeit).replace("{dauer}", satz.dauer(fenster.laenge_s))


## Die Karten des Fensters [param fenster] in Listenreihenfolge. [param satz] formatiert Stufe, Geld und Dauer;
## [param skala_geld] ist [member NachweisLesesicht.skala_geld] (≤ 0: kein Betrag); [param fenster_max_s] ist `fenster_max_s`
## (≤ 0: kein Zusatz „Fenster 48 h“); [param texte] liefert die Wörter zu den Schlüsseln `T_*`; [param bausteine] Namen,
## Takt und Kontingente (null: Ersatznamen, keine Kontingente). Leer, wenn das Fenster noch rechnet, ohne Fenster und ohne
## [param satz].
static func daten(fenster: NachweisLesesicht.FensterSicht, satz: NachweisSatz, skala_geld: int, fenster_max_s: int,
		texte: Callable, bausteine: Bausteine = null) -> Array[Ergebniskarte.Daten]:
	var karten: Array[Ergebniskarte.Daten] = []
	if rechnet(fenster):
		return karten
	if satz == null:
		push_error("ErgebniskarteDatenAusFenster.daten: kein NachweisSatz für die Texte")
		return karten
	var ruecknahme: bool = false
	for z: NachweisLesesicht.Zeile in fenster.zeilen:
		if z.ruecknahme_von != Kennungen.KEIN_EINGRIFF:
			ruecknahme = true
	for z: NachweisLesesicht.Zeile in fenster.zeilen:
		karten.append(zeile_daten(z, fenster, satz, skala_geld, fenster_max_s, texte, ruecknahme, bausteine))
	return karten


## Wahr, wenn [param fenster] keine Karte hat, weil seine Ergebnisse nicht freiliegen (es rechnet noch) oder es fehlt. Der
## Aufrufer setzt dann im Eintrag für Halbblatt und Logbuch `daten` auf null.
static func rechnet(fenster: NachweisLesesicht.FensterSicht) -> bool:
	return fenster == null or not fenster.ergebnisse_da


## Die Karte zur Zeile [param zeile] des Fensters [param fenster]; Parameter wie [method daten]. [param ruecknahme_im_fenster]
## ist wahr, wenn eine Zeile des Fensters eine Rücknahme ist; dann trägt die Rest-Karte den Satz „Die Rücknahme hob den
## ersten Eingriff auf.“
static func zeile_daten(zeile: NachweisLesesicht.Zeile, fenster: NachweisLesesicht.FensterSicht, satz: NachweisSatz,
		skala_geld: int, fenster_max_s: int, texte: Callable, ruecknahme_im_fenster: bool,
		bausteine: Bausteine = null) -> Ergebniskarte.Daten:
	var d: Ergebniskarte.Daten = Ergebniskarte.Daten.new()
	var namen: PackedStringArray = _namen(zeile, bausteine, texte)
	var e: NachweisEintrag = _eintrag(zeile, fenster)
	var was: String = satz.was(e, namen[0], namen[1], namen[2]) if zeile.art != NachweisLesesicht.ART_REST else ""
	if zeile.art != NachweisLesesicht.ART_REST:
		d.bezug_text = _bezug(zeile, namen[0], satz, bausteine, texte)
	if not zeile.ermittelt:
		d.art = Ergebniskarte.Art.NICHT_ERMITTELT
		d.nicht_ermittelt_text = _text(texte, T_NICHT_ERMITTELT)
		var b: Bausteine = bausteine if bausteine != null else Bausteine.new()
		d.satz = satz.satz_nicht_ermittelt(was, satz.grund(e, b.eingriffe_max, b.investitionen_max, b.versuche_max))
		return d
	d.stufe = zeile.se
	d.stufe_text = satz.stufe_wort(zeile.se)
	d.betrag_text = satz.betrag_zeile(zeile.betrag, skala_geld, fenster.laenge_s) if skala_geld > 0 else ""
	d.einmalig_text = _einmalig(zeile, satz, skala_geld)
	if zeile.art == NachweisLesesicht.ART_REST:
		d.art = Ergebniskarte.Art.REST
		d.satz = _rest_satz(zeile, satz, ruecknahme_im_fenster)
		d.zusammen_text = _text(texte, T_ZUSAMMEN)
		if fenster.zusammen != null:
			d.zusammen_stufe = fenster.zusammen.se
			d.zusammen_stufe_text = satz.stufe_wort(fenster.zusammen.se)
			d.zusammen_betrag_text = satz.geld(fenster.zusammen.betrag, skala_geld, true)
		return d
	d.art = Ergebniskarte.Art.EINGRIFF
	d.vergleich_text = _text(texte, _VERGLEICH.get(zeile.vergleich, &""))
	var ursache: int = zeile.ursache if zeile.ergebnis_v_da else NachweisErklaerwert.URSACHE_KEINE
	if zeile.ruecknahme_von != Kennungen.KEIN_EINGRIFF:
		d.satz = satz.ruecknahme_zweiter(was, ursache, zeile.ergebnis_v)
	else:
		d.satz = satz.satz(was, satz.warum(ursache, zeile.ergebnis_v))
	if zeile.aufgeloest:
		d.zusaetze.append(satz.aufgeloest())
	# „kürzer als ein Umlauf“ mit x = Fensterlänge, y = Umlauf (ADR-0015 Nachtrag 2026-12-22, Punkt 3).
	var kurz: String = satz.kurzes_fenster(e, fenster.laenge_s, zeile.umlauf_s)
	if not kurz.is_empty():
		d.zusaetze.append(kurz)
	if zeile.ohne_schiff:
		d.zusaetze.append(satz.ohne_schiff())
	var hoechst: String = satz.fenster_hoechst(fenster.laenge_s, fenster_max_s)
	if not hoechst.is_empty():
		d.zusaetze.append(hoechst)
	d.kerbe = zeile.kerbe
	return d


# Satz der Rest-Karte: bei einer Rücknahme im Fenster deren fester Satz, sonst der feste Satz, mit „Dabei …“ nur bei
# gültigem Erklärwert.
static func _rest_satz(zeile: NachweisLesesicht.Zeile, satz: NachweisSatz, ruecknahme_im_fenster: bool) -> String:
	if ruecknahme_im_fenster:
		return satz.ruecknahme_rest()
	if zeile.ergebnis_v_da:
		return satz.rest_satz(zeile.ursache, zeile.ergebnis_v)
	return satz.rest_satz(NachweisErklaerwert.URSACHE_KEINE, 0)


# Eintrag nur zum Formatieren aus den Bausteinen der Zeile. `t_i` = 0, damit [method NachweisSatz.kurzes_fenster] mit
# `t_ende` = Fensterlänge rechnet; `k` aus dem Fenster: mit Rest-Zeile 2, ohne 1 (bei k = 1 gibt es keinen Rest).
static func _eintrag(zeile: NachweisLesesicht.Zeile, fenster: NachweisLesesicht.FensterSicht) -> NachweisEintrag:
	var e: NachweisEintrag = NachweisEintrag.new()
	e.kommando_art = zeile.art
	e.ziel = zeile.ziel
	e.alter_wert = zeile.alter_wert
	e.neuer_wert = zeile.neuer_wert
	e.grund = zeile.grund
	e.t_i = 0
	var rest: bool = false
	for z: NachweisLesesicht.Zeile in fenster.zeilen:
		if z.art == NachweisLesesicht.ART_REST:
			rest = true
	e.k = 2 if rest else 1
	return e


# Namen [Ziel, alt, neu] aus [param bausteine]; leere Einträge nehmen den Ersatz mit Kennung bzw. die Zahl.
static func _namen(zeile: NachweisLesesicht.Zeile, bausteine: Bausteine, texte: Callable) -> PackedStringArray:
	var n: PackedStringArray = PackedStringArray(["", "", ""])
	if bausteine != null and bausteine.namen.is_valid():
		var gelesen: PackedStringArray = bausteine.namen.call(zeile)
		for i: int in mini(3, gelesen.size()):
			n[i] = gelesen[i]
	if n[0].is_empty():
		if zeile.art in _LINIEN_ARTEN:
			n[0] = _text(texte, T_LINIE_VORLAEUFIG).replace("{kennung}", str(zeile.ziel))
		elif zeile.art == NachweisSatz.ART_KAI_KAUFEN:
			n[0] = _text(texte, T_HAFEN_VORLAEUFIG).replace("{kennung}", str(zeile.ziel))
		else:
			n[0] = str(zeile.ziel)
	if n[1].is_empty():
		n[1] = str(zeile.alter_wert)
	if n[2].is_empty():
		n[2] = str(zeile.neuer_wert)
	return n


# Kartenzeile „{Linie} · Takt {Dauer}“ (Zeitraffer Story 014, Mockup): Takt bei `takt_setzen` der neue Wert, bei anderen
# Linienarten außer `linie_aufloesen` der Takt aus dem Leser; ohne Takt nur der Name des Ziels.
static func _bezug(zeile: NachweisLesesicht.Zeile, ziel_name: String, satz: NachweisSatz, bausteine: Bausteine,
		texte: Callable) -> String:
	var takt_s: int = -1
	if zeile.art == NachweisSatz.ART_TAKT:
		takt_s = zeile.neuer_wert
	elif zeile.art in _LINIEN_ARTEN and zeile.art != NachweisSatz.ART_LINIE_AUFLOESEN and bausteine != null \
			and bausteine.linien_takt_s.is_valid():
		takt_s = int(bausteine.linien_takt_s.call(zeile.ziel))
	if takt_s <= 0:
		return ziel_name
	return _text(texte, T_BEZUG_TAKT).replace("{linie}", ziel_name).replace("{takt}", satz.dauer(takt_s))


## „Einmalig gezahlt: {Geld}“ bei Linien- und Kaikauf (Nachweis Regel 14): Vorlage und Format aus
## [method NachweisSatz.einmalig_gezahlt], Preis aus [member NachweisLesesicht.Zeile.gezahlt]. Leer ohne Kauf oder Skala.
static func _einmalig(zeile: NachweisLesesicht.Zeile, satz: NachweisSatz, skala_geld: int) -> String:
	if not zeile.einmalig_gezahlt or skala_geld <= 0:
		return ""
	var kauf: NachweisEintrag = NachweisEintrag.new()
	kauf.kommando_art = zeile.art
	kauf.betrag = zeile.gezahlt
	return satz.einmalig_gezahlt(kauf, skala_geld)


static func _text(texte: Callable, schluessel: StringName) -> String:
	if schluessel.is_empty() or not texte.is_valid():
		return ""
	return String(texte.call(schluessel))
