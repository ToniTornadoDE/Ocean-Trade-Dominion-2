## Belegszene des Rückkehr-Halbblatts (Zeitraffer-Story 014; ZR AC-18, AC-21). Zeigt das Blatt in 390 × 844 über einer
## neutralen Fläche als Platzhalter der Karte. Aufruf mit `--write-movie` und dem Nutzer-Argument
## `--satz=ac54|dreissig` und `--bild=<absoluter Pfad.png>` nach `--`: `ac54` ist der Spielstand aus Nachweis AC-54 (F1 rechnet, F2 fertig, VERLAUF
## chronologisch), `dreissig` derselbe Nachweis mit 30 VERLAUF-Einträgen, `bausteine` die Karte von F2 über den echten
## Adapter aus Bausteinen (ADR-0015 Nachtrag 2026-12-22) samt Kartenzeile „Nord · Takt 12 h“. Nur Testgerüst, kein Spielcode.
extends Control

const SZENE: String = "res://src/anzeige/zeitraffer/rueckkehr_halbblatt.tscn"
const PFAD_KARTE: String = "res://assets/data/darstellung/ergebniskarte.json"
const PFAD_REGELN: String = "res://assets/data/darstellung/zeitraffer_regeln.json"
const PFAD_NACHWEIS_TEXTE: String = "res://assets/data/darstellung/nachweis_texte.json"
const PFAD_OBERFLAECHE_TEXTE: String = "res://assets/data/darstellung/oberflaeche_texte.json"
## Montag 19:40 Weltzeit (`neu_ab_s`).
const KOPF_T_S: int = 4 * 86400 + 19 * 3600 + 40 * 60
## 14 h Abwesenheit.
const ABW_S: int = 14 * 3600
## Beispieltexte der Logbuch-Zeilen je Art (Platzhalter, bis die Fachsysteme ihre Texte liefern).
const TEXTE: Array[String] = ["Abrechnung: +4 120,00 Geld", "Linie Nord: Schiff wartet in Rotterdam",
		"Reederei Kranich eröffnet Hamburg – Dakar", "Sturm vor Dakar: Takt +2 h"]
## Zeiten der drei Einträge des Satzes `ac54` in s nach `neu_ab_s`.
const AC54_VERSATZ_S: Array[int] = [1800, 12600, 37800]
## Belegmaß in dp (Referenz 390 × 844).
const BILD: Vector2i = Vector2i(390, 844)
## Bilder bis zum Speichern (Layout und Messung des Blatts).
const WARTE_BILDER: int = 5
## Abstand der 30 Einträge in s.
const SCHRITT_30_S: int = 1500


func _ready() -> void:
	var argumente: Dictionary = {}
	for arg: String in OS.get_cmdline_user_args():
		var teile: PackedStringArray = arg.trim_prefix("--").split("=", true, 1)
		if teile.size() == 2:
			argumente[teile[0]] = teile[1]
	var satz: String = argumente.get("satz", "ac54")
	# Web-Testbau: `?szene=zr_rueckkehr&satz=<satz>` (Testgerüst, Zeitraffer-Belege über Playwright).
	var web_satz: String = _web_satz("zr_rueckkehr")
	if web_satz != "":
		satz = web_satz
	var bild: String = argumente.get("bild", "")
	# Der Movie-Writer nimmt das Projektmaß 1152 × 648; das Belegbild entsteht deshalb in einem SubViewport mit 390 × 844.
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
	var d: Ergebniskarte.Daten = Ergebniskarte.Daten.new()
	d.stufe = 2
	d.stufe_text = "Plus · mittel"
	d.vergleich_text = "wie prognostiziert"
	d.satz = "Mehr Abfahrten, weniger Ladung blieb liegen."
	d.betrag_text = "+6 300,00 Geld"
	if satz == "bausteine":
		d = _karte_aus_bausteinen()
	var fenster: Array = [{"daten": null, "rechnet": true}, {"daten": d, "rechnet": false}]
	var verlauf: Array[LogbuchListe.Eintrag] = []
	var zeiten: Array[int] = []
	if satz == "dreissig":
		for i: int in 30:
			zeiten.append(KOPF_T_S + (i + 1) * SCHRITT_30_S)
	else:
		for v: int in AC54_VERSATZ_S:
			zeiten.append(KOPF_T_S + v)
	for i: int in zeiten.size():
		var e: LogbuchListe.Eintrag = LogbuchListe.Eintrag.new()
		e.zeile = LogbuchQuelle.Zeile.new(zeiten[i], i % TEXTE.size(), i, 0)
		verlauf.append(e)
	var pct: int = int((JSON.parse_string(FileAccess.get_file_as_string(PFAD_REGELN)) as Dictionary)["blatt_hoehe_max"])
	var hb: RueckkehrHalbblatt = (load(SZENE) as PackedScene).instantiate() as RueckkehrHalbblatt
	wurzel.add_child(hb)
	hb.einrichten(werte, ErgebniskarteWerte.aus_text(FileAccess.get_file_as_string(PFAD_KARTE)), pct,
			BILD)
	hb.inhalt_setzen(KOPF_T_S, ABW_S, fenster, verlauf,
			func(z: LogbuchQuelle.Zeile) -> String: return TEXTE[z.art % TEXTE.size()])
	for i: int in WARTE_BILDER:
		await get_tree().process_frame
	if satz == "dreissig":
		# VERLAUF ins Bild holen: die Liste bis zur Überschrift VERLAUF scrollen (AC-21, gescrollte Liste).
		var liste: ScrollContainer = hb.find_child("Liste", true, false) as ScrollContainer
		var kopf: Control = hb.find_child("VerlaufKopf", true, false) as Control
		if liste != null and kopf != null:
			liste.scroll_vertical = int(kopf.position.y)
		for i: int in WARTE_BILDER:
			await get_tree().process_frame
	await RenderingServer.frame_post_draw
	if not bild.is_empty():
		var fehler: Error = sicht.get_texture().get_image().save_png(bild)
		print("ZEITRAFFER_BILD ", bild, " ", error_string(fehler))


# Karte von F2 über [ErgebniskarteDatenAusFenster] aus Bausteinen: Takt Nord von 24 h auf 12 h, 120 TEU mehr, Umlauf 10 h
# in einem 8-h-Fenster. Texte aus den Spieldateien.
static func _karte_aus_bausteinen() -> Ergebniskarte.Daten:
	var z: NachweisLesesicht.Zeile = NachweisLesesicht.Zeile.new()
	z.eingriff_id = 1
	z.art = NachweisSatz.ART_TAKT
	z.ziel = 1
	z.alter_wert = 86_400
	z.neuer_wert = 43_200
	z.ursache = NachweisErklaerwert.URSACHE_TEU
	z.ergebnis_v = 120
	z.ergebnis_v_da = true
	z.umlauf_s = 36_000
	z.zustand = NachweisZustand.Wert.GESEHEN
	z.ermittelt = true
	z.se = 2
	z.betrag = 630_000
	z.vergleich = 0
	z.hat_bahn = true
	z.kerbe = true
	var f: NachweisLesesicht.FensterSicht = NachweisLesesicht.FensterSicht.new()
	f.zustand = NachweisZustand.Wert.GESEHEN
	f.ergebnisse_da = true
	f.laenge_s = 28_800
	f.zeilen = [z] as Array[NachweisLesesicht.Zeile]
	var texte: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string(PFAD_OBERFLAECHE_TEXTE)) as Dictionary)["texte"]
	var b: ErgebniskarteDatenAusFenster.Bausteine = ErgebniskarteDatenAusFenster.Bausteine.new()
	b.namen = func(_z: NachweisLesesicht.Zeile) -> PackedStringArray: return PackedStringArray(["Nord", "", ""])
	var satz: NachweisSatz = NachweisSatz.aus_text(FileAccess.get_file_as_string(PFAD_NACHWEIS_TEXTE))
	return ErgebniskarteDatenAusFenster.daten(f, satz, 100, 172_800,
			func(k: StringName) -> String: return String(texte.get(String(k), "")), b)[0]


# Satz aus dem Startparameter der Seite, wenn das Testgerüst diese Szene über `?szene=<schluessel>` gewählt hat; sonst leer.
static func _web_satz(schluessel: String) -> String:
	var g: GDScript = load("res://tests/web/testgeruest_web.gd") as GDScript
	var suche: String = str(g.get("startsuche"))
	if g.call("parameter", suche, "szene") != schluessel:
		return ""
	return str(g.call("parameter", suche, "satz"))
