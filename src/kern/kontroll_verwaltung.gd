## Zwischenstände, Verdrängung und begrenzte Versuche der Kontrollaufträge (GDD Regeln 17 und 18,
## ADR-0001 Entscheidung 3, ADR-0006 §3).
##
## Hält höchstens [member zwischenstand_max] Zwischenstände, je einen [KernFork] vor dem ersten
## Eingriff eines Besuchs, und die zugehörigen [KontrollAuftrag]-Objekte. Versuche und Status führt
## allein diese Klasse; den [NachweisPort] ruft sie nur über
## [method NachweisPort.kontrolle_nicht_ermittelt].
##
## Ein Zwischenstand ist ein eingefrorener Fork. Er hängt allein von Spielzustand, Spielzeit und
## Log-Index ab, nie von Klasse-B-Werten (Planung, Fristen, Rückstand): Die Verwaltung bekommt nur die
## beiden Klasse-A-Schwellen und liest keine Klasse-B-Datei. [method abdruck] macht das prüfbar.
## Jeder Versuch rechnet auf einer frischen Kopie des Zwischenstands; der Zwischenstand selbst bleibt
## unberührt.
class_name KontrollVerwaltung
extends RefCounted

## Grund: Der Zwischenstand des Auftrags fehlt oder wurde verdrängt.
const GRUND_ZWISCHENSTAND_FEHLT: StringName = &"zwischenstand_fehlt"
## Grund: [member kontroll_versuche_max] Versuche brachen ab.
const GRUND_VERSUCHE_ERSCHOEPFT: StringName = &"versuche_erschoepft"

## Status: Der Auftrag wartet auf einen Versuch oder läuft.
const STATUS_OFFEN: StringName = &"offen"
## Status: Der Versuch hat den Halt erreicht und das Ergebnis geliefert.
const STATUS_FERTIG: StringName = &"fertig"
## Status: Das Ergebnis lautet "nicht ermittelt"; kein weiterer Versuch startet.
const STATUS_NICHT_ERMITTELT: StringName = &"nicht_ermittelt"

## Plätze des Spielstands (A und B), aus denen das Spiel laden kann.
const PLAETZE: int = 2


## Ein gehaltener Zwischenstand: Fork vor dem ersten Eingriff eines Besuchs.
class Zwischenstand extends RefCounted:
	## Spielzeit des Zwischenstands (Fenster).
	var t_z: int = 0
	## Log-Index des ersten Eingriffs des Besuchs.
	var eingriff_log_index: int = 0
	## Der eingefrorene Fork; nur [method KernFork.als_verlauf] und Lesen. Null, solange ein geladener Datensatz
	## nicht dekodiert ist (ADR-0015 Lücke 4, Regel 4).
	var fork: KernFork
	## [method KernFork.zustand_pruefsumme] beim Anlegen; ein geladener Fork muss denselben Wert liefern.
	var abdruck: int = 0
	## [method KernFork.kommandos_pruefsumme] beim Anlegen (wartende Kommandos, ADR-0015 Regel 9).
	var kommandos_abdruck: int = 0
	## Der geladene Datensatz (Bytes), bis er dekodiert ist; leer bei einem im Lauf angelegten Zwischenstand.
	var bytes: PackedByteArray = PackedByteArray()


## Höchste Zahl gehaltener Zwischenstände (Regeldaten [code]zwischenstand_max[/code]).
var zwischenstand_max: int
## Höchste Zahl Versuche je Auftrag (Regeldaten [code]kontroll_versuche_max[/code]).
var kontroll_versuche_max: int

var _nachweis: NachweisPort
var _speicher: SpeicherPort
# Marken, deren Schreiben der Speicher noch nicht beantwortet hat: Vector2i(t_z, eingriff_id) -> Auftrags-ID.
# Der Versuch ist dann noch nicht gezählt ([member KontrollAuftrag.versuche] bleibt) und steht nicht im Platz.
var _marken_ausstehend: Dictionary = {}
# Auftrags-ID des unbeantworteten Schreibvorgangs, -1 ohne: Jeder Versuch schreibt die ganze Liste, deshalb steht höchstens
# einer aus, auch wenn sein Auftrag inzwischen endete.
var _schreiben_offen: int = -1
# Ein Auftrag wurde fertig, während ein Schreibvorgang ausstand; nach dessen Antwort folgt die Liste ohne ihn.
var _austragen_faellig: bool = false
# Bestätigte, gezählte Versuche, die noch keinen Kontrollverlauf erhielten: Vector2i(t_z, eingriff_id) -> true.
var _marken_bestaetigt: Dictionary = {}
# Letzte Rückmeldung des Speichers; ein Speicher darf schon innerhalb des Schreibaufrufs antworten.
var _letzte_id: int = -1
var _letztes_ergebnis: StringName = &""
var _zwischenstaende: Array[Zwischenstand] = []
var _auftraege: Array[KontrollAuftrag] = []
# Ende je Fenster (t_z -> HaltMarke), sobald es geschlossen ist; spät abgelegte Aufträge erhalten daraus ihren Halt.
# Nicht im Platz: Eine neu gebaute Verwaltung hält auch keine Zwischenstände, ein dort abgelegter Auftrag endet sofort
# mit GRUND_ZWISCHENSTAND_FEHLT und braucht keinen Halt. Ein Eintrag lebt nur so lang wie der Zwischenstand seines Fensters.
var _fensterenden: Dictionary = {}
# Geladene Zwischenstände: Decoder (Bytes -> LadeStand), Vorlage für KernFork.aus_stand, Fehler-Port, log_beginn des Platzes.
var _dekoder: Callable = Callable()
var _vorlage: KernFork.Verlauf = null
var _fehler: FehlerPort = null
var _log_beginn: int = 0
# Versuchsmarken aus `klein`, deren Auftrag der geladene Platz nicht kennt, je [t_z, eingriff_id, versuche]. Der Eingriff ist
# dann jünger als der Platz; die Wiedergabe des Journals legt den Auftrag erst nach dem Laden ab. Danach verfallen sie
# ([method marken_ohne_auftrag_verwerfen]).
var _marken_ohne_auftrag: Array[PackedInt64Array] = []
# Fenster (t_z), deren Datensatz schon gelöscht ist: Vector t_z -> true.
var _datensatz_geloescht: Dictionary = {}
# Fertige Fenster (t_z), deren Datensatz noch liegt: t_z -> Zahl der bestätigten Plätze, die das fertige Fenster enthalten.
var _fertig_gesichert: Dictionary = {}
# Fertige Fenster im Platz, der gerade geschrieben wird.
var _fertig_im_platz: Array[int] = []


## [param zwischenstand_max_] und [param kontroll_versuche_max_] sind die Klasse-A-Werte (mindestens 1).
## [param nachweis] darf null sein (Tests ohne Nachweis). [param speicher] darf null sein (Tests): dann startet ein
## Versuch ohne bestätigte Marke (ADR-0015 Lücke 4, Regel 3); sonst rechnet er erst nach der Bestätigung der Marke.
func _init(zwischenstand_max_: int, kontroll_versuche_max_: int, nachweis: NachweisPort,
		speicher: SpeicherPort = null) -> void:
	zwischenstand_max = maxi(1, zwischenstand_max_)
	kontroll_versuche_max = maxi(1, kontroll_versuche_max_)
	_nachweis = nachweis
	_speicher = speicher
	if _speicher != null:
		_speicher.geschrieben.connect(_auf_geschrieben)


## Legt einen Zwischenstand an. Hält die Verwaltung dann mehr als [member zwischenstand_max], fällt
## der älteste weg ([method verdraengen]); es bestehen nie mehr als [member zwischenstand_max].
## [param fork] trägt den Zustand vor dem ersten Eingriff; sein [method KernFork.spielzeit_s] ist
## [code]t_z[/code]. Gibt den verdrängten [code]t_z[/code] zurück, -1 ohne Verdrängung.
func zwischenstand_anlegen(fork: KernFork, eingriff_log_index: int) -> int:
	var z: Zwischenstand = Zwischenstand.new()
	z.t_z = fork.spielzeit_s()
	z.eingriff_log_index = eingriff_log_index
	z.fork = fork
	z.abdruck = fork.zustand_pruefsumme()
	z.kommandos_abdruck = fork.kommandos_pruefsumme()
	_datensatz_geloescht.erase(z.t_z)
	_fertig_gesichert.erase(z.t_z)
	# Regel 5: Ein neu angelegter Zwischenstand (Wiedergabe) ersetzt einen geladenen gleichen Fensters.
	for i: int in _zwischenstaende.size():
		if _zwischenstaende[i].t_z == z.t_z:
			_zwischenstaende[i] = z
			return -1
	_zwischenstaende.append(z)
	if _zwischenstaende.size() > zwischenstand_max:
		return verdraengen()
	return -1


## Wirft den ältesten Zwischenstand weg. Jeder offene Auftrag seines Fensters wird "nicht ermittelt"
## mit [constant GRUND_ZWISCHENSTAND_FEHLT] und dem Nachweis gemeldet; fertige behalten ihr Ergebnis.
## Gibt dessen [code]t_z[/code] zurück, -1 ohne Zwischenstand.
func verdraengen() -> int:
	if _zwischenstaende.is_empty():
		return -1
	var aeltester: Zwischenstand = _zwischenstaende.pop_front()
	if _zwischenstand(aeltester.t_z) == null:
		_fensterenden.erase(aeltester.t_z)
	_datensatz_loeschen(aeltester.t_z)
	for auftrag: KontrollAuftrag in _auftraege:
		if auftrag.t_z == aeltester.t_z and auftrag.status == STATUS_OFFEN:
			_nicht_ermittelt(auftrag, GRUND_ZWISCHENSTAND_FEHLT)
	return aeltester.t_z


## Lesesicht [code]verdraengt_bei_naechstem_eingriff[/code]: [code]t_z[/code] des Fensters, das der
## nächste Zwischenstand verdrängen würde, sonst -1. Meldet nichts (-1), solange weniger als
## [member zwischenstand_max] Zwischenstände bestehen oder das älteste Fenster keinen offenen Auftrag hat.
func verdraengt_bei_naechstem_eingriff() -> int:
	if _zwischenstaende.size() < zwischenstand_max:
		return -1
	var aeltester: Zwischenstand = _zwischenstaende[0]
	for auftrag: KontrollAuftrag in _auftraege:
		if auftrag.t_z == aeltester.t_z and auftrag.status == STATUS_OFFEN:
			return aeltester.t_z
	return -1


## Legt [param auftrag] ab (Rückgabe von [method NachweisPort.kommando_angenommen]). Fehlt der
## Zwischenstand seines Fensters, endet er sofort mit [constant GRUND_ZWISCHENSTAND_FEHLT]. Nennt eine beim Laden gelesene
## Versuchsmarke diesen Auftrag und kannte der Platz ihn nicht (die Wiedergabe legt ihn neu an), zählen ihre Versuche weiter,
## und der Nachweis erhält [method NachweisPort.kontrolle_gestartet] (ADR-0015 Lücke 4, Regeln 4 und 8).
func auftrag_ablegen(auftrag: KontrollAuftrag) -> void:
	_auftraege.append(auftrag)
	# Legt der Nachweis den Auftrag erst nach dem Ende seines Fensters ab (Kontingent frei geworden), erhält er den
	# Halt des Fensters sofort (Story 055 AC-B3); sonst bliebe sein t_ende für immer offen.
	if auftrag.status == STATUS_OFFEN and auftrag.halt == null and _fensterenden.has(auftrag.t_z):
		var ende: HaltMarke = _fensterenden[auftrag.t_z] as HaltMarke
		auftrag.halt = HaltMarke.new()
		auftrag.halt.t_s = ende.t_s
		auftrag.halt.vor_log_index = ende.vor_log_index
	var aus_marke: bool = _marke_uebernehmen(auftrag)
	if auftrag.status != STATUS_OFFEN:
		return
	if _zwischenstand(auftrag.t_z) == null:
		_nicht_ermittelt(auftrag, GRUND_ZWISCHENSTAND_FEHLT)
	elif aus_marke and auftrag.versuche > 0 and _nachweis != null:
		_nachweis.kontrolle_gestartet(auftrag.t_z, auftrag.eingriff_id, auftrag.versuche)


## Der Auftrag zu Fenster und Eingriff, null wenn unbekannt.
func auftrag_finden(t_z: int, eingriff_id: int) -> KontrollAuftrag:
	for auftrag: KontrollAuftrag in _auftraege:
		if auftrag.t_z == t_z and auftrag.eingriff_id == eingriff_id:
			return auftrag
	return null


## Offene Aufträge in Rechenfolge: ältestes Fenster zuerst, im Fenster nach Eingriffs-ID (= Log-Reihenfolge),
## der Verlauf ohne alle (Eingriffs-ID 0) zuletzt (Manifest, ADR-0006 §3).
func offene_in_reihenfolge() -> Array[KontrollAuftrag]:
	var liste: Array[KontrollAuftrag] = []
	for auftrag: KontrollAuftrag in _auftraege:
		if auftrag.status == STATUS_OFFEN:
			liste.append(auftrag)
	liste.sort_custom(_vor)
	return liste


## Startet einen Versuch für den Auftrag und gibt den [Kontrollverlauf] auf einer frischen Kopie des
## Zwischenstands zurück; der Aufruf zählt den Versuch. Gibt null zurück und startet nichts, wenn
## der Auftrag unbekannt oder nicht offen ist, sein [member KontrollAuftrag.halt] noch fehlt (t_ende
## offen), sein Zwischenstand fehlt ([constant GRUND_ZWISCHENSTAND_FEHLT]) oder die Versuche
## erschöpft sind ([constant GRUND_VERSUCHE_ERSCHOEPFT]); die beiden letzten Fälle melden dem Nachweis.
## [param haupt_log] ist das Log des Hauptverlaufs.
##
## Mit angebundenem [SpeicherPort] zählt der Versuch erst, wenn die Marke
## [method SpeicherPort.kontroll_versuche_schreiben] in [code]klein[/code] bestätigt ist (ADR-0015 Lücke 4, Regel 3):
## Der Aufruf schreibt die Marken aller Aufträge, diese mit dem neuen Zählerstand, und gibt null zurück, solange die
## Bestätigung aussteht oder noch eine andere Liste unbeantwortet ist
## ([method marke_ausstehend]). Scheitert das Schreiben, bleibt [member KontrollAuftrag.versuche] unverändert und
## kein Versuch startet; der nächste Aufruf versucht es mit demselben Zählerstand erneut. Nach der Bestätigung
## meldet der Aufruf [method NachweisPort.kontrolle_gestartet] und gibt den Verlauf zurück. Antwortet der Speicher
## schon innerhalb des Schreibaufrufs, startet der Versuch im selben Aufruf.
func versuch_starten(t_z: int, eingriff_id: int, haupt_log: KommandoLog) -> Kontrollverlauf:
	var auftrag: KontrollAuftrag = auftrag_finden(t_z, eingriff_id)
	if auftrag == null or auftrag.status != STATUS_OFFEN or auftrag.halt == null:
		return null
	var z: Zwischenstand = _zwischenstand(t_z)
	if z != null and z.fork == null and not _dekodieren(z):
		return null
	if z == null:
		_nicht_ermittelt(auftrag, GRUND_ZWISCHENSTAND_FEHLT)
		return null
	var schluessel: Vector2i = Vector2i(t_z, eingriff_id)
	if not _marken_bestaetigt.has(schluessel):
		if _marken_ausstehend.has(schluessel) or _schreiben_offen >= 0:
			return null
		if auftrag.versuche >= kontroll_versuche_max:
			_nicht_ermittelt(auftrag, GRUND_VERSUCHE_ERSCHOEPFT)
			return null
		if _speicher == null:
			auftrag.versuche += 1
		elif not _marke_schreiben(auftrag, schluessel):
			return null
	_marken_bestaetigt.erase(schluessel)
	if _nachweis != null:
		_nachweis.kontrolle_gestartet(t_z, eingriff_id, auftrag.versuche)
	var fork: KernFork = KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ, z.fork.als_verlauf())
	return Kontrollverlauf.new(fork, haupt_log, eingriff_id, _nachweis)


## Verwirft Marken ohne Antwort (Neuladen: der Speicher beantwortet laufende Schreibvorgänge nicht mehr). Der Zähler
## ist nie erhöht worden; der nächste [method versuch_starten] schreibt die Marke mit demselben Zählerstand neu.
## Bereits bestätigte, gezählte Versuche bleiben.
func ausstehende_marken_verwerfen() -> void:
	_marken_ausstehend.clear()
	_schreiben_offen = -1
	_austragen_faellig = false


## Die Wiedergabe des Journals ist fertig: Versuchsmarken, die kein Auftrag übernommen hat, verfallen (ADR-0015 Regel 4).
## Der Kern ruft es in Live; vorher wirken die Kommandos des Journals noch und legen Aufträge an.
func marken_ohne_auftrag_verwerfen() -> void:
	_marken_ohne_auftrag.clear()


## Löst die Verwaltung vom [SpeicherPort] (der Kern ersetzt sie). Danach bestätigt keine Antwort mehr eine Marke.
func trennen() -> void:
	if _speicher != null and _speicher.geschrieben.is_connected(_auf_geschrieben):
		_speicher.geschrieben.disconnect(_auf_geschrieben)
	_marken_ausstehend.clear()
	_schreiben_offen = -1
	_austragen_faellig = false


## Wahr, solange die Marke des Versuchs für den Auftrag geschrieben, aber nicht bestätigt ist. Eine solche Marke
## gehört nicht in [code]fenster.kontrolle[/code]: [member KontrollAuftrag.versuche] zählt sie noch nicht.
func marke_ausstehend(t_z: int, eingriff_id: int) -> bool:
	return _marken_ausstehend.has(Vector2i(t_z, eingriff_id))


## Meldet den Abbruch des laufenden Versuchs (geschlossener Tab, Absturz). Der Auftrag bleibt offen
## und startet beim nächsten [method versuch_starten] neu ab seinem Zwischenstand; zählt er schon
## [member kontroll_versuche_max] Versuche, endet er sofort mit [constant GRUND_VERSUCHE_ERSCHOEPFT].
func versuch_abgebrochen(t_z: int, eingriff_id: int) -> void:
	var auftrag: KontrollAuftrag = auftrag_finden(t_z, eingriff_id)
	if auftrag == null or auftrag.status != STATUS_OFFEN:
		return
	if auftrag.versuche >= kontroll_versuche_max:
		_nicht_ermittelt(auftrag, GRUND_VERSUCHE_ERSCHOEPFT)


## Meldet, dass der Versuch den Halt erreicht und das Ergebnis geliefert hat: Status "fertig". Sein Satz verlässt die
## Versuchsmarken in [code]klein[/code] (ADR-0015 Regel 3); sonst zählte ein Neuladen vor dem nächsten Platz gegen ihn.
func versuch_beendet(t_z: int, eingriff_id: int) -> void:
	var auftrag: KontrollAuftrag = auftrag_finden(t_z, eingriff_id)
	if auftrag != null and auftrag.status == STATUS_OFFEN:
		auftrag.status = STATUS_FERTIG
		_fenster_pruefen(t_z)
		_austragen()


## Setzt den Halt der offenen Aufträge des Fensters [param t_z], die noch keinen haben (Story 054 AC-B11,
## ADR-0006 §3): [param t_s] ist das Ende des Fensters, [param vor_log_index] -1 (Form a, Sekundenende) oder
## der Log-Index des neuen Eingriffs (Form b). Jeder Auftrag erhält eine eigene [HaltMarke]. Gibt die Zahl
## der gesetzten Halte zurück; ein vorhandener Halt bleibt unberührt.
func halte_setzen(t_z: int, t_s: int, vor_log_index: int) -> int:
	var gesetzt: int = 0
	var ende: HaltMarke = HaltMarke.new()
	ende.t_s = t_s
	ende.vor_log_index = vor_log_index
	_fensterenden[t_z] = ende
	for auftrag: KontrollAuftrag in _auftraege:
		if auftrag.t_z != t_z or auftrag.status != STATUS_OFFEN or auftrag.halt != null:
			continue
		auftrag.halt = HaltMarke.new()
		auftrag.halt.t_s = t_s
		auftrag.halt.vor_log_index = vor_log_index
		gesetzt += 1
	return gesetzt


## Zahl der gehaltenen Zwischenstände; nie größer als [member zwischenstand_max].
func zwischenstand_anzahl() -> int:
	return _zwischenstaende.size()


## [code]t_z[/code] der gehaltenen Zwischenstände, ältester zuerst.
func zwischenstand_zeiten() -> Array[int]:
	var zeiten: Array[int] = []
	for z: Zwischenstand in _zwischenstaende:
		zeiten.append(z.t_z)
	return zeiten


## Log-Indizes, die Zwischenstände und offene Aufträge noch brauchen (GDD Formel `log_beginn`:
## `z.log_start` und `a.log_start`). Ein offener Auftrag braucht den Index seines Zwischenstands.
func log_starts() -> Array[int]:
	var starts: Array[int] = []
	for z: Zwischenstand in _zwischenstaende:
		starts.append(z.eingriff_log_index)
	for a: KontrollAuftrag in _auftraege:
		if a.status != STATUS_OFFEN:
			continue
		var z: Zwischenstand = _zwischenstand(a.t_z)
		if z != null:
			starts.append(z.eingriff_log_index)
	return starts


## Abdruck der Zwischenstände: je Zwischenstand [code]t_z[/code], Log-Index und
## [method KernFork.zustand_pruefsumme] (die wartenden Kommandos prüft zusätzlich [member Zwischenstand.kommandos_abdruck]). Hängt von nichts ab, was die Verwaltung aus einer
## Klasse-B-Datei bekäme; eine geänderte Klasse-B-Datei ändert ihn nicht (GDD AC-48).
func abdruck() -> Array[int]:
	var werte: Array[int] = []
	for z: Zwischenstand in _zwischenstaende:
		werte.append(z.t_z)
		werte.append(z.eingriff_log_index)
		werte.append(z.abdruck)
	return werte


## Schreibt den Eintrag `kontrolle` des Abschnitts `fenster` (Version 3, ADR-0015 Lücke 4, Regel 2) als Wertbaum:
## `zwischenstaende` je [code][t_z, eingriff_log_index, abdruck][/code], `auftraege` je
## [code][t_z, eingriff_id, versuche, status, halt_t_s, halt_vor_log_index][/code] (-1 ohne Halt) und `fensterenden`
## je [code][t_z, t_s, vor_log_index][/code]. Ändert nichts. Ein Auftrag mit unbestätigter Marke zählt den Versuch noch nicht.
func verwaltung_lesen() -> Dictionary:
	var zwischen: Array = []
	for z: Zwischenstand in _zwischenstaende:
		zwischen.append([z.t_z, z.eingriff_log_index, z.abdruck, z.kommandos_abdruck])
	var auftraege: Array = []
	for a: KontrollAuftrag in _auftraege:
		auftraege.append([a.t_z, a.eingriff_id, a.versuche, String(a.status),
				a.halt.t_s if a.halt != null else -1, a.halt.vor_log_index if a.halt != null else -1])
	var enden: Array = []
	for t_z: Variant in _fensterenden:
		var ende: HaltMarke = _fensterenden[t_z] as HaltMarke
		enden.append([t_z, ende.t_s, ende.vor_log_index])
	return {"zwischenstaende": zwischen, "auftraege": auftraege, "fensterenden": enden}


## Bindet, was ein geladener Zwischenstand zum Dekodieren braucht: [param dekoder] (`func(bytes: PackedByteArray) ->
## LadeStand`, null bei unlesbarem Datensatz), die [param vorlage] für [method KernFork.aus_stand], den
## [param fehler]-Port und [param log_beginn] des geladenen Platzes. Vor [method verwaltung_laden] zu rufen.
func laden_vorbereiten(dekoder: Callable, vorlage: KernFork.Verlauf, fehler: FehlerPort, log_beginn: int) -> void:
	_dekoder = dekoder
	_vorlage = vorlage
	_fehler = fehler
	_log_beginn = log_beginn


## Baut Aufträge, Halte und Zuordnungen aus [param wert] ([method verwaltung_lesen]). Zwischenstände bleiben bis zur
## Fälligkeit als Bytes aus [param zwischenstaende] (t_z -> PackedByteArray). Ein Zwischenstand ohne Datensatz oder mit
## [code]log_beginn[/code] über seinem Log-Index (Regel 4) wird nicht gehalten; seine offenen Aufträge enden mit
## [constant GRUND_ZWISCHENSTAND_FEHLT]. [member KontrollAuftrag.versuche] ist das Maximum aus Platz und seinem Satz in
## [param versuchsmarken] (je [code][t_z, eingriff_id, versuche][/code]). Steht ein Auftrag nicht im Platz, gilt sein Satz,
## sobald die Wiedergabe ihn ablegt ([method auftrag_ablegen]), längstens bis [method marken_ohne_auftrag_verwerfen].
## Ein unlesbarer Wert lädt nichts. Zuvor muss der Nachweis zurückgesetzt sein.
func verwaltung_laden(wert: Dictionary, zwischenstaende: Dictionary,
		versuchsmarken: Array[PackedInt64Array]) -> void:
	_zwischenstaende.clear()
	_auftraege.clear()
	_fensterenden.clear()
	_datensatz_geloescht.clear()
	_fertig_gesichert.clear()
	_fertig_im_platz.clear()
	_marken_ohne_auftrag = versuchsmarken.duplicate()
	for eintrag: Variant in wert.get("zwischenstaende", []) as Array:
		if not _ganzzahlen(eintrag, 4):
			_melden(&"kontrolle_eintrag_unlesbar", 0)
			continue
		var e: Array = eintrag
		if not zwischenstaende.get(e[0]) is PackedByteArray or _log_beginn > (e[1] as int):
			continue
		var z: Zwischenstand = Zwischenstand.new()
		z.t_z = e[0]
		z.eingriff_log_index = e[1]
		z.abdruck = e[2]
		z.kommandos_abdruck = e[3]
		z.bytes = zwischenstaende[e[0]]
		_zwischenstaende.append(z)
	for eintrag: Variant in wert.get("fensterenden", []) as Array:
		if not _ganzzahlen(eintrag, 3):
			_melden(&"kontrolle_eintrag_unlesbar", 0)
			continue
		var ende: HaltMarke = HaltMarke.new()
		ende.t_s = (eintrag as Array)[1]
		ende.vor_log_index = (eintrag as Array)[2]
		_fensterenden[(eintrag as Array)[0]] = ende
	for eintrag: Variant in wert.get("auftraege", []) as Array:
		if not eintrag is Array or (eintrag as Array).size() != 6 or not (eintrag as Array)[3] is String:
			_melden(&"kontrolle_eintrag_unlesbar", 0)
			continue
		var e: Array = eintrag
		if not (e[0] is int and e[1] is int and e[2] is int and e[4] is int and e[5] is int):
			_melden(&"kontrolle_eintrag_unlesbar", 0)
			continue
		var a: KontrollAuftrag = KontrollAuftrag.new()
		a.t_z = e[0]
		a.eingriff_id = e[1]
		a.versuche = e[2]
		a.status = StringName(e[3] as String)
		if (e[4] as int) >= 0:
			a.halt = HaltMarke.new()
			a.halt.t_s = e[4]
			a.halt.vor_log_index = e[5]
		_marke_uebernehmen(a)
		_auftraege.append(a)
		if a.status == STATUS_OFFEN and _zwischenstand(a.t_z) == null:
			_nicht_ermittelt(a, GRUND_ZWISCHENSTAND_FEHLT)
	for t_z: Variant in zwischenstaende:
		if _zwischenstand(t_z as int) == null:
			_datensatz_loeschen(t_z as int)
	# Ein fertiges Fenster, dessen Datensatz beim Schließen des Tabs noch lag, wird erneut vorgemerkt.
	for t_z: Variant in _fensterenden:
		_fenster_pruefen(t_z as int)


## Meldet [method NachweisPort.kontrolle_gestartet] für jeden offenen Auftrag mit [member KontrollAuftrag.versuche] über
## 0 (ADR-0015 Lücke 4, Regel 8); der Kern ruft es nach [method verwaltung_laden]. Aufträge ohne Versuch melden nichts.
func gestartet_nach_laden_melden() -> void:
	if _nachweis == null:
		return
	for a: KontrollAuftrag in offene_in_reihenfolge():
		if a.versuche > 0:
			_nachweis.kontrolle_gestartet(a.t_z, a.eingriff_id, a.versuche)


## Der Kern hat die Verwaltung für einen Platz gelesen ([method verwaltung_lesen]) und schreibt ihn jetzt. Merkt sich die
## Fenster, die darin fertig stehen.
func platz_begonnen() -> void:
	_fertig_im_platz.assign(_fertig_gesichert.keys())


## Der Speicher hat den Platz aus [method platz_begonnen] beantwortet. Mit [param ok] zählt er für die darin fertigen
## Fenster; ihr Datensatz geht, sobald [constant PLAETZE] Plätze sie enthalten. Vorher führt ein Platz, aus dem das Spiel
## noch laden kann, den Auftrag als offen, und der Vergleich muss sich neu rechnen lassen.
func platz_beantwortet(ok: bool) -> void:
	var fertige: Array[int] = _fertig_im_platz.duplicate()
	_fertig_im_platz.clear()
	if not ok:
		return
	for t_z: int in fertige:
		if not _fertig_gesichert.has(t_z):
			continue
		_fertig_gesichert[t_z] += 1
		if _fertig_gesichert[t_z] >= PLAETZE:
			_datensatz_loeschen(t_z)


## Löscht alle gehaltenen und geladenen Datensätze (Gründung einer neuen Welt, Regeldaten geändert). Aufträge und
## Zwischenstände im Speicher bleiben unberührt.
func datensaetze_loeschen() -> void:
	for z: Zwischenstand in _zwischenstaende:
		_datensatz_loeschen(z.t_z)


# Hebt die Versuche des Auftrags auf seinen Satz aus `klein` und nimmt diesen heraus; false, wenn keiner ihn nennt.
func _marke_uebernehmen(auftrag: KontrollAuftrag) -> bool:
	for i: int in _marken_ohne_auftrag.size():
		var marke: PackedInt64Array = _marken_ohne_auftrag[i]
		if marke.size() != 3 or marke[0] != auftrag.t_z or marke[1] != auftrag.eingriff_id:
			continue
		auftrag.versuche = maxi(auftrag.versuche, marke[2])
		_marken_ohne_auftrag.remove_at(i)
		return true
	return false


# Die Liste für `klein` in Rechenfolge (ADR-0015 Regel 3): offene Aufträge mit Versuch und erschöpfte, deren Datensatz noch
# liegt; fertige nicht. [param naechster] zählt einen Versuch mehr, null keinen. Sätze ohne Auftrag stehen bis zum Ende der Wiedergabe mit darin.
func _marken_liste(naechster: KontrollAuftrag) -> Array[PackedInt64Array]:
	var auftraege: Array[KontrollAuftrag] = []
	for a: KontrollAuftrag in _auftraege:
		if a == naechster or (a.versuche > 0 and a.status == STATUS_OFFEN) or _erschoepft_mit_datensatz(a):
			auftraege.append(a)
	auftraege.sort_custom(_vor)
	var liste: Array[PackedInt64Array] = []
	for a: KontrollAuftrag in auftraege:
		liste.append(PackedInt64Array([a.t_z, a.eingriff_id, a.versuche + (1 if a == naechster else 0)]))
	liste.append_array(_marken_ohne_auftrag)
	return liste


# "Versuche erschöpft", und der Datensatz des Fensters liegt noch: Ein Platz, aus dem das Spiel noch laden kann, führt den
# Auftrag womöglich als offen, und sein Zähler darf nicht neu beginnen.
func _erschoepft_mit_datensatz(a: KontrollAuftrag) -> bool:
	return a.status == STATUS_NICHT_ERMITTELT and a.versuche >= kontroll_versuche_max \
			and not _datensatz_geloescht.has(a.t_z) and _zwischenstand(a.t_z) != null


func _ganzzahlen(eintrag: Variant, anzahl: int) -> bool:
	if not eintrag is Array or (eintrag as Array).size() != anzahl:
		return false
	for v: Variant in eintrag as Array:
		if not v is int:
			return false
	return true


# Dekodiert den geladenen Datensatz und prüft seinen Abdruck. Bei Misserfolg ist der Zwischenstand verworfen, sein
# Datensatz gelöscht und jeder offene Auftrag seines Fensters "nicht ermittelt"; eine Abweichung zählt am FehlerPort.
func _dekodieren(z: Zwischenstand) -> bool:
	if not _dekoder.is_valid() or _vorlage == null:
		_melden(&"zwischenstand_dekoder_fehlt", z.t_z)
	var stand: LadeStand = _dekoder.call(z.bytes) as LadeStand if _dekoder.is_valid() else null
	if stand == null and _dekoder.is_valid():
		_melden(&"zwischenstand_unlesbar", z.t_z)
	var fork: KernFork = KernFork.aus_stand(stand, _vorlage) if stand != null and _vorlage != null else null
	if stand != null and fork == null:
		_melden(&"zwischenstand_unlesbar", z.t_z)
	if fork != null and fork.zustand_pruefsumme() == z.abdruck and fork.kommandos_pruefsumme() == z.kommandos_abdruck:
		z.fork = fork
		z.bytes = PackedByteArray()
		return true
	if fork != null:
		_melden(&"zwischenstand_abdruck_abweichend", z.t_z)
	_zwischenstaende.erase(z)
	_datensatz_loeschen(z.t_z)
	for a: KontrollAuftrag in _auftraege:
		if a.t_z == z.t_z and a.status == STATUS_OFFEN:
			_nicht_ermittelt(a, GRUND_ZWISCHENSTAND_FEHLT)
	return false


# Zählt einen Fehlaufruf am FehlerPort (Art und Schlüssel); ohne FehlerPort geschieht nichts.
func _melden(art: StringName, schluessel: int) -> void:
	if _fehler != null:
		_fehler.melden(art, schluessel)


func _datensatz_loeschen(t_z: int) -> void:
	_fertig_gesichert.erase(t_z)
	if _speicher == null or _datensatz_geloescht.has(t_z):
		return
	_datensatz_geloescht[t_z] = true
	_speicher.zwischenstand_loeschen(t_z)


# Regel 6: Ist das Fenster geschlossen und jeder seiner Aufträge fertig oder "nicht ermittelt", braucht es den Datensatz nicht
# mehr, sobald das in beiden Plätzen steht ([method platz_beantwortet]).
func _fenster_pruefen(t_z: int) -> void:
	if not _fensterenden.has(t_z):
		return
	var hat_auftrag: bool = false
	for a: KontrollAuftrag in _auftraege:
		if a.t_z != t_z:
			continue
		if a.status == STATUS_OFFEN:
			return
		hat_auftrag = true
	if hat_auftrag and not _datensatz_geloescht.has(t_z) and not _fertig_gesichert.has(t_z) and _zwischenstand(t_z) != null:
		_fertig_gesichert[t_z] = 0


func _zwischenstand(t_z: int) -> Zwischenstand:
	for z: Zwischenstand in _zwischenstaende:
		if z.t_z == t_z:
			return z
	return null


# Schreibt die Marken, die des Auftrags mit dem nächsten Zählerstand. Gibt true zurück, wenn der Speicher sie schon innerhalb des
# Aufrufs bestätigt hat und der Versuch gezählt ist; sonst false (Bestätigung ausstehend oder Schreiben gescheitert).
func _marke_schreiben(auftrag: KontrollAuftrag, schluessel: Vector2i) -> bool:
	_letzte_id = -1
	var id: int = _speicher.kontroll_versuche_schreiben(_marken_liste(auftrag))
	if id < 0:
		return false
	if _letzte_id != id:
		_marken_ausstehend[schluessel] = id
		_schreiben_offen = id
		return false
	if _letztes_ergebnis != &"ok":
		return false
	auftrag.versuche += 1
	return true


# Schreibt die Marken ohne die fertigen Aufträge; steht noch ein Schreibvorgang aus, erst nach dessen Antwort. Ein
# gescheitertes Austragen wiederholt niemand: Der nächste Versuch schreibt ohnehin die ganze Liste.
func _austragen() -> void:
	if _speicher == null:
		return
	_austragen_faellig = _schreiben_offen >= 0
	if _austragen_faellig:
		return
	_letzte_id = -1
	var id: int = _speicher.kontroll_versuche_schreiben(_marken_liste(null))
	if id >= 0 and _letzte_id != id:
		_schreiben_offen = id


# Rückmeldung des Speichers: Bei "ok" zählt der Versuch und darf starten; sonst bleibt der Zähler, wie er war.
func _auf_geschrieben(auftrag_id: int, ergebnis: StringName) -> void:
	_letzte_id = auftrag_id
	_letztes_ergebnis = ergebnis
	if auftrag_id != _schreiben_offen:
		return
	_schreiben_offen = -1
	for schluessel: Vector2i in _marken_ausstehend:
		if _marken_ausstehend[schluessel] != auftrag_id:
			continue
		_marken_ausstehend.erase(schluessel)
		var auftrag: KontrollAuftrag = auftrag_finden(schluessel.x, schluessel.y)
		if ergebnis == &"ok" and auftrag != null and auftrag.status == STATUS_OFFEN:
			auftrag.versuche += 1
			_marken_bestaetigt[schluessel] = true
		break
	if _austragen_faellig:
		_austragen()


func _nicht_ermittelt(auftrag: KontrollAuftrag, grund: StringName) -> void:
	auftrag.status = STATUS_NICHT_ERMITTELT
	var schluessel: Vector2i = Vector2i(auftrag.t_z, auftrag.eingriff_id)
	_marken_ausstehend.erase(schluessel)
	_marken_bestaetigt.erase(schluessel)
	if _nachweis != null:
		_nachweis.kontrolle_nicht_ermittelt(auftrag.t_z, auftrag.eingriff_id, grund)
	_fenster_pruefen(auftrag.t_z)


# Rechenfolge: t_z aufsteigend, Eingriffs-ID 0 zuletzt, sonst aufsteigend.
func _vor(a: KontrollAuftrag, b: KontrollAuftrag) -> bool:
	if a.t_z != b.t_z:
		return a.t_z < b.t_z
	var ka: int = a.eingriff_id if a.eingriff_id != Kennungen.KEIN_EINGRIFF else Kennungen.EINGRIFF_MAX + 1
	var kb: int = b.eingriff_id if b.eingriff_id != Kennungen.KEIN_EINGRIFF else Kennungen.EINGRIFF_MAX + 1
	return ka < kb
