## Rollback-Szene des Abbruchtests am iPhone (Spielstand-Story 001, ADR-0002,
## Klausel "WebKit-Rollback-Test"). Sie läuft nur im Preset `testbau`, erreichbar
## über `?szene=rollback` aus der Platzhalter-Szene. Aufbau: eigene IndexedDB öffnen,
## Lauf-Zähler erhöhen, den alten Block mit gültiger Datenprüfsumme in Platz A
## ablegen, zurücklesen, prüfen und das Versuchsprotokoll an den Server schicken.
## Die Fälle A und B baut Story 002 bzw. 003 hierauf. Kein Kern, kein Spielstand.
extends Control

const Block := preload("res://tests/web/rollback_block.gd")

## Pfad des Brücken-Skripts im Export (Verification 5 in ADR-0002).
const BRUECKE_PFAD: String = "res://tests/web/rollback_bruecke.js"
## Größe der Nutzlast des alten Blocks in Byte.
const ALT_NUTZLAST_BYTES: int = 65536
## Muster des alten Blocks; Fall A schreibt später ein anderes.
const ALT_MUSTER: int = 1
## Größe der Nutzlast des neuen Blocks in Fall A (rund 1 MB).
const NEU_NUTZLAST_BYTES: int = 1048576
## Muster des neuen Blocks in Fall A; muss vom alten abweichen.
const NEU_MUSTER: int = 2
## Größe der Nutzlast des neuen Blocks in Fall B (rund 5 MB, ADR-0002 Testskizze).
const FALL_B_NUTZLAST_BYTES: int = 5242880
## Größe in MB nur für die Anzeige.
const NEU_B_MB: int = 5
## Wartegrenze für das Beanspruchen im zweiten Tab in Sekunden.
const TAB_ZWEI_WARTE_SEKUNDEN: float = 120.0
## Wartegrenze je Schritt in Sekunden.
const WARTE_SEKUNDEN: float = 15.0

@onready var _anzeige: Label = %Anzeige

var _zeilen: PackedStringArray = []
var _post_nr: int = 0


func _ready() -> void:
	_zeige("Rollback-Szene (Spielstand-Story 001)")
	if not OS.has_feature("web"):
		_zeige("NICHT GEMESSEN: IndexedDB gibt es nur im Web-Build.")
		print("ROLLBACK_AUFBAU: NICHT GEMESSEN (kein Web-Build)")
		return
	var vorab: Dictionary = Block.fall_parameter(str(_js("location.search")))
	if vorab["fall"] == "b" and vorab["tab"] == "zwei":
		await _tab_zwei()
		return
	var erfolg: bool = await _aufbau()
	if not erfolg:
		print("ROLLBACK_AUFBAU: FEHLER")
		return
	_zeige("AUFBAU OK")
	print("ROLLBACK_AUFBAU: OK")
	var parameter: Dictionary = Block.fall_parameter(str(_js("location.search")))
	if parameter["fall"] == "a":
		await _fall_a(int(parameter["versuche"]))
	elif parameter["fall"] == "b":
		await _fall_b(parameter)


## Führt den Aufbau aus; jeder Fehlschlag wird angezeigt und gemeldet, nie verschwiegen.
func _aufbau() -> bool:
	var bruecke: String = FileAccess.get_file_as_string(BRUECKE_PFAD)
	if bruecke.is_empty():
		return _fehler("Brücken-Skript aus res:// nicht lesbar")
	_js(bruecke)
	if not await _warte("RB.S.bereit||RB.S.fehler"):
		return _fehler("IndexedDB antwortet nicht")
	if str(_js("RB.S.fehler")) != "":
		return _fehler(str(_js("RB.S.fehler")))
	_zeige("IndexedDB geöffnet: linienwerk_rollback_spike (nicht /userfs)")

	_js("RB.zaehlerErhoehen()")
	if not await _warte("RB.S.zaehlerFertig") or _js("RB.S.zaehler") == null:
		return _fehler("Lauf-Zähler nicht bestätigt: " + str(_js("RB.S.fehler")))
	var zaehler: int = int(_js("RB.S.zaehler"))
	var versuch: String = "aufbau-%d-%d" % [Time.get_unix_time_from_system(), zaehler]
	_zeige("Lauf-Zähler (bestätigt): %d, Versuch: %s" % [zaehler, versuch])

	var alt: PackedByteArray = Block.baue_block(ALT_NUTZLAST_BYTES, ALT_MUSTER)
	_js("RB.legeAltenBlockAb(%s)" % JSON.stringify(Marshalls.raw_to_base64(alt)))
	if not await _warte("RB.S.abgelegt") or str(_js("RB.S.fehler")) != "":
		return _fehler("Platz A nicht bestätigt: " + str(_js("RB.S.fehler")))
	_js("RB.lesePlatzA()")
	if not await _warte("RB.S.gelesen") or str(_js("RB.S.fehler")) != "":
		return _fehler("Platz A nicht lesbar: " + str(_js("RB.S.fehler")))
	var gelesen: Variant = _js("RB.S.platzA")
	if not gelesen is PackedByteArray:
		return _fehler("Platz A leer oder nicht als Bytes gelesen")
	var platz_a: PackedByteArray = gelesen
	if platz_a != alt:
		return _fehler("Platz A nicht bytegleich (%d statt %d Byte)" % [platz_a.size(), alt.size()])
	if not Block.ist_gueltig(platz_a):
		return _fehler("Platz A ohne gültige Datenprüfsumme")
	_zeige("Platz A: alter Block, %d Byte, Datenprüfsumme gültig (%d)" % [platz_a.size(), Block.gespeicherte_pruefsumme(platz_a)])
	_zeige("Wächter: %d" % Block.waechter_als_ganzzahl(_js("RB.S.waechter")))

	var umgebung: Dictionary = JSON.parse_string(str(_js("RB.umgebung()")))
	var zeile: Dictionary = Block.protokollzeile(versuch, "aufbau", zaehler, platz_a, str(umgebung.get("user_agent", "")))
	zeile["umgebung"] = umgebung
	var datei: String = await _post(zeile)
	if datei == "":
		return _fehler("Versuchsprotokoll nicht beim Server angekommen")
	_zeige("Protokoll beim Server: " + datei)
	return true


## Zeigt eine Zeile an und schreibt sie in die Konsole.
func _zeige(text: String) -> void:
	_zeilen.append(text)
	_anzeige.text = "\n".join(_zeilen)
	print(text)


## Meldet einen Fehler sichtbar und gibt false zurück.
func _fehler(text: String) -> bool:
	_zeige("FEHLER: " + text)
	return false


func _js(code: String) -> Variant:
	return JavaScriptBridge.eval(code, true)


## Wartet, bis der JS-Ausdruck wahr ist; false bei Zeitüberschreitung.
func _warte(bedingung: String, sekunden: float = WARTE_SEKUNDEN) -> bool:
	var ende: int = Time.get_ticks_msec() + int(sekunden * 1000.0)
	while Time.get_ticks_msec() < ende:
		if bool(_js("!!(%s)" % bedingung)):
			return true
		await get_tree().process_frame
	return false


## Schickt die Zeile an den Server; liefert den Dateinamen, den er vergab, oder "".
func _post(zeile: Dictionary) -> String:
	_post_nr += 1
	var k: String = JSON.stringify("p%d" % _post_nr)
	_js("RB.post(%s,%s)" % [JSON.stringify(zeile), k])
	if not await _warte("RB.S.ok[%s]!==undefined" % k):
		return ""
	if not bool(_js("RB.S.ok[%s]===true" % k)):
		return ""
	await _warte("RB.S.datei[%s]!==undefined" % k)
	var datei: String = str(_js("RB.S.datei[%s]||''" % k))
	return datei if datei != "" else "(ohne Dateiname)"


## Fall A (Story 002), erreichbar über `?szene=rollback&fall=a[&versuche=N]`: legt den
## alten Block ab, führt dann `versuche` Abbrüche aus. Je Versuch: Zähler bestätigen,
## abbrechen, Platz A neu lesen, bewerten, Zeile an den Server (bestätigt), erst dann
## der nächste. Der erste Befund beendet den Lauf sofort und wird laut gemeldet.
func _fall_a(versuche: int) -> void:
	var lauf: String = str(int(Time.get_unix_time_from_system()))
	var alt: PackedByteArray = Block.baue_block(ALT_NUTZLAST_BYTES, ALT_MUSTER)
	var neu: PackedByteArray = Block.baue_block(NEU_NUTZLAST_BYTES, NEU_MUSTER)
	_js("RB.setzeNeuenBlock(%s)" % JSON.stringify(Marshalls.raw_to_base64(neu)))
	_js("RB.legeAltenBlockAb(%s)" % JSON.stringify(Marshalls.raw_to_base64(alt)))
	if not await _warte("RB.S.abgelegt") or str(_js("RB.S.fehler")) != "":
		_fall_a_ende("FEHLER", "Platz A nicht abgelegt: " + str(_js("RB.S.fehler")))
		return
	var user_agent: String = str(JSON.parse_string(str(_js("RB.umgebung()"))).get("user_agent", ""))
	_zeige("Fall A, Lauf %s: %d Versuche, neuer Block %d Byte" % [lauf, versuche, neu.size()])
	var bestanden: int = 0
	for nr: int in range(1, versuche + 1):
		var ergebnis: Dictionary = await _fall_a_versuch(alt, nr)
		if ergebnis.is_empty():
			_fall_a_ende("FEHLER", "Versuch %d: Schritt nicht bestätigt (%s)" % [nr, str(_js("RB.S.fehler"))])
			return
		var zaehler: int = int(ergebnis["zaehler"])
		var zeile: Dictionary = Block.protokollzeile_fall_a(lauf, nr, zaehler, ergebnis, user_agent)
		if await _post(zeile) == "":
			_fall_a_ende("FEHLER", "Versuch %d: Protokoll nicht beim Server" % nr)
			return
		if not ergebnis["bestanden"]:
			_fall_a_ende("BEFUND", "Versuch %d: %s" % [nr, ergebnis["befund"]])
			return
		bestanden += 1
		_anzeige.text = "\n".join(_zeilen) + "\nFall A: %d von %d" % [bestanden, versuche]
	_fall_a_ende("BESTANDEN", "%d von %d Versuchen, Lauf %s" % [bestanden, versuche, lauf])


## Ein Versuch; leeres Dictionary, wenn ein Schritt nicht bestätigt wurde. Sonst die
## Bewertung aus `Block.bewerte_fall_a` plus `zaehler`.
func _fall_a_versuch(alt: PackedByteArray, nr: int) -> Dictionary:
	_js("RB.zaehlerErhoehen()")
	if not await _warte("RB.S.zaehlerFertig") or _js("RB.S.zaehler") == null:
		return {}
	var zaehler: int = int(_js("RB.S.zaehler"))
	_js("RB.fallAVersuch()")
	if not await _warte("RB.S.fallAFertig"):
		return {}
	var abgebrochen: bool = bool(_js("RB.S.fallAAbbruch"))
	_js("RB.lesePlatzA()")
	if not await _warte("RB.S.gelesen"):
		return {}
	var gelesen: Variant = _js("RB.S.platzA")
	var bytes: PackedByteArray = gelesen if gelesen is PackedByteArray else PackedByteArray()
	var ergebnis: Dictionary = Block.bewerte_fall_a(alt, bytes, 1, _js("RB.S.waechter"), abgebrochen)
	var fehler: String = str(_js("RB.S.fallAFehler"))
	if fehler != "":
		ergebnis["bestanden"] = false
		ergebnis["befund"] = (str(ergebnis["befund"]) + "; " + fehler).trim_prefix("; ")
	ergebnis["zaehler"] = zaehler
	return ergebnis


## Schlusszeile von Fall A: Anzeige und Konsole `ROLLBACK_FALL_A: <ergebnis> - <text>`.
func _fall_a_ende(ergebnis: String, text: String) -> void:
	_zeige("FALL A %s: %s" % [ergebnis, text])
	print("ROLLBACK_FALL_A: %s - %s" % [ergebnis, text])


## Fall B (Story 003), `?szene=rollback&fall=b[&versuche=N][&halten=ms][&neu=1]`. Jeder
## Seitenaufruf ist ein Schritt der Schleife: Zuerst wird ein offener Versuch aus der Marke in
## IndexedDB bewertet (Platz A lesen, Zeile an den Server, Marke "bewertet"), dann beginnt der
## nächste (Zähler bestätigen, alten Block ablegen, Startzeile bestätigt, Marke "offen", Schreiben
## starten). Der Nutzer wischt Safari während der Anzeige "JETZT WEGWISCHEN" weg und öffnet die
## Seite wieder. Mit `ersatz=neuladen` lädt sich die Seite selbst neu (Chromium-Ersatz).
func _fall_b(parameter: Dictionary) -> void:
	var ersatz: bool = parameter["ersatz"]
	var soll: int = int(parameter["versuche"])
	var user_agent: String = str(JSON.parse_string(str(_js("RB.umgebung()"))).get("user_agent", ""))
	_js("RB.leseMarker()")
	if not await _warte("RB.S.markerGelesen"):
		_fall_b_ende("FEHLER", "Marke nicht lesbar: " + str(_js("RB.S.fehler")))
		return
	var marker: Dictionary = {}
	var roh: Variant = _js("RB.S.marker")
	if roh is String and JSON.parse_string(roh) is Dictionary:
		marker = JSON.parse_string(roh)
	if parameter["neu"]:
		_js("history.replaceState(null,'',location.search.replace(/[?&]neu=1/,'').replace(/^&/,'?'))")
		if marker.get("zustand", "") == "bewertet" or marker.get("zustand", "") == "ende" or marker.is_empty():
			marker = {}
	if marker.has("zustand") and (marker["zustand"] == "offen" or marker["zustand"] == "fertig"):
		var befund: String = await _fall_b_bewerten(marker, user_agent)
		if befund == "FEHLER":
			return
		marker["zustand"] = "bewertet"
		if befund != "":
			marker["zustand"] = "ende"
			await _marke_schreiben(marker)
			_fall_b_ende("BEFUND", befund)
			return
		await _marke_schreiben(marker)
	if marker.get("zustand", "") == "ende":
		_fall_b_ende("ENDE", "Lauf %s ist beendet; mit &neu=1 beginnt ein neuer" % str(marker.get("lauf", "")))
		return
	if marker.is_empty():
		marker = {"lauf": str(int(Time.get_unix_time_from_system())), "nr": 0, "gezaehlt": 0, "zustand": "neu"}
	if int(marker["gezaehlt"]) >= soll:
		marker["zustand"] = "ende"
		await _marke_schreiben(marker)
		_fall_b_ende("ENDE", "%d von %d unterbrochenen Versuchen bewertet, Lauf %s; auswerten.py ausführen" % [int(marker["gezaehlt"]), soll, str(marker["lauf"])])
		return
	await _fall_b_starten(marker, parameter, user_agent)


## Bewertet den offenen Versuch aus der Marke. Liefert "" bei Bestanden, den Befundtext bei
## einem Befund und "FEHLER" (nach Meldung), wenn ein Schritt nicht bestätigt wurde.
func _fall_b_bewerten(marker: Dictionary, user_agent: String) -> String:
	var alt: PackedByteArray = Block.baue_block(ALT_NUTZLAST_BYTES, ALT_MUSTER)
	var neu: PackedByteArray = Block.baue_block(FALL_B_NUTZLAST_BYTES, NEU_MUSTER)
	_js("RB.lesePlatzA()")
	if not await _warte("RB.S.gelesen") or str(_js("RB.S.fehler")) != "":
		_fall_b_ende("FEHLER", "Platz A nicht lesbar: " + str(_js("RB.S.fehler")))
		return "FEHLER"
	var gelesen: Variant = _js("RB.S.platzA")
	var bytes: PackedByteArray = gelesen if gelesen is PackedByteArray else PackedByteArray()
	var ergebnis: Dictionary = Block.bewerte_fall_b(alt, neu, bytes, _js("RB.S.waechter"), str(marker["zustand"]))
	var lauf: String = str(marker["lauf"])
	var nr: int = int(marker["nr"])
	var zeile: Dictionary = Block.protokollzeile_fall_b(lauf, nr, int(marker.get("zaehler", 0)), int(marker.get("start_ms", 0)), ergebnis, user_agent, bool(marker.get("ersatz", false)))
	if await _post(zeile) == "":
		_fall_b_ende("FEHLER", "Versuch %d: Protokoll nicht beim Server" % nr)
		return "FEHLER"
	_zeige("Versuch %d bewertet: Platz A = %s, Wächter %d, %s, %s" % [nr, ergebnis["ergebnis"], ergebnis["waechter"], "bestanden" if ergebnis["bestanden"] else "BEFUND", "zählt" if ergebnis["zaehlt"] else "zählt nicht (Schreiben lief durch)"])
	if ergebnis["zaehlt"] and ergebnis["bestanden"]:
		marker["gezaehlt"] = int(marker["gezaehlt"]) + 1
	return str(ergebnis["befund"])


## Beginnt den nächsten Versuch; ab dem Schreiben darf die Seite jederzeit enden.
func _fall_b_starten(marker: Dictionary, parameter: Dictionary, user_agent: String) -> void:
	var alt: PackedByteArray = Block.baue_block(ALT_NUTZLAST_BYTES, ALT_MUSTER)
	var neu: PackedByteArray = Block.baue_block(FALL_B_NUTZLAST_BYTES, NEU_MUSTER)
	_js("RB.zaehlerErhoehen()")
	if not await _warte("RB.S.zaehlerFertig") or _js("RB.S.zaehler") == null:
		_fall_b_ende("FEHLER", "Lauf-Zähler nicht bestätigt: " + str(_js("RB.S.fehler")))
		return
	var nr: int = int(marker["nr"]) + 1
	var start_ms: int = int(_js("Date.now()"))
	marker["nr"] = nr
	marker["zaehler"] = int(_js("RB.S.zaehler"))
	marker["start_ms"] = start_ms
	marker["ersatz"] = parameter["ersatz"]
	marker["zustand"] = "offen"
	_js("RB.setzeNeuenBlock(%s)" % JSON.stringify(Marshalls.raw_to_base64(neu)))
	_js("RB.legeAltenBlockAb(%s)" % JSON.stringify(Marshalls.raw_to_base64(alt)))
	if not await _warte("RB.S.abgelegt") or str(_js("RB.S.fehler")) != "":
		_fall_b_ende("FEHLER", "Alter Block nicht abgelegt: " + str(_js("RB.S.fehler")))
		return
	var start: Dictionary = Block.protokollzeile_fall_b_start(str(marker["lauf"]), nr, int(marker["zaehler"]), start_ms, bool(parameter["ersatz"]), user_agent)
	if await _post(start) == "":
		_fall_b_ende("FEHLER", "Startzeile nicht beim Server")
		return
	if not await _marke_schreiben(marker):
		_fall_b_ende("FEHLER", "Marke nicht bestätigt: " + str(_js("RB.S.fehler")))
		return
	_zeige("Versuch %d von %d, Start %d (ms), Schreiben %d MB, offen %d ms" % [nr, int(parameter["versuche"]), start_ms, NEU_B_MB, int(parameter["halten"])])
	_zeige(">>> JETZT SAFARI WEGWISCHEN, danach die Seite neu öffnen <<<" if not parameter["ersatz"] else "ERSATZ: Seite lädt sich selbst neu (kein Beleg für WebKit)")
	_js("RB.fallBStart(%d,%s)" % [int(parameter["halten"]), "true" if parameter["ersatz"] else "false"])
	if not await _warte("RB.S.fallBFertig||RB.S.fallBAbbruch||RB.S.fallBFehler", float(parameter["halten"]) / 1000.0 + WARTE_SEKUNDEN):
		_zeige("Schreiben weder bestätigt noch abgebrochen (hängt?)")
		return
	if bool(_js("RB.S.fallBFertig")):
		_zeige("Schreiben lief durch (nicht weggewischt): Versuch zählt nicht. Seite neu laden für den nächsten.")
	else:
		_zeige("FEHLER: " + str(_js("RB.S.fallBFehler")))


## Schreibt die Marke und wartet auf die Bestätigung.
func _marke_schreiben(marker: Dictionary) -> bool:
	_js("RB.schreibeMarker(%s)" % JSON.stringify(JSON.stringify(marker)))
	return await _warte("RB.S.markerGeschrieben") and str(_js("RB.S.fehler")) == ""


## Zweiter Tab (`&fall=b&tab=zwei`): misst, wie lange das Beanspruchen hinter einer offenen
## Platztransaktion des ersten Tabs wartet. Rührt Platz A nicht an (kein Aufbau).
func _tab_zwei() -> void:
	var bruecke: String = FileAccess.get_file_as_string(BRUECKE_PFAD)
	_js(bruecke)
	if not await _warte("RB.S.bereit||RB.S.fehler"):
		_fall_b_ende("FEHLER", "IndexedDB antwortet nicht")
		return
	var user_agent: String = str(JSON.parse_string(str(_js("RB.umgebung()"))).get("user_agent", ""))
	_zeige("Zweiter Tab: Beanspruchen läuft (Transaktion über klein und plaetze)")
	_js("RB.beanspruchen()")
	var fertig: bool = await _warte("RB.S.t2Fertig", TAB_ZWEI_WARTE_SEKUNDEN)
	var dauer: int = int(_js("RB.S.t2Dauer")) if fertig else int(TAB_ZWEI_WARTE_SEKUNDEN * 1000.0)
	_zeige("Beanspruchen %s nach %d ms" % ["fertig" if fertig else "NOCH NICHT fertig", dauer])
	await _post(Block.protokollzeile_tab_zwei(int(_js("Date.now()")), dauer, fertig, user_agent))
	print("ROLLBACK_FALL_B_TAB2: %s - %d ms" % ["fertig" if fertig else "wartet noch", dauer])


## Schlusszeile von Fall B: Anzeige und Konsole `ROLLBACK_FALL_B: <ergebnis> - <text>`.
func _fall_b_ende(ergebnis: String, text: String) -> void:
	_zeige("FALL B %s: %s" % [ergebnis, text])
	print("ROLLBACK_FALL_B: %s - %s" % [ergebnis, text])
