## Web-Testszene des Gründungsblatts (Reederei-Identität Story 009, AC-1 bis AC-3). Route im Preset `Testbau`:
## `?szene=gruendungsblatt` (Parameter: `fall=bestehende_welt` (auch `abbrechen`) oder `fall=laden_gescheitert` für das Blatt mit „Abbrechen“, `bewegung=reduziert`,
## `plattform=web` für die echte Texteingabe über `WebPlattform`, Story 014).
## Die Szene baut Daten, Hausfarben und Unicode-Tabellen aus den echten Dateien (das Blatt selbst baut nichts), stellt
## eine neutrale Fläche als Platzhalter für die Karte und die Abdeckung (Petrol 82 %) hinter das Blatt und öffnet es.
## Konsolenzeilen (Frame-Protokoll, `ms` = Engine-Ticks, `frame` = Prozessbild):
## `GRUENDUNGSBLATT: OFFEN`, `EINGLEITEN ms=.. frames=..`, `TUPFEN <schluessel> bis_bild_ms=..`, `GRUEND <name> <farbe>`,
## `ABGLEITEN ms=.. frames=..`, `LAGE ...`, bei Fehlern `ENDE FEHLER <Grund>`.
extends Control

const WebGeruest: GDScript = preload("res://tests/web/testgeruest_web.gd")
const PFAD_REGELDATEN: String = "res://assets/data/regeldaten/regeldaten.json"
const PFAD_HAUSFARBEN: String = "res://assets/data/darstellung/hausfarben.json"
## Präfix der Konsolenzeilen.
const PRAEFIX: String = "GRUENDUNGSBLATT: "
## Pause zwischen „Wird gegründet …“ und dem Abgleiten (Ersatz für die Bestätigung des Spielstands), Sekunden.
const BESTAETIGUNG_SEKUNDEN: float = 0.6
## `name_max` der Testszene (Wert der Regeldaten des Namens; hier nur Anzeige und Zähler).
const NAME_MAX: int = 24

## Der Fall des Blatts; vor `add_child` setzbar (Tests).
var fall: GruendungsblattZustand.Fall = GruendungsblattZustand.Fall.LEER
## Reduzierte Bewegung; vor `add_child` setzbar (Tests).
var bewegung_reduziert: bool = false
## Port der Texteingabe (Story 014); vor `add_child` setzbar, `null` heißt Desktop.
var plattform: PlattformPort = null

var _blatt: Gruendungsblatt = null
var _zustand: GruendungsblattZustand = null
var _abdeckung: ColorRect = null
var _t0: int = 0
var _f0: int = 0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var suche: String = WebGeruest.startsuche
	var fall_parameter: String = WebGeruest.parameter(suche, "fall")
	if fall_parameter == "abbrechen" or fall_parameter == "bestehende_welt":
		fall = GruendungsblattZustand.Fall.BESTEHENDE_WELT
	elif fall_parameter == "laden_gescheitert":
		fall = GruendungsblattZustand.Fall.LADEN_GESCHEITERT
	if WebGeruest.parameter(suche, "bewegung") == "reduziert":
		bewegung_reduziert = true
	if plattform == null and WebGeruest.parameter(suche, "plattform") == "web" and OS.has_feature("web"):
		var bruecke: WebBruecke = WebBruecke.new()
		if bruecke.verfuegbar():
			plattform = WebPlattform.new(bruecke, _sichtbare_breite)
		print(PRAEFIX + "PLATTFORM " + ("web" if plattform != null else "fehlt"))
	if plattform != null:
		plattform.lage_geaendert.connect(_auf_lage_protokoll)
		plattform.texteingabe_geaendert.connect(_auf_text_protokoll)
		plattform.texteingabe_beendet.connect(_auf_beendet_protokoll)
	_zustand = _zustand_bauen()
	var texte: GruendungsblattTexte = GruendungsblattTexte.laden()
	if _zustand == null or texte == null:
		print(PRAEFIX + "ENDE FEHLER Daten oder Texte ungültig")
		return
	var karte: ColorRect = ColorRect.new()
	karte.color = Color("#3A5560")
	karte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	karte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(karte)
	_abdeckung = ColorRect.new()
	_abdeckung.color = Color(Color("#0C3440"), 0.82)
	_abdeckung.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_abdeckung.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_abdeckung)
	_blatt = load("res://src/anzeige/identitaet/gruendungsblatt.tscn").instantiate() as Gruendungsblatt
	_blatt.bewegung_reduziert = bewegung_reduziert
	_blatt.einrichten(_zustand, texte, plattform)
	_blatt.tupfen_gewaehlt.connect(_auf_tupfen)
	_blatt.gruenden_getippt.connect(_auf_gruenden)
	_blatt.eingeglitten.connect(_auf_eingeglitten)
	_blatt.abgeglitten.connect(_auf_abgeglitten)
	add_child(_blatt)
	_t0 = Time.get_ticks_msec()
	_f0 = Engine.get_process_frames()
	_blatt.oeffnen()
	print(PRAEFIX + "OFFEN fall=%s bewegung_reduziert=%s" % [GruendungsblattZustand.Fall.keys()[fall], bewegung_reduziert])


## Das Blatt (Tests); `null` vor `_ready`.
func blatt() -> Gruendungsblatt:
	return _blatt


## Der Zustand (Tests).
func zustand() -> GruendungsblattZustand:
	return _zustand


## Die Abdeckung (Tests).
func abdeckung() -> ColorRect:
	return _abdeckung


func _zustand_bauen() -> GruendungsblattZustand:
	var wurzel: Variant = JSON.parse_string(FileAccess.get_file_as_string(PFAD_REGELDATEN))
	if not (wurzel is Dictionary):
		return null
	var d: Dictionary = wurzel
	var welt: WeltLeser = WeltLeser.aus_abschnitt(d["welt"] as Dictionary)
	var haefen: Array[int] = []
	for h: int in welt.haefen():
		haefen.append(h)
	var pi: IdentitaetRegeldaten.Pruefung = IdentitaetRegeldaten.aus_abschnitt(d["identitaet"] as Dictionary, haefen)
	var tab: UnicodeTabellen.Pruefung = UnicodeNamen.laden(FileAccess.get_file_as_string(UnicodeNamen.PFAD_TABELLEN))
	if not pi.ok() or not tab.ok():
		return null
	var protokoll: Array[Verstoss] = []
	var leser: HausfarbenLeser = HausfarbenLeser.aus_text(FileAccess.get_file_as_string(PFAD_HAUSFARBEN), protokoll)
	var ki: PackedStringArray = Namensregeln.ki_vergleichsformen([], tab.tabellen)
	var daten: IdentitaetGruendungsdaten = IdentitaetGruendungsdaten.bauen(pi.regeldaten, welt, leser, NAME_MAX, ki)
	var texte: GruendungsblattTexte = GruendungsblattTexte.laden()
	if texte == null:
		return null
	return GruendungsblattZustand.new(daten, texte, tab.tabellen, fall)


func _auf_eingeglitten() -> void:
	_messung_ausgeben("EINGLEITEN")
	var l: Dictionary = _blatt.lage()
	var tupfen: Array = l["tupfen"]
	print(PRAEFIX + "LAGE viewport=%s blatt=%s knopf=%s spalten=%d tupfen_erster=%s tupfen_letzter=%s" % [
		get_viewport_rect().size, l["blatt"], l["knopf"], l["spalten"], tupfen[0], tupfen[tupfen.size() - 1]])


func _auf_tupfen(schluessel: StringName) -> void:
	# Headless zeichnet nichts: `frame_post_draw` käme nie, und der Lambda-Anschluss am RenderingServer-Singleton bliebe
	# beim Beenden hängen (Absturz in "Run dispose test resources", Signal 11).
	if DisplayServer.get_name() == "headless":
		return
	var start: int = Time.get_ticks_usec()
	RenderingServer.frame_post_draw.connect(func() -> void:
		print(PRAEFIX + "TUPFEN %s bis_bild_ms=%.1f" % [schluessel, (Time.get_ticks_usec() - start) / 1000.0]),
		CONNECT_ONE_SHOT)


func _auf_gruenden(parameter: GruendungsblattZustand.Parameter) -> void:
	print(PRAEFIX + "GRUEND %s %s" % [parameter.name, parameter.hausfarbe])
	await get_tree().create_timer(BESTAETIGUNG_SEKUNDEN).timeout
	_t0 = Time.get_ticks_msec()
	_f0 = Engine.get_process_frames()
	_blatt.abgleiten(_abdeckung)


func _auf_abgeglitten() -> void:
	_messung_ausgeben("ABGLEITEN")


# Gibt die Messung des Tweens aus (Start bei Tween-Start, Ende bei finished); `wenige_bilder=ja` warnt vor einem Lauf mit
# höchstens 3 Bildern, dessen Dauer nichts über das Gleiten sagt.
func _messung_ausgeben(name: String) -> void:
	var m: Dictionary = _blatt.gleit_messung()
	if m.is_empty():
		print(PRAEFIX + name + " sofort")
		return
	print(PRAEFIX + "%s ms=%d soll_ms=%d frames=%d wenige_bilder=%s" % [name, m["ms"], m["soll_ms"], m["frames"],
			"ja" if m["wenige_bilder"] else "nein"])


func _sichtbare_breite() -> float:
	return get_viewport().get_visible_rect().size.x


func _auf_lage_protokoll(l: PlattformLage) -> void:
	print(PRAEFIX + "PLATTFORM_LAGE tastatur=%s" % l.tastatur_hoehe)
	call_deferred("_lage_melden_spaet")


func _lage_melden_spaet() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var l: Dictionary = _blatt.lage()
	print(PRAEFIX + "LAGE_NACH viewport=%s blatt=%s knopf=%s spalten=%d" % [get_viewport_rect().size, l["blatt"], l["knopf"], l["spalten"]])


func _auf_text_protokoll(text: String) -> void:
	print(PRAEFIX + "TEXT " + text)


func _auf_beendet_protokoll(grund: StringName) -> void:
	print(PRAEFIX + "BEENDET " + String(grund))
