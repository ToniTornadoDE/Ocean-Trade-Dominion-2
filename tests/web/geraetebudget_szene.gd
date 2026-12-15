## Messszene des Geraetebudgets fuer 7000 Ereignisse (Schiffe-Story 033; nur im Preset `testbau`, Aufruf
## `?szene=budget`). Je Lauf baut [Last3500Schiffe] (3500 Schiffe, 7000 Ereignisse in einer Sekunde, echte
## Ereignis-Handler des [SchiffeSystem]) neu auf; danach laufen die Ereignisse in Zeitscheiben zu je
## [constant GeraetebudgetMessung.SCHEIBE_US] ueber mehrere Bilder. Gemessen werden Wanduhr vom ersten bis zum letzten
## Ereignis und die Bildintervalle im Messfenster. Ein Warmlauf zaehlt nicht, danach 5 Laeufe. Zusaetzlich zaehlt der
## Teil `SR` ueber 7 Tage die Ereignisse je Tag und Art (ein Zaehlwert, kein Zeitwert).
## Die Anzeige liefert die Werte ohne Konsole; am Ende geht ein POST (alle Laeufe in einer Zeile) an `/protokoll`.
extends Control

const PRAEFIX: String = "budget"
const ERWARTET: int = 7000

var _umgebung: String = "headless"
var _laeufe: Array[Dictionary] = []
var _nummer: int = -1
var _last: Last3500Schiffe = null
var _anzahl: int = 0
var _start_us: int = 0
var _letztes_bild_us: int = 0
var _intervalle: Array[float] = []
var _bereit: bool = false
var _fertig: bool = false
var _zeitstempel: int = 0

@onready var _anzeige: Label = %Anzeige


func _ready() -> void:
	if OS.has_feature("web"):
		_umgebung = GeraeteBericht.umgebung_aus_user_agent(str(JavaScriptBridge.eval("navigator.userAgent", true)))
	_zeitstempel = int(Time.get_unix_time_from_system())
	_anzeige.text = "Geraetebudget (%s): Aufbau ..." % _umgebung
	# Zwei Bilder Ruhe, dann der Warmlauf (Nummer 0) und die Messlaeufe 1 bis 5.
	await get_tree().process_frame
	await get_tree().process_frame
	_lauf_vorbereiten()


func _process(_delta: float) -> void:
	if not _bereit or _fertig:
		return
	var jetzt_us: int = Time.get_ticks_usec()
	if _letztes_bild_us > 0:
		_intervalle.append(float(jetzt_us - _letztes_bild_us) / 1000.0)
	_letztes_bild_us = jetzt_us
	var scheibe_ende_us: int = jetzt_us + GeraetebudgetMessung.SCHEIBE_US
	while Time.get_ticks_usec() < scheibe_ende_us:
		var r: int = _last.lauf.schritt(Last3500Schiffe.T)
		if r == EreignisLauf.SCHRITT_GELAUFEN:
			_anzahl += 1
		elif r != EreignisLauf.SCHRITT_VERSCHOBEN:
			break
		if _last.schlange.ist_leer():
			break
	if _last.schlange.ist_leer() or _last.schlange.vorschau().zeit > Last3500Schiffe.T:
		_bereit = false
		_lauf_beenden(Time.get_ticks_usec())


## Baut den Lauf auf (ausserhalb der Messung) und gibt ihn zum Messen frei.
func _lauf_vorbereiten() -> void:
	_nummer += 1
	_anzeige.text = "Geraetebudget (%s): %s ..." % [_umgebung, "Warmlauf" if _nummer == 0 else "Lauf %d/%d" % [_nummer, GeraetebudgetMessung.LAEUFE]]
	await get_tree().process_frame
	_last = Last3500Schiffe.bauen(3500)
	_anzahl = 0
	_intervalle = []
	await get_tree().process_frame
	_letztes_bild_us = 0
	_start_us = Time.get_ticks_usec()
	_bereit = true


func _lauf_beenden(ende_us: int) -> void:
	var wand_ms: float = float(ende_us - _start_us) / 1000.0
	# Das erste Intervall enthaelt den Aufbau des Bildes; es bleibt drin, weil es zum Messfenster gehoert.
	if _nummer > 0:
		var e: Dictionary = GeraetebudgetMessung.lauf_ergebnis(_nummer, _anzahl, wand_ms, _intervalle, -1)
		_laeufe.append(e)
		print("BUDGET_LAUF_JSON ", JSON.stringify(e))
	_last = null
	if _nummer < GeraetebudgetMessung.LAEUFE:
		_lauf_vorbereiten()
	else:
		_abschliessen()


func _abschliessen() -> void:
	_fertig = true
	_anzeige.text = "Geraetebudget (%s): SR ueber 7 Tage ..." % _umgebung
	await get_tree().process_frame
	await get_tree().process_frame
	var sr: SrLauf = SrLauf.bauen()
	sr.kommandos_planen()
	sr.bis(SrLauf.ENDE_S)
	var ergebnis: Dictionary = {
		"umgebung": _umgebung,
		"zusammenfassung": GeraetebudgetMessung.zusammenfassen(_laeufe, ERWARTET),
		"laeufe": _laeufe,
		"sr": GeraetebudgetMessung.sr_zaehlung(sr.protokoll, SrLauf.T, 7),
		"scheibe_us": GeraetebudgetMessung.SCHEIBE_US,
	}
	print("BUDGET_JSON ", JSON.stringify(ergebnis))
	_anzeige.text = anzeige_text(ergebnis)
	if OS.has_feature("web"):
		var zeile: Dictionary = GeraeteBericht.protokollzeile(PRAEFIX + "-gesamt", _umgebung, ergebnis, _zeitstempel)
		var stand: String = await GeraeteBericht.hochladen(get_tree(), zeile)
		_anzeige.text += "\n\nUpload: %s" % stand
		print("BUDGET_UPLOAD ", stand)


## Lesbare Kurzfassung fuer die Anzeige.
static func anzeige_text(ergebnis: Dictionary) -> String:
	var z: Dictionary = ergebnis["zusammenfassung"]
	var sr: Dictionary = ergebnis["sr"]
	var zeilen: PackedStringArray = ["Geraetebudget fertig (%s)" % ergebnis["umgebung"]]
	zeilen.append("Wanduhr Median %s ms, Max %s ms (Soll hoechstens 1000)" % [z["wand_median_ms"], z["wand_max_ms"]])
	zeilen.append("Langsame Bilder (33 ms oder mehr), Max je Lauf: %s (Soll hoechstens 3)" % z["langsame_bilder_max"])
	zeilen.append("Alle 7000 gelaufen: %s; Rueckstand gemessen: %s" % [z["alle_ereignisse_gelaufen"], z["rueckstand_gemessen"]])
	zeilen.append("Urteil: %s (%s)" % [z["urteil"], z["schwellen_status"]])
	for l: Dictionary in ergebnis["laeufe"]:
		zeilen.append("Lauf %s: %s Ereignisse, %s ms, %s langsame, groesstes Bild %s ms" % [l["lauf"], l["ereignisse"], l["wand_ms"], l["langsame_bilder"], l["groesstes_bild_ms"]])
	zeilen.append("SR 7 Tage: %s Ereignisse, je Tag %s" % [sr["ereignisse_gesamt"], sr["ereignisse_pro_tag"]])
	zeilen.append("ereignisse_pro_tag (Mittel) %s, anteil_schiffe_pm %s (Platzhalter 26000 und 700)" % [sr["ereignisse_pro_tag_mittel"], sr["anteil_schiffe_pm"]])
	return "\n".join(zeilen)
