## Wortlaute und Zustand der Brennpunkte für Liste, Sheet und Leiste (EO Stories 023 und 025; GDD Brennpunkte und
## Maßnahmen, Regeln 9 und 11, „Anzeige aus der Lesesicht“). Liest nur: Lage aus den Lesesichten des Hauptverlaufs,
## „bearbeitet“ aus dem Log des laufenden Besuchs, „keine Maßnahme“ über das wirkungsfreie Prüfen des Katalogs.
class_name HostBrennpunktTexte
extends RefCounted


## Quellen, aus denen die Texte entstehen; der Host füllt sie einmal beim Einrichten.
class Quellen extends RefCounted:
	## Schiffe in Fahrt des Hauptverlaufs ([method HostBrennpunkte.bauen]).
	var quellen: BrennpunkteQuellen = null
	## Katalog-Sichten des Hauptverlaufs ([method HostBrennpunkte.bauen]); `null`: keine Texte.
	var sichten: BrennpunktKatalogSichten = null
	## Regeln von Brennpunkte und Maßnahmen.
	var regeln: BrennpunkteRegeln = null
	## Leser des Hafen-Panels `func(snapshot, hafen) -> HafenPanel.Daten` (Name, Gründe, Stau, Umsteiger).
	var hafen: Callable = Callable()
	## Leser des Linien-Panels `func(snapshot, linie) -> LinienPanel.Daten` (Name, Soll und Ist).
	var linie: Callable = Callable()
	## Wortlaute von Engpass (Stau, Umsteiger, Namen der Gründe).
	var hafen_texte: HafenPanel.Texte = null
	## `func(schluessel: StringName) -> String` für die Texte `bm_*`.
	var texte: Callable = Callable()
	## Fehlerzähler der Division in `fuellung_pm`.
	var fehler: Fehlerzaehler = Fehlerzaehler.new()

	## Wortlaut zu [param schluessel] mit eingesetzten Platzhaltern [param werte].
	func t(schluessel: StringName, werte: Dictionary = {}) -> String:
		return String(texte.call(schluessel)).format(werte)


## Quelle `func(brennpunkt: Brennpunkt, snapshot: Snapshot) -> EoBrennpunktText`; ungültig ohne Sichten oder Texte.
static func text_quelle(q: Quellen) -> Callable:
	if q.sichten == null or not q.texte.is_valid() or not q.hafen.is_valid() or not q.linie.is_valid():
		return Callable()
	return func(bp: Brennpunkt, snapshot: Snapshot) -> EoBrennpunktText: return lesen(bp, snapshot, q)


## Titel, Eintrag und Beleg von [param bp] zum Stand [param snapshot].
static func lesen(bp: Brennpunkt, snapshot: Snapshot, q: Quellen) -> EoBrennpunktText:
	var t := EoBrennpunktText.new()
	match bp.art:
		Brennpunkt.Art.ENGPASS:
			_engpass(t, q.hafen.call(snapshot, bp.hafen) as HafenPanel.Daten, q)
		Brennpunkt.Art.FRACHTBERG:
			var h: HafenPanel.Daten = q.hafen.call(snapshot, bp.hafen) as HafenPanel.Daten
			var name: String = _linie(bp.linie, snapshot, q)
			var art: String = q.t(&"bm_art_frachtberg")
			t.eintrag = q.t(&"bm_titel", {"ort": h.hafen, "art": art})
			t.titel = q.t(&"bm_titel_fach", {"ort": h.hafen, "art": art, "fach": q.t(&"bm_fach_linie", {"linie": name})})
			t.beleg = q.t(&"bm_beleg_frachtberg", {"linie": name,
					"teu": HafenPanel.teu_runden(q.sichten.wartend_hl(bp.hafen, bp.linie))})
		Brennpunkt.Art.TAKT:
			var laengste: bool = bp.gruende.has(&"unterbesetzt")
			_an_linie(t, bp, snapshot, q, &"bm_art_unterbesetzt" if laengste else &"bm_art_hinkt")
			var d: LinienPanel.Daten = q.linie.call(snapshot, bp.linie) as LinienPanel.Daten
			if laengste:
				t.beleg = q.t(&"bm_beleg_laengste")
			elif d != null:
				t.beleg = q.t(&"bm_beleg_takt" if d.takt_ist_h != LinienPanel.OHNE_MESSWERT else &"bm_beleg_takt_ohne_ist",
						{"soll": d.takt_soll_h, "ist": d.takt_ist_h})
		Brennpunkt.Art.LEER:
			_an_linie(t, bp, snapshot, q, &"bm_art_leer")
			var pm: int = BrennpunkteFormeln.fuellung_pm(q.quellen.fahrt_ladung(bp.linie),
					q.quellen.fahrt_kapazitaet(bp.linie), q.fehler)
			t.beleg = q.t(&"bm_beleg_leer", {"prozent": HafenPanel.rund_div(pm, HafenPanel.PROMILLE_JE_PROZENT)})
	return t


static func _an_linie(t: EoBrennpunktText, bp: Brennpunkt, snapshot: Snapshot, q: Quellen, art: StringName) -> void:
	t.titel = q.t(&"bm_titel", {"ort": q.t(&"bm_fach_linie", {"linie": _linie(bp.linie, snapshot, q)}), "art": q.t(art)})
	t.eintrag = t.titel


static func _linie(linie: int, snapshot: Snapshot, q: Quellen) -> String:
	var d: LinienPanel.Daten = q.linie.call(snapshot, linie) as LinienPanel.Daten
	return d.linie if d != null and d.linie != "" else str(linie)


# Titel mit den Gründen (der schwerere zuerst), Beleg aus den Zeilen von Engpass: Stau und wartende Schiffe beim Grund
# Kai, eigene Umsteiger beim Grund Umstieg.
static func _engpass(t: EoBrennpunktText, d: HafenPanel.Daten, q: Quellen) -> void:
	var art: String = q.t(&"bm_art_0")
	var fach: String = HafenPanel.gruende_text(d.gruende, q.hafen_texte) if q.hafen_texte != null else ""
	t.titel = q.t(&"bm_titel", {"ort": d.hafen, "art": art}) if fach == "" \
			else q.t(&"bm_titel_fach", {"ort": d.hafen, "art": art, "fach": fach})
	t.eintrag = t.titel
	if q.hafen_texte == null:
		return
	var teile := PackedStringArray()
	if d.gruende.has(HafenPanel.Grund.KAI):
		var stau: String = HafenPanel.stau_text(d, q.hafen_texte)
		if stau != "":
			teile.append(stau)
		var n: int = d.warteschlange.size()
		if n > 0:
			teile.append(q.t(&"bm_beleg_wartet" if n == 1 else &"bm_beleg_warten", {"n": n}))
	if d.gruende.has(HafenPanel.Grund.UMSTIEG):
		var umsteiger: String = HafenPanel.umsteiger_text(d, q.hafen_texte)
		if umsteiger != "":
			teile.append(umsteiger)
	t.beleg = q.t(&"bm_beleg_trenner").join(teile)


## Maßnahmen des laufenden Besuchs aus dem Log. Die Leiste fragt je Bild: Neu gelesen wird nur, wenn das Log gewachsen ist
## oder ein neuer Besuch begonnen hat.
class BesuchsLog extends RefCounted:
	var _port: LesesichtPort
	var _beginn: int = -1
	var _ende: int = 0
	var _stand: BrennpunkteBearbeitet.BesuchsMassnahmen = null

	func _init(port: LesesichtPort) -> void:
		_port = port

	## Der aktuelle Stand.
	func stand() -> BrennpunkteBearbeitet.BesuchsMassnahmen:
		var beginn: int = maxi(0, _port.besuch_log_beginn())
		if _stand == null or beginn != _beginn:
			_beginn = beginn
			_ende = beginn
			_stand = null
		var gewachsen: bool = false
		while true:
			var seite: Array[LogEintrag] = _port.log_lesen(_ende, BrennpunkteBearbeitet.SEITE)
			if seite.is_empty():
				break
			gewachsen = true
			_ende = maxi(_ende + 1, seite[-1].log_index + 1)
		if _stand == null or gewachsen:
			_stand = BrennpunkteBearbeitet.lesen(_port)
		return _stand


## Quelle `func(brennpunkte: Array[Brennpunkt]) -> Array[bool]`: je Eintrag wahr, wenn er im Besuch bearbeitet ist
## (Regel 11). Die Leiste zählt die übrigen.
static func bearbeitet_quelle(q: Quellen, besuch: BesuchsLog) -> Callable:
	return func(brennpunkte: Array[Brennpunkt]) -> Array[bool]:
		var aus: Array[bool] = []
		var m: BrennpunkteBearbeitet.BesuchsMassnahmen = besuch.stand()
		for bp: Brennpunkt in brennpunkte:
			aus.append(BrennpunkteBearbeitet.ist_bearbeitet(bp, m, q.sichten))
		return aus


## Quelle `func(brennpunkte: Array[Brennpunkt]) -> Array[StringName]` mit dem Zustand je Listeneintrag
## ([EoBrennpunktText]); [param kommandos] prüft wirkungsfrei, ob eine Maßnahme annehmbar ist.
static func zustand_quelle(q: Quellen, besuch: BesuchsLog, kommandos: KommandoPort) -> Callable:
	if q.sichten == null or q.regeln == null or kommandos == null:
		return Callable()
	var bearbeitet: Callable = bearbeitet_quelle(q, besuch)
	return func(brennpunkte: Array[Brennpunkt]) -> Array[StringName]:
		var aus: Array[StringName] = []
		var fertig: Array[bool] = bearbeitet.call(brennpunkte)
		for i: int in brennpunkte.size():
			if fertig[i]:
				aus.append(EoBrennpunktText.BEARBEITET)
			elif BrennpunktKatalog.ohne_gueltige_massnahme(
					BrennpunktKatalog.geprueft(brennpunkte[i], q.sichten, q.regeln, kommandos)):
				aus.append(EoBrennpunktText.OHNE_MASSNAHME)
			else:
				aus.append(EoBrennpunktText.OFFEN)
		return aus


## Maßnahmen des Brennpunkt-Sheets in Katalogreihenfolge, auch die mangels Schiff gesperrten: Das Sheet zeigt sie mit
## ihrem Grund (UX `brennpunkt.md`, K6). Leer, wenn keine annehmbar ist (Zustand 10).
static func felder(bp: Brennpunkt, sichten: BrennpunktKatalogSichten, regeln: BrennpunkteRegeln,
		kommandos: KommandoPort) -> Array[Kommando]:
	var aus: Array[Kommando] = []
	var katalog: Array[KatalogEintrag] = BrennpunktKatalog.geprueft(bp, sichten, regeln, kommandos)
	if BrennpunktKatalog.ohne_gueltige_massnahme(katalog):
		return aus
	for e: KatalogEintrag in katalog:
		aus.append(e.kommando)
	return aus
