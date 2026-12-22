## Belegszene des Logbuch-Blatts (Zeitraffer-Story 016; ZR AC-23, AC-24; KI-Reederei AC-48). Zeigt das Blatt in
## 390 × 844 über einer neutralen Fläche als Platzhalter der Karte. Aufruf mit `--write-movie` und den Nutzer-Argumenten
## `--satz=alle|arten` und `--bild=<absoluter Pfad.png>` nach `--`: `alle` sind Einträge über 5 Tage mit dem Hinweis
## „Ältere Einträge nicht gehalten“ und einer Ergebniskarte an ihrem Fensterbeginn (AC-23); `arten` ist die Periode aus
## AC-24 (1 Abrechnung, 3 Ereigniszeilen, 2 KI-Zeilen, 1 Ergebniskarte). Nur Testgerüst, kein Spielcode.
extends Control

const SZENE: String = "res://src/anzeige/zeitraffer/logbuch_blatt.tscn"
const PFAD_KARTE: String = "res://assets/data/darstellung/ergebniskarte.json"
## Belegmaß in dp (Referenz 390 × 844).
const BILD: Vector2i = Vector2i(390, 844)
## Bilder bis zum Speichern (Layout, Messung, Scrollen ans Ende).
const WARTE_BILDER: int = 8
const TAG: int = 86400
const STUNDE: int = 3600
const MINUTE: int = 60
## Ereignistexte je Bezug (Platzhalter, bis Ereignisse (klein) seine Texte liefert).
const EREIGNISSE: Dictionary = {
	7: "Hafenmesse in Hamburg, mehr Fracht ab Mo 21:40 für 5 h",
	8: "Hafenmesse in Hamburg, Fracht wieder normal",
}
const NAMEN: Dictionary = {
	&"reederei": {2: "Südkreuz"},
	&"region": {5: "Afrika"},
	&"hafen": {11: "Santos", 12: "Dakar"},
}


func _ready() -> void:
	var argumente: Dictionary = {}
	for arg: String in OS.get_cmdline_user_args():
		var teile: PackedStringArray = arg.trim_prefix("--").split("=", true, 1)
		if teile.size() == 2:
			argumente[teile[0]] = teile[1]
	var satz: String = argumente.get("satz", "alle")
	# Web-Testbau: `?szene=zr_logbuch&satz=<satz>` (Testgerüst, Zeitraffer-Belege über Playwright).
	var web_satz: String = _web_satz("zr_logbuch")
	if web_satz != "":
		satz = web_satz
	var bild: String = argumente.get("bild", "")
	# Der Movie-Writer nimmt das Projektmaß; das Belegbild entsteht deshalb in einem SubViewport mit 390 × 844.
	var rahmen: SubViewportContainer = SubViewportContainer.new()
	add_child(rahmen)
	var sicht: SubViewport = SubViewport.new()
	sicht.size = BILD
	sicht.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	rahmen.add_child(sicht)
	# Ohne Größe ist der Container 0 × 0 und gibt keine Zeiger-Ereignisse an den SubViewport weiter (Touch im Web-Testbau).
	rahmen.size = Vector2(BILD)
	var wurzel: Control = Control.new()
	wurzel.size = Vector2(BILD)
	sicht.add_child(wurzel)
	var werte: ZeitrafferBildWerte = ZeitrafferBildWerte.laden()
	var karte: ColorRect = ColorRect.new()
	karte.color = werte.petrol_tief
	karte.size = Vector2(BILD)
	wurzel.add_child(karte)
	var verlauf: Array[LogbuchListe.Eintrag] = []
	var fenster: Array = []
	var jetzt: int
	if satz == "arten":
		jetzt = 2 * TAG + 20 * STUNDE
		var d0: int = 2 * TAG
		_zeile(verlauf, d0 + 6 * STUNDE, LogbuchUebernahme.ART_ABRECHNUNG, 0, 9440000)
		_zeile(verlauf, d0 + 7 * STUNDE, LogbuchUebernahme.ART_KI, 2, (LogbuchUebernahme.KI_REGION_ERSCHLIESSEN << 48) | 5)
		_zeile(verlauf, d0 + 8 * STUNDE, LogbuchUebernahme.ART_KI, 2,
				(LogbuchUebernahme.KI_LINIE_KAUFEN << 48) | (11 << 24) | 12)
		_zeile(verlauf, d0 + 10 * STUNDE, LogbuchUebernahme.ART_EREIGNIS, LogbuchUebernahme.PHASE_ANGEKUENDIGT, 7)
		_zeile(verlauf, d0 + 11 * STUNDE, LogbuchUebernahme.ART_EREIGNIS, LogbuchUebernahme.PHASE_BEGONNEN, 7)
		_zeile(verlauf, d0 + 15 * STUNDE, LogbuchUebernahme.ART_EREIGNIS, LogbuchUebernahme.PHASE_BEENDET, 8)
		fenster.append(_fenster(d0 + 9 * STUNDE + 30 * MINUTE))
	else:
		jetzt = 4 * TAG + 8 * STUNDE
		var hinweis: LogbuchListe.Eintrag = LogbuchListe.Eintrag.new()
		hinweis.text_schluessel = LogbuchListe.HINWEIS_NICHT_GEHALTEN
		verlauf.append(hinweis)
		for tag: int in 4:
			_zeile(verlauf, tag * TAG + 6 * STUNDE, LogbuchUebernahme.ART_ABRECHNUNG, 0, (90000 + tag * 1250) * 100)
			_zeile(verlauf, tag * TAG + 18 * STUNDE, LogbuchUebernahme.ART_ABRECHNUNG, 0, (-12300 + tag * 100) * 100)
		_zeile(verlauf, 3 * TAG + 11 * STUNDE, LogbuchUebernahme.ART_KI, 2,
				(LogbuchUebernahme.KI_LINIE_KAUFEN << 48) | (11 << 24) | 12)
		_zeile(verlauf, 3 * TAG + 19 * STUNDE, LogbuchUebernahme.ART_EREIGNIS, LogbuchUebernahme.PHASE_ANGEKUENDIGT, 7)
		_zeile(verlauf, 4 * TAG + 2 * STUNDE + 40 * MINUTE, LogbuchUebernahme.ART_EREIGNIS,
				LogbuchUebernahme.PHASE_BEENDET, 8)
		_zeile(verlauf, 4 * TAG + 6 * STUNDE, LogbuchUebernahme.ART_ABRECHNUNG, 0, 10125000)
		fenster.append(_fenster(4 * TAG))
	var lb: LogbuchBlatt = (load(SZENE) as PackedScene).instantiate() as LogbuchBlatt
	wurzel.add_child(lb)
	lb.einrichten(werte, ErgebniskarteWerte.aus_text(FileAccess.get_file_as_string(PFAD_KARTE)), BILD)
	lb.inhalt_setzen(verlauf, fenster, 0, jetzt, _namen)
	lb.oeffnen(LogbuchBlatt.Filter.ALLE)
	for i: int in WARTE_BILDER:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	if not bild.is_empty():
		var fehler: Error = sicht.get_texture().get_image().save_png(bild)
		print("ZEITRAFFER_BILD ", bild, " ", error_string(fehler))


func _zeile(verlauf: Array[LogbuchListe.Eintrag], zeit: int, art: int, a: int, b: int) -> void:
	var e: LogbuchListe.Eintrag = LogbuchListe.Eintrag.new()
	e.zeile = LogbuchQuelle.Zeile.new(zeit, art, a, b)
	verlauf.append(e)


func _fenster(beginn_s: int) -> Dictionary:
	var d: Ergebniskarte.Daten = Ergebniskarte.Daten.new()
	d.stufe = 2
	d.stufe_text = "Plus · mittel"
	d.vergleich_text = "wie prognostiziert"
	d.satz = "Linie Nord · Takt 8 h"
	d.betrag_text = "+6 300,00 Geld"
	d.kerbe = true
	return {"daten": d, "beginn_s": beginn_s, "bezug": 1}


func _namen(art: StringName, wert: int) -> String:
	if art == LogbuchBlatt.NAME_EREIGNIS:
		return EREIGNISSE.get(wert, "")
	return (NAMEN.get(art, {}) as Dictionary).get(wert, "")


# Satz aus dem Startparameter der Seite, wenn das Testgerüst diese Szene über `?szene=<schluessel>` gewählt hat; sonst leer.
static func _web_satz(schluessel: String) -> String:
	var g: GDScript = load("res://tests/web/testgeruest_web.gd") as GDScript
	var suche: String = str(g.get("startsuche"))
	if g.call("parameter", suche, "szene") != schluessel:
		return ""
	return str(g.call("parameter", suche, "satz"))
