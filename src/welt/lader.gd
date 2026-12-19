## Lader der Regeldaten (ADR-0004 Abschnitt 5). Nimmt Dateiinhalte als Text, kein Dateizugriff.
## Dieser Stand: Stufe 1 (Abdruck je Abschnitt), Stufe 2 im Abschnitt `welt` bis `distanz_tabelle`
## (`tabelle_leer`, `feld_fehlt`, `nicht_ganzzahlig`, `bereich`, `kennung`, `verweis`,
## `region_ohne_hafen`, `distanz_tabelle`) und die Klasse B von Brennpunkte und Maßnahmen (Stufen 4 und 5).
## Stufe 2 meldet den ersten Verstoß in der Reihenfolge der Weltdaten Regel 13. Die Darstellung (Stufe 6)
## liest `Darstellung.aus_text` außerhalb des Laders. Die Dateireihenfolge ist bedeutungslos: `WeltLeser`
## sortiert beim Bau.
class_name RegeldatenLader
extends RefCounted

const _STUFE_ABDRUCK: int = 1
const _STUFE_INHALT: int = 2
const _STUFE_VORGABEN: int = 4
const _STUFE_STELLSCHRAUBEN: int = 5
const _VORGABEN: StringName = &"vorgaben"
const _STELLSCHRAUBEN: StringName = &"stellschrauben"
const _WELT: StringName = &"welt"
const _VERSION_FELD: String = "regeldaten_version"
## Listenschlüssel des Abschnitts `welt` und Schema-Eintrag je Liste, in der Reihenfolge der Datei.
const _WELT_LISTEN: Array = [
	["regionen", &"region"],
	["haefen", &"hafen"],
	["distanzen", &"distanz"],
	["schiffsklassen", &"schiffsklasse"],
]
## Felder, deren Wert eine Ganzzahl nach der Grammatik sein muss.
const _ZAHLARTEN: Array[StringName] = [
	WeltSchema.ART_KENNUNG, WeltSchema.ART_VERWEIS, WeltSchema.ART_ZAHL, WeltSchema.ART_GELD,
]


## Höchstzahl gleichzeitiger Engpässe aus Klasse A; Bezug der Invariante `brennpunkt_max` <= `engpass_max`.
var engpass_max: int = EngpassRegeldaten.ENGPASS_MAX
## Vorgabe von `horizont_s` der Prognose in Sekunden; Bezug der Prüfung 1 von Ereignisse (INV-2, Stufe 3).
var horizont_vorgabe_s: int = WeltSchema.HORIZONT_S_VORGABE

# `vorlauf_s` des geprüften Abschnitts `ereignisse`; 0, wenn das Bündel ihn nicht trägt.
var _vorlauf_s: int = 0


## Lädt die Regeldaten aus dem Text von `regeldaten.json` und prüft die Klasse B von Brennpunkte und
## Maßnahmen (Stufen 4 und 5, ADR-0004 Abschnitt 5). Sind Vorgaben und Stellschrauben beide leer, bleibt die
## Klasse B ungelesen (`brennpunkte_regeln` null). Verletzen die Vorgaben eine Bedingung, ist das ein Verstoß
## der Stufe 4 und die Regeldaten sind ungültig. Verletzt nur die aktive Datei eine, bleibt sie ungelesen: Die
## Vorgaben gelten, `protokoll` erhält einen Eintrag der Stufe 5, und der Start gelingt. Die Darstellung (Stufe 6) liest
## `Darstellung.aus_text` außerhalb des Laders; `_darstellung_roh` bleibt ungenutzt.
func laden(regeldaten_roh: String, vorgaben_roh: String, stellschrauben_roh: String,
		_darstellung_roh: String) -> LadeBefund:
	var befund: LadeBefund = LadeBefund.new()
	_vorlauf_s = 0
	var buendel: Variant = JSON.parse_string(regeldaten_roh)
	if typeof(buendel) != TYPE_DICTIONARY:
		befund.verstoss_a = Verstoss.neu(_STUFE_ABDRUCK, Verstoss.ART_FORMAT)
		return befund
	var b: Dictionary = buendel as Dictionary
	befund.verstoss_a = _stufe_1(b)
	if befund.verstoss_a != null:
		return befund
	befund.verstoss_a = _stufe_2(b, befund.protokoll)
	if befund.verstoss_a != null:
		return befund
	var fach: Dictionary = {}
	befund.verstoss_a = _fachsysteme(b, fach)
	if befund.verstoss_a != null:
		return befund
	var ereignisse: EreignisRegeln = null
	var phasen: Dictionary = {}
	if b.get(String(EreignisRegelnPruefung.ABSCHNITT)) is Dictionary:
		var gelesen: Dictionary = EreignisRegelnPruefung.lesen(b[String(EreignisRegelnPruefung.ABSCHNITT)] as Dictionary)
		_vorlauf_s = (gelesen["kopf"] as Dictionary)[&"vorlauf_s"]
		ereignisse = EreignisRegeln.new(gelesen)
		phasen = EreignisRegelnPruefung.phasen(b[String(EreignisRegelnPruefung.ABSCHNITT)] as Dictionary)
	if vorgaben_roh != "" or stellschrauben_roh != "":
		_klasse_b(befund, vorgaben_roh, stellschrauben_roh)
		if befund.verstoss_a != null:
			return befund
	var version: GanzzahlErgebnis = Ganzzahl.lesen(b.get(_VERSION_FELD))
	befund.ereignis_regeln = ereignisse
	befund.schiffe_regeldaten = fach.get(SchiffeRegeldaten.ABSCHNITT)
	befund.engpass_regeldaten = fach.get(EngpassRegeldaten.ABSCHNITT)
	befund.fracht_regeln = fach.get(FrachtRegeln.ABSCHNITT)
	befund.liniennetz_regeldaten = fach.get(LiniennetzRegeldaten.ABSCHNITT)
	befund.wirtschaft_regeldaten = fach.get(WirtschaftRegeldaten.ABSCHNITT)
	befund.identitaet_regeldaten = fach.get(IdentitaetRegeldaten.ABSCHNITT)
	befund.regeln = Regeldaten.new(version.wert, WeltLeser.aus_abschnitt(b[_WELT] as Dictionary), phasen)
	return befund


# Stufe 2 der Fachsystem-Abschnitte in fester Reihenfolge: schiffe, engpass, fracht, liniennetz, wirtschaft
# (Story 030). Ein Abschnitt, den das Bündel nicht trägt, bleibt ungelesen. Die geprüften Objekte kommen
# unter dem Abschnittsschlüssel in `fertig`. Erster Verstoß: Klasse A mit Abschnitt und Wertname.
func _fachsysteme(b: Dictionary, fertig: Dictionary) -> Verstoss:
	var welt: Dictionary = b[_WELT] as Dictionary
	var kapazitaeten: Array[int] = []
	for roh: Variant in welt["schiffsklassen"] as Array:
		kapazitaeten.append(Ganzzahl.lesen((roh as Dictionary)["kapazitaet"]).wert)
	var haefen: Array[int] = []
	for roh: Variant in welt["haefen"] as Array:
		haefen.append(Ganzzahl.lesen((roh as Dictionary)["id"]).wert)
	var kap_max: int = 0
	var kap_min: int = 0
	if not kapazitaeten.is_empty():
		kap_max = kapazitaeten[0]
		kap_min = kapazitaeten[0]
		for k: int in kapazitaeten:
			kap_max = maxi(kap_max, k)
			kap_min = mini(kap_min, k)
	var schiffe: Dictionary = _abschnitt(b, SchiffeRegeldaten.ABSCHNITT)
	var engpass: Dictionary = _abschnitt(b, EngpassRegeldaten.ABSCHNITT)
	if not schiffe.is_empty():
		var ps: SchiffeRegeldaten.Pruefung = SchiffeRegeldaten.aus_abschnitt(schiffe)
		if not ps.ok():
			return _fach_verstoss(SchiffeRegeldaten.ABSCHNITT, ps.fehler, schiffe)
		fertig[SchiffeRegeldaten.ABSCHNITT] = ps.regeldaten
	if not engpass.is_empty():
		var sr: SchiffeRegeldaten = fertig.get(SchiffeRegeldaten.ABSCHNITT)
		if sr == null:
			return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_FELD_FEHLT, EngpassRegeldaten.ABSCHNITT,
					SchiffeRegeldaten.ABSCHNITT)
		var pe: EngpassRegeldaten.Pruefung = EngpassRegeldaten.aus_abschnitt(engpass, sr.grund_s, sr.je_teu_s,
				kap_max, kap_min)
		if not pe.ok():
			return _fach_verstoss(EngpassRegeldaten.ABSCHNITT, pe.fehler, engpass)
		fertig[EngpassRegeldaten.ABSCHNITT] = pe.regeldaten
	var fracht: Dictionary = _abschnitt(b, FrachtRegeln.ABSCHNITT)
	if not fracht.is_empty():
		var pf: FrachtRegeln.Pruefung = FrachtRegeln.aus_abschnitt(fracht, haefen)
		if not pf.ok():
			return _fach_verstoss(FrachtRegeln.ABSCHNITT, pf.fehler, fracht)
		fertig[FrachtRegeln.ABSCHNITT] = pf.regeldaten
	var liniennetz: Dictionary = _abschnitt(b, LiniennetzRegeldaten.ABSCHNITT)
	if not liniennetz.is_empty():
		var pl: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.aus_abschnitt(liniennetz)
		if not pl.ok():
			return _fach_verstoss(LiniennetzRegeldaten.ABSCHNITT, pl.fehler, liniennetz)
		fertig[LiniennetzRegeldaten.ABSCHNITT] = pl.regeldaten
	var wirtschaft: Dictionary = _abschnitt(b, WirtschaftRegeldaten.ABSCHNITT)
	if not wirtschaft.is_empty():
		var pw: WirtschaftRegeldaten.Pruefung = WirtschaftRegeldaten.aus_abschnitt(wirtschaft)
		if not pw.ok():
			return _fach_verstoss(WirtschaftRegeldaten.ABSCHNITT, pw.fehler, wirtschaft)
		fertig[WirtschaftRegeldaten.ABSCHNITT] = pw.regeldaten
	var identitaet: Dictionary = _abschnitt(b, IdentitaetRegeldaten.ABSCHNITT)
	if not identitaet.is_empty():
		var pi: IdentitaetRegeldaten.Pruefung = IdentitaetRegeldaten.aus_abschnitt(identitaet, haefen)
		if not pi.ok():
			return Verstoss.neu(_STUFE_INHALT, pi.art, IdentitaetRegeldaten.ABSCHNITT, pi.fehler[0],
					String(pi.fehler[0]))
		fertig[IdentitaetRegeldaten.ABSCHNITT] = pi.regeldaten
	return null


# Abschnitt des Bündels oder ein leeres Dictionary, wenn er fehlt.
func _abschnitt(b: Dictionary, name: StringName) -> Dictionary:
	var roh: Variant = b.get(String(name))
	return roh as Dictionary if roh is Dictionary else {}


# Verstoß der Klasse A für den ersten Fehlernamen. Art: fehlender Wert `feld_fehlt`, nicht lesbarer Wert
# `nicht_ganzzahlig` bzw. `bereich`, sonst `bereich` (auch für Kreuzprüfungen und Namen wie `startwerte.7`).
func _fach_verstoss(name: StringName, fehler: Array[StringName], abschnitt: Dictionary) -> Verstoss:
	var feld: StringName = fehler[0]
	var art: StringName = Verstoss.ART_BEREICH
	if abschnitt.has(String(feld)):
		var g: GanzzahlErgebnis = Ganzzahl.lesen(abschnitt[String(feld)])
		if not g.ok and abschnitt[String(feld)] is String:
			art = _grammatik_art(g)
	elif not String(feld).contains("."):
		art = Verstoss.ART_FELD_FEHLT
	var alle: PackedStringArray = PackedStringArray()
	for f: StringName in fehler:
		alle.append(String(f))
	return Verstoss.neu(_STUFE_INHALT, art, name, feld, ",".join(alle))


# Stufen 4 und 5 für Brennpunkte und Maßnahmen. Setzt `verstoss_a` (Vorgaben) oder `protokoll` (aktive Datei).
func _klasse_b(befund: LadeBefund, vorgaben_roh: String, stellschrauben_roh: String) -> void:
	var vorgaben: Dictionary = {}
	var v: Verstoss = _brennpunkte_pruefen(vorgaben_roh, _STUFE_VORGABEN, _VORGABEN, vorgaben)
	if v != null:
		befund.verstoss_a = v
		return
	var aktiv: Dictionary = {}
	if stellschrauben_roh != "":
		var a: Verstoss = _brennpunkte_pruefen(stellschrauben_roh, _STUFE_STELLSCHRAUBEN, _STELLSCHRAUBEN, aktiv)
		if a != null:
			befund.protokoll.append(a)
			aktiv = vorgaben
	else:
		aktiv = vorgaben
	befund.brennpunkte_regeln = BrennpunkteRegeln.new(
		aktiv["brennpunkt_max"], aktiv["massnahmen_je_brennpunkt"], aktiv["frachtberg_pm"],
		aktiv["leer_schwelle_pm"], aktiv["leer_min_schiffe"])


# Prüft einen Text der Klasse B: Format, Felder, Grammatik, Bereiche, dann die Invarianten gegen Klasse A.
# Bei Erfolg liefert die Funktion null und füllt `werte` mit Name -> int. Sonst den ersten Verstoß.
func _brennpunkte_pruefen(roh: String, stufe: int, abschnitt: StringName, werte: Dictionary) -> Verstoss:
	var daten: Variant = JSON.parse_string(roh)
	if typeof(daten) != TYPE_DICTIONARY:
		return Verstoss.neu(stufe, Verstoss.ART_FORMAT, abschnitt)
	var d: Dictionary = daten as Dictionary
	var felder: Dictionary = WeltSchema.BRENNPUNKTE_STELLSCHRAUBEN
	for name: StringName in felder.keys():
		if not d.has(String(name)):
			return Verstoss.neu(stufe, Verstoss.ART_FELD_FEHLT, abschnitt, name)
	for name: StringName in felder.keys():
		var z: GanzzahlErgebnis = Ganzzahl.lesen(d[String(name)])
		if not z.ok:
			return Verstoss.neu(stufe, _grammatik_art(z), abschnitt, name)
		werte[name] = z.wert
	var v: Verstoss = _stellschrauben_bereiche_pruefen(werte, stufe, abschnitt)
	if v != null:
		return v
	return _invarianten_pruefen(d, werte, stufe, abschnitt)


# Art des Verstoßes für eine misslungene Ganzzahl: Überlauf aus int64 ist `bereich`, sonst `nicht_ganzzahlig`.
func _grammatik_art(z: GanzzahlErgebnis) -> StringName:
	return Verstoss.ART_BEREICH if z.art == &"bereich" else Verstoss.ART_NICHT_GANZZAHLIG


# Bereiche je Feld nach `WeltSchema.BRENNPUNKTE_STELLSCHRAUBEN`; `werte` ist vollständig gelesen.
func _stellschrauben_bereiche_pruefen(werte: Dictionary, stufe: int, abschnitt: StringName) -> Verstoss:
	var felder: Dictionary = WeltSchema.BRENNPUNKTE_STELLSCHRAUBEN
	for name: StringName in felder.keys():
		var def: Dictionary = felder[name] as Dictionary
		var wert: int = werte[name]
		var zu_klein: bool = wert < (def[WeltSchema.MIN] as int)
		var zu_gross: bool = def.has(WeltSchema.MAX) and wert > (def[WeltSchema.MAX] as int)
		if zu_klein or zu_gross:
			return Verstoss.neu(stufe, Verstoss.ART_BEREICH, abschnitt, name, "%s=%d" % [name, wert])
	return null


# Querbedingungen: `brennpunkt_max` <= `engpass_max`, `frachtberg_pm` <= 2000, dann INV-2 von Ereignisse.
func _invarianten_pruefen(d: Dictionary, werte: Dictionary, stufe: int, abschnitt: StringName) -> Verstoss:
	if (werte[&"brennpunkt_max"] as int) > engpass_max:
		return Verstoss.neu(stufe, Verstoss.ART_INVARIANTE, abschnitt, WeltSchema.INV_BRENNPUNKT_MAX,
				"brennpunkt_max=%d engpass_max=%d" % [werte[&"brennpunkt_max"], engpass_max])
	if (werte[&"frachtberg_pm"] as int) > WeltSchema.FRACHTBERG_PM_MAX:
		return Verstoss.neu(stufe, Verstoss.ART_INVARIANTE, abschnitt, WeltSchema.INV_FRACHTBERG_PM,
				"frachtberg_pm=%d" % [werte[&"frachtberg_pm"]])
	# INV-2: `horizont_s` ist optional in der Klasse-B-Datei; `vorlauf_s` von Ereignisse muss größer sein.
	if _vorlauf_s > 0 and d.has("horizont_s"):
		var h: GanzzahlErgebnis = Ganzzahl.lesen(d["horizont_s"])
		if not h.ok:
			return Verstoss.neu(stufe, _grammatik_art(h), abschnitt, &"horizont_s")
		if _vorlauf_s <= h.wert:
			return Verstoss.neu(stufe, Verstoss.ART_INVARIANTE, abschnitt, WeltSchema.INV_VORLAUF,
					"vorlauf_s=%d horizont_s=%d" % [_vorlauf_s, h.wert])
	return null


# Stufe 1: Abdruck je Abschnitt, Schlüssel in Byte-Reihenfolge. `welt` ist Pflicht.
func _stufe_1(buendel: Dictionary) -> Verstoss:
	var schluessel: Array[String] = []
	for k: Variant in buendel.keys():
		if k is String and k != _VERSION_FELD and buendel[k] is Dictionary:
			schluessel.append(k as String)
	if not schluessel.has(String(_WELT)):
		schluessel.append(String(_WELT))
	schluessel.sort_custom(_bytes_kleiner)
	for name: String in schluessel:
		var abschnitt: Variant = buendel.get(name)
		var soll: String = ""
		if abschnitt is Dictionary:
			soll = Abdruck.rechnen(abschnitt as Dictionary)
		var ist: Variant = (abschnitt as Dictionary).get("abdruck") if abschnitt is Dictionary else null
		if soll == "" or typeof(ist) != TYPE_STRING or ist != soll:
			return Verstoss.neu(_STUFE_ABDRUCK, Verstoss.ART_ABDRUCK, StringName(name), &"abdruck")
	return null


# Stufe 2: Inhalt. Erweiterungspunkt: weitere Abschnitte kommen mit den Stories ihrer Systeme.
func _stufe_2(buendel: Dictionary, protokoll: Array[Verstoss]) -> Verstoss:
	var version: GanzzahlErgebnis = Ganzzahl.lesen(buendel.get(_VERSION_FELD))
	if not buendel.has(_VERSION_FELD):
		return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_FELD_FEHLT, &"", StringName(_VERSION_FELD))
	if not version.ok:
		# Überlauf aus int64 ist `bereich`, jeder Grammatikverstoß `nicht_ganzzahlig` (ADR-0004 Abschnitt 2).
		var art: StringName = Verstoss.ART_BEREICH if version.art == &"bereich" else Verstoss.ART_NICHT_GANZZAHLIG
		return Verstoss.neu(_STUFE_INHALT, art, &"", StringName(_VERSION_FELD))
	var v: Verstoss = _pruefe_welt(buendel[_WELT] as Dictionary)
	if v == null and buendel.get(String(EreignisRegelnPruefung.ABSCHNITT)) is Dictionary:
		var haefen: Array = (buendel[_WELT] as Dictionary)["haefen"] as Array
		v = EreignisRegelnPruefung.pruefen(buendel[String(EreignisRegelnPruefung.ABSCHNITT)] as Dictionary,
				horizont_vorgabe_s, haefen.size(), protokoll)
	return v


# Abschnitt `welt` in der Reihenfolge der Regel 13.
func _pruefe_welt(welt: Dictionary) -> Verstoss:
	var v: Verstoss = _tabellen_pruefen(welt)
	if v == null:
		v = _felder_pruefen(welt)
	if v == null:
		v = _zahlen_pruefen(welt)
	if v == null:
		v = _bereiche_pruefen(welt)
	if v == null:
		v = _kennungen_pruefen(welt)
	if v == null:
		v = _verweise_pruefen(welt)
	if v == null:
		v = _regionen_ohne_hafen_pruefen(welt)
	if v == null:
		v = _distanztabelle_pruefen(welt)
	return v


func _tabellen_pruefen(welt: Dictionary) -> Verstoss:
	for paar: Array in _WELT_LISTEN:
		var liste: Variant = welt.get(paar[0])
		if not (liste is Array) or (liste as Array).is_empty():
			return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_TABELLE_LEER, _WELT, StringName(paar[0]))
	return null


func _felder_pruefen(welt: Dictionary) -> Verstoss:
	for paar: Array in _WELT_LISTEN:
		var felder: Dictionary = WeltSchema.EINTRAEGE[paar[1]]
		for roh: Variant in welt[paar[0]] as Array:
			var eintrag: Dictionary = roh as Dictionary if roh is Dictionary else {}
			for name: StringName in felder.keys():
				if not eintrag.has(String(name)):
					return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_FELD_FEHLT, _WELT, name, _kennung(paar[1], eintrag))
	return null


func _zahlen_pruefen(welt: Dictionary) -> Verstoss:
	for paar: Array in _WELT_LISTEN:
		var felder: Dictionary = WeltSchema.EINTRAEGE[paar[1]]
		for roh: Variant in welt[paar[0]] as Array:
			var eintrag: Dictionary = roh as Dictionary
			for name: StringName in felder.keys():
				if not _ZAHLARTEN.has((felder[name] as Dictionary)[WeltSchema.ART]):
					continue
				# Überlauf (`bereich`) gehört zu Story 009; hier zählt nur die Grammatik.
				if Ganzzahl.lesen(eintrag[String(name)]).art == &"nicht_ganzzahlig":
					return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_NICHT_GANZZAHLIG, _WELT, name, _kennung(paar[1], eintrag))
	return null


# Bereich: jedes Zahlenfeld mit `min`/`max` im Schema, `kennung`/`verweis`/`geld` nur auf int64-Überlauf.
# Kein Klemmen, kein Ersatzwert. Der Befund trägt keine Kennung (GDD Regel 13).
func _bereiche_pruefen(welt: Dictionary) -> Verstoss:
	for paar: Array in _WELT_LISTEN:
		var felder: Dictionary = WeltSchema.EINTRAEGE[paar[1]]
		for roh: Variant in welt[paar[0]] as Array:
			var eintrag: Dictionary = roh as Dictionary
			for name: StringName in felder.keys():
				var def: Dictionary = felder[name] as Dictionary
				if not _ZAHLARTEN.has(def[WeltSchema.ART]):
					continue
				var z: GanzzahlErgebnis = Ganzzahl.lesen(eintrag[String(name)])
				var ausserhalb: bool = not z.ok
				if z.ok and def.has(WeltSchema.MIN):
					ausserhalb = z.wert < (def[WeltSchema.MIN] as int) or z.wert > (def[WeltSchema.MAX] as int)
				if ausserhalb:
					return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_BEREICH, _WELT, name)
	return null


# Kennung: Wert ab 1 und je Liste einmalig. Gemeldet wird der zweite Eintrag mit gleicher Kennung.
func _kennungen_pruefen(welt: Dictionary) -> Verstoss:
	for paar: Array in _WELT_LISTEN:
		if paar[1] == &"distanz":
			continue
		var gesehen: Dictionary = {}
		for roh: Variant in welt[paar[0]] as Array:
			var eintrag: Dictionary = roh as Dictionary
			var id: int = Ganzzahl.lesen(eintrag["id"]).wert
			if id < 1 or gesehen.has(id):
				return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_KENNUNG, _WELT, &"id", _kennung(paar[1], eintrag))
			gesehen[id] = true
	return null


# Verweis: `region_id` muss eine Region, `hafen_a` und `hafen_b` müssen einen Hafen treffen.
func _verweise_pruefen(welt: Dictionary) -> Verstoss:
	var regionen: Dictionary = _kennungen_von(welt["regionen"] as Array)
	var haefen: Dictionary = _kennungen_von(welt["haefen"] as Array)
	var ziele: Array = [
		["haefen", &"hafen", &"region_id", regionen],
		["distanzen", &"distanz", &"hafen_a", haefen],
		["distanzen", &"distanz", &"hafen_b", haefen],
	]
	for ziel: Array in ziele:
		for roh: Variant in welt[ziel[0]] as Array:
			var eintrag: Dictionary = roh as Dictionary
			var wert: int = Ganzzahl.lesen(eintrag[String(ziel[2])]).wert
			if not (ziel[3] as Dictionary).has(wert):
				return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_VERWEIS, _WELT, ziel[2], _kennung(ziel[1], eintrag))
	return null


# Region ohne Hafen: jede Region muss von mindestens einem Hafen per `region_id` getroffen werden.
# Gemeldet wird die kleinste Kennung ohne Hafen (Feld `id`, Kennung der Region).
func _regionen_ohne_hafen_pruefen(welt: Dictionary) -> Verstoss:
	var belegt: Dictionary = {}
	for roh: Variant in welt["haefen"] as Array:
		belegt[Ganzzahl.lesen((roh as Dictionary)["region_id"]).wert] = true
	var ohne: Array[int] = []
	for id: int in _kennungen_von(welt["regionen"] as Array).keys():
		if not belegt.has(id):
			ohne.append(id)
	if ohne.is_empty():
		return null
	ohne.sort()
	return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_REGION_OHNE_HAFEN, _WELT, &"id", str(ohne[0]))


# Distanztabelle: je Zeile `hafen_a` < `hafen_b`, kein Paar doppelt, alle n(n-1)/2 Paare vorhanden.
# Zeilen werden in Dateireihenfolge geprüft (erste fehlerhafte Zeile), fehlende Paare aufsteigend.
# Die Dreiecksregel und das Toleranzband laufen nicht auf dem Gerät (GDD Edge Cases).
func _distanztabelle_pruefen(welt: Dictionary) -> Verstoss:
	var gesehen: Dictionary = {}
	for roh: Variant in welt["distanzen"] as Array:
		var eintrag: Dictionary = roh as Dictionary
		var a: int = Ganzzahl.lesen(eintrag["hafen_a"]).wert
		var b: int = Ganzzahl.lesen(eintrag["hafen_b"]).wert
		if a >= b or gesehen.has(Vector2i(a, b)):
			return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_DISTANZ_TABELLE, _WELT, &"hafen_a", _kennung(&"distanz", eintrag))
		gesehen[Vector2i(a, b)] = true
	var ids: Array = _kennungen_von(welt["haefen"] as Array).keys()
	ids.sort()
	for i: int in ids.size():
		for j: int in range(i + 1, ids.size()):
			if not gesehen.has(Vector2i(ids[i] as int, ids[j] as int)):
				return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_DISTANZ_TABELLE, _WELT, &"distanzen", "%d:%d" % [ids[i], ids[j]])
	return null


func _kennungen_von(liste: Array) -> Dictionary:
	var ergebnis: Dictionary = {}
	for roh: Variant in liste:
		ergebnis[Ganzzahl.lesen((roh as Dictionary)["id"]).wert] = true
	return ergebnis


# Kennung des Eintrags als Text; eine Distanz trägt das Paar `a:b`.
func _kennung(eintragsart: StringName, eintrag: Dictionary) -> String:
	if eintragsart == &"distanz":
		return "%s:%s" % [str(eintrag.get("hafen_a", "")), str(eintrag.get("hafen_b", ""))]
	return str(eintrag.get("id", ""))


static func _bytes_kleiner(a: String, b: String) -> bool:
	return WertbaumKodierer.bytes_kleiner(a.to_utf8_buffer(), b.to_utf8_buffer())
