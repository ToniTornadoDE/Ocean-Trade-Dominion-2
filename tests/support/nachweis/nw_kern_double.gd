## `Kern-Double` des Nachweises (Story nachweis/002): spielt die Rolle des Kerns gegenüber dem [NachweisPort]. Es hält
## je Fenster `t_z`, `t_ende` und die Verläufe Haupt, Kontrolle_i und OhneAlle (fertig oder „nicht ermittelt“ mit Grund),
## das Eingriffs-Log mit IDs und Besitzer und die Ereignisse Fensterende, Öffnen und Besuchsende. Mit gesetztem
## [member port] ruft es die Port-Methoden in der Form des Kerns (ADR-0006 §3, ADR-0015); ohne Port protokolliert es nur.
## Es ersetzt nicht [KernFork]. Per `preload` laden; kein `class_name`.
extends RefCounted

const Nw1 = preload("res://tests/fixtures/nachweis/nw1.gd")
const NwAufbau = preload("res://tests/support/nachweis/nw_aufbau.gd")

## Ereignisname: ein Fenster hat sein Ende erreicht.
const EREIGNIS_FENSTERENDE: StringName = &"fensterende"
## Ereignisname: ein Öffnen wurde festgestellt.
const EREIGNIS_OEFFNEN: StringName = &"oeffnen"
## Ereignisname: der Besuch ist zu Ende. Der [NachweisPort] hat dafür keine Methode; das Double protokolliert es nur.
const EREIGNIS_BESUCHSENDE: StringName = &"besuchsende"


## Ergebnis eines Verlaufs im Fenster.
class VerlaufStand extends RefCounted:
	## Verlauf ist fertig.
	var fertig: bool = false
	## Verlauf endete ohne Wert.
	var nicht_ermittelt: bool = false
	## Gezählte Versuche (wie `versuche` des KontrollAuftrag im Kern).
	var versuche: int = 0
	## Grund bei `nicht_ermittelt`, sonst leer.
	var grund: StringName = &""


## Ein Fenster des Kerns.
class FensterStand extends RefCounted:
	var t_z: int = 0
	## Sekunde des Fensterendes; -1, solange es nicht feststeht.
	var t_ende: int = -1
	## Verlaufsschlüssel auf [VerlaufStand].
	var verlaeufe: Dictionary[int, VerlaufStand] = {}


## Der Port des Nachweises; null, solange keiner gesetzt ist (nur protokollieren).
var port: NachweisPort
## Aufbau der Register je Verlauf; null, solange keiner gesetzt ist.
var aufbau: NwAufbau
## Eingriffs-Log in Reihenfolge; `log_index` gleich Position.
var log: Array[LogEintrag] = []
## Ereignisse in Reihenfolge.
var ereignisse: Array[StringName] = []
## Fenster in Anlagereihenfolge.
var fenster_liste: Array[FensterStand] = []


## Legt ein Fenster an; [param t_ende] −1 heißt „steht nicht fest“.
func fenster_anlegen(t_z: int, t_ende: int = -1) -> FensterStand:
	var f: FensterStand = FensterStand.new()
	f.t_z = t_z
	f.t_ende = t_ende
	fenster_liste.append(f)
	return f


## Fenster mit diesem `t_z`; null ohne Treffer.
func fenster_von(t_z: int) -> FensterStand:
	for f: FensterStand in fenster_liste:
		if f.t_z == t_z:
			return f
	return null


## Stand des Verlaufs im Fenster; für einen unbekannten Verlauf ein neuer, offener Stand.
func verlauf_stand(t_z: int, verlauf: int) -> VerlaufStand:
	var f: FensterStand = fenster_von(t_z)
	if f == null:
		return VerlaufStand.new()
	if not f.verlaeufe.has(verlauf):
		f.verlaeufe[verlauf] = VerlaufStand.new()
	return f.verlaeufe[verlauf]


## Trägt einen Eingriff ins Log ein und liefert den Eintrag.
func eingriff_eintragen(eingriff_id: int, besitzer: int, art: StringName, zeit: int) -> LogEintrag:
	var e: LogEintrag = LogEintrag.new()
	e.log_index = log.size()
	e.eingriff_id = eingriff_id
	e.besitzer = besitzer
	e.art = art
	e.zeit = zeit
	log.append(e)
	return e


## Ereignis Fensterende: ruft `fensterende_erreicht(t_ende, vor_log_index, sichten)` mit dem Register des Hauptverlaufs.
## [param vor_log_index] −1 ist Form (a), sonst Form (b).
func fensterende(t_z: int, vor_log_index: int = -1) -> void:
	ereignisse.append(EREIGNIS_FENSTERENDE)
	var f: FensterStand = fenster_von(t_z)
	if port != null and f != null and aufbau != null:
		port.fensterende_erreicht(f.t_ende, vor_log_index, aufbau.register(Nw1.VERLAUF_HAUPT, f.t_ende))


## Ereignis Öffnen. Bei einem neuen Besuch ([param neuer_besuch]) meldet es zuerst `besuch_begonnen(spielzeit_s)`, dann
## `zielzeit_bestaetigt(t_ziel)`. Beim Neuladen ohne Öffnen ([param neuer_besuch] false) meldet es nur die Zielzeit
## (ADR-0015 Lücke 3: ein Neuladen ruft `besuch_begonnen` nicht).
func oeffnen(t_ziel: int, spielzeit_s: int, neuer_besuch: bool = true) -> void:
	ereignisse.append(EREIGNIS_OEFFNEN)
	if port != null:
		if neuer_besuch:
			port.besuch_begonnen(spielzeit_s)
		port.zielzeit_bestaetigt(t_ziel)


## Ereignis Besuchsende; nur protokolliert (siehe [constant EREIGNIS_BESUCHSENDE]).
func besuchsende() -> void:
	ereignisse.append(EREIGNIS_BESUCHSENDE)


## Beginnt einen Versuch des Kontrollverlaufs: zählt `versuche` hoch und meldet `kontrolle_gestartet(t_z, verlauf,
## versuch)` vor dem Rechnen, wie der Kern.
func kontrolle_starten(t_z: int, verlauf: int) -> void:
	var s: VerlaufStand = verlauf_stand(t_z, verlauf)
	s.versuche += 1
	if port != null:
		port.kontrolle_gestartet(t_z, verlauf, s.versuche)


## Meldet den Halt eines Kontrollverlaufs ([param verlauf] ist `Kontrolle_i` oder OhneAlle) und markiert ihn fertig.
## Hat noch kein Versuch begonnen, beginnt er zuerst über [method kontrolle_starten].
func kontrolle_am_halt(t_z: int, verlauf: int) -> void:
	var f: FensterStand = fenster_von(t_z)
	if verlauf_stand(t_z, verlauf).versuche == 0:
		kontrolle_starten(t_z, verlauf)
	verlauf_stand(t_z, verlauf).fertig = true
	if port != null and f != null and aufbau != null:
		port.kontrolle_am_halt(t_z, verlauf, f.t_ende, aufbau.register(verlauf, f.t_ende))


## Meldet einen Verlauf als „nicht ermittelt“ mit Grund.
func kontrolle_nicht_ermittelt(t_z: int, verlauf: int, grund: StringName) -> void:
	var s: VerlaufStand = verlauf_stand(t_z, verlauf)
	s.nicht_ermittelt = true
	s.grund = grund
	if port != null:
		port.kontrolle_nicht_ermittelt(t_z, verlauf, grund)
