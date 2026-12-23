## Linien-Panel (Entscheidungs-Oberfläche Story 017; GDD Regel 8, Zeile „Linien-Panel“, Regel 10; Schiffe und Reisen
## AC-54, AC-55, AC-58; Fracht und Nachfrage AC-67; UX-Spec `panels.md`, Wireframe „Linien-Panel“, P8, Z2;
## TR-oberflaeche-002, TR-schiffe-012, TR-liniennetz-012). Titel mit Lage, Takt-Zeile, wartende TEU je Richtung, Liste
## „Schiffe dieser Linie“ mit „Linie auflösen“ als letztem Eintrag, Feld Takt mit vier Stufen-Chips (Story 037;
## Liniennetz und Takt AC-69, AC-72), Feld Schiffszahl mit −, +, „Auf Bedarf“, Vorschau-Satz
## und Prognose-Zeile, Primärknopf „Takt setzen“ oder „Schiffszahl setzen“ je nach Wahl; höchstens eine Wahl je Panel.
##
## Wählen und Senden laufen über den injizierten [KommandoWeg] des Sheets (`Oberflaeche.kommando_weg(sheet)`): −, + und
## „Auf Bedarf“ ändern nur die Zielzahl des Zählers (sichtbar im nächsten Bild, ohne Kommando); erst
## [method setzen] sendet `schiffszahl_setzen`. Die Karte kennt das Panel nicht, sie ändert sich erst über den
## nächsten Snapshot nach der Journal-Bestätigung (ADR-0007 §2). Jede neue Zielzahl ≠ aktuell geht als genau ein
## Kandidat an die [PrognoseSteuerung] (Regel 14).
##
## Das Panel liest über einen injizierten Leser `Callable(snapshot: Snapshot) -> LinienPanel.Daten`; alle Fachwerte
## (aktuell, frei, Bedarf, `flotte_max`, Sätze der Systeme) kommen fertig aus [Daten]. Es rechnet nur die Grenze des
## Zählers nach Z2 (`mini(aktuell + frei, flotte_max)`) und rundet TEU auf 10 wie das Hafen-Panel. Keine Animation,
## also auch bei reduzierter Bewegung nur das Schlussbild; kein `_process`, kein Ton.
##
## Aufbau von oben (GDD „Aufbau jeder Oberfläche“): Titel, `Rolle` mit den Lesezeilen, `Liste` ab `daumen_oben`, `Felder`,
## `Setzen`. Die [Oberflaeche] gibt `Rolle`, `Liste` und `Felder` ihre Höhe ([method kopf], [method liste], [method felder]).
##
## Knotennamen: `Titel`; in `Rolle` `TaktZeile`, `Wartend0` …, `SchiffeKopf`; in `Liste` `Schiff0` … (Buttons) und
## `Aufloesen`; in `Felder` `Takt` mit `Stufen` (`Stufe0` …) und `TaktText` sowie `Feld` mit
## `Zaehler` (`Minus`, `Anzeige`, `Plus`, `Bedarf`), `Grund`, `Vorschau`, `Prognose`; `Setzen`. Bei offenem
## Bestätigungsstreifen ([method streifen_zeigen]) stehen statt Liste, Feld und `Setzen` `StreifenTitel`, `StreifenGrund`,
## `StreifenZeile0` … und `Streifen` mit `Abbrechen` und `Ausfuehren` (UX `panels.md`, Z3).
class_name LinienPanel
extends VBoxContainer

## Ein Schiffs-Eintrag öffnet das Schiffs-Panel als Ebene 2 (Story 018).
signal schiff_gewaehlt(schiff_id: int)
## „Linie auflösen“ öffnet den Bestätigungsstreifen (Story 009).
signal aufloesen_gewaehlt(linie_id: int)
## Liste und Felder kamen dazu oder gingen (Bestätigungsstreifen); die Bereiche brauchen neue Höhen.
signal aufbau_geaendert()

## Quelle für [method PrognoseSteuerung.oeffnen].
const QUELLE: StringName = &"linie"
## Rundungsschritt der TEU (Fracht UI Requirements: `rund_div(x, 10) · 10`).
const TEU_SCHRITT: int = 10
## [member Daten.takt_ist_h] ohne gefahrenen Abstand (gleich `LiniennetzLesesicht.KEINE`).
const OHNE_MESSWERT: int = -1
## Alpha eines gesperrten Zähler-Knopfs (UX-Spec `panels.md`, Zustand 3: „mit 40 %“).
const GESPERRT_ALPHA: float = 0.4
## Stunden eines Tags; ein Ring je Abfahrt am Tag.
const STUNDEN_JE_TAG: int = 24
## Lücke im Text der gewählten Schiffszahl, in die der Pfeil gezeichnet wird: Die eingebaute Schrift kennt „→“ nicht, der
## Web-Bau zeigte ein Kästchen. Geschützte Leerzeichen, damit die Lücke nicht umbricht.
const PFEIL_PLATZ: String = "\u00A0\u00A0\u00A0\u00A0\u00A0\u00A0"
## Freier Rand links und rechts des Pfeils als Anteil der Lücke.
const PFEIL_RAND_ANTEIL: float = 0.18
## Länge der Spitze je Achse als Anteil der Lücke.
const PFEIL_ARM_ANTEIL: float = 0.17
## Strichstärke des Pfeils, dp.
const PFEIL_STRICH: float = 1.5
## Ab diesem Vielfachen von `bedarf_breite` bricht „Auf Bedarf“ um.
const BEDARF_UEBERHANG: float = 1.25
## Luft in dp neben dem längsten Wort: Ist der Knopf genau so breit wie das Wort, fehlt im Browser der letzte Buchstabe.
const BEDARF_LUFT: float = 8.0


## Wartende TEU einer Richtung an einem Hafen (Fracht, Wegplan nennt die Linie).
class Richtung extends RefCounted:
	## Name der Richtung als Anzeigetext (etwa `hin`, `rueck`).
	var richtung: String = ""
	## Name des Hafens.
	var hafen: String = ""
	## Wartende TEU, ungerundet.
	var teu: int = 0


## Ein Schiff der Linie (Schiffe und Reisen, Schiffsliste).
class SchiffEintrag extends RefCounted:
	## Schiffs-ID für das Schiffs-Panel.
	var id: int = 0
	## Fertiger Eintragstext „Name · Zustand, Ladung“ aus der Lesesicht.
	var text: String = ""


## Werte eines Bildes aus den Lesesichten von Liniennetz, Schiffe und Fracht.
class Daten extends RefCounted:
	## Linien-ID für Kommando und Signale.
	var linie_id: int = 0
	## Name der Linie.
	var linie: String = ""
	## Lage als Wortlaut des Liniennetzes (etwa „hinkt“).
	var lage: String = ""
	## Soll-Takt in Stunden.
	var takt_soll_h: int = 0
	## Ist-Abstand in Stunden, der größere Wert der beiden Richtungen; [constant OHNE_MESSWERT] ohne Messwert.
	var takt_ist_h: int = OHNE_MESSWERT
	## Taktstufen in der Reihenfolge ihres Index: `h` (Stunden) und `bedarf` (Schiffe; unter 0 unbekannt). Leer: kein Feld.
	var takt_stufen: Array[Dictionary] = []
	## Index der geltenden Stufe in [member takt_stufen]; -1 unbekannt.
	var takt_stufe: int = -1
	## Wartende TEU je Richtung.
	var wartend: Array[Richtung] = []
	## Schiffe der Linie in Anzeigereihenfolge.
	var schiffe: Array[SchiffEintrag] = []
	## Aktuelle Schiffszahl der Linie.
	var aktuell: int = 0
	## Freie Schiffe des Spielers.
	var frei: int = 0
	## `schiffe_bedarf` der aktuellen Stufe.
	var bedarf: int = 0
	## Regelwert `flotte_max` (Schiffe und Reisen).
	var flotte_max: int = 0
	## Satz zu `zu_wenig_schiffe` mit der Zahl freier Schiffe („Nur 2 freie Schiffe.“).
	var text_zu_wenig: String = ""
	## Satz an der Grenze `flotte_max` („Mehr Schiffe gehen nicht.“).
	var text_flotte_max: String = ""
	## Vorschau-Satz von Schiffe und Reisen zur Zielzahl: `func(soll: int) -> String`; ungültig ohne.
	var vorschau_zu: Callable = Callable()


## Wortlaute und Maße aus `assets/data/darstellung/linien_panel.json`.
class Texte extends RefCounted:
	## Pfad der Wertedatei.
	const DATEI: String = "res://assets/data/darstellung/linien_panel.json"
	## Pflichtschlüssel unter `texte`.
	const SCHLUESSEL: Array[String] = ["titel_lage", "lage_im_takt", "lage_hinkt", "lage_unterbesetzt",
			"lage_wird_gemessen", "lage_ohne_schiffe", "takt", "takt_ohne_ist", "wartend", "schiffe_kopf", "aufloesen", "aufloesen_titel",
			"aufloesen_titel_ohne", "aufloesen_schiffe", "aufloesen_schiffe_eins", "aufloesen_reise",
			"aufloesen_reise_eins", "aufloesen_abbrechen", "aufloesen_ausfuehren", "minus", "plus",
			"auf_bedarf", "bedarf", "anzeige", "anzeige_eins", "anzeige_wahl", "anzeige_wahl_eins", "setzen",
			"takt_stufe", "takt_schiffe", "takt_gilt", "takt_waehlen", "takt_setzen"]
	## Pflichtschlüssel unter `masse` (dp).
	const MASSE: Array[String] = ["tipp_min", "bedarf_breite", "eintrag_h", "knopf_h", "stufe_h", "stufe_umriss",
			"titel_h", "takt_h", "schiffszahl_h", "feld_rand",
			"feld_spalt"]
	## Texte je Schlüssel.
	var t: Dictionary[String, String] = {}
	## Mindestseite einer Tippfläche (−, +), dp.
	var tipp_min: int = 0
	## Breite von „Auf Bedarf“, dp.
	var bedarf_breite: int = 0
	## Höhe eines Listeneintrags, dp.
	var eintrag_h: int = 0
	## Höhe des Primärknopfs, dp.
	var knopf_h: int = 0
	## Höhe eines Stufen-Chips, dp.
	var stufe_h: int = 0
	## Umriss des gewählten Stufen-Chips, dp.
	var stufe_umriss: int = 0
	## Höhe der Titelzeile, dp.
	var titel_h: int = 0
	## Höhe des Felds Takt mit einzeiliger Prognose-Zeile, dp.
	var takt_h: int = 0
	## Höhe des Felds Schiffszahl mit einzeiliger Prognose-Zeile, dp.
	var schiffszahl_h: int = 0
	## Innenrand eines Felds links und rechts, dp; er zählt beim Platz der Prognose-Zeile (K10).
	var feld_rand: int = 0
	## Abstand der Zeilen in einem Feld, dp.
	var feld_spalt: int = 0

	## Liest die Werte aus JSON; `null` bei fehlendem Schlüssel oder ungültigem Inhalt.
	static func aus_text(roh: String) -> Texte:
		var daten: Variant = JSON.parse_string(roh)
		if not daten is Dictionary:
			return null
		return aus_dict(daten as Dictionary)

	## Liest die Werte aus einem Dictionary mit `texte` und `masse`; `null` bei Fehlern.
	static func aus_dict(d: Dictionary) -> Texte:
		if not d.get("texte") is Dictionary or not d.get("masse") is Dictionary:
			return null
		var w: Texte = Texte.new()
		for s: String in SCHLUESSEL:
			if not d["texte"].get(s) is String:
				return null
			w.t[s] = d["texte"][s]
		for m: String in MASSE:
			var v: Variant = d["masse"].get(m)
			if not (v is int or v is float) or int(v) <= 0:
				return null
		w.tipp_min = int(d["masse"]["tipp_min"])
		w.bedarf_breite = int(d["masse"]["bedarf_breite"])
		w.eintrag_h = int(d["masse"]["eintrag_h"])
		w.knopf_h = int(d["masse"]["knopf_h"])
		w.stufe_h = int(d["masse"]["stufe_h"])
		w.stufe_umriss = int(d["masse"]["stufe_umriss"])
		w.titel_h = int(d["masse"]["titel_h"])
		w.takt_h = int(d["masse"]["takt_h"])
		w.schiffszahl_h = int(d["masse"]["schiffszahl_h"])
		w.feld_rand = int(d["masse"]["feld_rand"])
		w.feld_spalt = int(d["masse"]["feld_spalt"])
		return w

	## Setzt [param werte] in den Text des Schlüssels [param s] ein.
	func f(s: String, werte: Dictionary = {}) -> String:
		return t[s].format(werte)


var _werte: ErgebniskarteWerte
var _texte: Texte
var _weg: KommandoWeg
var _prognose: PrognoseSteuerung
var _leser: Callable
var _besitzer: int
var _d: Daten = null
var _snapshot_id: int = -1
var _prognose_text: String = ""
var _anforderung_ms: int = 0
var _uhr: Callable = Time.get_ticks_msec
var _feld_zuwachs: float = 0.0
var _mit_streifen: bool = false
# Offener Bestätigungsstreifen „Linie auflösen“; er überdauert neue Snapshots.
var _streifen: Bestaetigungsstreifen = null


## [param werte]: Farben und Größen; [param texte]: Wortlaute und Maße; [param weg]: Kommandoweg des Sheets;
## [param prognose]: Prognose-Steuerung (optional); [param besitzer]: Besitzer der Kommandos; [param leser]:
## `Callable(Snapshot) -> Daten` (optional, sonst [method oeffnen] und [method daten_setzen] direkt).
func _init(werte: ErgebniskarteWerte, texte: Texte, weg: KommandoWeg, prognose: PrognoseSteuerung, besitzer: int,
		leser: Callable = Callable()) -> void:
	_werte = werte
	_texte = texte
	_weg = weg
	_prognose = prognose
	_besitzer = besitzer
	_leser = leser
	name = "LinienPanel"
	add_theme_constant_override(&"separation", werte.spalt)
	_weg.geaendert.connect(_neu_aufbauen)
	_weg.angenommen.connect(_auf_angenommen)


## Öffnet das Panel zum Snapshot [param snapshot_id] mit [param d]: Zähler auf aktuell, keine Wahl, kein Prognose-Lauf.
func oeffnen(snapshot_id: int, d: Daten) -> void:
	_d = d
	_snapshot_id = snapshot_id
	var keine: Array[Kommando] = []
	var stufen: Array[Kommando] = []
	for i: int in d.takt_stufen.size():
		stufen.append(kommando_takt(i))
	_weg.oeffnen(snapshot_id, stufen)
	_zaehler_einrichten()
	if _prognose != null:
		_prognose.oeffnen(QUELLE, keine)
	_neu_aufbauen()


## Liest das Bild [param snapshot] über den Leser; bei unveränderter Snapshot-ID nichts.
func aktualisieren(snapshot: Snapshot) -> void:
	if snapshot == null or snapshot.snapshot_id == _snapshot_id or not _leser.is_valid():
		return
	var d: Daten = _leser.call(snapshot) as Daten
	if _d == null:
		oeffnen(snapshot.snapshot_id, d)
		return
	daten_setzen(snapshot.snapshot_id, d)


## Neues Bild [param d] zum Snapshot [param snapshot_id]. Ändert sich die Grenze oder die aktuelle Zahl (etwa nach der
## Journal-Bestätigung), richtet der Zähler sich neu ein und die Wahl fällt weg; sonst bleibt die Wahl.
func daten_setzen(snapshot_id: int, d: Daten) -> void:
	var alt: Daten = _d
	_d = d
	_snapshot_id = snapshot_id
	_weg.snapshot(snapshot_id)
	if alt == null or alt.aktuell != d.aktuell or grenze(alt) != grenze(d):
		if not _weg.wartet():
			_zaehler_einrichten()
	_neu_aufbauen()


## Zeitquelle in ms für den Primärknopf (Tests und Oberfläche injizieren sie).
func zeit_quelle_setzen(uhr: Callable) -> void:
	_uhr = uhr


## Die Oberfläche schließt: Prognose-Lauf verwerfen.
func schliessen() -> void:
	if _prognose != null:
		_prognose.schliessen()


## Gewählte, noch nicht bestätigte Prognose für [method Karte.prognose_wahl] als `[art, kennung, stufe_idx]` aus der
## Prognose-Sicht [param sicht]: bei gewähltem Zielwert [constant Karte.WAHL_LINIE] mit der Linie des Kommandos und der
## Stufe des Kandidaten. Ohne Prognose-Steuerung, ohne Wahl, ohne erreichte Stufe, beim Warten auf das Journal und nach
## dem Schließen `[Karte.WAHL_KEINE, -1, 0]`.
func prognose_wahl(sicht: PrognoseLesesicht) -> Array:
	var keine: Array = [Karte.WAHL_KEINE, -1, 0]
	if _prognose == null or _weg.wartet() or _weg.wahl() == KommandoWeg.KEINE_WAHL:
		return keine
	var k: Kommando = _weg.gewaehltes_kommando()
	if k == null:
		return keine
	var kandidat: PrognoseLesesicht.Kandidat = _prognose.kandidat_zu(sicht, k)
	if kandidat == null or not kandidat.erreicht:
		return keine
	var takt: bool = k.art == LiniennetzApi.ART_TAKT_SETZEN
	var linie: Variant = k.nutzdaten.get(LiniennetzApi.NUTZ_LINIE if takt else SchiffeApi.NUTZ_LINIE)
	if (linie is int or linie is float) and int(linie) > 0:
		return [Karte.WAHL_LINIE, int(linie), kandidat.stufe_idx]
	return keine


## Obere Grenze des Zählers (UX-Spec `panels.md`, Z2): aktuell + freie Schiffe, höchstens `flotte_max`.
static func grenze(d: Daten) -> int:
	return mini(d.aktuell + d.frei, d.flotte_max)


## Ziel von „Auf Bedarf“: `schiffe_bedarf`, höchstens [method grenze].
static func bedarf_ziel(d: Daten) -> int:
	return clampi(d.bedarf, 0, grenze(d))


## Menge in TEU auf 10 gerundet.
static func teu_runden(teu: int) -> int:
	return HafenPanel.teu_runden(teu)


## Tipp auf −. Liefert true, wenn sich die Zielzahl geändert hat. Sendet nie.
func minus() -> bool:
	return _schritt(-1)


## Tipp auf +. An der Grenze ohne Wirkung. Sendet nie.
func plus() -> bool:
	return _schritt(1)


## Tipp auf „Auf Bedarf“: Ziel = Bedarf, höchstens die Grenze. Gesperrt bei Bedarf = aktuell. Sendet nie.
func auf_bedarf() -> bool:
	if auf_bedarf_gesperrt():
		return false
	return _schritt(bedarf_ziel(_d) - _weg.zaehler_ziel())


## Tipp auf den Chip der Taktstufe [param index]: wählt sie, ein zweiter Tipp hebt die Wahl auf; eine Wahl der Schiffszahl
## fällt weg. Ohne Wirkung auf der geltenden Stufe. Liefert true, wenn sich die Wahl geändert hat. Sendet nie.
func takt_tippen(index: int) -> bool:
	if index == _d.takt_stufe or not _weg.tippen(index):
		return false
	if _weg.gewaehlt(index):
		_wahl_vorhersagen()
	return true


## Index der gewählten Taktstufe; [constant KommandoWeg.KEINE_WAHL] ohne.
func takt_gewaehlt() -> int:
	return maxi(_weg.wahl(), KommandoWeg.KEINE_WAHL)


## Tipp auf den Primärknopf zur Zeit [param jetzt_ms]: sendet über den Kommandoweg; null bei gesperrtem Knopf.
func setzen(jetzt_ms: int) -> PruefErgebnis:
	var k: Kommando = _weg.gewaehltes_kommando()
	var e: PruefErgebnis = _weg.bestaetigen(jetzt_ms)
	if e != null and e.angenommen and _prognose != null and k != null:
		_prognose.bestaetigt(k)
	return e


## Zeile 2 des Zählerfelds aus der Prognose-Sicht [param sicht] mit den Wörtern von [param zeile] zur Zeit
## [param jetzt_ms] (EO Regel 14 und 16): Stufe des gewählten Zielwerts; vor dem ersten Messpunkt ab `rechnet_ab_ms`
## seit der Wahl „wird gerechnet“. Leer ohne Prognose-Steuerung, ohne Wahl und beim Warten auf das Journal.
func prognose_inhalt(sicht: PrognoseLesesicht, zeile: PrognoseZeile, jetzt_ms: int) -> PrognoseZeile.Inhalt:
	if _prognose == null or zeile == null or _weg.wartet() or _weg.wahl() == KommandoWeg.KEINE_WAHL:
		return PrognoseZeile.Inhalt.new()
	var k: Kommando = _weg.gewaehltes_kommando()
	if k == null:
		return PrognoseZeile.Inhalt.new()
	return zeile.inhalt(_prognose.kandidat_zu(sicht, k), jetzt_ms - _anforderung_ms)


## Der zuletzt gesetzte Text der Prognose-Zeile ([method prognose_text_setzen]).
func prognose_text() -> String:
	return _prognose_text


## Text der Prognose-Zeile im Feld (von der Oberfläche aus [PrognoseZeile] gesetzt).
func prognose_text_setzen(text: String) -> void:
	if text == _prognose_text:
		return
	_prognose_text = text
	_neu_aufbauen()


## Zielzahl des Zählers.
func ziel() -> int:
	return _weg.zaehler_ziel()


## Wahr, solange eine Wahl der Schiffszahl besteht (Ziel ≠ aktuell).
func gewaehlt() -> bool:
	return _weg.wahl() == KommandoWeg.WAHL_ZAEHLER


## − gesperrt (Ziel 0) oder keine Eingabe.
func minus_gesperrt() -> bool:
	return _weg.zaehler_ziel() <= 0 or not _weg.nimmt_eingabe()


## + gesperrt (Ziel an der Grenze) oder keine Eingabe.
func plus_gesperrt() -> bool:
	return _weg.zaehler_ziel() >= grenze(_d) or not _weg.nimmt_eingabe()


## „Auf Bedarf“ gesperrt bei Bedarf = aktuell oder ohne Eingabe.
func auf_bedarf_gesperrt() -> bool:
	return _d.bedarf == _d.aktuell or not _weg.nimmt_eingabe()


## Satz des Systems an der oberen Grenze (Z2): `flotte_max` vor `zu_wenig_schiffe`; leer unter der Grenze.
func grund_text() -> String:
	if _weg.zaehler_ziel() < grenze(_d):
		return ""
	return _d.text_flotte_max if _d.aktuell + _d.frei > _d.flotte_max else _d.text_zu_wenig


## Satz zu `zu_wenig_schiffe` mit der Zahl freier Schiffe aus dem letzten Bild.
func text_zu_wenig() -> String:
	return _d.text_zu_wenig


## Kommando `takt_setzen` auf die Stufe [param stufe] für diese Linie.
func kommando_takt(stufe: int) -> Kommando:
	var k: Kommando = Kommando.new()
	k.besitzer = _besitzer
	k.art = LiniennetzApi.ART_TAKT_SETZEN
	k.nutzdaten = {LiniennetzApi.NUTZ_LINIE: _d.linie_id, LiniennetzApi.NUTZ_STUFE: stufe}
	return k


## Kommando `schiffszahl_setzen` auf [param soll] für diese Linie.
func kommando_zu(soll: int) -> Kommando:
	var k: Kommando = Kommando.new()
	k.besitzer = _besitzer
	k.art = SchiffeApi.ART_SCHIFFSZAHL_SETZEN
	k.nutzdaten = {SchiffeApi.NUTZ_LINIE: _d.linie_id, SchiffeApi.NUTZ_SOLL: soll}
	return k


## Bestätigungsstreifen „Linie auflösen“ mit `linie_aufloesen` für diese Linie (Investition mit Eingriffs-ID, ADR-0005):
## Titel, Zahl der betroffenen Schiffe und dass sie danach unzugeteilt sind (Liniennetz AC-73). Ohne Schiffe nur der Titel.
func aufloesen_streifen() -> Bestaetigungsstreifen:
	var k: Kommando = Kommando.new()
	k.besitzer = _besitzer
	k.art = Liniennetz.ART_LINIE_AUFLOESEN
	# Die Eingriffs-ID fordert der [KommandoWeg] beim Senden an.
	k.nutzdaten = {Liniennetz.NUTZ_LINIE: _d.linie_id}
	var st: Bestaetigungsstreifen = Bestaetigungsstreifen.new()
	st.art = k.art
	st.kommando = k
	st.abbrechen_text = _texte.f("aufloesen_abbrechen")
	st.ausfuehren_text = _texte.f("aufloesen_ausfuehren")
	var titel: String = "aufloesen_titel_ohne" if _d.linie.is_empty() else "aufloesen_titel"
	var zeilen: PackedStringArray = PackedStringArray([_texte.f(titel, {"linie": _d.linie})])
	if _d.aktuell > 0:
		var eins: String = "_eins" if _d.aktuell == 1 else ""
		zeilen.append(_texte.f("aufloesen_schiffe" + eins, {"n": _d.aktuell}))
		zeilen.append(_texte.f("aufloesen_reise" + eins))
	st.zeilen = zeilen
	return st


## Zeigt [param st] statt Liste, Feld und Primärknopf, bis er endet (Z3); die Wurzel öffnet ihn im Sheet.
func streifen_zeigen(st: Bestaetigungsstreifen) -> void:
	_streifen = st
	st.geaendert.connect(_neu_aufbauen)
	st.beendet.connect(func(_folge: Bestaetigungsstreifen.Folge) -> void:
		_streifen = null
		_neu_aufbauen())
	_neu_aufbauen()


func _zaehler_einrichten() -> void:
	_weg.zaehler_einrichten(_d.aktuell, 0, grenze(_d), kommando_zu)


func _schritt(schritt: int) -> bool:
	if schritt == 0 or not _weg.zaehler_tippen(schritt):
		return false
	if gewaehlt():
		_wahl_vorhersagen()
	return true


# Fordert den Lauf für die neue Wahl an (Regel 14); die Zeile der vorigen Wahl verschwindet sofort.
func _wahl_vorhersagen() -> void:
	if _prognose == null:
		return
	_prognose.waehlen(_weg.gewaehltes_kommando())
	_anforderung_ms = int(_uhr.call())
	prognose_text_setzen("")


# Nach der Annahme ist die gesetzte Stufe die geltende, schon vor dem nächsten Snapshot (UX `panels.md`, Zustand 2).
func _auf_angenommen(k: Kommando, _ergebnis: PruefErgebnis) -> void:
	if _d != null and k.art == LiniennetzApi.ART_TAKT_SETZEN:
		_d.takt_stufe = int(k.nutzdaten[LiniennetzApi.NUTZ_STUFE])


## Bereich der Lesezeilen über `daumen_oben`; `null` vor dem ersten Bild.
func kopf() -> RollBereich:
	return get_node_or_null(^"Rolle") as RollBereich


## Listenbereich ab `daumen_oben`; `null` vor dem ersten Bild und bei offenem Bestätigungsstreifen.
func liste() -> RollBereich:
	return get_node_or_null(^"Liste") as RollBereich


## Bereich der Felder; er scrollt nur bei vergrößerter Schrift. `null` wie bei [method liste].
func felder() -> RollBereich:
	return get_node_or_null(^"Felder") as RollBereich


## Höhe eines Listeneintrags in dp.
func eintrag_h() -> float:
	return float(_texte.eintrag_h)


## Platz einer Prognose-Zeile im Feld bei der Sheet-Breite [param breite] ohne Seitenrand, in dp.
func prognose_breite(breite: float) -> float:
	return breite - 2.0 * float(_texte.feld_rand)


## Höhe des Primärknopfs in dp, wie er steht.
func setzen_h() -> float:
	return (get_node(^"Setzen") as Control).get_combined_minimum_size().y


## Höhen der Felder von oben nach unten (UX `panels.md`, Feldhöhen). [param zuwachs] in dp kommt je Feld dazu, wenn die
## längste Prognose-Zeile nicht in eine Zeile passt (K10); er gilt ab diesem Ruf auch für die gezeichneten Felder.
func feld_hoehen(zuwachs: float) -> PackedFloat64Array:
	if not is_equal_approx(zuwachs, _feld_zuwachs):
		_feld_zuwachs = zuwachs
		_neu_aufbauen()
	var aus := PackedFloat64Array()
	if _d != null and not _d.takt_stufen.is_empty():
		aus.append(float(_texte.takt_h) + zuwachs)
	aus.append(float(_texte.schiffszahl_h) + zuwachs)
	return aus


# Gleicht die Knoten mit dem Bild ab; bestehende Knöpfe bleiben, damit ein Tipp über mehrere Snapshots ankommt.
func _neu_aufbauen() -> void:
	if _d == null:
		return
	var ab := KnotenAbgleich.new(self)
	var d: Daten = _d
	var titel: String = d.linie if d.lage.is_empty() else _texte.f("titel_lage", {"linie": d.linie, "lage": d.lage})
	add_theme_constant_override(&"separation", 0)
	var kopfzeile: Label = _label(ab, "Titel", titel, _werte.groesse_satz, _werte.schrift)
	kopfzeile.custom_minimum_size.y = _texte.titel_h
	kopfzeile.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# Titel, Felder und Knopfzeile stehen fest; Lesezeilen und Liste scrollen je für sich (PN-4).
	var rolle := KnotenAbgleich.new(ab.rolle(_werte.spalt).inhalt())
	_label(rolle, "TaktZeile", _texte.f("takt_ohne_ist" if d.takt_ist_h < 0 else "takt", {"soll": d.takt_soll_h, "ist": d.takt_ist_h}), _werte.groesse_satz,
			_werte.schrift)
	for i: int in d.wartend.size():
		var r: Richtung = d.wartend[i]
		_label(rolle, "Wartend%d" % i, _texte.f("wartend", {"richtung": r.richtung, "teu": teu_runden(r.teu),
				"hafen": r.hafen}), _werte.groesse_satz, _werte.schrift)
	if _streifen != null:
		_streifen_zeichnen(rolle, ab)
		rolle.fertig()
		ab.fertig()
		_aufbau_melden()
		return
	_label(rolle, "SchiffeKopf", _texte.f("schiffe_kopf"), _werte.groesse_klein, _werte.schrift_leise)
	rolle.fertig()
	var reihe := KnotenAbgleich.new(ab.rolle(0, "Liste").inhalt())
	var eingabe: bool = _weg.nimmt_eingabe()
	for i: int in d.schiffe.size():
		var s: SchiffEintrag = d.schiffe[i]
		var b: Button = _knopf(reihe, "Schiff%d" % i, s.text, Vector2(0, _texte.eintrag_h), not eingabe,
				func() -> void: schiff_gewaehlt.emit(s.id))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var auf: Button = _knopf(reihe, "Aufloesen", _texte.f("aufloesen"), Vector2(0, _texte.eintrag_h), not eingabe,
			func() -> void: aufloesen_gewaehlt.emit(d.linie_id))
	auf.alignment = HORIZONTAL_ALIGNMENT_LEFT
	reihe.fertig()
	var felder_ab := KnotenAbgleich.new(ab.rolle(0, "Felder").inhalt())
	if not d.takt_stufen.is_empty():
		_takt_feld(felder_ab, d)
	_feld(felder_ab, d)
	felder_ab.fertig()
	_knopf(ab, "Setzen", _knopf_beschriftung(), Vector2(0, _texte.knopf_h), _weg.knopf() != KommandoWeg.Knopf.FREI,
			func() -> void: setzen(_uhr.call()))
	ab.fertig()
	_aufbau_melden()


func _aufbau_melden() -> void:
	var steht: bool = _streifen != null
	if steht != _mit_streifen:
		_mit_streifen = steht
		aufbau_geaendert.emit()


# Titel, nach einer Ablehnung der Grund und Text des offenen Streifens in [param rolle], seine Knopfzeile fest in [param ab].
func _streifen_zeichnen(rolle: KnotenAbgleich, ab: KnotenAbgleich) -> void:
	var zeilen: PackedStringArray = _streifen.text_zeilen()
	_label(rolle, "StreifenTitel", zeilen[0], _werte.groesse_satz, _werte.schrift)
	if not _streifen.grund().is_empty():
		_label(rolle, "StreifenGrund", _streifen.grund(), _werte.groesse_satz, _werte.schrift)
	for i: int in range(1, zeilen.size()):
		_label(rolle, "StreifenZeile%d" % (i - 1), zeilen[i], _werte.groesse_satz, _werte.schrift)
	var reihe: BoxContainer = ab.kasten("Streifen", false)
	reihe.add_theme_constant_override(&"separation", _werte.abstand)
	var z := KnotenAbgleich.new(reihe)
	var h: Vector2 = Vector2(0, _texte.knopf_h)
	var st: Bestaetigungsstreifen = _streifen
	var ab_knopf: Button = _knopf(z, "Abbrechen", st.abbrechen_text, h, not _weg.nimmt_eingabe(),
			func() -> void: st.abbrechen())
	var aus: Button = _knopf(z, "Ausfuehren", st.knopf_text(), h, st.knopf() != KommandoWeg.Knopf.FREI,
			func() -> void: st.ausfuehren(int(_uhr.call())))
	for b: Button in [ab_knopf, aus]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if st.stil() == Bestaetigungsstreifen.Stil.UMRISS:
		_umriss(aus)
	z.fertig()


# Umriss-Knopf ohne Füllung und ohne Zinnober (Regel 7, destruktive Aktion).
func _umriss(b: Button) -> void:
	if b.has_theme_stylebox_override(&"normal"):
		return
	var stil := StyleBoxFlat.new()
	stil.draw_center = false
	stil.border_color = _werte.schrift_leise
	stil.set_border_width_all(_werte.pille_umriss)
	stil.set_corner_radius_all(_werte.radius)
	for zustand: StringName in [&"normal", &"hover", &"pressed", &"disabled"]:
		b.add_theme_stylebox_override(zustand, stil)


# Feld Takt: vier Chips und darunter „Takt wählen“, die Prognose der Wahl oder „Maßnahme gesetzt“.
func _takt_feld(oben: KnotenAbgleich, d: Daten) -> void:
	var kasten: BoxContainer = oben.kasten("Takt", true)
	kasten.custom_minimum_size.y = float(_texte.takt_h) + _feld_zuwachs
	kasten.add_theme_constant_override(&"separation", _texte.feld_spalt)
	var ab := KnotenAbgleich.new(kasten)
	var reihe: BoxContainer = ab.kasten("Stufen", false)
	reihe.add_theme_constant_override(&"separation", _werte.abstand)
	var z := KnotenAbgleich.new(reihe)
	for i: int in d.takt_stufen.size():
		var c := z.eigener("Stufe%d" % i, _neuer_chip.bind(i)) as EoTaktChip
		var h: int = int(d.takt_stufen[i]["h"])
		var n: int = int(d.takt_stufen[i]["bedarf"])
		var gilt: bool = i == d.takt_stufe
		@warning_ignore("integer_division")
		var ringe: int = 0 if gilt or h <= 0 else STUNDEN_JE_TAG / h
		var zeile2: String = _texte.f("takt_gilt") if gilt else (_texte.f("takt_schiffe", {"n": n}) if n >= 0 else "")
		c.zeigen(_texte.f("takt_stufe", {"h": h}), ringe, zeile2, _werte.schrift, _texte.stufe_h, _werte.groesse_satz,
				_werte.groesse_klein)
		c.disabled = gilt or not _weg.nimmt_eingabe() or _weg.feld_gesperrt(i)
		c.modulate.a = GESPERRT_ALPHA if c.disabled else 1.0
		c.set_pressed_no_signal(_weg.gewaehlt(i))
	z.fertig()
	var satz: String = _texte.f("takt_waehlen")
	if takt_gewaehlt() != KommandoWeg.KEINE_WAHL:
		satz = _prognose_text
	elif d.takt_stufe >= 0 and _weg.feld_gesetzt(d.takt_stufe):
		satz = _weg.feld_text(d.takt_stufe)
	_label(ab, "TaktText", satz, _werte.groesse_klein, _werte.schrift)
	ab.fertig()


func _neuer_chip(index: int) -> EoTaktChip:
	var c := EoTaktChip.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.pressed.connect(func() -> void:
		if not takt_tippen(index):
			_neu_aufbauen())
	for zustand: StringName in [&"normal", &"hover", &"disabled", &"pressed", &"hover_pressed"]:
		var an: bool = zustand == &"pressed" or zustand == &"hover_pressed"
		var stil := StyleBoxFlat.new()
		stil.draw_center = false
		stil.border_color = _werte.schrift if an else _werte.schrift_leise
		stil.set_border_width_all(_texte.stufe_umriss if an else 1)
		stil.set_corner_radius_all(_werte.radius)
		c.add_theme_stylebox_override(zustand, stil)
	return c


func _feld(oben: KnotenAbgleich, d: Daten) -> void:
	var kasten: BoxContainer = oben.kasten("Feld", true)
	kasten.custom_minimum_size.y = float(_texte.schiffszahl_h) + _feld_zuwachs
	kasten.add_theme_constant_override(&"separation", _texte.feld_spalt)
	var ab := KnotenAbgleich.new(kasten)
	var zeile: BoxContainer = ab.kasten("Zaehler", false)
	zeile.add_theme_constant_override(&"separation", _werte.abstand)
	var z := KnotenAbgleich.new(zeile)
	var seite: Vector2 = Vector2(_texte.tipp_min, _texte.tipp_min)
	_knopf(z, "Minus", _texte.f("minus"), seite, minus_gesperrt(), minus)
	var anzeige: String = _texte.f("anzeige_eins" if d.aktuell == 1 else "anzeige", {"aktuell": d.aktuell})
	if gewaehlt():
		anzeige = _wahl_text(d.aktuell, PFEIL_PLATZ)
	elif d.bedarf != d.aktuell:
		anzeige = _texte.f("bedarf", {"n": d.bedarf})
	var a: Label = _label(z, "Anzeige", anzeige, _werte.groesse_satz, _werte.schrift)
	a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	a.accessibility_name = _wahl_text(d.aktuell, " → ") if gewaehlt() else ""
	if not a.draw.is_connected(_pfeil_zeichnen):
		a.draw.connect(_pfeil_zeichnen)
	_knopf(z, "Plus", _texte.f("plus"), seite, plus_gesperrt(), plus)
	_bedarf_umbrechen(_knopf(z, "Bedarf", _texte.f("auf_bedarf"), Vector2(_texte.bedarf_breite, _texte.tipp_min),
			auf_bedarf_gesperrt(), auf_bedarf))
	z.fertig()
	var grund: String = grund_text()
	var satz: String = d.vorschau_zu.call(ziel()) if gewaehlt() and d.vorschau_zu.is_valid() else ""
	var vorschau: bool = not satz.is_empty()
	if not grund.is_empty():
		# Der Grund beginnt den Vorschau-Satz (Z2), damit das Feld mit beiden seine Höhe hält.
		_label(ab, "Grund", grund + " " + satz if vorschau else grund, _werte.groesse_klein, _werte.schrift)
	elif vorschau:
		_label(ab, "Vorschau", satz, _werte.groesse_klein, _werte.schrift_leise)
	if gewaehlt() and not _prognose_text.is_empty():
		_label(ab, "Prognose", _prognose_text, _werte.groesse_klein, _werte.schrift)
	ab.fertig()


# Vergrößerte Schrift (EO Regel 25): Braucht „Auf Bedarf“ deutlich mehr als `bedarf_breite`, bricht es zwischen den Wörtern
# um und ist nur so breit wie sein längstes Wort. So bleibt der Schiffszahl daneben Platz für ganze Wörter.
func _bedarf_umbrechen(b: Button) -> void:
	var schrift: Font = b.get_theme_font(&"font")
	var rand: float = b.get_theme_stylebox(&"normal").get_minimum_size().x
	var breite: Callable = func(text: String) -> float:
		return ceilf(schrift.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, _werte.groesse_satz).x) + rand
	var eng: bool = breite.call(b.text) > _texte.bedarf_breite * BEDARF_UEBERHANG
	b.autowrap_mode = TextServer.AUTOWRAP_WORD if eng else TextServer.AUTOWRAP_OFF
	if eng:
		for wort: String in b.text.split(" "):
			b.custom_minimum_size.x = maxf(b.custom_minimum_size.x, breite.call(wort) + BEDARF_LUFT)


# Text der gewählten Schiffszahl; [param pfeil] steht zwischen der geltenden und der gewählten Zahl.
func _wahl_text(aktuell: int, pfeil: String) -> String:
	return _texte.f("anzeige_wahl_eins" if ziel() == 1 else "anzeige_wahl",
			{"aktuell": aktuell, "ziel": ziel(), "pfeil": pfeil})


func _pfeil_zeichnen() -> void:
	pfeil_in(get_node_or_null(^"Felder/Inhalt/Feld/Zaehler/Anzeige") as Label, _werte.schrift)


## Zeichnet je einen Pfeil in der Farbe [param farbe] in jede Lücke [constant PFEIL_PLATZ] im Text von [param a]; nur in dessen
## `draw`. Ohne Lücke im Text ohne Wirkung.
static func pfeil_in(a: Label, farbe: Color) -> void:
	var von: int = a.text.find(PFEIL_PLATZ) if a != null else -1
	while von >= 0:
		var platz: Rect2 = a.get_character_bounds(von).merge(a.get_character_bounds(von + PFEIL_PLATZ.length() - 1))
		var rand: float = platz.size.x * PFEIL_RAND_ANTEIL
		var spitze: Vector2 = Vector2(platz.end.x - rand, platz.get_center().y)
		var arm: float = platz.size.x * PFEIL_ARM_ANTEIL
		a.draw_line(Vector2(platz.position.x + rand, spitze.y), spitze, farbe, PFEIL_STRICH, true)
		a.draw_polyline(PackedVector2Array([spitze + Vector2(-arm, -arm), spitze, spitze + Vector2(-arm, arm)]),
				farbe, PFEIL_STRICH, true)
		von = a.text.find(PFEIL_PLATZ, von + PFEIL_PLATZ.length())


func _knopf_beschriftung() -> String:
	var ersatz: String = _weg.knopf_text()
	if not ersatz.is_empty():
		return ersatz
	return _texte.f("setzen" if gewaehlt() or _d.takt_stufen.is_empty() else "takt_setzen")


func _knopf(ab: KnotenAbgleich, knoten: String, text: String, mindest: Vector2, gesperrt: bool,
		ruf: Callable) -> Button:
	var b: Button = ab.knopf(knoten, ruf)
	b.text = text
	b.custom_minimum_size = mindest
	b.disabled = gesperrt
	b.modulate.a = GESPERRT_ALPHA if gesperrt else 1.0
	b.add_theme_font_size_override(&"font_size", _werte.groesse_satz)
	return b


func _label(ab: KnotenAbgleich, knoten: String, text: String, groesse: int, farbe: Color) -> Label:
	var l: Label = ab.label(knoten)
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override(&"font_size", groesse)
	l.add_theme_color_override(&"font_color", farbe)
	return l
