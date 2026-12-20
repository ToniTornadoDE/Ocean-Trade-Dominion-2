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


## Ein gehaltener Zwischenstand: Fork vor dem ersten Eingriff eines Besuchs.
class Zwischenstand extends RefCounted:
	## Spielzeit des Zwischenstands (Fenster).
	var t_z: int = 0
	## Log-Index des ersten Eingriffs des Besuchs.
	var eingriff_log_index: int = 0
	## Der eingefrorene Fork; nur [method KernFork.als_verlauf] und Lesen.
	var fork: KernFork


## Höchste Zahl gehaltener Zwischenstände (Regeldaten [code]zwischenstand_max[/code]).
var zwischenstand_max: int
## Höchste Zahl Versuche je Auftrag (Regeldaten [code]kontroll_versuche_max[/code]).
var kontroll_versuche_max: int

var _nachweis: NachweisPort
var _speicher: SpeicherPort
# Marken, deren Schreiben der Speicher noch nicht beantwortet hat: Vector2i(t_z, eingriff_id) -> Auftrags-ID.
# Der Versuch ist dann noch nicht gezählt ([member KontrollAuftrag.versuche] bleibt) und steht nicht im Platz.
var _marken_ausstehend: Dictionary = {}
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
## Zwischenstand seines Fensters, endet er sofort mit [constant GRUND_ZWISCHENSTAND_FEHLT].
func auftrag_ablegen(auftrag: KontrollAuftrag) -> void:
	_auftraege.append(auftrag)
	# Legt der Nachweis den Auftrag erst nach dem Ende seines Fensters ab (Kontingent frei geworden), erhält er den
	# Halt des Fensters sofort (Story 055 AC-B3); sonst bliebe sein t_ende für immer offen.
	if auftrag.status == STATUS_OFFEN and auftrag.halt == null and _fensterenden.has(auftrag.t_z):
		var ende: HaltMarke = _fensterenden[auftrag.t_z] as HaltMarke
		auftrag.halt = HaltMarke.new()
		auftrag.halt.t_s = ende.t_s
		auftrag.halt.vor_log_index = ende.vor_log_index
	if auftrag.status == STATUS_OFFEN and _zwischenstand(auftrag.t_z) == null:
		_nicht_ermittelt(auftrag, GRUND_ZWISCHENSTAND_FEHLT)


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
## [method SpeicherPort.kontroll_versuch_schreiben] in [code]klein[/code] bestätigt ist (ADR-0015 Lücke 4, Regel 3):
## Der Aufruf schreibt die Marke mit dem neuen Zählerstand und gibt null zurück, solange die Bestätigung aussteht
## ([method marke_ausstehend]). Scheitert das Schreiben, bleibt [member KontrollAuftrag.versuche] unverändert und
## kein Versuch startet; der nächste Aufruf versucht es mit demselben Zählerstand erneut. Nach der Bestätigung
## meldet der Aufruf [method NachweisPort.kontrolle_gestartet] und gibt den Verlauf zurück. Antwortet der Speicher
## schon innerhalb des Schreibaufrufs, startet der Versuch im selben Aufruf.
func versuch_starten(t_z: int, eingriff_id: int, haupt_log: KommandoLog) -> Kontrollverlauf:
	var auftrag: KontrollAuftrag = auftrag_finden(t_z, eingriff_id)
	if auftrag == null or auftrag.status != STATUS_OFFEN or auftrag.halt == null:
		return null
	var z: Zwischenstand = _zwischenstand(t_z)
	if z == null:
		_nicht_ermittelt(auftrag, GRUND_ZWISCHENSTAND_FEHLT)
		return null
	var schluessel: Vector2i = Vector2i(t_z, eingriff_id)
	if not _marken_bestaetigt.has(schluessel):
		if _marken_ausstehend.has(schluessel):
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


## Löst die Verwaltung vom [SpeicherPort] (der Kern ersetzt sie). Danach bestätigt keine Antwort mehr eine Marke.
func trennen() -> void:
	if _speicher != null and _speicher.geschrieben.is_connected(_auf_geschrieben):
		_speicher.geschrieben.disconnect(_auf_geschrieben)
	_marken_ausstehend.clear()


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


## Meldet, dass der Versuch den Halt erreicht und das Ergebnis geliefert hat: Status "fertig".
func versuch_beendet(t_z: int, eingriff_id: int) -> void:
	var auftrag: KontrollAuftrag = auftrag_finden(t_z, eingriff_id)
	if auftrag != null and auftrag.status == STATUS_OFFEN:
		auftrag.status = STATUS_FERTIG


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
## [method KernFork.zustand_pruefsumme]. Hängt von nichts ab, was die Verwaltung aus einer
## Klasse-B-Datei bekäme; eine geänderte Klasse-B-Datei ändert ihn nicht (GDD AC-48).
func abdruck() -> Array[int]:
	var werte: Array[int] = []
	for z: Zwischenstand in _zwischenstaende:
		werte.append(z.t_z)
		werte.append(z.eingriff_log_index)
		werte.append(z.fork.zustand_pruefsumme())
	return werte


func _zwischenstand(t_z: int) -> Zwischenstand:
	for z: Zwischenstand in _zwischenstaende:
		if z.t_z == t_z:
			return z
	return null


# Schreibt die Marke mit dem nächsten Zählerstand. Gibt true zurück, wenn der Speicher sie schon innerhalb des
# Aufrufs bestätigt hat und der Versuch gezählt ist; sonst false (Bestätigung ausstehend oder Schreiben gescheitert).
func _marke_schreiben(auftrag: KontrollAuftrag, schluessel: Vector2i) -> bool:
	_letzte_id = -1
	var id: int = _speicher.kontroll_versuch_schreiben(auftrag.t_z, auftrag.eingriff_id, auftrag.versuche + 1)
	if id < 0:
		return false
	if _letzte_id != id:
		_marken_ausstehend[schluessel] = id
		return false
	if _letztes_ergebnis != &"ok":
		return false
	auftrag.versuche += 1
	return true


# Rückmeldung des Speichers: Bei "ok" zählt der Versuch und darf starten; sonst bleibt der Zähler, wie er war.
func _auf_geschrieben(auftrag_id: int, ergebnis: StringName) -> void:
	_letzte_id = auftrag_id
	_letztes_ergebnis = ergebnis
	for schluessel: Vector2i in _marken_ausstehend:
		if _marken_ausstehend[schluessel] != auftrag_id:
			continue
		_marken_ausstehend.erase(schluessel)
		var auftrag: KontrollAuftrag = auftrag_finden(schluessel.x, schluessel.y)
		if ergebnis == &"ok" and auftrag != null and auftrag.status == STATUS_OFFEN:
			auftrag.versuche += 1
			_marken_bestaetigt[schluessel] = true
		return


func _nicht_ermittelt(auftrag: KontrollAuftrag, grund: StringName) -> void:
	auftrag.status = STATUS_NICHT_ERMITTELT
	var schluessel: Vector2i = Vector2i(auftrag.t_z, auftrag.eingriff_id)
	_marken_ausstehend.erase(schluessel)
	_marken_bestaetigt.erase(schluessel)
	if _nachweis != null:
		_nachweis.kontrolle_nicht_ermittelt(auftrag.t_z, auftrag.eingriff_id, grund)


# Rechenfolge: t_z aufsteigend, Eingriffs-ID 0 zuletzt, sonst aufsteigend.
func _vor(a: KontrollAuftrag, b: KontrollAuftrag) -> bool:
	if a.t_z != b.t_z:
		return a.t_z < b.t_z
	var ka: int = a.eingriff_id if a.eingriff_id != Kennungen.KEIN_EINGRIFF else Kennungen.EINGRIFF_MAX + 1
	var kb: int = b.eingriff_id if b.eingriff_id != Kennungen.KEIN_EINGRIFF else Kennungen.EINGRIFF_MAX + 1
	return ka < kb
