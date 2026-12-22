## `FAKE_LS` (GDD Entscheidungs-Oberfläche, Acceptance Criteria, Fixtures): Fake-Lesesichten je Fachsystem, die Tests direkt
## setzen; kein Simulationskern. Jeder Aufruf von [method snapshot] liefert einen neuen [EoFakeLs.FakeSnapshot] mit streng
## steigender Kennung, in den der aktuelle Stand der gesetzten Sichten kopiert wird. Spätere Stories ergänzen hier weitere
## Sichten (Linien, Häfen, Konto, Prognose …) nach demselben Muster: Feld am Fake, Kopie im Snapshot, statische Lesefunktion.
class_name EoFakeLs
extends LesesichtPort

## Kommando-Log (Story 028): Einträge mit `log_index` und `eingriff_id`; leer liefert [method log_lesen] nichts.
var log: Array[LogEintrag] = []
## Nachweis-Lesesicht (Story 028); null: kein Nachweis.
var nachweis: NachweisLesesicht = null

## Unveränderlicher Stand eines Bildes mit den Sichten zum Zeitpunkt von [method EoFakeLs.snapshot].
class FakeSnapshot extends Snapshot:
	## Je gemeldetem Brennpunkt: Maßnahme gesetzt.
	var brennpunkte_gesetzt: Array[bool] = []

## Je gemeldetem Brennpunkt der Lesesicht von Brennpunkte und Maßnahmen, ob seine Maßnahme gesetzt ist.
var brennpunkte_gesetzt: Array[bool] = []
## Liefert [method kern_status]; ohne `FAKE_KERN` gilt Live.
var kern: EoFakeKern = null
## Zahl der Aufrufe von [method snapshot].
var aufrufe: int = 0


## Textquelle für [method Oberflaeche.einrichten]: der Schlüssel selbst. Nicht `HostOberflaeche.schluessel_als_text`: Dessen
## Tabelle ist statisch und bleibt nach jedem Hoststart derselben Sitzung gefüllt, das Ergebnis hinge an der Reihenfolge.
static func schluessel_als_text(schluessel: StringName) -> String:
	return String(schluessel)


## Quelle der Brennpunkte für [method Oberflaeche.einrichten]: liest nur aus [param snapshot].
static func brennpunkte_lesen(snapshot: Snapshot) -> Array[bool]:
	return (snapshot as FakeSnapshot).brennpunkte_gesetzt.duplicate()


## Sicht, die [method prognose_lesen] liefert (Vorgabe `null`: keine Prognose).
var prognose_sicht: PrognoseLesesicht = null
## Identitäts-Sicht, die [method snapshot] unter [constant Karte.SICHT_IDENTITAET] ablegt (Vorgabe `null`: keine).
var identitaet: IdentitaetLesesicht = null
## Liniennetz-Sicht, die [method snapshot] unter [constant Karte.SICHT_LINIENNETZ] ablegt (Vorgabe `null`: keine).
var liniennetz: LiniennetzLesesicht = null


func prognose_lesen(_snapshot: Snapshot) -> Lesesicht:
	return prognose_sicht


func snapshot() -> Snapshot:
	aufrufe += 1
	var s: FakeSnapshot = FakeSnapshot.new()
	s.snapshot_id = aufrufe
	s.brennpunkte_gesetzt = brennpunkte_gesetzt.duplicate()
	if identitaet != null:
		s.sicht_ablegen(Karte.SICHT_IDENTITAET, identitaet)
	if liniennetz != null:
		s.sicht_ablegen(Karte.SICHT_LINIENNETZ, liniennetz)
	return s


func kern_status() -> KernStatus:
	if kern != null:
		return kern.kern_status()
	var status: KernStatus = KernStatus.new()
	status.zustand = KernZustand.LIVE
	return status


func log_lesen(ab_index: int, max_n: int) -> Array[LogEintrag]:
	var aus: Array[LogEintrag] = []
	for le: LogEintrag in log:
		if le.log_index >= ab_index and aus.size() < max_n:
			aus.append(le)
	return aus


## Lesesicht des Nachweises (Story 028): die gesetzte [member nachweis], unabhängig vom Snapshot.
func nachweis_lesen(_snapshot: Snapshot) -> Lesesicht:
	return nachweis


## Logbuch-Zusammenfassungen (ADR-0007 §3a): die EO liest sie nicht; das Double liefert leer.
func zusammenfassungen_lesen(_ab_folge: int, _max_n: int) -> PackedInt64Array:
	return PackedInt64Array()


## Ende der Zusammenfassungen; die EO liest es nicht.
func zusammenfassungen_ende() -> int:
	return 0


## Verworfene Zusammenfassungen; die EO liest sie nicht.
func zusammenfassungen_verworfen() -> int:
	return 0


## Antwort auf [method verdraengt_bei_naechstem_eingriff]: Beginn `t_z` des verdrängten Fensters in Spielsekunden, -1 ohne
## (ergänzt von EO Story 009, TR-nachweis-017).
var verdraengt_s: int = -1


func verdraengt_bei_naechstem_eingriff() -> int:
	return verdraengt_s
