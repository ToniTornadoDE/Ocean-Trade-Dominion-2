## Fertigstellen eines Fensters (Nachweis Story 015, GDD nachweis.md Regeln 2, 7, 8, 11 und 12, ADR-0006 §3): reine
## Ganzzahl-Rechnung für Ergebnis je Messwert, Beiträge der Erklärwerte und die Zeilen „Rest“ und „zusammen“. Der
## [Nachweis] ruft sie, sobald ein Fenster freigegeben ist, und schreibt die Werte fest. Der Nachweis schätzt nie einen Wert.
class_name NachweisFertigstellen
extends RefCounted

## Name der Rest-Zeile („Zusammenspiel/Markt“) in [member NachweisEintrag.kommando_art].
const ART_REST: StringName = &"rest"
## Name der Zeile „zusammen“ in [member NachweisEintrag.kommando_art].
const ART_ZUSAMMEN: StringName = &"zusammen"
## Fehlerart beim FehlerPort, wenn beim Fertigstellen keine Stellschrauben des Nachweises gesetzt sind.
const ART_STELLSCHRAUBEN_FEHLEN: StringName = &"nachweis_stellschrauben_fehlen"


## Eingaben, die der Host aus den Regeldaten liest und dem Nachweis reicht (Zahlen, keine Klassen anderer Systeme).
class FertigEingaben:
	extends RefCounted
	## Messpunkte der Prognose in Sekunden seit der Annahme, aufsteigend.
	var messpunkte_s: Array[int] = []
	## Kleinstes `betriebskosten_tag` aller Klassen.
	var bk_min: int = 0
	## Rückfall `erloes_grund` für den mittleren Erlös je TEU (Wirtschaft).
	var erloes_grund: int = 0
	## Eigene Schiffe je Klasse im Hauptverlauf am Fensterende.
	var n_je_klasse: Array[int] = []
	## `betriebskosten_tag` je Klasse, gleiche Reihenfolge wie [member n_je_klasse].
	var kosten_tag_je_klasse: Array[int] = []


## Fehlerart beim FehlerPort, wenn ein Auftrag mit Platz weder Wert noch Grund hat (Dateninkonsistenz; der Eintrag lautet „nicht ermittelt“).
const ART_AUFTRAG_OHNE_WERT: StringName = &"nachweis_auftrag_ohne_wert"


## Wahr, wenn [param pm] drei streng aufsteigende Schwellen in 0 bis 1000 trägt.
static func pm_gueltig(pm: Array[int]) -> bool:
	return pm.size() == 3 and pm[0] >= 0 and pm[0] < pm[1] and pm[1] < pm[2] and pm[2] <= 1000


## `ergebnis_v` je Messwertart: `fenster_delta(v, Haupt) − fenster_delta(v, verlauf)`.
static func ergebnisse_je_art(zwischen: Messwerte, haupt: Messwerte, verlauf: Messwerte, fehler: FehlerPort) -> Dictionary[StringName, int]:
	var erg: Dictionary[StringName, int] = {}
	for art: StringName in NachweisErgebnis.ARTEN:
		erg[art] = NachweisErgebnis.ergebnis(NachweisErgebnis.fenster_delta(art, zwischen, haupt, fehler),
				NachweisErgebnis.fenster_delta(art, zwischen, verlauf, fehler))
	return erg


## Beiträge `c_teu`, `c_wz`, `c_wt` (ungültige auf 0). Das GDD (`erklaerwert_rang`) bildet `m` aus `teu_H + teu_X` des verglichenen
## Verlaufs; ist dessen `teu` ungültig ([param teu_gueltig] falsch), fehlt die Quelle von `m`, und es gilt der Rückfall `erloes_grund`
## statt eines gesättigten Werts. `c_wz` bleibt davon unberührt, `c_wt` hängt von `m` ab (Konflikt mit GDD AC-28: siehe Story-Notes).
static func beitraege(zwischen: Messwerte, haupt: Messwerte, verlauf: Messwerte, ergebnisse: Dictionary[StringName, int],
		teu_gueltig: bool, eingaben: FertigEingaben, stell: NachweisStellschrauben, fehler: FehlerPort) -> Array[int]:
	var teu_h: int = haupt.teu_abgeliefert - zwischen.teu_abgeliefert if teu_gueltig else 0
	var teu_x: int = verlauf.teu_abgeliefert - zwischen.teu_abgeliefert if teu_gueltig else 0
	var m: int = NachweisErklaerwert.mittlerer_erloes_je_teu(haupt.erloes - zwischen.erloes, verlauf.erloes - zwischen.erloes,
			teu_h, teu_x, eingaben.erloes_grund, fehler)
	var bk: int = NachweisErklaerwert.mittlere_betriebskosten(eingaben.n_je_klasse, eingaben.kosten_tag_je_klasse, fehler)
	var roh: Array[int] = NachweisErklaerwert.beitraege(m, bk, ergebnisse[NachweisErgebnis.ART_TEU],
			ergebnisse[NachweisErgebnis.ART_WARTEZEIT_KAI_S], ergebnisse[NachweisErgebnis.ART_FRACHT_WARTEND_TEU],
			stell.gew_wz_pm(), stell.gew_wt_pm(), fehler)
	return NachweisErklaerwert.beitraege_gueltig(roh, NachweisErklaerwert.gueltig_je_erklaerwert(teu_gueltig))


## Setzt den Eintrag auf „nicht ermittelt“ mit [param grund]: ohne Stufe, Betrag und Ursache.
static func nicht_ermittelt(eintrag: NachweisEintrag, grund: StringName) -> void:
	eintrag.grund = grund
	eintrag.sp = 0
	eintrag.se = 0
	eintrag.abstand = 0
	eintrag.ergebnis = 0
	eintrag.vergleich = 9
	eintrag.ursache = 0
	eintrag.beitraege = []
	eintrag.hat_prognose = false
	eintrag.fuer_trefferquote = false
	eintrag.ergebnis_v = 0
	eintrag.ergebnis_v_gueltig = false


## Messwertart je dominantem Erklärwert (Index = `ursache`; 0 hat keine).
const _ART_JE_URSACHE: Array[StringName] = [
	&"", NachweisErgebnis.ART_TEU, NachweisErgebnis.ART_WARTEZEIT_KAI_S, NachweisErgebnis.ART_FRACHT_WARTEND_TEU,
]


## Schreibt `ergebnis_v` des dominanten Erklärwerts fest (ADR-0015 Nachtrag 2026-12-22): bei `ursache` 1 bis 3 der Wert der
## Messwertart aus [param je_art] mit gesetztem Gültigkeitsbit, sonst 0 und ungültig (dann entfällt das Warum).
static func ergebnis_v_setzen(eintrag: NachweisEintrag, je_art: Dictionary) -> void:
	var art: StringName = _ART_JE_URSACHE[eintrag.ursache] if eintrag.ursache > 0 and eintrag.ursache < _ART_JE_URSACHE.size() \
			else &""
	if art == &"" or not je_art.has(art):
		eintrag.ergebnis_v = 0
		eintrag.ergebnis_v_gueltig = false
		return
	eintrag.ergebnis_v = je_art[art] as int
	eintrag.ergebnis_v_gueltig = true


## Rechnet „zusammen“ und Rest für das Fenster und legt sie in [member NachweisFenster.zusammen] und [member NachweisFenster.rest] ab.
## „zusammen“ hängt nur vom Verlauf OhneAlle und der Gültigkeit des Fensters ab ([param grund_zusammen], GDD Regel 11: immer eine
## Zeile); der Rest braucht zusätzlich die Werte aller Plätze ([param grund_rest], mindestens [param grund_zusammen]).
## [param einzelne] sind die `ergebnis_v` aller Plätze mit Wert, [param einzelne_teu_gueltig] ist wahr, wenn `teu` in allen gültig ist.
## Ein Grund ungleich [constant NachweisEintrag.GRUND_KEIN] heißt „nicht ermittelt“; ist [param grund_zusammen] leer, hat der Aufrufer
## geprüft, dass der Verlauf OhneAlle einen Wert trägt. [param pm] sind gültige Schwellen.
static func rest_rechnen(fenster: NachweisFenster, einzelne: Array[Dictionary], einzelne_teu_gueltig: bool, grund_zusammen: StringName,
		grund_rest: StringName, eingaben: FertigEingaben, pm: Array[int], stell: NachweisStellschrauben, fehler: FehlerPort) -> void:
	fenster.rest = _zeile(fenster, ART_REST)
	fenster.zusammen = _zeile(fenster, ART_ZUSAMMEN)
	var ohne: Messwerte = fenster.kontrollwerte.get(Kennungen.KEIN_EINGRIFF, null)
	if grund_zusammen != NachweisEintrag.GRUND_KEIN or ohne == null:
		var grund: StringName = grund_zusammen if grund_zusammen != NachweisEintrag.GRUND_KEIN else NachweisEintrag.GRUND_WERT_UNGUELTIG
		nicht_ermittelt(fenster.zusammen, grund)
		nicht_ermittelt(fenster.rest, grund)
		return
	var haupt: Messwerte = fenster.haupt
	var delta_h: int = NachweisErgebnis.fenster_delta(NachweisErgebnis.ART_BETRIEBSERGEBNIS, fenster.zwischen, haupt, fehler)
	var delta_o: int = NachweisErgebnis.fenster_delta(NachweisErgebnis.ART_BETRIEBSERGEBNIS, fenster.zwischen, ohne, fehler)
	var laenge: int = NachweisBasis.laenge_rest(fenster.t_z, haupt.t_s, laenge_max(fenster, haupt), fehler)
	var basis: int = NachweisBasis.basis(laenge, ohne.erloes - fenster.zwischen.erloes, eingaben.bk_min, fehler)
	var zus: NachweisEintrag = fenster.zusammen
	zus.ergebnis = delta_h - delta_o
	zus.basis = basis
	zus.se = NachweisStufe.stufe_idx(zus.ergebnis, basis, pm[0], pm[1], pm[2])
	zus.fertig = true
	if grund_rest != NachweisEintrag.GRUND_KEIN:
		nicht_ermittelt(fenster.rest, grund_rest)
		return
	var rest_je_art: Dictionary[StringName, int] = {}
	for art: StringName in NachweisErgebnis.ARTEN:
		var liste: Array[int] = []
		for e: Dictionary in einzelne:
			liste.append(e[art] as int)
		rest_je_art[art] = NachweisErgebnis.rest(NachweisErgebnis.fenster_delta(art, fenster.zwischen, haupt, fehler),
				NachweisErgebnis.fenster_delta(art, fenster.zwischen, ohne, fehler), liste)
	var teu_gueltig: bool = fenster.zwischen.teu_gueltig and haupt.teu_gueltig and ohne.teu_gueltig and einzelne_teu_gueltig
	var rest: NachweisEintrag = fenster.rest
	rest.ergebnis = rest_je_art[NachweisErgebnis.ART_BETRIEBSERGEBNIS]
	rest.basis = basis
	rest.se = NachweisStufe.stufe_idx(rest.ergebnis, basis, pm[0], pm[1], pm[2])
	rest.beitraege = beitraege(fenster.zwischen, haupt, ohne, rest_je_art, teu_gueltig, eingaben, stell, fehler)
	rest.ursache = NachweisErklaerwert.ursache(rest.beitraege, rest.ergebnis, rest.se, stell.ursache_min_pm())
	ergebnis_v_setzen(rest, rest_je_art)
	rest.fertig = true


## Obergrenze für `laenge_s`: das festgeschriebene `fenster_max_s`, bei unbekanntem Wert die Fensterlänge selbst.
static func laenge_max(fenster: NachweisFenster, haupt: Messwerte) -> int:
	return fenster.max_s if fenster.max_s >= 0 else maxi(haupt.t_s - fenster.t_z, 0)


static func _zeile(fenster: NachweisFenster, art: StringName) -> NachweisEintrag:
	var zeile: NachweisEintrag = NachweisEintrag.new()
	zeile.kommando_art = art
	zeile.t_z = fenster.t_z
	zeile.t_i = fenster.t_z
	zeile.platz = false
	return zeile
