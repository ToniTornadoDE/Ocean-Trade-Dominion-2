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
## Den Satz (Was und Warum, Grund bei „nicht ermittelt“) reicht die Funktion aus [member NachweisLesesicht.Zeile.satz] durch:
## Namen, `t_i`, `k` und die rohen Erklärwerte stehen nicht in der Lesesicht. Nur der feste Satz der Rest-Karte entsteht
## hier, wenn die Zeile keinen trägt.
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

## Vergleichscode (GDD Formel `vergleich`) zu Textschlüssel.
const _VERGLEICH: Dictionary[int, StringName] = {
	-1: T_VERGLEICH_SCHWAECHER, 0: T_VERGLEICH_WIE, 1: T_VERGLEICH_STAERKER, 2: T_VERGLEICH_ANDERS, 9: T_VERGLEICH_OHNE,
}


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
## (≤ 0: kein Zusatz „Fenster 48 h“); [param texte] liefert die Wörter zu den Schlüsseln `T_*`. Leer, wenn das Fenster noch
## rechnet, ohne Fenster und ohne [param satz].
static func daten(fenster: NachweisLesesicht.FensterSicht, satz: NachweisSatz, skala_geld: int, fenster_max_s: int,
		texte: Callable) -> Array[Ergebniskarte.Daten]:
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
		karten.append(zeile_daten(z, fenster, satz, skala_geld, fenster_max_s, texte, ruecknahme))
	return karten


## Wahr, wenn [param fenster] keine Karte hat, weil seine Ergebnisse nicht freiliegen (es rechnet noch) oder es fehlt. Der
## Aufrufer setzt dann im Eintrag für Halbblatt und Logbuch `daten` auf null.
static func rechnet(fenster: NachweisLesesicht.FensterSicht) -> bool:
	return fenster == null or not fenster.ergebnisse_da


## Die Karte zur Zeile [param zeile] des Fensters [param fenster]; Parameter wie [method daten]. [param ruecknahme_im_fenster]
## ist wahr, wenn eine Zeile des Fensters eine Rücknahme ist; dann trägt die Rest-Karte den Satz „Die Rücknahme hob den
## ersten Eingriff auf.“
static func zeile_daten(zeile: NachweisLesesicht.Zeile, fenster: NachweisLesesicht.FensterSicht, satz: NachweisSatz,
		skala_geld: int, fenster_max_s: int, texte: Callable, ruecknahme_im_fenster: bool) -> Ergebniskarte.Daten:
	var d: Ergebniskarte.Daten = Ergebniskarte.Daten.new()
	if not zeile.ermittelt:
		d.art = Ergebniskarte.Art.NICHT_ERMITTELT
		d.nicht_ermittelt_text = _text(texte, T_NICHT_ERMITTELT)
		d.satz = zeile.satz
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
	d.satz = zeile.satz
	if zeile.aufgeloest:
		d.zusaetze.append(satz.aufgeloest())
	var hoechst: String = satz.fenster_hoechst(fenster.laenge_s, fenster_max_s)
	if not hoechst.is_empty():
		d.zusaetze.append(hoechst)
	d.kerbe = zeile.kerbe
	return d


# Satz der Rest-Karte: bei einer Rücknahme im Fenster deren fester Satz, sonst der Satz der Lesesicht, sonst der feste
# Grundsatz ohne „Dabei …“ (das Warum braucht den rohen Erklärwert, den die Lesesicht nicht trägt).
static func _rest_satz(zeile: NachweisLesesicht.Zeile, satz: NachweisSatz, ruecknahme_im_fenster: bool) -> String:
	if ruecknahme_im_fenster:
		return satz.ruecknahme_rest()
	if not zeile.satz.is_empty():
		return zeile.satz
	return satz.rest_satz(NachweisErklaerwert.URSACHE_KEINE, 0)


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
