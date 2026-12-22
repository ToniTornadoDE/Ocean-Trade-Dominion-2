## Wiedergabe von Platz und Journal beim Laden, Kern-Seite (GDD Regel 26, ADR-0002 §6 und §9,
## Story 030).
##
## Der Spielstand liest die Einträge (Schritt 6 der Ladereihenfolge) und übergibt sie als
## [JournalWiedergabe.Eintrag]. Sie wirken erst im Schritt "Nachholen" (Schritt 11); diese Klasse
## wird erst dort gerufen. Auswahl ([method auswaehlen]): Einträge mit Log-Index ab dem Log-Ende
## des Platzes und einer Generation von mindestens [code]journal_basis[/code], aufsteigend nach
## Log-Index; bei gleichem Log-Index gilt die höhere Generation. Ein beschädigter Eintrag beendet
## die Wiedergabe; er und alle Einträge dahinter gehen an den Löschweg ([param loeschen_ab]).
##
## Die Kommandoart steht im Eintrag als Name (Text), nie als Nummer (Befund K1): Ein Eintrag
## mit anderer Art-Form gilt als beschädigt.
##
## Anwenden ([method anwenden]): Je Eintrag setzt der [KommandoDienst] Zähler und Log, danach
## reiht der [EreignisLauf] das Kommando zu seinem Zeitstempel ein; es wirkt als Letztes seiner
## Sekunde (Phase 255, Regel 13).
class_name JournalWiedergabe
extends RefCounted

## Grund des Stopps: kein Stopp.
const KEIN_STOPP: StringName = &""
## Grund des Stopps: ein beschädigter Eintrag; er und alle dahinter werden gelöscht.
const STOPP_BESCHAEDIGT: StringName = &"beschaedigt"
## Grund des Stopps: Lücke im Log-Index; nichts wird gelöscht.
const STOPP_LUECKE: StringName = &"luecke"
## Grund des Stopps: der Terminkalender nimmt das Kommando nicht an; nichts wird gelöscht.
const STOPP_NICHT_PLANBAR: StringName = &"nicht_planbar"


## Ein gelesener Journal-Eintrag, wie ihn der Spielstand übergibt.
class Eintrag:
	extends RefCounted
	## true, wenn Länge, Prüfsumme und Wertbaum des Eintrags stimmen (Sache des Spielstands).
	var ok: bool = false
	var log_index: int = 0
	var generation: int = 0
	## Das Kommando als Wertbaum: Tabelle mit [code]art[/code] (Text), [code]besitzer[/code],
	## [code]zeitstempel[/code], [code]eingriff_id[/code] (Ganzzahlen) und [code]nutzdaten[/code].
	var baum: Variant = null


	## Baut einen gültigen Eintrag aus dem Wertbaum eines Kommandos (Art als Name).
	static func aus_kommando(log_index_: int, generation_: int, kommando: Kommando) -> Eintrag:
		var e: Eintrag = Eintrag.new()
		e.ok = true
		e.log_index = log_index_
		e.generation = generation_
		e.baum = {
			"art": String(kommando.art),
			"besitzer": kommando.besitzer,
			"zeitstempel": kommando.zeitstempel,
			"eingriff_id": kommando.eingriff_id,
			"nutzdaten": kommando.nutzdaten.duplicate(true),
		}
		return e


## Ergebnis einer Wiedergabe.
class Ergebnis:
	extends RefCounted
	## Zahl der angewendeten Einträge.
	var angewendet: int = 0
	## Grund des Stopps, siehe [constant JournalWiedergabe.KEIN_STOPP] und die Stopp-Konstanten.
	var stopp: StringName = JournalWiedergabe.KEIN_STOPP
	## Log-Index des Eintrags, an dem eine Lücke oder ein nicht planbares Kommando die Wiedergabe beendete; sonst -1.
	var abbruch_index: int = -1
	## Log-Index, ab dem gelöscht wurde; -1, wenn nichts gelöscht wurde.
	var geloescht_ab: int = -1


## [code]journal_basis[/code] eines Platzes (GDD Regel 26): die niedrigste Generation unter den
## übernommenen, noch nicht eingearbeiteten Einträgen ([param offene_generationen]); ohne solche
## Einträge die [param eigene_generation].
static func basis_berechnen(eigene_generation: int, offene_generationen: Array[int]) -> int:
	var basis: int = eigene_generation
	for generation: int in offene_generationen:
		basis = mini(basis, generation)
	return basis


## Wandelt den Wertbaum eines Eintrags in ein [Kommando]; null, wenn er nicht lesbar ist.
## Die Art muss ein Text sein (Befund K1): eine Nummer oder ein anderer Typ ergibt null.
static func kommando_lesen(baum: Variant) -> Kommando:
	if not (baum is Dictionary):
		return null
	var tabelle: Dictionary = baum
	var art: Variant = tabelle.get("art", null)
	var besitzer: Variant = tabelle.get("besitzer", null)
	var zeit: Variant = tabelle.get("zeitstempel", null)
	var eingriff: Variant = tabelle.get("eingriff_id", null)
	var nutz: Variant = tabelle.get("nutzdaten", null)
	if typeof(art) != TYPE_STRING and typeof(art) != TYPE_STRING_NAME:
		return null
	if typeof(besitzer) != TYPE_INT or typeof(zeit) != TYPE_INT or typeof(eingriff) != TYPE_INT:
		return null
	if not (nutz is Dictionary):
		return null
	var kommando: Kommando = Kommando.new()
	kommando.art = StringName(art)
	kommando.besitzer = besitzer
	kommando.zeitstempel = zeit
	kommando.eingriff_id = eingriff
	kommando.nutzdaten = (nutz as Dictionary).duplicate(true)
	# Optional (nur Log-Einträge, Story 054 AC-B14, AC-B16); ein anderer Typ gilt als nicht vorhanden.
	if typeof(tabelle.get("quelle", null)) == TYPE_INT:
		kommando.quelle = tabelle["quelle"]
	# Die Marke steht als Ganzzahl 1 ([method KommandoLog.zeile_von]); jeder andere Wert gilt als nicht verworfen.
	var verworfen: Variant = tabelle.get("verworfen", 0)
	kommando.verworfen = typeof(verworfen) == TYPE_INT and verworfen == 1
	return kommando


## Wählt aus [param eintraege] die Einträge, die nach einem Platz gelten (Log-Index ab
## [param log_ende], Generation ab [param journal_basis]); aufsteigend, je Log-Index der mit der
## höchsten Generation. Der erste beschädigte Eintrag (oder einer mit unlesbarem Kommando) in
## dieser Reihenfolge beendet die Auswahl: [param stopp_ab] erhält seinen Log-Index (sonst -1).
static func auswaehlen(eintraege: Array[Eintrag], log_ende: int, journal_basis: int,
		stopp_ab: Array[int] = []) -> Array[Eintrag]:
	var sortiert: Array[Eintrag] = eintraege.duplicate()
	sortiert.sort_custom(func(a: Eintrag, b: Eintrag) -> bool:
		if a.log_index != b.log_index:
			return a.log_index < b.log_index
		return a.generation > b.generation)
	var gewaehlt: Array[Eintrag] = []
	var letzter: int = -1
	stopp_ab.clear()
	stopp_ab.append(-1)
	for eintrag: Eintrag in sortiert:
		if not eintrag.ok or (eintrag.log_index >= log_ende and eintrag.generation >= journal_basis
				and kommando_lesen(eintrag.baum) == null):
			stopp_ab[0] = eintrag.log_index
			break
		if eintrag.log_index < log_ende or eintrag.generation < journal_basis:
			continue
		if eintrag.log_index == letzter:
			continue
		letzter = eintrag.log_index
		gewaehlt.append(eintrag)
	return gewaehlt


## Spielt Platz plus Journal ein. [param log_ende] und [param journal_basis] stammen vom Platz;
## [param dienst] und [param lauf] gehören dem geladenen Zustand. Bei einem beschädigten Eintrag
## ruft [param loeschen_ab] ([code]func(log_index: int) -> void[/code]) mit dessen Log-Index auf.
static func anwenden(eintraege: Array[Eintrag], log_ende: int, journal_basis: int,
		dienst: KommandoDienst, lauf: EreignisLauf, loeschen_ab: Callable = Callable()) -> Ergebnis:
	var ergebnis: Ergebnis = Ergebnis.new()
	var stopp: Array[int] = []
	var gewaehlt: Array[Eintrag] = auswaehlen(eintraege, log_ende, journal_basis, stopp)
	for eintrag: Eintrag in gewaehlt:
		var kommando: Kommando = kommando_lesen(eintrag.baum)
		if not dienst.kommando_wiedergeben(kommando, eintrag.log_index):
			ergebnis.stopp = STOPP_LUECKE
			ergebnis.abbruch_index = eintrag.log_index
			return ergebnis
		if not lauf.kommando_einreihen(KommandoLog.kopiere_kommando(kommando), eintrag.log_index):
			ergebnis.stopp = STOPP_NICHT_PLANBAR
			ergebnis.abbruch_index = eintrag.log_index
			return ergebnis
		ergebnis.angewendet += 1
	if stopp[0] >= 0:
		ergebnis.stopp = STOPP_BESCHAEDIGT
		ergebnis.geloescht_ab = stopp[0]
		if loeschen_ab.is_valid():
			loeschen_ab.call(stopp[0])
	return ergebnis
