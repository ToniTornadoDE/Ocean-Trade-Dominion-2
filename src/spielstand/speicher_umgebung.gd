## Tab/App-Erkennung, [code]persist()[/code] und [code]storage.estimate[/code] beim Start
## (GDD Regel 18, TR-spielstand-014; Spielstand-Story 028).
##
## Fragt über den [SpeicherAdapter]: läuft das Spiel als Home-Screen-App? Nur dann folgt
## [code]persist()[/code]; jeder Start fragt neu, bis die Antwort true ist, das merkt sich nichts über
## den Start hinaus. Im Tab bleibt das Band „Probe im Browser“ ([method band_probe_im_browser]),
## ebenso ohne Browser-Speicher-API. Die Lesesicht dafür ist [SpielstandLesesicht] (Story 037); die Anzeige des Bands gehört dem Presentation-Epic.
## Alle Aufträge nutzen den einen [AuftragsZaehler] des Spielstands.
class_name SpeicherUmgebung
extends RefCounted

## Home-Screen-App erkannt (nach [method pruefen]); false im Tab und ohne Speicher-API.
var ist_app: bool = false
## [code]persist()[/code] lieferte true in diesem Start.
var persist_gewaehrt: bool = false
## Die Antwort auf die Frage nach der Anzeigeart ist da (gleich ob Tab, App oder gescheitert). Bis dahin ist
## [member ist_app] nur der Anfangswert; das Band wartet darauf, damit es in der App nicht kurz aufblitzt (Story 037).
var anzeigeart_bekannt: bool = false
## [code]persist()[/code] wurde beantwortet (gewährt oder nicht). In der App nach [method pruefen] gesetzt.
var persist_beantwortet: bool = false
## Der Auftrag für [code]persist()[/code] ließ sich nicht anlegen (Auftragszähler erschöpft); [member persist_beantwortet]
## ist dann true, [member persist_gewaehrt] false.
var persist_fehler: bool = false
## [code]storage.estimate[/code] hat geantwortet.
var schaetzung_vorhanden: bool = false
## Quota in Byte aus [code]storage.estimate[/code].
var quota_bytes: int = 0
## Belegte Byte aus [code]storage.estimate[/code].
var belegt_bytes: int = 0

var _adapter: SpeicherAdapter
var _zaehler: AuftragsZaehler
var _erwartet: Dictionary = {}


func _init(adapter: SpeicherAdapter, zaehler: AuftragsZaehler) -> void:
	_adapter = adapter
	_zaehler = zaehler
	_adapter.fertig.connect(_on_fertig)


## Startprüfung: Anzeigeart, bei der App dann [code]persist()[/code], dazu die Schätzung des
## Speichers. Mit asynchronem Adapter laufen die Antworten später ein.
func pruefen() -> void:
	_auftrag(&"anzeigeart")
	_auftrag(&"schaetzung")


## true, solange das Band „Probe im Browser“ stehen muss: im Tab und ohne Browser-Speicher-API.
## In der App steht es nicht, auch wenn [code]persist()[/code] false lieferte (GDD Edge Cases).
func band_probe_im_browser() -> bool:
	return not ist_app


## [code]quota − belegt[/code] (GDD Formel [code]speicher_frei[/code]); 0 ohne Schätzung.
func frei_bytes() -> int:
	return maxi(quota_bytes - belegt_bytes, 0) if schaetzung_vorhanden else 0


func _auftrag(art: StringName) -> void:
	var id: int = _zaehler.naechste()
	if id < 0:
		if art == &"persist":
			persist_fehler = true
			persist_beantwortet = true
		return
	_erwartet[id] = art
	match art:
		&"anzeigeart":
			_adapter.anzeigeart_abfragen(id)
		&"persist":
			_adapter.persist_anfragen(id)
		&"schaetzung":
			_adapter.speicher_schaetzen(id)


func _on_fertig(auftrag_id: int, ergebnis: StringName, daten: PackedByteArray) -> void:
	if not _erwartet.has(auftrag_id):
		return
	var art: StringName = _erwartet[auftrag_id] as StringName
	_erwartet.erase(auftrag_id)
	match art:
		&"anzeigeart":
			anzeigeart_bekannt = true
			ist_app = ergebnis == &"ok" and daten.size() == 1 and daten[0] == 1
			if ist_app:
				_auftrag(&"persist")
		&"persist":
			persist_beantwortet = true
			persist_gewaehrt = ergebnis == &"ok" and daten.size() == 1 and daten[0] == 1
		&"schaetzung":
			schaetzung_vorhanden = ergebnis == &"ok" and daten.size() == 16
			if schaetzung_vorhanden:
				quota_bytes = AdapterFormat.bytes_zu_int(daten, 0)
				belegt_bytes = AdapterFormat.bytes_zu_int(daten, 8)
