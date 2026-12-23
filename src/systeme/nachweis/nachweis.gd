## Modulhülle des Nachweises (Nachweis Story 003, ADR-0006 §3, ADR-0005 §7): setzt den [NachweisPort] um, den der Kern
## als einzigen Weg zum Nachweis ruft. Der Nachweis ist kein registriertes Fachsystem ([Fachsystem]) und hat keinen
## Zustandsabschnitt; er sendet und prüft keine Kommandos und schreibt nie in Simulationszustand, Log oder Prüfsumme.
## Der Host meldet ihn vor dem Laden mit `Kern.nachweis_anmelden` an, höchstens einmal. Die Fensterdaten holt der Kern
## mit [method fensterdaten_lesen] und gibt sie nach dem Laden mit [method zuruecksetzen] zurück (nach der Gründung: null).
## Story 006: Bei jedem angenommenen Eingriff legt er einen [NachweisEintrag] an und gibt die Kontrollaufträge zurück.
## Fachlogik folgt in den Stories 007 bis 018; Eingaben, die der Nachweis braucht, kommen über den Konstruktor.
class_name Nachweis
extends NachweisPort

## Schlüssel der Liste offener Aufträge in den Fensterdaten (Port-Doku, simulationskern/054 AC-B15).
const SCHLUESSEL_AUFTRAEGE: StringName = &"auftraege"
## Schlüssel der Version des Nachweis-Teils der Fensterdaten (Story 022); fehlt er, gilt das alte Format mit nur `auftraege`.
const SCHLUESSEL_VERSION: StringName = &"version"
## Schlüssel der Fenster, aller Einträge und von `t_z` des letzten Zwischenstands (Story 022).
const SCHLUESSEL_FENSTER: StringName = &"fenster"
const SCHLUESSEL_EINTRAEGE: StringName = &"eintraege"
const SCHLUESSEL_T_Z_AKTUELL: StringName = &"t_z_aktuell"
## Version des Nachweis-Teils der Fensterdaten. 1: Fenster als Texte (siehe [method NachweisFenster.zu_wertbaum]), Einträge als
## Texte (siehe [method NachweisEintrag.zu_text]). 2: Einträge zusätzlich mit `umlauf_s`, `ergebnis_v` und zwei Bits
## (ADR-0015 Nachtrag 2026-12-22).
const FENSTERDATEN_VERSION: int = 2
## Älteste Version der Fensterdaten, die [method zuruecksetzen] noch liest (Migration, ADR-0015 Nachtrag 2026-12-22).
const FENSTERDATEN_VERSION_MIN: int = 1
## Fehlerart beim FehlerPort, wenn ein Teil der Fensterdaten beim Laden nicht lesbar ist (er entfällt, der Rest bleibt).
const ART_FENSTERDATEN_UNLESBAR: StringName = &"nachweis_fensterdaten_unlesbar"
## Rückgabe von [method naechste_grenze_s], wenn kein Fenster offen ist.
const KEINE_GRENZE: int = -1

## Rückgabe von [method eintrag_zustand] ohne Eintrag.
const ZUSTAND_UNBEKANNT: int = -1

## Fehlerart: `skala_geld` fehlt beim Bau der Lesesicht (einmal gemeldet).
const ART_SKALA_GELD_FEHLT: StringName = &"nachweis_skala_geld_fehlt"
## Fehlerart beim FehlerPort, wenn beim Fertigstellen keine drei Stufen-Schwellen vorliegen.
const ART_SCHWELLEN_FEHLEN: StringName = &"nachweis_schwellen_fehlen"
## Fehlerart beim FehlerPort, wenn die Quelle von `fenster_max_s` keine Ganzzahl ≥ 0 liefert (es entsteht kein Fenster).
const ART_FENSTER_MAX_UNGUELTIG: StringName = &"nachweis_fenster_max_ungueltig"
## Fehlerart beim FehlerPort, wenn der Kern einen Grund meldet, den er nicht melden darf (Programmfehler; nichts wird abgelegt).
const ART_GRUND_UNBEKANNT: StringName = &"nachweis_grund_unbekannt"
## Fehlerart beim FehlerPort, wenn ein neuer Kontrollauftrag in einem schon freigegebenen Fenster entsteht (er wird nicht geführt).
const ART_AUFTRAG_NACH_FREIGABE: StringName = &"nachweis_auftrag_nach_freigabe"
## Schlüssel in der Antwort der Ablage-Quelle: `delta` und `erl(Basis)` je erreichtem Messpunkt (je eine `Array[int]`).
const ABLAGE_DELTA: String = "delta"
const ABLAGE_ERL_BASIS: String = "erl_basis"

## Kommandoarten (Namen; der Scan verbietet fremde Klassen, ADR-0005 §8).
const ART_TAKT_SETZEN: StringName = &"takt_setzen"
const ART_SCHIFFSZAHL_SETZEN: StringName = &"schiffszahl_setzen"
const ART_GRUNDSATZ_SETZEN: StringName = &"grundsatz_setzen"
const ART_LINIE_KAUFEN: StringName = &"linie_kaufen"
const ART_KAI_KAUFEN: StringName = &"kai_kaufen"
const ART_LINIE_AUFLOESEN: StringName = &"linie_aufloesen"
## Nutzdaten-Schlüssel. Belegt: `linie`, `stufe` (Liniennetz), `soll` (Schiffe), `fach`, `wahl` (Engpass) und die vom Kern
## vorgemerkten Quellen unter [constant KommandoDienst.NUTZ_NEUE_QUELLEN] (Liste; die Linie von `linie_kaufen` steht an
## erster Stelle, `kommando_dienst.gd` `kommando_senden`). VORLÄUFIG, nicht belegt: `hafen` und `zahl` von `kai_kaufen`;
## das GDD Investitionen und Netzstile (Kommandotabelle) nennt nur „Hafen, Zahl, Kaufpreis“, und `kai_kaufen` ist noch
## nicht gebaut (investitionen/009). Dort abgleichen; bis dahin ist das Ziel eines Kaikaufs 0, wenn der Schlüssel fehlt.
const NUTZ_LINIE: String = "linie"
const NUTZ_STUFE: String = "stufe"
const NUTZ_SOLL: String = "soll"
const NUTZ_FACH: String = "fach"
const NUTZ_WAHL: String = "wahl"
const NUTZ_HAFEN: String = "hafen"
const NUTZ_ZAHL: String = "zahl"
## Code eines Grundsatz-Fachs oder einer Wahl, die in den übergebenen Listen fehlt.
const CODE_UNBEKANNT: int = -1

## Das Fenster [param t_z] ist von Bereit auf Gesehen gewechselt (genau einmal je Wechsel); der Host bindet es an
## `Teil2Bedingung.nachweis_gesehen` (host/028).
signal gesehen(t_z: int)

## Die Fensterdaten als Wertbaum; `auftraege` ist eine Liste von Paaren `[t_z, eingriff_id]`.
var _fensterdaten: Dictionary = {}
## Gleiche Kontingentgrenzen wie der Kern ([KontrollPlaner]); der Nachweis zählt die Plätze nie anders.
var _planer: KontrollPlaner
## Liefert den Planer des Kerns zum Zeitpunkt der Meldung (`func() -> KontrollPlaner`); hat Vorrang vor [member _planer].
## Der Kern baut seinen Planer bei `klasse_b_uebernehmen` neu, deshalb liest der Nachweis ihn je Aufruf.
var _planer_quelle: Callable = Callable()
## Wahr, sobald die Warnung „ohne Planer“ ausgegeben wurde (einmal je Nachweis).
var _warnung_planer: bool = false
## Wahr, sobald die Warnung „ohne FehlerPort“ ausgegeben wurde (einmal je Nachweis).
var _warnung_fehler: bool = false
## Wahr, wenn der Konstruktor einen Planer erhielt.
var _planer_gegeben: bool = false
## `takt_stufen_s` der Liniennetz-Regeldaten (Index 0 der längste Takt), um die Stufe in Sekunden zu lesen.
var _takt_stufen_s: Array[int]
## Fach (StringName) auf die Wahlliste des Fachs; Reihenfolge der Schlüssel und Listen = Code (Engpass: Index der Wahl).
var _grundsatz_wahlen: Dictionary
## Übrige Klasse-B-Werte des Nachweises (Story nachweis/004); `null`, bis der Host sie setzt.
var _stellschrauben: NachweisStellschrauben = null
## Liefert die Stufen-Schwellen in Promille (`func() -> Array[int]`: klein, mittel, groß) frisch je Aufruf. Die Prognose besitzt die
## Werte; der Host bindet die Quelle und reicht Zahlen durch (keine Klasse eines anderen Systems, keine Kopie im Nachweis).
var _schwellen_quelle: Callable = Callable()
## Liefert `fenster_max_s` (`func() -> int`, Klasse B des Kerns) beim Anlegen eines Zwischenstands; der Wert wird im Fenster festgeschrieben.
var _fenster_max_quelle: Callable = Callable()
## Der Zwischenstand, dessen Annahme das Fenster noch öffnen muss (Story 008); null ohne einen solchen.
var _ausstehend: NachweisFenster = null
## Geöffnete Fenster in Öffnungsreihenfolge.
var _fenster: Array[NachweisFenster] = []
## Liefert die Prognose-Ablage je Eingriffs-ID (`func(eingriff_id: int) -> Dictionary`): leer ohne Eintrag, sonst `delta` und
## `erl_basis` je erreichtem Messpunkt. Der Nachweis liest sie nur beim Fertigstellen und hält keine Kopie (ADR-0005 §7).
var _ablage_quelle: Callable = Callable()
## Meldestelle für Fehlaufrufe (der Host bindet den Port des Hauptverlaufs).
var _fehler: FehlerPort = FehlerPort.new()
## Quelle von `skala_geld` (`func() -> int`); ungültig, solange der Host sie nicht bindet.
var _skala_geld_quelle: Callable = Callable()
## Wahr, sobald das Fehlen von `skala_geld` gemeldet wurde.
var _skala_gemeldet: bool = false
## Wahr, sobald der Host eine Meldestelle gebunden hat; sonst warnt das erste Fertigstellen einmal.
var _fehler_gebunden: bool = false
## Liefert die Eingaben zum Fertigstellen (`func() -> NachweisFertigstellen.FertigEingaben`); ist sie gebunden, rechnet jede Freigabe
## das Fenster sofort fertig (Story 015). Ohne Quelle ruft der Host [method fenster_fertigstellen] selbst.
var _fertig_quelle: Callable = Callable()
## Alle Einträge in Annahmereihenfolge.
var _eintraege: Array[NachweisEintrag] = []
## `t_z` des Fensters, dessen Zwischenstand zuletzt angelegt wurde; -1 vor dem ersten.
var _t_z_aktuell: int = -1
## `t_z` auf den Plan des Fensters.
var _plaene: Dictionary[int, FensterPlan] = {}


## Eingriffe eines Fensters in Log-Reihenfolge, für die Kontingente.
class FensterPlan:
	extends RefCounted
	var ids: Array[int] = []
	var arten: Array[StringName] = []
	## Wahr, wenn der Auftrag ohne alle Eingriffe schon zurückgegeben wurde.
	var ohne_alle_gemeldet: bool = false


## [param planer] trägt die Kontingentgrenzen des Kerns (null: Vorgaben). [param takt_stufen_s] übersetzt die Stufe von
## `takt_setzen` in Sekunden (leer: der neue Takt lautet 0). [param grundsatz_wahlen] bildet je Fach (StringName) die
## Wahlliste ab; der Index des Fachs unter den Schlüsseln und der Index der Wahl in der Liste sind die Codes.
func _init(planer: KontrollPlaner = null, takt_stufen_s: Array[int] = [], grundsatz_wahlen: Dictionary = {}) -> void:
	_planer_gegeben = planer != null
	_planer = planer if planer != null else KontrollPlaner.new()
	_takt_stufen_s = takt_stufen_s.duplicate()
	_grundsatz_wahlen = grundsatz_wahlen.duplicate(true)
	_leeren()


## Bindet den Planer des Kerns: [param quelle] ist `func() -> KontrollPlaner` (der Host übergibt
## `func() -> KontrollPlaner: return kern.kontroll_planer()`). Der Nachweis zählt die Plätze dann mit denselben Grenzen
## wie der Kern (Klasse B, [method KontrollPlaner.aus_klasse_b]).
func planer_quelle_setzen(quelle: Callable) -> void:
	_planer_quelle = quelle


## Setzt die Tabellen, die Stufe und Grundsatz in Zahlen übersetzen (siehe [method _init]); der Host liest sie aus den
## Regeldaten von Liniennetz (`takt_stufen_s`) und Engpass (Wahllisten je Fach).
func zieltabellen_setzen(takt_stufen_s: Array[int], grundsatz_wahlen: Dictionary) -> void:
	_takt_stufen_s = takt_stufen_s.duplicate()
	_grundsatz_wahlen = grundsatz_wahlen.duplicate(true)


## Übernimmt die übrigen Klasse-B-Werte des Nachweises. Der Host ruft das beim Aufbau. Die Schließzeiten der Darstellung
## bekommt der Nachweis nie (ADR-0013).
func stellschrauben_setzen(stellschrauben: NachweisStellschrauben) -> void:
	_stellschrauben = stellschrauben


## Die übrigen Klasse-B-Werte des Nachweises; `null`, solange der Host sie nicht gesetzt hat.
func stellschrauben() -> NachweisStellschrauben:
	return _stellschrauben


## Bindet die Quelle der Stufen-Schwellen: [param quelle] ist `func() -> Array[int]` (klein, mittel, groß in Promille). Der Host
## bindet eine Methode, die die Werte je Aufruf aus den Einstellungen der Prognose liest.
func schwellen_quelle_setzen(quelle: Callable) -> void:
	_schwellen_quelle = quelle


## Die Stufen-Schwellen (klein, mittel, groß) in Promille, frisch aus der Quelle; leer ohne gültige Quelle.
func schwellen_lesen() -> Array[int]:
	var ergebnis: Array[int] = []
	if _schwellen_quelle.is_valid():
		ergebnis.assign(_schwellen_quelle.call() as Array)
	return ergebnis


## Bindet die Quelle der Prognose-Ablage: [param quelle] ist `func(eingriff_id: int) -> Dictionary` (leer ohne Eintrag, sonst
## `delta` und `erl_basis`, je `Array[int]` über die erreichten Messpunkte). Der Host reicht einen schmalen Lese-Zugang durch.
func ablage_quelle_setzen(quelle: Callable) -> void:
	_ablage_quelle = quelle


## Bindet die Meldestelle für Fehlaufrufe ([FehlerPort] des Hauptverlaufs). Der Host muss sie binden; ohne Aufruf zählt ein eigener
## Port, den niemand liest, und das erste Fertigstellen gibt dazu eine Warnung aus.
func fehler_setzen(fehler: FehlerPort) -> void:
	_fehler = fehler
	_fehler_gebunden = fehler != null


## Stellt den Eintrag fertig (Story 012, GDD Regel 6): liest die Prognose-Ablage der Eingriffs-ID erst jetzt, wählt den
## Messpunkt zur [param laenge_s] aus [param messpunkte_s] (Regeldaten der Prognose), rechnet `sp` und `se` mit den
## Schwellen von jetzt und schreibt `sp`, `se`, `ergebnis`, `basis` und `vergleich` fest. Nachweis-Ergebnis [param ergebnis]
## und kumulierte Erlöse der Kontrolle am Fensterende [param erl_kontrolle_ende] liefert der Aufrufer (Stories 009 und 015);
## [param bk_min] ist das kleinste `betriebskosten_tag`. Investitionen sind immer „ohne Prognose“ und lesen die Ablage nicht.
## Ist der Eingriff unbekannt, schon fertig oder sind die drei Schwellen nicht streng aufsteigend in 0 bis 1000
## (Fehler [constant ART_SCHWELLEN_FEHLEN] über den [FehlerPort]), ändert der Aufruf nichts. Die Festwerte (`fertig`, `sp`,
## `se`, `ergebnis`, `basis`, `vergleich`, `abstand`, `fuer_trefferquote`) stehen im [NachweisEintrag] und teilen dessen Persistenz
## (Stories 022 und 027). Die Gültigkeit von `erl_ti` prüft Story 014, nicht diese Methode.
func eintrag_fertigstellen(eingriff_id: int, laenge_s: int, ergebnis: int, erl_kontrolle_ende: int,
		messpunkte_s: Array[int], bk_min: int) -> void:
	var eintrag: NachweisEintrag = eintrag_finden(eingriff_id)
	if eintrag == null or eintrag.fertig:
		return
	if not _fehler_gebunden and not _warnung_fehler:
		_warnung_fehler = true
		push_warning("Nachweis: kein FehlerPort gebunden; Fehlaufrufe werden nicht beim Host gezählt")
	var pm: Array[int] = schwellen_lesen()
	if pm.size() != 3 or pm[0] < 0 or pm[0] >= pm[1] or pm[1] >= pm[2] or pm[2] > 1000:
		_fehler.melden(ART_SCHWELLEN_FEHLEN, eingriff_id)
		return
	var basis: int = NachweisBasis.basis(laenge_s, erl_kontrolle_ende - eintrag.erl_ti, bk_min, _fehler)
	var se: int = NachweisStufe.stufe_idx(ergebnis, basis, pm[0], pm[1], pm[2])
	var ablage: Dictionary = _ablage_lesen(eintrag)
	var delta: Array[int] = _int_liste(ablage.get(ABLAGE_DELTA, []))
	var erl_basis: Array[int] = _int_liste(ablage.get(ABLAGE_ERL_BASIS, []))
	var idx: int = NachweisVergleich.messpunkt_index(laenge_s, mini(delta.size(), erl_basis.size()), messpunkte_s)
	eintrag.hat_prognose = idx >= 0
	eintrag.sp = 0
	eintrag.abstand = 0
	if idx >= 0:
		eintrag.sp = NachweisVergleich.sp(delta[idx], erl_basis[idx], messpunkte_s[idx], bk_min, pm[0], pm[1], pm[2], _fehler)
		eintrag.abstand = NachweisVergleich.abstand(eintrag.sp, se)
	eintrag.se = se
	eintrag.ergebnis = ergebnis
	eintrag.basis = basis
	eintrag.vergleich = NachweisVergleich.vergleich(eintrag.sp, se, eintrag.hat_prognose)
	eintrag.fuer_trefferquote = eintrag.hat_prognose
	eintrag.fertig = true


## Bindet die Quelle der Eingaben zum Fertigstellen ([param quelle] ist `func() -> NachweisFertigstellen.FertigEingaben`).
func fertig_quelle_setzen(quelle: Callable) -> void:
	_fertig_quelle = quelle


## Rechnet das freigegebene Fenster [param t_z] einmal fertig (Story 015, GDD Regeln 7, 11 und 12): je Eingriff mit Platz
## `ergebnis`, `basis`, `se`, `sp`, `vergleich`, `abstand` und `ursache`, bei k ≥ 2 die Zeilen Rest und „zusammen“, danach stehen
## die Werte fest. Ein Eintrag mit `erl_ti_gueltig` falsch lautet „nicht ermittelt (Wert ungültig)“, weil seine `basis` sonst
## geschätzt wäre. Wahr bei Wirkung; falsch, wenn das Fenster fehlt, nicht freigegeben, schon fertig oder ohne Hauptwert ist oder
## Schwellen oder Stellschrauben fehlen (Fehler über den [FehlerPort]).
func fenster_fertigstellen(t_z: int, eingaben: NachweisFertigstellen.FertigEingaben) -> bool:
	var fenster: NachweisFenster = fenster_zu(t_z)
	if fenster == null or eingaben == null or not fenster.freigegeben or fenster.fertig or fenster.haupt == null:
		return false
	var pm: Array[int] = schwellen_lesen()
	if not NachweisFertigstellen.pm_gueltig(pm):
		_fehler.melden(ART_SCHWELLEN_FEHLEN, t_z)
		return false
	if _stellschrauben == null:
		_fehler.melden(NachweisFertigstellen.ART_STELLSCHRAUBEN_FEHLEN, t_z)
		return false
	var plaetze: Array[NachweisEintrag] = []
	for eintrag: NachweisEintrag in _eintraege:
		if eintrag.t_z == t_z and eintrag.platz:
			plaetze.append(eintrag)
	for eintrag: NachweisEintrag in _eintraege:
		if eintrag.t_z == t_z:
			eintrag.k = plaetze.size()
	var einzelne: Array[Dictionary] = []
	var teu_alle: bool = true
	var platz_grund: StringName = NachweisEintrag.GRUND_KEIN
	for eintrag: NachweisEintrag in plaetze:
		var wert: Messwerte = fenster.kontrollwerte.get(eintrag.eingriff_id, null)
		if wert == null:
			var grund_platz: StringName = fenster.kontrollgruende.get(eintrag.eingriff_id, NachweisEintrag.GRUND_KEIN)
			if grund_platz == NachweisEintrag.GRUND_KEIN:
				# Dateninkonsistenz: Die Freigabe verlangt Wert oder Grund je Auftrag; der Eintrag lautet „nicht ermittelt“.
				_fehler.melden(NachweisFertigstellen.ART_AUFTRAG_OHNE_WERT, eintrag.eingriff_id)
				grund_platz = NachweisEintrag.GRUND_WERT_UNGUELTIG
				if eintrag.grund == NachweisEintrag.GRUND_KEIN:
					NachweisFertigstellen.nicht_ermittelt(eintrag, grund_platz)
			if platz_grund == NachweisEintrag.GRUND_KEIN:
				platz_grund = grund_platz
			continue
		var erg: Dictionary[StringName, int] = NachweisFertigstellen.ergebnisse_je_art(fenster.zwischen, fenster.haupt, wert, _fehler)
		einzelne.append(erg)
		teu_alle = teu_alle and wert.teu_gueltig
		if eintrag.grund == NachweisEintrag.GRUND_KEIN:
			_eintrag_rechnen(fenster, eintrag, wert, erg, eingaben)
	if plaetze.size() >= 2:
		var grund_zusammen: StringName = fenster.kontrollgruende.get(Kennungen.KEIN_EINGRIFF, NachweisEintrag.GRUND_KEIN)
		if grund_zusammen == NachweisEintrag.GRUND_KEIN and not fenster.kontrollwerte.has(Kennungen.KEIN_EINGRIFF):
			_fehler.melden(NachweisFertigstellen.ART_AUFTRAG_OHNE_WERT, Kennungen.KEIN_EINGRIFF)
			grund_zusammen = NachweisEintrag.GRUND_WERT_UNGUELTIG
		if grund_zusammen == NachweisEintrag.GRUND_KEIN and not fenster.wert_gueltig():
			grund_zusammen = NachweisEintrag.GRUND_WERT_UNGUELTIG
		var grund_rest: StringName = grund_zusammen if grund_zusammen != NachweisEintrag.GRUND_KEIN else platz_grund
		NachweisFertigstellen.rest_rechnen(fenster, einzelne, teu_alle, grund_zusammen, grund_rest, eingaben, pm, _stellschrauben, _fehler)
	fenster.fertig = true
	return true


## Die Rücknahme in einem fertigen Fenster (Story 017, GDD Edge Cases): die Eingriffs-ID des früheren Eingriffs, den der Eingriff
## [param eingriff_id] zurücknimmt, sonst [constant Kennungen.KEIN_EINGRIFF]. Gilt nur für Einträge mit Platz im fertigen Fenster
## ([method NachweisSatz.ist_ruecknahme]); gibt es mehrere Kandidaten, zählt der zuletzt angenommene. Es zählen nur benachbarte Paare: In einer Kette
## A→B→A→B nimmt jeder Eingriff den unmittelbar vorigen zurück, nicht den davor. Die Antwort wird jedes
## Mal aus den Einträgen abgeleitet, nichts davon steht in den Fensterdaten und keine Zahl ändert sich.
func ruecknahme_von(eingriff_id: int) -> int:
	var spaeter: NachweisEintrag = eintrag_finden(eingriff_id)
	if spaeter == null or not _ruecknahme_moeglich(spaeter):
		return Kennungen.KEIN_EINGRIFF
	for index: int in range(_eintraege.size() - 1, -1, -1):
		var frueher: NachweisEintrag = _eintraege[index]
		if frueher.t_z == spaeter.t_z and frueher.platz and NachweisSatz.ist_ruecknahme(frueher, spaeter):
			return frueher.eingriff_id
	return Kennungen.KEIN_EINGRIFF


## Die Eingriffs-ID des ersten späteren Eingriffs, dessen [method ruecknahme_von] [param eingriff_id] ist, sonst
## [constant Kennungen.KEIN_EINGRIFF]. Der Satz des früheren Eingriffs nutzt „galt nur …“, mit `t_i` der Rücknahme minus `t_i`
## des früheren als Dauer.
func zurueckgenommen_durch(eingriff_id: int) -> int:
	for e: NachweisEintrag in _eintraege:
		if ruecknahme_von(e.eingriff_id) == eingriff_id and eingriff_id != Kennungen.KEIN_EINGRIFF:
			return e.eingriff_id
	return Kennungen.KEIN_EINGRIFF


## Wahr, wenn im fertigen Fenster [param t_z] mindestens ein Eingriff einen anderen zurücknimmt: Dann nutzt der Rest den Satz
## der Rücknahme (`NachweisSatz.ruecknahme_rest`) und behält die Zeile „zusammen“.
func fenster_hat_ruecknahme(t_z: int) -> bool:
	for e: NachweisEintrag in _eintraege:
		if e.t_z == t_z and ruecknahme_von(e.eingriff_id) != Kennungen.KEIN_EINGRIFF:
			return true
	return false


## Die Einträge in Annahmereihenfolge (Kopie der Liste, die Einträge selbst sind geteilt).
func eintraege() -> Array[NachweisEintrag]:
	return _eintraege.duplicate()


## Bindet die Quelle von `skala_geld` ([param quelle] ist `func() -> int`; der Host reicht den Wert aus den Regeldaten der Wirtschaft durch,
## GDD Tuning Knobs: gelesen, nicht besessen).
func skala_geld_quelle_setzen(quelle: Callable) -> void:
	_skala_geld_quelle = quelle


## `skala_geld` frisch aus der Quelle; 0 ohne gültige Quelle oder bei einem Wert unter 1. Der Nachweis rät nie einen Wert.
func skala_geld_lesen() -> int:
	if not _skala_geld_quelle.is_valid():
		return 0
	var wert: Variant = _skala_geld_quelle.call()
	return wert as int if typeof(wert) == TYPE_INT and (wert as int) > 0 else 0


## `t_z` aller gehaltenen Fenster, das kleinste zuerst; auch ein Fenster ohne Eintrag (etwa zwischen Zwischenstand und erstem Eingriff).
func fenster_beginne() -> Array[int]:
	var beginne: Array[int] = []
	for f: NachweisFenster in _fenster:
		beginne.append(f.t_z)
	beginne.sort()
	return beginne


## Die Lesesicht des Nachweises (Story 020): Fenster und Zeilen als Kopien, ohne Rechnung und ohne Wirkung. `snapshot_id` und
## Spielzeit stempelt der Zugang am [LesesichtPort]. Fehlt `skala_geld` (keine Quelle oder ungültig), trägt die Sicht 0 und der
## [FehlerPort] hört einmal [constant ART_SKALA_GELD_FEHLT]; die Beträge sind dann nicht in Geld umzurechnen.
func lesesicht() -> Lesesicht:
	var sicht: NachweisLesesicht = NachweisLesesicht.bauen(self)
	sicht.skala_geld = skala_geld_lesen()
	if sicht.skala_geld == 0 and not _skala_gemeldet:
		_skala_gemeldet = true
		_fehler.melden(ART_SKALA_GELD_FEHLT, 0)
	return sicht


## Der Eintrag zur Eingriffs-ID, null wenn keiner besteht.
func eintrag_finden(eingriff_id: int) -> NachweisEintrag:
	for e: NachweisEintrag in _eintraege:
		if e.eingriff_id == eingriff_id:
			return e
	return null


## Bindet die Quelle von `fenster_max_s`: [param quelle] ist `func() -> int` (der Host reicht den Klasse-B-Wert des Kerns durch).
## Der Nachweis liest ihn beim Anlegen des Zwischenstands und schreibt ihn im Fenster fest. Ohne Quelle gibt es keine
## implizite Grenze `t_z + fenster_max_s`.
func fenster_max_quelle_setzen(quelle: Callable) -> void:
	_fenster_max_quelle = quelle


## Das Fenster mit diesem `t_z`; null, wenn keines geöffnet wurde.
func fenster_zu(t_z: int) -> NachweisFenster:
	for f: NachweisFenster in _fenster:
		if f.t_z == t_z:
			return f
	return null


## Zahl der geöffneten Fenster.
func fenster_anzahl() -> int:
	return _fenster.size()


## Das kleinste feststehende `t_ende` eines geöffneten Fensters ohne gesicherten Hauptwert (festes Ende aus Zielzeit oder
## Form (b), sonst `t_z` + festgeschriebenes `fenster_max_s`); [constant KEINE_GRENZE] ohne ein solches Fenster.
func naechste_grenze_s() -> int:
	var kleinste: int = KEINE_GRENZE
	for f: NachweisFenster in _fenster:
		if f.ist_gesichert():
			continue
		var g: int = f.grenze_s()
		if g != NachweisFenster.KEINE_GRENZE and (kleinste == KEINE_GRENZE or g < kleinste):
			kleinste = g
	return kleinste


## Sichert den Hauptwert genau einmal. Form (a) ([param vor_log_index] = -1): das ungesicherte Fenster, dessen Grenze
## [param t_ende] ist, wird bei `t_ende` gemessen. Form (b): das älteste ungesicherte Fenster, das ein früherer Eingriff
## als [param vor_log_index] geöffnet hat, wird bei `t_ende` (der Sekunde des Besuchs) gemessen und endet dort.
## Ohne passendes Fenster, bei gesichertem Hauptwert oder bei entfallenem Hauptwert ([method haupt_entfaellt]) ohne Wirkung. Ohne [param sichten] gilt der Wert als ungültig.
func fensterende_erreicht(t_ende: int, vor_log_index: int, sichten: LesesichtRegister) -> void:
	var ziel: NachweisFenster = null
	for f: NachweisFenster in _fenster:
		if f.ende_erreicht():
			continue
		if vor_log_index < 0:
			if f.grenze_s() == t_ende:
				ziel = f
				break
		elif f.log_index < vor_log_index and f.t_z <= t_ende:
			ziel = f
			break
	if ziel != null:
		for eintrag: NachweisEintrag in _eintraege:
			if eintrag.t_z == ziel.t_z:
				_linie_lesen(eintrag, sichten, true)
		ziel.sichern(_messen(sichten, t_ende))
		# Nach dem Laden kann der Kern den Beginn eines Versuchs melden, bevor die Wiedergabe das Fensterende erreicht (Story 023).
		ziel.zustand_anheben(NachweisZustand.Wert.WIRD_GERECHNET if ziel.gestartet else NachweisZustand.Wert.WARTET)
		_freigabe_pruefen(ziel)


## Setzt `t_ende` des offenen Fensters mit `t_z` < [param t_ziel] und ohne festes Ende (das erste, wenn mehrere gelten).
## Gesicherte Fenster, Fenster ohne Hauptwert, Fenster mit festem Ende und Fenster mit `t_z` ≥ `t_ziel` bleiben unberührt. Eine Zielzeit hinter
## `t_z + max_s` wird auf diese Grenze geklemmt (das Fenster endet nie später). Annahme: Der Kern hält höchstens ein
## offenes Fenster ohne festes Ende; gälten mehrere, träfe es das erste (älteste).
func zielzeit_bestaetigt(t_ziel: int) -> void:
	for f: NachweisFenster in _fenster:
		if not f.ende_erreicht() and not f.ende_fest() and f.t_z < t_ziel:
			f.ende_setzen(t_ziel if f.max_s < 0 else mini(t_ziel, f.t_z + f.max_s))
			return


## Liest die Werte am Zwischenstand einmal und hält sie für das Fenster, das die Annahme des Eingriffs mit
## [param eingriff_log_index] öffnet (Story 008). Ohne folgende Annahme öffnet er kein Fenster; ein neuer Zwischenstand
## ersetzt einen noch nicht geöffneten. `fenster_max_s` wird hier aus der Quelle gelesen und festgeschrieben.
func zwischenstand_angelegt(t_z: int, eingriff_log_index: int, sichten: LesesichtRegister) -> void:
	_t_z_aktuell = t_z
	var max_s: int = -1
	if _fenster_max_quelle.is_valid():
		var roh: Variant = _fenster_max_quelle.call()
		if typeof(roh) != TYPE_INT or (roh as int) < 0:
			_fehler.melden(ART_FENSTER_MAX_UNGUELTIG, t_z)
			_ausstehend = null
			return
		max_s = roh as int
	_ausstehend = NachweisFenster.new(t_z, eingriff_log_index, max_s, _messen(sichten, t_z))


## Legt für einen Eingriff (Besitzer Spieler, Eingriffs-ID ≠ 0) einen [NachweisEintrag] an und gibt die neuen
## Kontrollaufträge zurück: einen für den Eingriff, wenn er einen Platz hat, und genau einmal je Fenster den Auftrag ohne
## alle (Eingriffs-ID 0), sobald zwei Eingriffe einen Platz haben. Alles andere (ID 0, KI, Platzhalter, bekannte ID)
## liefert eine leere Liste ohne Eintrag. Betrag aus [member Wirkung.betrag], alter Wert
## aus [member Wirkung.alter_wert] (Story 007). `erl_ti` liest der Nachweis je Aufruf aus [param sichten] zur Sekunde [param zeit]
## und hält die Sicht nie darüber hinaus (ADR-0005 §3); ohne Register oder bei ungültiger Messung ist `erl_ti_gueltig` falsch.
func kommando_angenommen(kommando: Kommando, log_index: int, zeit: int, wirkung: Wirkung,
		sichten: LesesichtRegister) -> Array[KontrollAuftrag]:
	var auftraege: Array[KontrollAuftrag] = []
	if kommando == null or kommando.besitzer != KommandoDienst.BESITZER_SPIELER or kommando.eingriff_id == Kennungen.KEIN_EINGRIFF \
			or kommando.platzhalter or kommando.verworfen or eintrag_finden(kommando.eingriff_id) != null:
		return auftraege
	_fenster_oeffnen(log_index)
	if _t_z_aktuell < 0:
		push_warning("Nachweis: Eingriff %d ohne vorherigen Zwischenstand; t_z ist unbekannt (-1)" % kommando.eingriff_id)
	var plan: FensterPlan = _plaene.get(_t_z_aktuell, null)
	if plan == null:
		plan = FensterPlan.new()
		_plaene[_t_z_aktuell] = plan
	plan.ids.append(kommando.eingriff_id)
	plan.arten.append(kommando.art)
	var plaetze: Array[int] = _aktueller_planer().plaene(plan.ids, plan.arten)
	var eintrag: NachweisEintrag = NachweisEintrag.new()
	eintrag.eingriff_id = kommando.eingriff_id
	eintrag.kommando_art = kommando.art
	eintrag.ziel = _ziel(kommando)
	eintrag.neuer_wert = _neuer_wert(kommando)
	eintrag.betrag = wirkung.betrag if wirkung != null else 0
	eintrag.alter_wert = wirkung.alter_wert if wirkung != null else 0
	_erloes_lesen(eintrag, sichten, zeit)
	_linie_lesen(eintrag, sichten, false)
	eintrag.t_i = zeit
	eintrag.log_index = log_index
	eintrag.t_z = _t_z_aktuell
	eintrag.platz = plaetze.has(kommando.eingriff_id)
	eintrag.grund = NachweisEintrag.GRUND_KEIN if eintrag.platz else NachweisEintrag.GRUND_GRENZE_ERREICHT
	_eintraege.append(eintrag)
	if eintrag.platz:
		auftraege.append(_auftrag(eintrag))
		_auftrag_fuehren(eintrag.t_z, eintrag.eingriff_id)
	if not plan.ohne_alle_gemeldet and plaetze.has(Kennungen.KEIN_EINGRIFF):
		plan.ohne_alle_gemeldet = true
		# Der Verlauf ohne alle trägt nur Fenster und ID 0: Er lässt alle Eingriffe weg, hat also keine Art, kein Ziel, keinen
		# Wert und keinen Betrag (ADR-0001 KontrollAuftrag: „Eingriffs-ID 0 für den Verlauf ohne alle“).
		var ohne_alle: KontrollAuftrag = KontrollAuftrag.new()
		ohne_alle.t_z = _t_z_aktuell
		ohne_alle.eingriff_id = Kennungen.KEIN_EINGRIFF
		auftraege.append(ohne_alle)
		_auftrag_fuehren(_t_z_aktuell, Kennungen.KEIN_EINGRIFF)
	return auftraege


## Wahr, wenn die Maßnahme [param kommando] einen eigenen Nachweis hat (Prognose Story 023; GDD Regel 2, Prognose Regel 12): Es gibt
## ihren Eintrag mit Platz, oder sie bekäme als nächster Eingriff des laufenden Fensters einen. Der Kern meldet die Annahme
## zuerst der Prognose und dann dem Nachweis, darum fragt die Prognose vor dem Eintrag. Zählt mit demselben Planer wie
## [method kommando_angenommen]; reine Abfrage, sie ändert weder Plan noch Einträge. Ein Kommando ohne Eingriffs-ID, der KI
## oder ohne Wirkung (Platzhalter, verworfen) hat keinen.
func hat_eigenen_nachweis(kommando: Kommando) -> bool:
	if kommando == null or kommando.besitzer != KommandoDienst.BESITZER_SPIELER or kommando.eingriff_id == Kennungen.KEIN_EINGRIFF \
			or kommando.platzhalter or kommando.verworfen:
		return false
	var eintrag: NachweisEintrag = eintrag_finden(kommando.eingriff_id)
	if eintrag != null:
		return eintrag.platz
	var ids: Array[int] = []
	var arten: Array[StringName] = []
	var plan: FensterPlan = _plaene.get(_t_z_aktuell, null)
	if plan != null:
		ids = plan.ids.duplicate()
		arten = plan.arten.duplicate()
	ids.append(kommando.eingriff_id)
	arten.append(kommando.art)
	return _aktueller_planer().plaene(ids, arten).has(kommando.eingriff_id)


## Der Kern meldet den ersten gezählten Versuch eines Kontrollverlaufs (ADR-0015 Lücke 2a): Das Fenster [param t_z] rückt mit allen
## Einträgen auf Wird gerechnet vor, aber erst ab Wartet (vorher, vor dem gesicherten Hauptwert, rückt der Zustand nicht vor).
## `gestartet` (Story 022, wird mit den Fensterdaten gesichert) setzt jeder Aufruf für ein bekanntes Fenster, auch vor Wartet;
## [method fensterende_erreicht] rückt das Fenster dann gleich bis Wird gerechnet vor (Story 023).
## Spätere Aufrufe (weitere Aufträge, neue Versuche) und ein schon weiter gerücktes Fenster ändern den Zustand nicht, ein
## unbekanntes Fenster ändert nichts; die Drosselung meldet nichts und lässt den Zustand daher stehen.
func kontrolle_gestartet(t_z: int, _ohne_eingriff: int, _versuch: int) -> void:
	var fenster: NachweisFenster = fenster_zu(t_z)
	if fenster == null:
		return
	fenster.gestartet = true
	if fenster.zustand >= NachweisZustand.Wert.WARTET:
		fenster.zustand_anheben(NachweisZustand.Wert.WIRD_GERECHNET)


## Der Zustand des Eintrags zur Eingriffs-ID ([enum NachweisZustand.Wert]): der Zustand seines Fensters, Offen solange noch kein
## Fenster geöffnet ist; [constant ZUSTAND_UNBEKANNT] ohne Eintrag (auch nach dem Verwerfen, dann ist der Eintrag entfallen).
func eintrag_zustand(eingriff_id: int) -> int:
	var eintrag: NachweisEintrag = eintrag_finden(eingriff_id)
	if eintrag == null:
		return ZUSTAND_UNBEKANNT
	var fenster: NachweisFenster = fenster_zu(eintrag.t_z)
	return fenster.zustand if fenster != null else NachweisZustand.Wert.OFFEN


## Der Kern meldet ein festgestelltes Öffnen (ADR-0015 Lücke 3a, Story 019): Alle Fenster auf Gesehen rücken mit ihren Einträgen auf
## Im Logbuch. Fenster in anderen Zuständen (auch Bereit) bleiben. Danach läuft [method fenster_begrenzen] erneut, weil erst Im
## Logbuch ein Fenster verworfen werden darf. Ein Laden ohne Öffnen ruft das nicht.
func besuch_begonnen(_spielzeit_s: int) -> void:
	var gewechselt: bool = false
	for fenster: NachweisFenster in _fenster:
		if fenster.zustand == NachweisZustand.Wert.GESEHEN:
			gewechselt = fenster.zustand_anheben(NachweisZustand.Wert.IM_LOGBUCH) or gewechselt
	if gewechselt:
		fenster_begrenzen()


## Die Karte quittiert den Beginn der Schließ-Folge (ADR-0015 Lücke 3c, Story 019; der Host leitet `nachweis_folge_begonnen(t_z)`
## weiter): Das Fenster [param t_z] rückt mit allen Einträgen von Bereit auf Gesehen und meldet [signal gesehen] genau einmal. Wahr
## bei Wirkung. Ein unbekanntes Fenster, ein Fenster in einem anderen Zustand als Bereit und eine zweite Meldung ändern nichts und
## melden nichts.
func folge_begonnen(t_z: int) -> bool:
	var fenster: NachweisFenster = fenster_zu(t_z)
	if fenster == null or fenster.zustand != NachweisZustand.Wert.BEREIT:
		return false
	fenster.zustand_anheben(NachweisZustand.Wert.GESEHEN)
	gesehen.emit(t_z)
	return true


## Legt den Wert am Halt ab (Story 009): liest `messwerte_lesen(sichten, t_ende)` für den Verlauf ohne den Eingriff
## [param ohne_eingriff] (0: Verlauf ohne alle) und hält ihn im Fenster [param t_z]. Der Auftrag zählt dann als fertig; ein
## zweiter Aufruf für denselben Verlauf, ein Auftrag mit Grund und ein unbekannter Auftrag (etwa nach dem Laden) ändern
## nichts. Ohne [param sichten] ist der Wert ungültig (der Nachweis schätzt nie). Sind alle Aufträge des Fensters erledigt
## und ist das Fenster am Ende ([method NachweisFenster.ende_erreicht]), gibt es die Ergebnisse gemeinsam frei (Regel 7).
## Ein Halt für ein Fenster, das der Nachweis nicht kennt (etwa nach dem Laden, solange die Einträge nicht persistent sind),
## streicht den Auftrag nur aus der Liste der Fensterdaten; er legt nichts ab und meldet keinen Fehler.
func kontrolle_am_halt(t_z: int, ohne_eingriff: int, t_ende: int, sichten: LesesichtRegister) -> void:
	var fenster: NachweisFenster = fenster_zu(t_z)
	if fenster != null and fenster.auftrag_offen(ohne_eingriff):
		fenster.wert_ablegen(ohne_eingriff, _messen(sichten, t_ende))
	_auftrag_erledigt(t_z, ohne_eingriff)
	_freigabe_pruefen(fenster)


## Meldet, dass ein Auftrag endgültig ohne Wert endet (Story 009). [param grund] ist einer der drei Gründe des Kerns
## ([constant NachweisEintrag.GRUENDE_KERN]); jeder andere ist ein Programmfehler ([constant ART_GRUND_UNBEKANNT] über den
## [FehlerPort]) und wird nicht abgelegt. Ein Auftrag mit Wert oder Grund behält ihn (der erste Grund bleibt). Der Grund steht
## am Eintrag, sobald das Fenster freigegeben ist (Regel 7); fertige Aufträge behalten ihr Ergebnis. Der Kern kann
## `nicht_ermittelt` vor dem Fensterende melden (Verdrängung, Regeldaten-Wechsel, Laden); die Freigabe wartet dann auf das Ende.
## Beim Grund `regeldaten_geaendert` entfällt der Hauptwert des Fensters ([method haupt_entfaellt]): Der Kern baut sein Fenster beim
## Laden mit Regelwechsel geschlossen neu auf und liefert für das Fenster keinen Hauptwert mehr.
## Ein unbekanntes Fenster streicht den Auftrag nur aus der Liste der Fensterdaten, ohne Fehler.
func kontrolle_nicht_ermittelt(t_z: int, ohne_eingriff: int, grund: StringName) -> void:
	if not NachweisEintrag.GRUENDE_KERN.has(grund):
		_fehler.melden(ART_GRUND_UNBEKANNT, ohne_eingriff)
		return
	var fenster: NachweisFenster = fenster_zu(t_z)
	if fenster != null:
		fenster.grund_ablegen(ohne_eingriff, grund)
	_auftrag_erledigt(t_z, ohne_eingriff)
	# Laden mit Regelwechsel (Story 028, GDD Regel 12, AC-59): Der Kern baut sein Fenster geschlossen neu auf (`_besuch_verdrahten`,
	# `_laden_zeiten_uebernehmen`), auch beim Einspielen des Journals; es kommt kein Hauptwert mehr. Das Fenster endet ohne Hauptwert.
	if grund == NachweisEintrag.GRUND_REGELDATEN_GEAENDERT:
		haupt_entfaellt(t_z)
		return
	_freigabe_pruefen(fenster)


## Erklärt das Fenster [param t_z] für endgültig ohne Hauptwert (Regeldaten gewechselt), damit die Freigabe nicht auf ein Ende
## wartet, das nie kommt. Verdrahtet ist nur der Fall „Regeldaten geändert“ nach dem Laden (über [method kontrolle_nicht_ermittelt],
## Story 028); der [NachweisPort] kennt diesen Aufruf nicht. Die Verdrängung (Zwischenstand fehlt) braucht ihn nicht: Das Fenster
## des ältesten Zwischenstands ist dann durch den nächsten Eingriff schon geschlossen und gesichert (Story 026). Gibt frei, wenn
## alle Aufträge erledigt sind.
func haupt_entfaellt(t_z: int) -> void:
	var fenster: NachweisFenster = fenster_zu(t_z)
	if fenster == null or fenster.ist_gesichert():
		return
	fenster.haupt_entfallen = true
	fenster.zustand_anheben(NachweisZustand.Wert.WARTET)
	_freigabe_pruefen(fenster)


## Formel `wert_gueltig` (Story 014) für das Fenster [param t_z]: falsch, wenn eine Messung des Fensters ungültig ist (die Rest-Karte
## und „zusammen“ lauten dann ebenfalls „nicht ermittelt“, Story 015). Ein unbekanntes Fenster gilt als ungültig (nie schätzen).
func fenster_wert_gueltig(t_z: int) -> bool:
	var fenster: NachweisFenster = fenster_zu(t_z)
	return fenster != null and fenster.wert_gueltig()


## Wahr, wenn alle Aufträge des Fensters fertig oder endgültig „nicht ermittelt“ sind und die Ergebnisse freiliegen.
func fenster_freigegeben(t_z: int) -> bool:
	var fenster: NachweisFenster = fenster_zu(t_z)
	return fenster != null and fenster.freigegeben


## Der Wert am Halt des Verlaufs ohne [param ohne_eingriff] im Fenster [param t_z]; null, solange das Fenster nicht
## freigegeben ist, oder wenn der Auftrag keinen Wert hat. Teilergebnisse gibt es nicht.
func kontrollwert(t_z: int, ohne_eingriff: int) -> Messwerte:
	var fenster: NachweisFenster = fenster_zu(t_z)
	if fenster == null or not fenster.freigegeben:
		return null
	return fenster.kontrollwerte.get(ohne_eingriff, null)


## Der endgültige Grund „nicht ermittelt“ des Auftrags; [constant NachweisEintrag.GRUND_KEIN], solange das Fenster nicht
## freigegeben ist oder der Auftrag einen Wert hat.
func kontrollgrund(t_z: int, ohne_eingriff: int) -> StringName:
	var fenster: NachweisFenster = fenster_zu(t_z)
	if fenster == null or not fenster.freigegeben:
		return NachweisEintrag.GRUND_KEIN
	return fenster.kontrollgruende.get(ohne_eingriff, NachweisEintrag.GRUND_KEIN)


## Setzt die Fensterdaten nach dem Laden oder leert sie nach der Gründung ([param fensterdaten] = null). Ein Wert, der
## kein Wertbaum im Format von [method fensterdaten_lesen] ist, leert ebenfalls; unbrauchbare Paare in `auftraege` entfallen.
## Fenster und Einträge kommen aus `fenster` und `eintraege` (Version 2; Version 1 ohne die Bausteine der Ergebniskarte wird
## migriert, ADR-0015 Nachtrag 2026-12-22); ein nicht lesbarer Teil entfällt und wird über den
## [FehlerPort] gemeldet ([constant ART_FENSTERDATEN_UNLESBAR]). Ohne Version gilt das alte Format. Die Kontingentpläne werden
## aus den Einträgen neu gebaut.
func zuruecksetzen(fensterdaten: Variant) -> void:
	_leeren()
	if not fensterdaten is Dictionary:
		return
	var roh: Dictionary = fensterdaten as Dictionary
	var auftraege: Array = []
	var liste: Variant = roh.get(SCHLUESSEL_AUFTRAEGE, null)
	if liste is Array:
		for paar: Variant in (liste as Array):
			if _ist_paar(paar):
				auftraege.append([(paar as Array)[0], (paar as Array)[1]])
	# Unbekannte Schlüssel des alten Formats bleiben erhalten; die Schlüssel dieses Nachweises werden beim Lesen neu gebaut.
	_fensterdaten = roh.duplicate(true)
	for eigen: StringName in [SCHLUESSEL_VERSION, SCHLUESSEL_FENSTER, SCHLUESSEL_EINTRAEGE, SCHLUESSEL_T_Z_AKTUELL]:
		_fensterdaten.erase(eigen)
	_fensterdaten[SCHLUESSEL_AUFTRAEGE] = auftraege
	if not roh.has(SCHLUESSEL_VERSION):
		return
	if typeof(roh[SCHLUESSEL_VERSION]) != TYPE_INT or (roh[SCHLUESSEL_VERSION] as int) < FENSTERDATEN_VERSION_MIN \
			or (roh[SCHLUESSEL_VERSION] as int) > FENSTERDATEN_VERSION:
		_fehler.melden(ART_FENSTERDATEN_UNLESBAR, -1)
		return
	var version: int = roh[SCHLUESSEL_VERSION] as int
	var fenster_liste: Variant = roh.get(SCHLUESSEL_FENSTER, [])
	if fenster_liste is Array:
		for eintrag: Variant in (fenster_liste as Array):
			var f: NachweisFenster = NachweisFenster.aus_wertbaum(eintrag, version)
			if f == null or fenster_zu(f.t_z) != null or not _fenster_bekannt(f):
				_fehler.melden(ART_FENSTERDATEN_UNLESBAR, -1)
				continue
			_fenster.append(f)
	else:
		_fehler.melden(ART_FENSTERDATEN_UNLESBAR, -1)
	var eintrag_liste: Variant = roh.get(SCHLUESSEL_EINTRAEGE, [])
	if eintrag_liste is Array:
		for text: Variant in (eintrag_liste as Array):
			var e: NachweisEintrag = NachweisEintrag.aus_text(text as String, version) if text is String else null
			if e == null or eintrag_finden(e.eingriff_id) != null or not _kommandoart_bekannt(e.kommando_art):
				_fehler.melden(ART_FENSTERDATEN_UNLESBAR, -1)
				continue
			_eintraege.append(e)
			_plan_fortschreiben(e.t_z, e.eingriff_id, e.kommando_art)
	else:
		_fehler.melden(ART_FENSTERDATEN_UNLESBAR, -1)
	var aktuell: Variant = roh.get(SCHLUESSEL_T_Z_AKTUELL, -1)
	_t_z_aktuell = aktuell as int if typeof(aktuell) == TYPE_INT else -1


## Liefert eine Kopie der Fensterdaten; ändert nichts. Solange kein Auftrag, kein Fenster und kein Eintrag vorliegt, liefert
## sie `null` („keine Fensterdaten“): Der Kern schreibt den Platz-Abschnitt `fenster` nur bei einem Dictionary und
## lässt ihn sonst weg (`Kern._fenster_abschnitt_anhaengen`). Mit Fenstern oder Einträgen kommen `version`, `t_z_aktuell`,
## `fenster`, `eintraege` dazu (Story 022; ein noch nicht geöffneter Zwischenstand wird nicht gesichert); alle Zahlen sind Ganzzahlen, der Rest Texte und Listen.
func fensterdaten_lesen() -> Variant:
	if _ist_leer():
		return null
	var daten: Dictionary = _fensterdaten.duplicate(true)
	if _fenster.is_empty() and _eintraege.is_empty():
		return daten
	var fenster_liste: Array = []
	for f: NachweisFenster in _fenster:
		fenster_liste.append(f.zu_wertbaum())
	var eintrag_liste: Array = []
	for e: NachweisEintrag in _eintraege:
		eintrag_liste.append(e.zu_text())
	daten[SCHLUESSEL_VERSION] = FENSTERDATEN_VERSION
	daten[SCHLUESSEL_T_Z_AKTUELL] = _t_z_aktuell
	daten[SCHLUESSEL_FENSTER] = fenster_liste
	daten[SCHLUESSEL_EINTRAEGE] = eintrag_liste
	return daten


# Führt den Auftrag als offen: in der Liste der Fensterdaten (bis Wert oder Grund vorliegt) und im Fenster, sofern eines besteht.
func _auftrag_fuehren(t_z: int, ohne_eingriff: int) -> void:
	var fenster: NachweisFenster = fenster_zu(t_z)
	if fenster != null and fenster.freigegeben:
		_fehler.melden(ART_AUFTRAG_NACH_FREIGABE, ohne_eingriff)
		return
	var offen: Array = _fensterdaten[SCHLUESSEL_AUFTRAEGE] as Array
	if not offen.has([t_z, ohne_eingriff]):
		offen.append([t_z, ohne_eingriff])
	if fenster != null:
		fenster.auftrag_aufnehmen(ohne_eingriff)


# Streicht den Auftrag aus der Liste der Fensterdaten, sobald ein Wert oder Grund vorliegt (auch ohne bekanntes Fenster).
func _auftrag_erledigt(t_z: int, ohne_eingriff: int) -> void:
	var offen: Array = _fensterdaten[SCHLUESSEL_AUFTRAEGE] as Array
	var fenster: NachweisFenster = fenster_zu(t_z)
	if fenster != null and fenster.auftrag_offen(ohne_eingriff):
		return
	offen.erase([t_z, ohne_eingriff])


# Gibt das Fenster frei, sobald alle Aufträge erledigt sind UND das Fenster am Ende ist (Hauptwert gesichert oder endgültig
# entfallen). Beleg: Der Kern kann `kontrolle_nicht_ermittelt` vor dem Fensterende melden: `KontrollVerwaltung.verdraengen`
# (src/kern/kontroll_verwaltung.gd:113), `RegelWechsel.auftraege_verwerfen` (src/kern/regel_wechsel.gd:41) und
# `Kern._auftraege_nach_laden_melden` (src/kern/kern.gd:1801) kennen kein Fensterende. Ohne diese Bedingung stünden dann
# Ergebnisse, bevor der Hauptwert feststeht. Die Gründe wandern im selben Schritt an die Einträge (Regel 7); deren Stufenwerte
# bleiben leer.
func _freigabe_pruefen(fenster: NachweisFenster) -> void:
	if fenster == null or fenster.freigegeben or not fenster.alle_auftraege_erledigt() or not fenster.ende_erreicht():
		return
	fenster.freigegeben = true
	fenster.zustand_anheben(NachweisZustand.Wert.BEREIT)
	for eintrag: NachweisEintrag in _eintraege:
		if eintrag.t_z == fenster.t_z and fenster.kontrollgruende.has(eintrag.eingriff_id):
			eintrag.grund = fenster.kontrollgruende[eintrag.eingriff_id]
			eintrag.sp = 0
			eintrag.se = 0
			eintrag.abstand = 0
			eintrag.ergebnis = 0
			eintrag.vergleich = 9
			eintrag.hat_prognose = false
			eintrag.fuer_trefferquote = false
	if not fenster.wert_gueltig():
		_wert_ungueltig_setzen(fenster)
	if _fertig_quelle.is_valid():
		fenster_fertigstellen(fenster.t_z, _fertig_quelle.call() as NachweisFertigstellen.FertigEingaben)
	fenster_begrenzen()


## Story 018 (GDD Zeile 79, Regel 15, Edge Case „mehr als nachweis_fenster_max Fenster“): Gehalten werden höchstens `fenster_max()`
## Fenster, gleich welchen Zustands. Sind es mehr, entfällt das älteste Fenster (kleinstes `t_z`) im Zustand Im Logbuch mit allen
## Einträgen; es steht vorher auf Verworfen. Ein Fenster in einem früheren Zustand (Bereit, Gesehen, ...) wird nie verworfen: Das
## Limit darf dann vorübergehend überschritten werden, bis Story 019 es auf Im Logbuch setzt und diese Methode wieder läuft.
## Die Test-Messung (Epic Test-Messung) muss ihre Werte vorher übernommen haben. Ohne Stellschrauben gilt keine Grenze (nur Tests).
func fenster_begrenzen() -> void:
	if _stellschrauben == null:
		return
	while _fenster.size() > _stellschrauben.fenster_max():
		var aeltestes: NachweisFenster = null
		for f: NachweisFenster in _fenster:
			if f.zustand == NachweisZustand.Wert.IM_LOGBUCH and (aeltestes == null or f.t_z < aeltestes.t_z):
				aeltestes = f
		if aeltestes == null:
			return
		_fenster_verwerfen(aeltestes)


# Rechnet einen Eintrag mit Platz und Wert fertig (Story 015): Festwerte über [method eintrag_fertigstellen], dazu Beiträge und Ursache.
func _eintrag_rechnen(fenster: NachweisFenster, eintrag: NachweisEintrag, wert: Messwerte, erg: Dictionary[StringName, int],
		eingaben: NachweisFertigstellen.FertigEingaben) -> void:
	if not eintrag.erl_ti_gueltig:
		NachweisFertigstellen.nicht_ermittelt(eintrag, NachweisEintrag.GRUND_WERT_UNGUELTIG)
		return
	var laenge: int = NachweisBasis.laenge_eingriff(fenster.haupt.t_s, eintrag.t_i, NachweisFertigstellen.laenge_max(fenster, fenster.haupt), _fehler)
	var be: int = erg[NachweisErgebnis.ART_BETRIEBSERGEBNIS]
	eintrag_fertigstellen(eintrag.eingriff_id, laenge, be, wert.erloes, eingaben.messpunkte_s, eingaben.bk_min)
	var teu_gueltig: bool = fenster.zwischen.teu_gueltig and fenster.haupt.teu_gueltig and wert.teu_gueltig
	eintrag.beitraege = NachweisFertigstellen.beitraege(fenster.zwischen, fenster.haupt, wert, erg, teu_gueltig, eingaben, _stellschrauben, _fehler)
	eintrag.ursache = NachweisErklaerwert.ursache(eintrag.beitraege, be, eintrag.se, _stellschrauben.ursache_min_pm())
	NachweisFertigstellen.ergebnis_v_setzen(eintrag, erg)


## Wert von `Linie.Status.AKTIV` in [member LiniennetzLesesicht.LinienSicht.status]. Der Nachweis liest das Liniennetz nur über
## seine Lesesicht (Architektur-Scan); ein Test hält den Wert gleich.
const LINIE_AKTIV: int = 0
## Wert von `LageUrteil.Lage.OHNE_SCHIFFE` in [member LiniennetzLesesicht.LinienSicht.lage]; ein Test hält den Wert gleich.
const LAGE_OHNE_SCHIFFE: int = 4


# ADR-0015 Nachtrag 2026-12-22: liest den Umlauf der Linie `ziel` (nur Takt, Schiffszahl, Linienkauf) aus der Liniennetz-Lesesicht,
# solange die Linie besteht; am Fensterende ([param am_ende]) dazu den Merker „ohne Schiff“ des Linienkaufs. Fehlt die Linie
# (oder ist sie aufgelöst), bleibt der Umlauf der Annahme und der Merker falsch. Ein unbekannter Umlauf der Sicht ist kein Umlauf.
func _linie_lesen(eintrag: NachweisEintrag, sichten: LesesichtRegister, am_ende: bool) -> void:
	if not eintrag.kommando_art in [ART_TAKT_SETZEN, ART_SCHIFFSZAHL_SETZEN, ART_LINIE_KAUFEN]:
		return
	var netz: LiniennetzLesesicht = sichten.sicht(NachweisMessung.SCHLUESSEL_LINIENNETZ) as LiniennetzLesesicht \
			if sichten != null else null
	var ls: LiniennetzLesesicht.LinienSicht = netz.linie(eintrag.ziel) if netz != null and netz.hat(eintrag.ziel) else null
	if am_ende and eintrag.kommando_art == ART_LINIE_KAUFEN:
		eintrag.ohne_schiff = ls != null and ls.status == LINIE_AKTIV and ls.lage == LAGE_OHNE_SCHIFFE
	if ls == null or ls.status != LINIE_AKTIV:
		return
	eintrag.umlauf_s = ls.umlauf_s if ls.umlauf_s > 0 else NachweisEintrag.KEIN_UMLAUF


# Setzt das Fenster auf Verworfen und entfernt es mit seinen Einträgen, Plänen und offenen Paaren der Fensterdaten.
func _fenster_verwerfen(fenster: NachweisFenster) -> void:
	fenster.zustand_anheben(NachweisZustand.Wert.VERWORFEN)
	_fenster.erase(fenster)
	_plaene.erase(fenster.t_z)
	var behalten: Array[NachweisEintrag] = []
	for eintrag: NachweisEintrag in _eintraege:
		if eintrag.t_z != fenster.t_z:
			behalten.append(eintrag)
	_eintraege = behalten
	var offen: Array = _fensterdaten[SCHLUESSEL_AUFTRAEGE] as Array
	for i: int in range(offen.size() - 1, -1, -1):
		if (offen[i] as Array)[0] == fenster.t_z:
			offen.remove_at(i)


# Story 014: Ist eine Messung des Fensters ungültig, lauten alle Einträge des Fensters ohne früheren Grund „nicht ermittelt“ mit
# Grund „Wert ungültig“ und ohne Werte. Ein Grund, der schon feststeht (Grenze erreicht, Kerngrund), bleibt der erste.
func _wert_ungueltig_setzen(fenster: NachweisFenster) -> void:
	for eintrag: NachweisEintrag in _eintraege:
		if eintrag.t_z == fenster.t_z and eintrag.grund == NachweisEintrag.GRUND_KEIN:
			eintrag.grund = NachweisEintrag.GRUND_WERT_UNGUELTIG
			eintrag.sp = 0
			eintrag.se = 0
			eintrag.abstand = 0
			eintrag.ergebnis = 0
			eintrag.vergleich = 9
			eintrag.hat_prognose = false
			eintrag.fuer_trefferquote = false


# Wahr, wenn [param eintrag] einen Platz hat und sein Fenster fertig ist.
func _ruecknahme_moeglich(eintrag: NachweisEintrag) -> bool:
	if not eintrag.platz:
		return false
	var fenster: NachweisFenster = fenster_zu(eintrag.t_z)
	return fenster != null and fenster.fertig


func _ist_leer() -> bool:
	return _fensterdaten.size() == 1 and (_fensterdaten[SCHLUESSEL_AUFTRAEGE] as Array).is_empty() and _fenster.is_empty() \
			and _eintraege.is_empty()


func _leeren() -> void:
	_fensterdaten = {SCHLUESSEL_AUFTRAEGE: []}
	_eintraege.clear()
	_plaene.clear()
	_fenster.clear()
	_ausstehend = null
	_t_z_aktuell = -1


# Wahr, wenn die Kommandoart eine der Eingriffsarten oder eine der Zeilen „rest“ und „zusammen“ ist.
func _kommandoart_bekannt(art: StringName) -> bool:
	return [ART_TAKT_SETZEN, ART_SCHIFFSZAHL_SETZEN, ART_GRUNDSATZ_SETZEN, ART_LINIE_KAUFEN, ART_KAI_KAUFEN, ART_LINIE_AUFLOESEN,
			NachweisFertigstellen.ART_REST, NachweisFertigstellen.ART_ZUSAMMEN].has(art)


# Wahr, wenn die Gründe des Fensters und die Namen von Rest und „zusammen“ bekannt sind.
func _fenster_bekannt(f: NachweisFenster) -> bool:
	for grund: StringName in f.kontrollgruende.values():
		if not NachweisEintrag.GRUENDE.has(grund):
			return false
	if f.rest != null and not (f.rest.kommando_art == NachweisFertigstellen.ART_REST and _grund_bekannt(f.rest.grund)):
		return false
	return f.zusammen == null or (f.zusammen.kommando_art == NachweisFertigstellen.ART_ZUSAMMEN and _grund_bekannt(f.zusammen.grund))


func _grund_bekannt(grund: StringName) -> bool:
	return grund == NachweisEintrag.GRUND_KEIN or NachweisEintrag.GRUENDE.has(grund)


# Schreibt den Plan des Fensters [param t_z] um einen Eingriff fort (beim Annehmen und beim Laden); wahr, wenn der Auftrag ohne alle
# gerade neu zu melden ist.
func _plan_fortschreiben(t_z: int, eingriff_id: int, art: StringName) -> bool:
	var plan: FensterPlan = _plaene.get(t_z, null)
	if plan == null:
		plan = FensterPlan.new()
		_plaene[t_z] = plan
	plan.ids.append(eingriff_id)
	plan.arten.append(art)
	if plan.ohne_alle_gemeldet or not _aktueller_planer().plaene(plan.ids, plan.arten).has(Kennungen.KEIN_EINGRIFF):
		return false
	plan.ohne_alle_gemeldet = true
	return true


# Liest die Ablage der Eingriffs-ID; Investitionen (Linien- und Kaikauf, Auflösen) haben keine Prognose und lesen nichts.
func _ablage_lesen(eintrag: NachweisEintrag) -> Dictionary:
	if not _ablage_quelle.is_valid() or _ist_investition(eintrag.kommando_art):
		return {}
	var roh: Variant = _ablage_quelle.call(eintrag.eingriff_id)
	return roh as Dictionary if roh is Dictionary else {}


# Liste aus Ganzzahlen; jede andere Form (kein Array, ein Element kein int) gilt als leer.
func _int_liste(roh: Variant) -> Array[int]:
	var liste: Array[int] = []
	if not roh is Array:
		return liste
	for wert: Variant in (roh as Array):
		if typeof(wert) != TYPE_INT:
			return [] as Array[int]
		liste.append(wert as int)
	return liste


func _ist_investition(art: StringName) -> bool:
	return art == ART_LINIE_KAUFEN or art == ART_KAI_KAUFEN or art == ART_LINIE_AUFLOESEN


# Öffnet das ausstehende Fenster, wenn die Annahme den Log-Index des Zwischenstands trägt und für `t_z` keines besteht.
func _fenster_oeffnen(log_index: int) -> void:
	if _ausstehend == null or _ausstehend.log_index != log_index:
		return
	if fenster_zu(_ausstehend.t_z) == null:
		_fenster.append(_ausstehend)
	_ausstehend = null


# Liest die fünf Werte zur Sekunde; ohne Register sind sie ungültig (der Nachweis schätzt nie).
func _messen(sichten: LesesichtRegister, t_s: int) -> Messwerte:
	if sichten == null:
		var leer: Messwerte = Messwerte.new()
		leer.t_s = t_s
		leer.gueltig = false
		leer.teu_gueltig = false
		return leer
	return NachweisMessung.messwerte_lesen(sichten, t_s)


# Der Planer des Kerns, sonst der übergebene, sonst die Vorgaben (mit einer Warnung, weil der Kern dann andere Grenzen
# haben kann).
func _aktueller_planer() -> KontrollPlaner:
	if _planer_quelle.is_valid():
		var geliefert: KontrollPlaner = _planer_quelle.call() as KontrollPlaner
		if geliefert != null:
			return geliefert
	if not _planer_gegeben and not _warnung_planer:
		_warnung_planer = true
		push_warning("Nachweis: kein Planer des Kerns gebunden; es gelten die Vorgaben der Kontingente")
	return _planer


# Liest `erl_ti` über die Messfunktion (Besitzer 1, Sekunde der Annahme); schätzt nie. Die Gültigkeit der Messung ist hier
# streng: Sie verlangt auch eine Schiffe-Sicht zur Sekunde und gültigen Betrieb, damit nie ein halb belastbarer Wert gilt.
func _erloes_lesen(eintrag: NachweisEintrag, sichten: LesesichtRegister, zeit: int) -> void:
	if sichten == null:
		return
	var messwerte: Messwerte = NachweisMessung.messwerte_lesen(sichten, zeit)
	eintrag.erl_ti_gueltig = messwerte.gueltig
	if messwerte.gueltig:
		eintrag.erl_ti = messwerte.erloes


# Der Kern besitzt Versuche und Status; der Nachweis füllt nur die fachlichen Felder (ADR-0006 §3).
func _auftrag(eintrag: NachweisEintrag) -> KontrollAuftrag:
	var auftrag: KontrollAuftrag = KontrollAuftrag.new()
	auftrag.t_z = eintrag.t_z
	auftrag.eingriff_id = eintrag.eingriff_id
	auftrag.kommando_art = eintrag.kommando_art
	auftrag.ziel = eintrag.ziel
	auftrag.alter_wert = eintrag.alter_wert
	auftrag.neuer_wert = eintrag.neuer_wert
	auftrag.betrag = eintrag.betrag
	return auftrag


func _nutz(kommando: Kommando, schluessel: String, vorgabe: int) -> int:
	var wert: Variant = kommando.nutzdaten.get(schluessel, vorgabe)
	return wert as int if typeof(wert) == TYPE_INT else vorgabe


func _ziel(kommando: Kommando) -> int:
	match kommando.art:
		ART_TAKT_SETZEN, ART_SCHIFFSZAHL_SETZEN, ART_LINIE_AUFLOESEN:
			return _nutz(kommando, NUTZ_LINIE, 0)
		ART_LINIE_KAUFEN:
			var quellen: Variant = kommando.nutzdaten.get(KommandoDienst.NUTZ_NEUE_QUELLEN, [])
			if quellen is Array and not (quellen as Array).is_empty() and typeof((quellen as Array)[0]) == TYPE_INT:
				return (quellen as Array)[0] as int
			return 0
		ART_KAI_KAUFEN:
			return _nutz(kommando, NUTZ_HAFEN, 0)
		ART_GRUNDSATZ_SETZEN:
			return _grundsatz_wahlen.keys().find(StringName(str(kommando.nutzdaten.get(NUTZ_FACH, ""))))
	return 0


func _neuer_wert(kommando: Kommando) -> int:
	match kommando.art:
		ART_TAKT_SETZEN:
			var stufe: int = _nutz(kommando, NUTZ_STUFE, -1)
			return _takt_stufen_s[stufe] if stufe >= 0 and stufe < _takt_stufen_s.size() else 0
		ART_SCHIFFSZAHL_SETZEN:
			return _nutz(kommando, NUTZ_SOLL, 0)
		ART_KAI_KAUFEN:
			return _nutz(kommando, NUTZ_ZAHL, 0)
		ART_GRUNDSATZ_SETZEN:
			var fach: StringName = StringName(str(kommando.nutzdaten.get(NUTZ_FACH, "")))
			var wahlen: Variant = _grundsatz_wahlen.get(fach, null)
			if wahlen is Array:
				return (wahlen as Array).find(StringName(str(kommando.nutzdaten.get(NUTZ_WAHL, ""))))
			return CODE_UNBEKANNT
	return 0


func _ist_paar(paar: Variant) -> bool:
	if not paar is Array:
		return false
	var a: Array = paar as Array
	return a.size() == 2 and typeof(a[0]) == TYPE_INT and typeof(a[1]) == TYPE_INT
