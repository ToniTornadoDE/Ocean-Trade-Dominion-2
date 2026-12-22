## Folgen geänderter Regeldaten beim Laden (GDD Edge Case "andere Regeldaten", Regeln 11 und 17,
## Story simulationskern/041; ADR-0001 Entscheidung 3, ADR-0004 §9).
##
## Weicht die [code]regeldaten_version[/code] des Platzes von der der geladenen Regeldaten ab, gilt die neue
## Version ab der gespeicherten Spielzeit. Der Kern ruft diese Hilfen nur dann:
## - [method schlange_neu]: Die Warteschlange erhält Schlüssel mit den neuen Phasen.
## - [method auftraege_verwerfen]: Offene Kontrollaufträge enden mit [constant GRUND].
## - [method journal_anwenden]: Journal-Einträge erhalten neue Log-Indizes, ein ungültiges Kommando wirkt nicht.
## Ohne Regeländerung ruft der Kern nichts davon; die Gegenprobe ist der unveränderte Ladeweg.
class_name RegelWechsel
extends RefCounted

## Grund, den der Kern dem Nachweis für jeden verworfenen Auftrag nennt.
const GRUND: StringName = &"regeldaten_geaendert"


## Baut aus [param alt] eine Warteschlange, in der jedes Ereignis, dessen Art in [param phasen]
## (Art als Name auf Phase) steht, die neue Phase trägt. Kommandos (Phase 255) und Arten ohne Eintrag behalten
## ihre Phase. Die Einfügefolge der alten Ordnung bleibt der Gleichstandsbruch. Die untere Grenze des laufenden
## Ereignisses entfällt: Die neuen Regeln gelten ab der gespeicherten Spielzeit, und alle wartenden Ereignisse
## sind noch nicht gelaufen. Gibt null zurück, wenn ein Ereignis nicht planbar ist.
static func schlange_neu(alt: EreignisWarteschlange, phasen: Dictionary) -> EreignisWarteschlange:
	var neu: EreignisWarteschlange = EreignisWarteschlange.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var alte_phasen: PackedInt64Array = alt.phasen()
	var eintraege: Array[Ereignis] = alt.eintraege_kopieren()
	for i: int in eintraege.size():
		var phase: int = alte_phasen[i]
		if phase != EreignisSchluessel.PHASE_KOMMANDO and phasen.has(eintraege[i].art):
			phase = phasen[eintraege[i].art] as int
		if not neu.planen(eintraege[i], phase, fehler):
			return null
	return neu


## Beendet jeden offenen Auftrag aus [param verwaltung] als "nicht ermittelt" mit [constant GRUND].
## Zuerst setzt der Kern die Fensterdaten des Nachweises auf den geladenen Stand [param fensterdaten]
## ([method NachweisPort.zuruecksetzen]; null bei einem Platz ohne Fensterdaten), damit Einträge und freigegebene
## Fenster bleiben (GDD nachweis AC-59, Story nachweis/028),
## danach meldet er je Auftrag in Rechenfolge [method NachweisPort.kontrolle_nicht_ermittelt]. Zwischenstände
## bestehen nach dem Laden nicht mehr, weil der Kern seine Teile neu baut. [param verwaltung] und [param nachweis]
## dürfen null sein. Gibt die Zahl der verworfenen Aufträge zurück.
static func auftraege_verwerfen(verwaltung: KontrollVerwaltung, nachweis: NachweisPort,
		fensterdaten: Variant = null) -> int:
	if nachweis != null:
		nachweis.zuruecksetzen(fensterdaten)
	if verwaltung == null:
		return 0
	var anzahl: int = 0
	for auftrag: KontrollAuftrag in verwaltung.offene_in_reihenfolge():
		auftrag.status = KontrollVerwaltung.STATUS_NICHT_ERMITTELT
		anzahl += 1
		if nachweis != null:
			nachweis.kontrolle_nicht_ermittelt(auftrag.t_z, auftrag.eingriff_id, GRUND)
	return anzahl


## Spielt Platz plus Journal unter neuen Regeldaten ein. Gewählt wird wie bei
## [method JournalWiedergabe.auswaehlen]; die Einträge erhalten aber fortlaufend neue Log-Indizes ab dem
## nächsten freien Index von [param log], gleich welchen Index sie trugen. Jedes Kommando wirkt zu seinem
## Zeitstempel in Phase 255. Ein Kommando, das keine Art eines Systems in [param systeme] trägt oder einen
## ungültigen Besitzer hat, entfällt beim Einspielen ohne Log-Eintrag, ohne Eingriffs-ID und ohne Änderung des
## Fehlerzählers. Ob das System das Kommando annimmt, prüft der [EreignisLauf] erst zum Zeitpunkt des Laufs
## (Story 054, AC-B14): Bei Ablehnung wirkt es nicht, der Fehlerzähler bleibt, und im Log bleibt der Eintrag
## mit [member Kommando.verworfen] stehen (Entscheidung, siehe Story 054: der Index war schon vergeben und
## die Warteschlange trägt ihn als Nummer; ein Entfernen verschöbe die Indizes der Folgeeinträge). Der
## Nachweis erhält für Spielerkommandos mit Eingriff dann
## [code]kontrolle_nicht_ermittelt(t_z, eingriff_id, GRUND)[/code]. [code]t_z[/code] ist das des Fensters:
## [param fenster_t_z] (-1 ohne offenes Fenster), sonst der Zeitstempel des ersten Spieler-Eingriffs des
## Journals, der das Fenster eröffnet. Ein beschädigter Eintrag geht wie sonst an [param loeschen_ab].
## Kommandos laufen mit [constant EreignisLauf.QUELLE_JOURNAL] und damit nach jedem KI-Kommando ihrer Sekunde.
static func journal_anwenden(eintraege: Array[JournalWiedergabe.Eintrag], log_ende: int, journal_basis: int,
		dienst: KommandoDienst, lauf: EreignisLauf, log: KommandoLog, systeme: Array[Fachsystem],
		nachweis: NachweisPort, loeschen_ab: Callable = Callable(), fenster_t_z: int = -1) -> JournalWiedergabe.Ergebnis:
	var ergebnis: JournalWiedergabe.Ergebnis = JournalWiedergabe.Ergebnis.new()
	var stopp: Array[int] = []
	# Log-Index -> [t_z, Eingriff-ID] der Spielerkommandos mit Eingriff, für die Meldung beim Verwurf zur Laufzeit.
	var meldungen: Dictionary = {}
	lauf.journal_pruefung_setzen(_laufzeit_pruefung(systeme, log, nachweis, meldungen))
	var gewaehlt: Array[JournalWiedergabe.Eintrag] = JournalWiedergabe.auswaehlen(
			eintraege, log_ende, journal_basis, stopp)
	for eintrag: JournalWiedergabe.Eintrag in gewaehlt:
		var kommando: Kommando = JournalWiedergabe.kommando_lesen(eintrag.baum)
		var eingriff: bool = kommando.besitzer == KommandoDienst.BESITZER_SPIELER \
				and kommando.eingriff_id != Kennungen.KEIN_EINGRIFF
		if eingriff and fenster_t_z < 0:
			fenster_t_z = kommando.zeitstempel
		if not _vorab_gueltig(kommando, systeme):
			if nachweis != null and eingriff:
				nachweis.kontrolle_nicht_ermittelt(fenster_t_z, kommando.eingriff_id, GRUND)
			continue
		# Vor dem Log-Eintrag: Das Log führt die Quelle mit (Story 054, AC-B16).
		kommando.quelle = EreignisLauf.QUELLE_JOURNAL
		var index: int = log.naechster_index()
		if eingriff:
			meldungen[index] = [fenster_t_z, kommando.eingriff_id]
		if not dienst.kommando_wiedergeben(kommando, index):
			ergebnis.stopp = JournalWiedergabe.STOPP_LUECKE
			ergebnis.abbruch_index = eintrag.log_index
			return ergebnis
		if not lauf.kommando_einreihen(KommandoLog.kopiere_kommando(kommando), index, true):
			ergebnis.stopp = JournalWiedergabe.STOPP_NICHT_PLANBAR
			ergebnis.abbruch_index = eintrag.log_index
			return ergebnis
		ergebnis.angewendet += 1
	if stopp[0] >= 0:
		ergebnis.stopp = JournalWiedergabe.STOPP_BESCHAEDIGT
		ergebnis.geloescht_ab = stopp[0]
		if loeschen_ab.is_valid():
			loeschen_ab.call(stopp[0])
	return ergebnis


## Die Vorprüfung eines Forks (Story 055 AC-B4): dieselbe Gültigkeitsregel wie im Hauptverlauf, gegen die Systeme
## und das Log des Forks; sie meldet nichts an den Nachweis. Ein Fork darf den Nachweis nie berühren.
static func fork_pruefung(systeme: Array[Fachsystem], log: KommandoLog) -> Callable:
	return _laufzeit_pruefung(systeme, log, null, {})


# Die Prüfung, die der Lauf unmittelbar vor der Wirkung eines Journal-Kommandos ruft (AC-B14). Bei Ablehnung trägt sie
# den Verwurf im Log nach und meldet ihn dem Nachweis, wenn das Kommando einen Eingriff trägt ([param meldungen]).
static func _laufzeit_pruefung(systeme: Array[Fachsystem], log: KommandoLog, nachweis: NachweisPort,
		meldungen: Dictionary) -> Callable:
	return func(kommando: Kommando, log_index: int) -> bool:
		if _gueltig(kommando, systeme):
			return true
		var eintrag_im_log: Kommando = log.eintrag(log_index)
		if eintrag_im_log != null:
			eintrag_im_log.verworfen = true
		if nachweis != null and meldungen.has(log_index):
			var angaben: Array = meldungen[log_index]
			nachweis.kontrolle_nicht_ermittelt(angaben[0] as int, angaben[1] as int, GRUND)
		return false


# Vorprüfung beim Einspielen: Besitzer erlaubt und Art bei einem System bekannt (sonst lässt sich nichts einreihen).
static func _vorab_gueltig(kommando: Kommando, systeme: Array[Fachsystem]) -> bool:
	if not Kennungen.besitzer_gueltig(kommando.besitzer) or kommando.besitzer == Kennungen.BESITZER_WELT:
		return false
	for system: Fachsystem in systeme:
		if system.kommandoarten().has(kommando.art):
			return true
	return false


# Gültig unter den neuen Regeldaten zum Zeitpunkt des Laufs: Besitzer erlaubt, Art bekannt, das System nimmt das
# Kommando an. Zustand und Log prüft der Dienst hier nicht; das Nachholen läuft nicht live.
static func _gueltig(kommando: Kommando, systeme: Array[Fachsystem]) -> bool:
	if not Kennungen.besitzer_gueltig(kommando.besitzer) or kommando.besitzer == Kennungen.BESITZER_WELT:
		return false
	for system: Fachsystem in systeme:
		if system.kommandoarten().has(kommando.art):
			return system.kommando_pruefen(kommando).angenommen
	return false
