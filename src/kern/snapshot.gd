## Unveränderlicher Stand eines Verlaufs am Ende einer Scheibe (ADR-0007 Key Interfaces, GDD Regel 23).
##
## Ein Snapshot gilt für einen Zeitpunkt zwischen zwei Ereignissen und ist nur lesbar: Er hält Werte
## und tiefe Kopien der Abschnitte, nie einen Verweis auf den Zustand des Kerns, und jedes Lesen
## liefert wieder eine tiefe Kopie. Wer einen gelesenen Container verändert, ändert weder den Snapshot
## noch den Kern; die Prüfsumme bleibt gleich (Story 025, AC-33). Die Lesesichten der Fachsysteme
## ([Lesesicht]) entstehen in der Darstellungs-Epic und lesen aus diesen Abschnitten.
class_name Snapshot
extends RefCounted

## Streng steigend je Verlauf; nie -1.
var snapshot_id: int = 0
## Spielzeit des Stands in Sekunden.
var spielzeit_s: int = 0

# Schlüssel (StringName) -> Wertbaum des Abschnitts als tiefe Kopie.
var _abschnitte: Dictionary = {}
# Schlüssel (StringName) -> beim Bauen gestempelte [Lesesicht] (simulationskern/073).
var _sichten: Dictionary[StringName, Lesesicht] = {}


## Baut einen Snapshot aus den Abschnitten [param schreiber] (etwa [method Kern.abschnitte_schreiben]).
## Die Werte werden tief kopiert; spätere Änderungen am Zustand erreichen den Snapshot nicht.
static func bauen(id: int, zeit_s: int, schreiber: Array[AbschnittSchreiber]) -> Snapshot:
	var snapshot: Snapshot = Snapshot.new()
	snapshot.snapshot_id = id
	snapshot.spielzeit_s = zeit_s
	for abschnitt: AbschnittSchreiber in schreiber:
		snapshot._abschnitte[abschnitt.schluessel] = abschnitt.werte().duplicate(true)
	return snapshot


## true, wenn der Snapshot einen Abschnitt unter [param schluessel_name] trägt.
func hat_abschnitt(schluessel_name: StringName) -> bool:
	return _abschnitte.has(schluessel_name)


## Die Schlüssel der Abschnitte in der Reihenfolge des Bauens.
func schluessel() -> Array[StringName]:
	var liste: Array[StringName] = []
	for eintrag: Variant in _abschnitte.keys():
		liste.append(eintrag as StringName)
	return liste


## Tiefe Kopie des Abschnitts [param schluessel_name]; leer, wenn er fehlt. Die Kopie gehört dem Aufrufer.
func abschnitt(schluessel_name: StringName) -> Array:
	if not _abschnitte.has(schluessel_name):
		return []
	return (_abschnitte[schluessel_name] as Array).duplicate(true)


## Die beim Bauen gehaltene Lesesicht des Fachsystems mit Zustandsschlüssel [param schluessel_name] (ADR-0007 Key Interfaces),
## gestempelt mit [member snapshot_id] und [member spielzeit_s] dieses Snapshots; null, wenn der Schlüssel nicht angemeldet war
## ([method LesesichtPort.sichten_anmelden]) oder kein Modul ihn trägt. Die Sicht ist der Wert beim Bauen; spätere Änderungen
## am Zustand erreichen sie nicht. Jeder Aufruf liefert dieselbe Instanz; sie ist nur zum Lesen da.
func sicht(schluessel_name: StringName) -> Lesesicht:
	return _sichten.get(schluessel_name, null) as Lesesicht


## Legt die Lesesicht [param sicht] unter [param schluessel_name] ab. Nur [KernLesesichtPort] ruft das beim Bauen des Snapshots,
## bevor er ihn herausgibt; danach bleibt der Snapshot unverändert.
func sicht_ablegen(schluessel_name: StringName, sicht_: Lesesicht) -> void:
	_sichten[schluessel_name] = sicht_
