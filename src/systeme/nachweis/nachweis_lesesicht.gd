## Lesesicht des Nachweises im Snapshot (Story nachweis/020, GDD nachweis.md Regel 7, 13, UI Requirements „Reihenfolge in der
## Liste“, AC-33, AC-44, AC-47; ADR-0005 §3 und §7, ADR-0007, ADR-0015 Lücke 3). Karte, Rückkehr-Ansicht, Logbuch und Test-Messung
## lesen den Nachweis nur hierüber. Die Sicht enthält nur Werte und Kopien (keine geteilten Einträge) und rechnet nichts: Sie
## liest den Stand des [Nachweis], ohne ihn zu ändern, und braucht nach dem Laden keine Rechnung.
##
## Fenster stehen nach ihrem Beginn (`t_z`), das ältere zuerst. Ein Fenster, dessen Ergebnisse nicht freiliegen (es rechnet
## noch, oder die Festwerte fehlen noch), erscheint nur mit Beginn und Zustand ([member FensterSicht.ergebnisse_da] falsch,
## keine Zeilen, keine Länge): Teilergebnisse gibt es nicht. Liegen sie frei, stehen alle Zeilen im selben Lesevorgang da, der
## Rest immer zuletzt. Texte gibt es nicht; Satz und Bausteine kommen als Werte ([member Zeile.satz] bleibt leer, bis Story 016
## die Texte liefert). Der Betrag ist die Rohzahl [member Zeile.betrag] zu [member skala_geld].
## `snapshot_id` und `gueltig_ab_s` setzt der Zugang am [LesesichtPort].
class_name NachweisLesesicht
extends Lesesicht

## Kennung der Zeile „Rest“ in [member Zeile.art].
const ART_REST: StringName = &"rest"

## Wert von [member verdraengt_beginn_s], wenn nichts verdrängt würde.
const KEIN_FENSTER: int = -1

## Skala der Geldwerte der Beträge (Rohzahl je Geldeinheit), aus den Regeldaten der Wirtschaft; setzt [method Nachweis.lesesicht].
## 0 heißt: unbekannt, die Beträge sind nicht in Geld umzurechnen.
var skala_geld: int = 0
## Die gehaltenen Fenster nach Beginn, das ältere zuerst.
var fenster: Array[FensterSicht] = []
## Beginn (`t_z`) des Fensters, dessen offene Aufträge der nächste Eingriff verdrängen würde (Story 021, GDD AC-77);
## [constant KEIN_FENSTER], wenn nichts verdrängt würde. Setzt der Zugang am [LesesichtPort] über [method verdraengung_setzen].
var verdraengt_beginn_s: int = KEIN_FENSTER


## Wahr, wenn der nächste Eingriff ein Fenster verdrängen würde.
func meldet_verdraengung() -> bool:
	return verdraengt_beginn_s != KEIN_FENSTER


## Setzt die Meldung aus dem Kern; jeder Wert unter 0 heißt [constant KEIN_FENSTER]. Nur der Zugang am [LesesichtPort] ruft sie.
func verdraengung_setzen(beginn_s: int) -> void:
	verdraengt_beginn_s = beginn_s if beginn_s >= 0 else KEIN_FENSTER


## Der Hinweis „Damit bleibt der Nachweis ab {Wochentag} {Uhrzeit} ohne Ergebnis.“ (GDD Sonderbaustein „Hinweis vor dem
## Bestätigen“). [param zeit_text] liefert zum Beginn des Fensters (`Callable(int) -> String`) Wochentag und Uhrzeit; die
## Spieluhr der Darstellung gibt es noch nicht, der Aufrufer reicht sie. Leer ohne Meldung, ohne [param satz] oder ohne
## gültige [param zeit_text]. Fehlt die Uhr oder liefert sie einen leeren Text, bleibt der Hinweis leer (kein halber Satz) und
## [code]push_error[/code] meldet das Fehlen. Rechnet nichts und sperrt nichts.
func hinweis(satz: NachweisSatz, zeit_text: Callable) -> String:
	if not meldet_verdraengung() or satz == null:
		return ""
	if not zeit_text.is_valid():
		push_error("NachweisLesesicht.hinweis: keine Uhr für Wochentag und Uhrzeit")
		return ""
	var zeit: String = zeit_text.call(verdraengt_beginn_s) as String
	if zeit.is_empty():
		push_error("NachweisLesesicht.hinweis: die Uhr lieferte keinen Text für den Beginn %d" % verdraengt_beginn_s)
		return ""
	return satz.hinweis_verdraengt(zeit)


## Ein Fenster in der Liste.
class FensterSicht extends RefCounted:
	## Beginn des Fensters (Spielzeit des Zwischenstands).
	var beginn_s: int = 0
	## Zustand ([enum NachweisZustand.Wert]).
	var zustand: int = NachweisZustand.Wert.OFFEN
	## Wahr, wenn die Ergebnisse freiliegen; sonst fehlen Länge und Zeilen.
	var ergebnisse_da: bool = false
	## Länge in Sekunden (Ende − Beginn); 0, solange die Ergebnisse nicht freiliegen oder kein Ende feststeht.
	var laenge_s: int = 0
	## Die Zeilen in Log-Reihenfolge, die Zeile „Rest“ ([constant ART_REST]) zuletzt, wenn es sie gibt.
	var zeilen: Array[Zeile] = []
	## Die Zeile „zusammen“ (Gesamtwirkung); null bei einem Eingriff und solange die Ergebnisse fehlen.
	var zusammen: Zeile = null


## Eine Zeile (Eingriff, Rest oder „zusammen“) als Kopie.
class Zeile extends RefCounted:
	var eingriff_id: int = 0
	## Kommandoart als Name, bei Rest [constant ART_REST].
	var art: StringName = &""
	## Ziel je Art (Linie, Fach-Code oder Hafen).
	var ziel: int = 0
	## Bausteine des Satzes: alter und neuer Wert, dominanter Erklärwert (0 bis 3) und Beiträge der Erklärwerte.
	var alter_wert: int = 0
	var neuer_wert: int = 0
	var ursache: int = 0
	var beitraege: Array[int] = []
	## Fertiger Satz; leer, solange der Host keine Texte lädt.
	var satz: String = ""
	## Zustand des Eintrags ([enum NachweisZustand.Wert]).
	var zustand: int = NachweisZustand.Wert.OFFEN
	## Wahr, wenn ein Ergebnis vorliegt; falsch bei „nicht ermittelt“.
	var ermittelt: bool = false
	## Grund bei „nicht ermittelt“, sonst leer.
	var grund: StringName = &""
	## Stufen-Index des Ergebnisses (−3 bis +3) und der Prognose.
	var se: int = 0
	var sp: int = 0
	## Betrag: Betriebsergebnis-Differenz als Rohzahl (zu [member NachweisLesesicht.skala_geld]).
	var betrag: int = 0
	## Vergleichscode (−1, 0, +1, 2 oder 9 ohne Prognose).
	var vergleich: int = 9
	## `se − sp`; nur gültig, wenn [member abstand_da] wahr ist.
	var abstand: int = 0
	var abstand_da: bool = false
	## Wahr, wenn die Zeile für die Trefferquote zählt (nur mit Prognose).
	var fuer_trefferquote: bool = false
	## Wahr, wenn der Eingriff eine Bahn auf der Karte hat (nicht bei Kaikauf, Rest und aufgelöster Linie).
	var hat_bahn: bool = false
	## Wahr, wenn die Karte die Kerbe zeigt: Bahn, ermittelt und Zustand Gesehen (ADR-0015 Lücke 3).
	var kerbe: bool = false
	## Wahr, wenn die Linie des Eingriffs im selben Fenster aufgelöst wurde, vor oder nach dem Eingriff (GDD AC-47).
	var aufgeloest: bool = false
	## Wahr bei Linien- und Kaikauf („Einmalig gezahlt“); [member gezahlt] ist der Preis als Rohzahl.
	var einmalig_gezahlt: bool = false
	var gezahlt: int = 0
	## Eingriffs-ID des früheren Eingriffs, den dieser zurücknimmt; [constant Kennungen.KEIN_EINGRIFF] sonst.
	var ruecknahme_von: int = 0
	## Bausteine der Ergebniskarte (ADR-0015 Nachtrag 2026-12-22), nur bei ermittelter Zeile, sonst die Grundwerte: Umlauf der
	## Linie in Sekunden ([constant NachweisEintrag.KEIN_UMLAUF] ohne), Merker „noch kein Schiff zugeteilt“ und der Wert des
	## dominanten Erklärwerts für das Warum ([member ergebnis_v_da] falsch: kein Warum). Den Satz baut die Darstellung.
	var umlauf_s: int = NachweisEintrag.KEIN_UMLAUF
	var ohne_schiff: bool = false
	var ergebnis_v: int = 0
	var ergebnis_v_da: bool = false


## Baut die Sicht aus dem Stand von [param quelle]; ändert nichts.
static func bauen(quelle: Nachweis) -> NachweisLesesicht:
	var sicht: NachweisLesesicht = NachweisLesesicht.new()
	var alle: Array[NachweisEintrag] = quelle.eintraege()
	for t_z: int in quelle.fenster_beginne():
		var f: NachweisFenster = quelle.fenster_zu(t_z)
		if f != null:
			sicht.fenster.append(_fenster_bauen(quelle, f, alle))
	return sicht


static func _fenster_bauen(quelle: Nachweis, f: NachweisFenster, alle: Array[NachweisEintrag]) -> FensterSicht:
	var s: FensterSicht = FensterSicht.new()
	s.beginn_s = f.t_z
	s.zustand = f.zustand
	s.ergebnisse_da = f.freigegeben and f.fertig
	if not s.ergebnisse_da:
		return s
	s.laenge_s = maxi(0, f.ende_s - f.t_z) if f.ende_s >= 0 else 0
	for eintrag: NachweisEintrag in alle:
		if eintrag.t_z == f.t_z:
			s.zeilen.append(_zeile(quelle, f, eintrag, alle))
	if f.rest != null:
		s.zeilen.append(_zeile(quelle, f, f.rest, alle))
	if f.zusammen != null:
		s.zusammen = _zeile(quelle, f, f.zusammen, alle)
	return s


static func _zeile(quelle: Nachweis, f: NachweisFenster, e: NachweisEintrag, alle: Array[NachweisEintrag]) -> Zeile:
	var z: Zeile = Zeile.new()
	var ist_rest: bool = e == f.rest
	var echt: bool = not ist_rest and e != f.zusammen
	z.eingriff_id = e.eingriff_id
	z.art = ART_REST if ist_rest else e.kommando_art
	z.ziel = e.ziel
	z.alter_wert = e.alter_wert
	z.neuer_wert = e.neuer_wert
	z.ursache = e.ursache
	z.beitraege = e.beitraege.duplicate()
	z.zustand = f.zustand
	z.grund = e.grund
	z.ermittelt = e.grund == NachweisEintrag.GRUND_KEIN and e.fertig
	if z.ermittelt:
		z.se = e.se
		z.sp = e.sp
		z.betrag = e.ergebnis
		z.vergleich = e.vergleich
		z.abstand_da = e.hat_prognose
		z.abstand = e.abstand if e.hat_prognose else 0
		z.fuer_trefferquote = e.fuer_trefferquote and e.hat_prognose
		z.umlauf_s = e.umlauf_s
		z.ohne_schiff = e.ohne_schiff
		z.ergebnis_v = e.ergebnis_v if e.ergebnis_v_gueltig else 0
		z.ergebnis_v_da = e.ergebnis_v_gueltig
	if not echt:
		return z
	var linie_ziel: bool = e.kommando_art in [NachweisSatz.ART_TAKT, NachweisSatz.ART_SCHIFFSZAHL, NachweisSatz.ART_LINIE_KAUFEN,
			NachweisSatz.ART_LINIE_AUFLOESEN]
	if linie_ziel:
		# GDD AC-47: „im selben Fenster ist A aufgelöst“, unabhängig von der Reihenfolge der Eingriffe. Die Zeile von
		# `linie_aufloesen` selbst gilt ebenfalls als aufgelöst und hat keine Bahn: Die Linie besteht nicht mehr (GDD Regel 14, Edge Case).
		for andere: NachweisEintrag in alle:
			if andere.t_z == e.t_z and andere.kommando_art == NachweisSatz.ART_LINIE_AUFLOESEN and andere.ziel == e.ziel:
				z.aufgeloest = true
	z.hat_bahn = not z.aufgeloest and e.kommando_art in [NachweisSatz.ART_TAKT, NachweisSatz.ART_SCHIFFSZAHL,
			NachweisSatz.ART_GRUNDSATZ, NachweisSatz.ART_LINIE_KAUFEN]
	z.kerbe = z.hat_bahn and z.ermittelt and f.zustand == NachweisZustand.Wert.GESEHEN
	z.einmalig_gezahlt = e.kommando_art in [NachweisSatz.ART_LINIE_KAUFEN, NachweisSatz.ART_KAI_KAUFEN]
	z.gezahlt = e.betrag if z.einmalig_gezahlt else 0
	z.ruecknahme_von = quelle.ruecknahme_von(e.eingriff_id)
	return z
