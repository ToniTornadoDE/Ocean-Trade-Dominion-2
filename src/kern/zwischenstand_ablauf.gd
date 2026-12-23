## Erster Eingriff eines Besuchs: Zwischenstand, Hauptwert und Marke (GDD Regel 17, ADR-0001
## Entscheidung 3, ADR-0006 §3, Story 038).
##
## Reihenfolge beim ersten Eingriff eines Besuchs (Schritte 1 bis 6):
## 1. Ereignisse und frühere Kommandos der Sekunde laufen.
## 2. [method NachweisPort.fensterende_erreicht] (Form (b), Log-Index des Eingriffs), wenn ein Fenster offen ist.
## 3. Zwischenstand: Fork vor dem Eingriff in die [KontrollVerwaltung], dann
##    [method NachweisPort.zwischenstand_angelegt]; das neue [Fenster] beginnt.
## 4. Wirkung des Kommandos (über den [KommandoDienst]).
## 5. [method NachweisPort.kommando_angenommen]; die Aufträge gehen an die Verwaltung.
## 6. Die Grenze wird neu gefragt: [method NachweisPort.naechste_grenze_s] (Rückgabe von [method grenze_fragen]).
## Weitere Eingriffe desselben Besuchs lassen 2 und 3 aus. Der Journal-Eintrag des ersten Eingriffs trägt
## die Marke [constant NUTZ_MARKE] mit dem festgeschriebenen `fenster_max_s`.
##
## Wiedergabe ([method wiedergeben]): Fehlt der Zwischenstand beim Laden, entsteht er unmittelbar vor dem
## markierten Eintrag neu, mit dem Wert aus der Marke. Bei geänderten Regeldaten entfällt die Neuanlage (Story 041).
class_name ZwischenstandAblauf
extends RefCounted

## Schlüssel der Marke in den Nutzdaten des Kommandos; der Wert ist `fenster_max_s` in Sekunden.
const NUTZ_MARKE: String = "zwischenstand_hier"

var _verlauf: KernFork.Verlauf
var _dienst: KommandoDienst
var _verwaltung: KontrollVerwaltung
var _nachweis: NachweisPort
var _sichten: LesesichtRegister
var _besuch: Besuch
var _fenster: Fenster
var _prognose_quelle: Callable
var _max_s: int
var _letzte_grenze_s: int = -1
var _frist: JournalFrist = null
var _planer: KontrollPlaner = null
# `func(t_z: int, fork: KernFork) -> void`: schreibt den Datensatz des neuen Zwischenstands (ADR-0015 Regel 1).
var _datensatz_schreiber: Callable = Callable()
# Eingriffe je Fenster (t_z) in Log-Reihenfolge: "ids" (Array[int]) und "arten" (Array[StringName]). Nach dem Laden fehlt
# das offene Fenster hier; der nächste Auftrag liest es aus dem Log ([method _eingriffe_aus_log]).
var _eingriffe: Dictionary = {}
# Aufträge des Verlaufs ohne alle Eingriffe (ID 0), die auf den zweiten Platz des Fensters warten.
var _ohne_alle: Dictionary = {}
# Gesendetes Kommando, dessen Journal-Antwort noch aussteht; null sonst.
var _wartend: Wartend = null
# Log-Index, an dem die letzte Wiedergabe abbrach; -1 ohne Abbruch.
var _wiedergabe_abbruch: int = -1


# Was [method senden] bis zur späten Antwort des Journals merkt.
class Wartend extends RefCounted:
	var spieler: bool = false
	var eingriff: bool = false
	var uhr_s: int = 0


## [param verlauf] und [param dienst] gehören dem Hauptverlauf (oder dem geladenen Platz bei der
## Wiedergabe). [param fenster_max_s] ist der Klasse-B-Wert, der in die Marke geschrieben wird.
## [param nachweis] darf null sein.
func _init(verlauf: KernFork.Verlauf, dienst: KommandoDienst, verwaltung: KontrollVerwaltung,
		nachweis: NachweisPort, sichten: LesesichtRegister, besuch: Besuch, fenster: Fenster,
		fenster_max_s: int) -> void:
	_verlauf = verlauf
	_dienst = dienst
	_verwaltung = verwaltung
	_nachweis = nachweis
	_sichten = sichten
	_besuch = besuch
	_fenster = fenster
	_max_s = fenster_max_s
	# Schritt 5 meldet der Lauf, sobald das Kommando gewirkt hat (mit der echten Wirkung, Story 052).
	_verlauf.lauf.kommando_haken_setzen(_angenommen_melden)
	_dienst.vor_annahme_setzen(_vor_annahme)
	_dienst.kommando_entschieden.connect(_auf_entschieden)


## Bindet die [JournalFrist] (Story 028, AC-77): Solange ein Schreiben auf seine Bestätigung wartet oder der
## Kern in „Sichern hängt“ ist, rechnet [method rechnen_bis] nichts.
func frist_anbinden(frist: JournalFrist) -> void:
	_frist = frist


## Bindet den [KontrollPlaner] (Story 050 Teil B, AC-B3): Aufträge von Eingriffen ohne Kontingentplatz legt der
## Ablauf nicht in die [KontrollVerwaltung] (ADR-0001 Entscheidung 6, Nachtrag 2026-12-14): kein Kontrollverlauf
## und kein [code]kontrolle_nicht_ermittelt[/code]. Der Auftrag des Verlaufs ohne alle (ID 0) folgt, sobald das
## Fenster zwei Plätze belegt. Ohne Planer legt der Ablauf jeden Auftrag ab.
func planer_anbinden(planer: KontrollPlaner) -> void:
	_planer = planer


## Bindet das Schreiben des Zwischenstand-Datensatzes (ADR-0015 Lücke 4, Regel 1): [param schreiber]
## (`func(t_z: int, fork: KernFork) -> void`) läuft genau einmal je angelegtem Zwischenstand, ohne auf die Bestätigung zu warten.
func datensatz_schreiber_anbinden(schreiber: Callable) -> void:
	_datensatz_schreiber = schreiber


## Das offene Fenster.
func fenster() -> Fenster:
	return _fenster


## Ergebnis der letzten Frage nach der nächsten Grenze (Schritt 6); -1 ohne Grenze oder ohne Nachweis.
func letzte_grenze_s() -> int:
	return _letzte_grenze_s


## Sendet ein Spielerkommando durch die Schritte 1 bis 6. [param uhr_s] ist die Uhr für `zuletzt_aktiv`.
## Der erste Eingriff eines Besuchs trägt die Marke schon im Journal; der Zwischenstand entsteht erst unmittelbar vor der
## Annahme ([method _vor_annahme]). Bei offener Antwort des Journals steht der Kern so lange still, also ist es derselbe
## Stand; Schritte 4 bis 6 folgen dann mit der Bestätigung. Eine Ablehnung oder ein gescheitertes Sichern ändert nichts.
func senden(kommando: Kommando, uhr_s: int) -> PruefErgebnis:
	var eingriff: bool = kommando.besitzer == KommandoDienst.BESITZER_SPIELER \
			and bool(kommando.nutzdaten.get(KommandoDienst.NUTZ_EINGRIFF, false))
	var sendung: Kommando = KommandoLog.kopiere_kommando(kommando)
	if eingriff and not _besuch.hat_eingriff():
		sendung.nutzdaten[NUTZ_MARKE] = _max_s
	var ergebnis: PruefErgebnis = _dienst.kommando_senden(sendung)
	if ergebnis.offen:
		_wartend = Wartend.new()
		_wartend.spieler = kommando.besitzer == KommandoDienst.BESITZER_SPIELER
		_wartend.eingriff = eingriff
		_wartend.uhr_s = uhr_s
	elif ergebnis.angenommen:
		_nach_annahme(kommando.besitzer == KommandoDienst.BESITZER_SPIELER, eingriff, uhr_s)
	return ergebnis


# Schritte 1 bis 3, gerufen vom Dienst unmittelbar vor der Annahme: Trägt das Kommando die Marke, entsteht der
# Zwischenstand vor seiner Wirkung, zur Spielzeit des Kommandos.
func _vor_annahme(kommando: Kommando, log_index: int) -> void:
	if not kommando.nutzdaten.has(NUTZ_MARKE):
		return
	var t: int = _verlauf.spielzeit.sekunden()
	_verlauf.lauf.bis(t)
	_zwischenstand_anlegen(t, log_index, int(kommando.nutzdaten[NUTZ_MARKE]))


# Schritte 4 bis 6 nach der Annahme: Das Kommando wirkt, Besuch und Fenster erfahren den Eingriff.
func _nach_annahme(spieler: bool, eingriff: bool, uhr_s: int) -> void:
	var zeit: int = _verlauf.spielzeit.sekunden()
	_verlauf.lauf.bis(zeit)
	if spieler:
		_besuch.kommando_angenommen(uhr_s, eingriff, zeit)
		if eingriff:
			_fenster.eingriff_melden(zeit)
	grenze_fragen()


# Späte Antwort des Journals auf das Kommando aus [method senden].
func _auf_entschieden(ergebnis: PruefErgebnis) -> void:
	var wartend: Wartend = _wartend
	_wartend = null
	if wartend != null and ergebnis.angenommen:
		_nach_annahme(wartend.spieler, wartend.eingriff, wartend.uhr_s)


## Bindet die Prognose (Prognose Story 011): [param quelle] (`func() -> PrognosePort`) liefert den Port des Kerns zum
## Zeitpunkt der Meldung, null heißt ohne Prognose. Der Ablauf meldet ihr jedes Spielerkommando, das gewirkt hat
## ([method PrognosePort.kommando_angenommen]); der Kern ruft den Host nie, die Prognose liegt hinter dem Port.
func prognose_anbinden(quelle: Callable) -> void:
	_prognose_quelle = quelle


# Meldet der Prognose ein angenommenes Spielerkommando (ADR-0006 §2 „Bestätigen“); mit Kopie, damit sie nichts verändert.
func _prognose_melden(kommando: Kommando) -> void:
	if not _prognose_quelle.is_valid() or kommando.besitzer != KommandoDienst.BESITZER_SPIELER:
		return
	var port: PrognosePort = _prognose_quelle.call() as PrognosePort
	if port != null:
		port.kommando_angenommen(KommandoLog.kopiere_kommando(kommando))


# Schritt 5: Haken des Laufs nach der Wirkung eines Kommandos. Meldet Spielerkommandos dem Nachweis (Kopie,
# Log-Index, Zeit, Wirkung, Register des Hauptverlaufs) und legt die zurückgegebenen Aufträge in die Verwaltung.
func _angenommen_melden(kommando: Kommando, log_index: int, zeit: int, wirkung: Wirkung) -> void:
	_prognose_melden(kommando)
	if _nachweis == null or kommando.besitzer != KommandoDienst.BESITZER_SPIELER:
		return
	var auftraege: Array[KontrollAuftrag] = _nachweis.kommando_angenommen(
			KommandoLog.kopiere_kommando(kommando), log_index, zeit, wirkung, _sichten)
	_auftraege_ablegen(kommando, log_index, auftraege)


# Legt die Aufträge ab, die einen Kontingentplatz haben; ohne Planer alle.
func _auftraege_ablegen(kommando: Kommando, log_index: int, auftraege: Array[KontrollAuftrag]) -> void:
	if _planer == null:
		for auftrag: KontrollAuftrag in auftraege:
			_verwaltung.auftrag_ablegen(auftrag)
		return
	for auftrag: KontrollAuftrag in auftraege:
		if auftrag.eingriff_id == Kennungen.KEIN_EINGRIFF:
			var wartend: Array = _ohne_alle.get(auftrag.t_z, [])
			wartend.append(auftrag)
			_ohne_alle[auftrag.t_z] = wartend
			continue
		if not _eingriffe.has(auftrag.t_z):
			_eingriffe[auftrag.t_z] = _eingriffe_aus_log(kommando, log_index)
		var fenster_eingriffe: Dictionary = _eingriffe[auftrag.t_z]
		var ids: Array[int] = fenster_eingriffe["ids"]
		var arten: Array[StringName] = fenster_eingriffe["arten"]
		if not ids.has(auftrag.eingriff_id):
			ids.append(auftrag.eingriff_id)
			arten.append(kommando.art)
		if _planer.plaene(ids, arten).has(auftrag.eingriff_id):
			_verwaltung.auftrag_ablegen(auftrag)
	for t_z: int in _ohne_alle.keys():
		var belegt: Dictionary = _eingriffe.get(t_z, {})
		if belegt.is_empty() or not _planer.plaene(belegt["ids"], belegt["arten"]).has(Kennungen.KEIN_EINGRIFF):
			continue
		for wartender: KontrollAuftrag in _ohne_alle[t_z]:
			_verwaltung.auftrag_ablegen(wartender)
		_ohne_alle.erase(t_z)


# Eingriffe des Fensters, zu dem [param kommando] an [param log_index] gehört, vor ihm in Log-Reihenfolge. Das Fenster beginnt
# mit dem Eingriff, der die Marke [constant NUTZ_MARKE] trägt; ist es das Kommando selbst, gibt es keine.
func _eingriffe_aus_log(kommando: Kommando, log_index: int) -> Dictionary:
	var ids: Array[int] = []
	var arten: Array[StringName] = []
	var i: int = -1 if kommando.nutzdaten.has(NUTZ_MARKE) else log_index - 1
	while i >= 0:
		var k: Kommando = _verlauf.log.eintrag(i)
		if k == null or k.platzhalter:
			break
		if k.besitzer == KommandoDienst.BESITZER_SPIELER and k.eingriff_id != Kennungen.KEIN_EINGRIFF and not k.verworfen:
			ids.append(k.eingriff_id)
			arten.append(k.art)
		if k.nutzdaten.has(NUTZ_MARKE):
			break
		i -= 1
	ids.reverse()
	arten.reverse()
	return {"ids": ids, "arten": arten}


## Schritt 6: fragt den Nachweis nach der nächsten Grenze; -1 ohne Nachweis.
func grenze_fragen() -> int:
	_letzte_grenze_s = _nachweis.naechste_grenze_s() if _nachweis != null else -1
	return _letzte_grenze_s


## Wiedergabe beim Laden: Legt für jeden Eintrag mit der Marke [constant NUTZ_MARKE] den Zwischenstand
## neu an, unmittelbar bevor er wirkt (Ereignisse und frühere Kommandos der Sekunde sind gelaufen).
## Das Fenster beginnt mit dem Wert der Marke, nie mit dem aktuellen Klasse-B-Wert. Danach geht jeder Eintrag
## wie in [method JournalWiedergabe.anwenden] ins Log und in die Warteschlange. Gibt die Zahl der
## angewendeten Einträge zurück; wie dort bricht eine Lücke oder ein nicht planbares Kommando ab. Ein
## beschädigter Eintrag beendet die Auswahl; [param loeschen_ab] erhält dann seinen Log-Index (wie in
## [method JournalWiedergabe.anwenden]). Den Abbruch nennt [method wiedergabe_abbruch].
func wiedergeben(eintraege: Array[JournalWiedergabe.Eintrag], log_ende: int, journal_basis: int,
		loeschen_ab: Callable = Callable()) -> int:
	var stopp: Array[int] = []
	var angewendet: int = 0
	_wiedergabe_abbruch = -1
	for eintrag: JournalWiedergabe.Eintrag in JournalWiedergabe.auswaehlen(eintraege, log_ende, journal_basis, stopp):
		var kommando: Kommando = JournalWiedergabe.kommando_lesen(eintrag.baum)
		# Ein zur Laufzeit verworfenes Kommando meldet wie im Hauptverlauf weder Besuch noch Fenster (AC-B9).
		var eingriff: bool = kommando.besitzer == KommandoDienst.BESITZER_SPIELER \
				and kommando.eingriff_id != Kennungen.KEIN_EINGRIFF and not kommando.verworfen
		var marke: bool = kommando.nutzdaten.has(NUTZ_MARKE)
		# Eine Lücke im Log-Index gehört Kommandos der KI: Sie stehen nicht im Journal und entstehen beim Rechnen bis zum
		# Eintrag neu (Story spielstand/051). Bleibt die Lücke danach, endet die Wiedergabe unten wie bisher.
		if marke or eintrag.log_index > _verlauf.log.naechster_index():
			# Wie live in [method rechnen_bis]: Liegt die Grenze eines offenen Fensters (auch eines aus dem Platz)
			# vor dem Eintrag, endet es dort (Form a, Log-Index -1) und nicht erst am Eintrag.
			var grenze: int = fenster_grenze_s()
			if grenze >= 0 and grenze <= kommando.zeitstempel:
				_verlauf.lauf.bis(grenze)
				fenster_beenden(grenze)
			_verlauf.lauf.bis(kommando.zeitstempel)
		if marke:
			_zwischenstand_anlegen(kommando.zeitstempel, eintrag.log_index, int(kommando.nutzdaten[NUTZ_MARKE]))
		if eingriff:
			_besuch.eingriff_merken(kommando.zeitstempel)
			_fenster.eingriff_melden(kommando.zeitstempel)
		if not _dienst.kommando_wiedergeben(kommando, eintrag.log_index):
			_wiedergabe_abbruch = eintrag.log_index
			return angewendet
		if not _verlauf.lauf.kommando_einreihen(KommandoLog.kopiere_kommando(kommando), eintrag.log_index):
			_wiedergabe_abbruch = eintrag.log_index
			return angewendet
		angewendet += 1
	if stopp[0] >= 0 and loeschen_ab.is_valid():
		loeschen_ab.call(stopp[0])
	return angewendet


## Log-Index des ersten Eintrags, den die letzte [method wiedergeben] wegen einer Lücke oder als nicht planbar nicht
## anwenden konnte; er und alle dahinter fehlen. -1 ohne Abbruch.
func wiedergabe_abbruch() -> int:
	return _wiedergabe_abbruch


## Rechnet bis [param ziel_s]. Liegt die Grenze des Fensters davor, läuft der Hauptverlauf zuerst bis
## zu ihr (alle Ereignisse und Kommandos dieser Sekunde, kein späteres), und der Nachweis sichert über
## [method NachweisPort.fensterende_erreicht] (Form (a)) den Hauptwert genau einmal; dann geht es weiter.
## Gibt true zurück, wenn ein Fensterende gemeldet wurde. Wartet die gebundene [JournalFrist] auf eine
## Bestätigung oder ist sie abgelaufen, geschieht nichts und die Antwort ist false.
func rechnen_bis(ziel_s: int) -> bool:
	if _frist != null and (_frist.offen() or _frist.haengt()):
		return false
	var gemeldet: bool = false
	if _fenster.ist_offen():
		var grenze: int = fenster_grenze_s()
		if grenze <= ziel_s:
			_verlauf.lauf.bis(grenze)
			fenster_beenden(grenze)
			gemeldet = true
	_verlauf.lauf.bis(ziel_s)
	return gemeldet


## Spielzeit, an der das offene Fenster endet (festes Ende, sonst Zwischenstand plus `fenster_max_s`); -1 ohne
## offenes Fenster. Das Nachholen fragt sie (Story 054 AC-B11).
func fenster_grenze_s() -> int:
	if not _fenster.ist_offen():
		return -1
	return _fenster.t_ende() if _fenster.t_ende() >= 0 else _fenster.grenze_s()


## Schließt das offene Fenster an [param grenze_s] (Form a): Der Nachweis sichert den Hauptwert über
## [method NachweisPort.fensterende_erreicht], und die Aufträge des Fensters erhalten ihren Halt. Der Aufrufer hat
## vorher alle Ereignisse und Kommandos bis zur Grenze gerechnet. Ohne offenes Fenster geschieht nichts.
func fenster_beenden(grenze_s: int) -> void:
	if not _fenster.ist_offen():
		return
	var t_z: int = _fenster.t_z()
	_fenster.schliessen(grenze_s)
	if _nachweis != null:
		_nachweis.fensterende_erreicht(grenze_s, -1, _sichten)
	_verwaltung.halte_setzen(t_z, grenze_s, -1)


func _zwischenstand_anlegen(t: int, log_index: int, max_s: int) -> void:
	if _fenster.ist_offen():
		var fest: bool = _fenster.t_ende() >= 0
		var t_z_alt: int = _fenster.t_z()
		var ende: int = _fenster.schliessen(t)
		if _nachweis != null:
			_nachweis.fensterende_erreicht(ende, -1 if fest else log_index, _sichten)
		_verwaltung.halte_setzen(t_z_alt, ende, -1 if fest else log_index)
	var fork: KernFork = KernFork.erzeugen(&"zwischenstand", KernFork.KEIN_ERSATZ, _verlauf)
	_verwaltung.zwischenstand_anlegen(fork, log_index)
	if _datensatz_schreiber.is_valid():
		_datensatz_schreiber.call(t, fork)
	if _nachweis != null:
		_nachweis.zwischenstand_angelegt(t, log_index, _sichten)
	_fenster.anlegen(t, max_s)
