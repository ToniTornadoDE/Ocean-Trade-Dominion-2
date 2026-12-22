## Ladeprüfung des Abschnitts `ereignisse` (Ereignisse GDD, Startliste „Prüfung beim Laden“, Prüfungen 1 bis 7;
## ADR-0004 Abschnitt 5). Meldet den ersten Verstoß mit Prüfnummer und korrigiert keinen Wert.
## Reihenfolge: erst Felder, Grammatik und int64-Bereich (Stufe 2, Arten `feld_fehlt`, `nicht_ganzzahlig`, `bereich`),
## dann die Prüfungen 1 bis 6 in der Reihenfolge ihrer Nummer. Prüfung 7 ist nur eine Warnung.
class_name EreignisRegelnPruefung
extends RefCounted

## Name des Abschnitts im Bündel.
const ABSCHNITT: StringName = &"ereignisse"
const _STUFE_INHALT: int = 2
const _STUFE_QUER: int = 3
const _VORLAUF_MAX: int = 604800
const _F_GRENZE_MIN: int = 250
const _F_GRENZE_MAX: int = 3000
const _F_MITTE: int = 1000
const _F_SCHRITT_MAX: int = 500
const _D_SCHRITT_MIN: int = 3600
const _D_SCHRITT_MAX: int = 86400
const _D_MIN_UNTEN: int = 86400
const _D_MAX_OBEN: int = 604800
const _G_MAX: int = 2147483648
const _TAKT_MIN: int = 21600
const _TAKT_MAX: int = 259200
const _STREU_MAX: int = 900


## Prüft `abschnitt` und liefert den ersten Verstoß, sonst `null`. `horizont_s` ist die Vorgabe der Klasse B,
## `hafen_zahl` die Zahl der Häfen der Weltdaten. Prüfung 7 (Warnung) hängt `warnungen` einen Eintrag an.
static func pruefen(abschnitt: Dictionary, horizont_s: int, hafen_zahl: int, warnungen: Array[Verstoss]) -> Verstoss:
	var v: Verstoss = _felder_pruefen(abschnitt)
	if v != null:
		return v
	v = _arten_pruefen(abschnitt)
	if v != null:
		return v
	v = _kommandoarten_pruefen(abschnitt)
	if v != null:
		return v
	var g: Dictionary = lesen(abschnitt)
	var kopf: Dictionary = g["kopf"] as Dictionary
	var anlaesse: Array = g["anlaesse"] as Array
	v = _pruefung_1(kopf, horizont_s)
	if v == null:
		v = _pruefung_2(anlaesse)
	if v == null:
		v = _pruefung_3(anlaesse)
	if v == null:
		v = _pruefung_4(anlaesse)
	if v == null:
		v = _pruefung_5(kopf)
	if v == null:
		v = _pruefung_6(kopf, hafen_zahl)
	if v == null:
		_pruefung_7(anlaesse, warnungen)
	return v


## Liest einen geprüften Abschnitt: `{"kopf": {Name: int}, "anlaesse": [Dictionary], "arten": {Name: ID},
## "kommandoarten": {Name: Nummer}}`. Nur nach bestandener
## Feldprüfung aufrufen; die Anlässe stehen in Dateireihenfolge.
static func lesen(abschnitt: Dictionary) -> Dictionary:
	var kopf: Dictionary = {}
	for name: StringName in WeltSchema.EREIGNISSE_KOPF.keys():
		kopf[name] = Ganzzahl.lesen(abschnitt[String(name)]).wert
	var anlaesse: Array = []
	for roh: Variant in abschnitt[String(WeltSchema.EREIGNISSE_ANLASS_LISTE)] as Array:
		var eintrag: Dictionary = roh as Dictionary
		var a: Dictionary = {}
		for name: StringName in WeltSchema.EREIGNISSE_ANLASS.keys():
			var def: Dictionary = WeltSchema.EREIGNISSE_ANLASS[name] as Dictionary
			if def[WeltSchema.ART] == WeltSchema.ART_ZAHL:
				a[String(name)] = Ganzzahl.lesen(eintrag[String(name)]).wert
			else:
				a[String(name)] = eintrag[String(name)]
		anlaesse.append(a)
	var arten: Dictionary = {}
	var liste: Variant = abschnitt.get(String(WeltSchema.EREIGNISSE_ARTEN_LISTE))
	if liste is Array:
		for roh_art: Variant in liste as Array:
			var art: Dictionary = roh_art as Dictionary
			arten[StringName(str(art["name"]))] = Ganzzahl.lesen(art["id"]).wert
	var kommandoarten: Dictionary = {}
	var kliste: Variant = abschnitt.get(String(WeltSchema.EREIGNISSE_KOMMANDO_LISTE))
	if kliste is Array:
		for roh_k: Variant in kliste as Array:
			var k: Dictionary = roh_k as Dictionary
			kommandoarten[StringName(str(k["name"]))] = Ganzzahl.lesen(k["nummer"]).wert
	return {"kopf": kopf, "anlaesse": anlaesse, "arten": arten, "kommandoarten": kommandoarten}


## Phase je Ereignisart aus einem geprüften Abschnitt: Name als [StringName] auf Phase. Leer ohne Liste `ereignisarten`.
## Nur nach bestandener Prüfung aufrufen.
static func phasen(abschnitt: Dictionary) -> Dictionary:
	var ergebnis: Dictionary = {}
	var liste: Variant = abschnitt.get(String(WeltSchema.EREIGNISSE_ARTEN_LISTE))
	if not (liste is Array):
		return ergebnis
	for roh: Variant in liste as Array:
		var eintrag: Dictionary = roh as Dictionary
		ergebnis[StringName(str(eintrag["name"]))] = Ganzzahl.lesen(eintrag["phase"]).wert
	return ergebnis


# Liste `ereignisarten` (ADR-0005 Abschnitt 5), falls vorhanden: je Eintrag Felder, Grammatik, Bereich von Phase und ID,
# dann doppelte ID und doppelter Name. Erster Verstoß in Dateireihenfolge; Kennung ist der Name (sonst `#Index`).
static func _arten_pruefen(abschnitt: Dictionary) -> Verstoss:
	var feld: StringName = WeltSchema.EREIGNISSE_ARTEN_LISTE
	if not abschnitt.has(String(feld)):
		return null
	var liste: Variant = abschnitt[String(feld)]
	if not (liste is Array):
		return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_FELD_FEHLT, ABSCHNITT, feld)
	if (liste as Array).is_empty():
		return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_TABELLE_LEER, ABSCHNITT, feld)
	var ids: Dictionary = {}
	var namen: Dictionary = {}
	for i: int in (liste as Array).size():
		var eintrag: Dictionary = (liste as Array)[i] as Dictionary if (liste as Array)[i] is Dictionary else {}
		var kennung: String = str(eintrag.get("name", "#%d" % i))
		var v: Verstoss = _art_felder_pruefen(eintrag, kennung)
		if v == null:
			v = _art_werte_pruefen(eintrag, kennung, ids, namen)
		if v != null:
			return v
	return null


# Name nicht leer, ID und Phase vorhanden und Ganzzahl nach der Grammatik.
static func _art_felder_pruefen(eintrag: Dictionary, kennung: String) -> Verstoss:
	var name: Variant = eintrag.get("name")
	if typeof(name) != TYPE_STRING or name == "":
		return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_FELD_FEHLT, ABSCHNITT, &"name", kennung)
	for feld: StringName in [&"id", &"phase"]:
		if not eintrag.has(String(feld)):
			return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_FELD_FEHLT, ABSCHNITT, feld, kennung)
	for feld: StringName in [&"id", &"phase"]:
		var z: GanzzahlErgebnis = Ganzzahl.lesen(eintrag[String(feld)])
		if not z.ok:
			var art: StringName = Verstoss.ART_BEREICH if z.art == &"bereich" else Verstoss.ART_NICHT_GANZZAHLIG
			return Verstoss.neu(_STUFE_INHALT, art, ABSCHNITT, feld, kennung)
	return null


# Phase 0 bis 254, ID 0 bis 65534 (65535 ist `kennung`), keine ID und kein Name zweimal. Füllt `ids` und `namen`.
static func _art_werte_pruefen(eintrag: Dictionary, kennung: String, ids: Dictionary, namen: Dictionary) -> Verstoss:
	var phase: int = Ganzzahl.lesen(eintrag["phase"]).wert
	var id: int = Ganzzahl.lesen(eintrag["id"]).wert
	if phase < 0 or phase > WeltSchema.EREIGNISART_PHASE_MAX:
		return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_BEREICH, ABSCHNITT, &"phase", kennung)
	if id < 0 or id > WeltSchema.EREIGNISART_ID_MAX + 1:
		return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_BEREICH, ABSCHNITT, &"id", kennung)
	if id > WeltSchema.EREIGNISART_ID_MAX or ids.has(id):
		return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_KENNUNG, ABSCHNITT, &"id", kennung)
	if namen.has(kennung):
		return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_KENNUNG, ABSCHNITT, &"name", kennung)
	ids[id] = true
	namen[kennung] = true
	return null


# Liste `kommandoarten` (ADR-0005 Abschnitt 4, Kommandoart-Nummern), falls vorhanden: je Eintrag Name nicht leer, Nummer
# vorhanden, ganzzahlig nach der Grammatik und 0 bis 65 535, dann doppelte Nummer und doppelter Name. Erster Verstoß in
# Dateireihenfolge; Kennung ist der Name (sonst `#Index`).
static func _kommandoarten_pruefen(abschnitt: Dictionary) -> Verstoss:
	var feld: StringName = WeltSchema.EREIGNISSE_KOMMANDO_LISTE
	if not abschnitt.has(String(feld)):
		return null
	var liste: Variant = abschnitt[String(feld)]
	if not (liste is Array):
		return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_FELD_FEHLT, ABSCHNITT, feld)
	if (liste as Array).is_empty():
		return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_TABELLE_LEER, ABSCHNITT, feld)
	var nummern: Dictionary = {}
	var namen: Dictionary = {}
	for i: int in (liste as Array).size():
		var eintrag: Dictionary = (liste as Array)[i] as Dictionary if (liste as Array)[i] is Dictionary else {}
		var kennung: String = str(eintrag.get("name", "#%d" % i))
		var name: Variant = eintrag.get("name")
		if typeof(name) != TYPE_STRING or name == "":
			return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_FELD_FEHLT, ABSCHNITT, &"name", kennung)
		if not eintrag.has("nummer"):
			return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_FELD_FEHLT, ABSCHNITT, &"nummer", kennung)
		var z: GanzzahlErgebnis = Ganzzahl.lesen(eintrag["nummer"])
		if not z.ok:
			var art: StringName = Verstoss.ART_BEREICH if z.art == &"bereich" else Verstoss.ART_NICHT_GANZZAHLIG
			return Verstoss.neu(_STUFE_INHALT, art, ABSCHNITT, &"nummer", kennung)
		if z.wert < 0 or z.wert > WeltSchema.KOMMANDOART_NUMMER_MAX:
			return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_BEREICH, ABSCHNITT, &"nummer", kennung)
		if nummern.has(z.wert):
			return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_KENNUNG, ABSCHNITT, &"nummer", kennung)
		if namen.has(kennung):
			return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_KENNUNG, ABSCHNITT, &"name", kennung)
		nummern[z.wert] = true
		namen[kennung] = true
	return null


# Felder vorhanden, Zahlen nach der Grammatik, dann int64-Überlauf. Jeweils über alle Felder, bevor die nächste Art zählt.
static func _felder_pruefen(abschnitt: Dictionary) -> Verstoss:
	var liste: Variant = abschnitt.get(String(WeltSchema.EREIGNISSE_ANLASS_LISTE))
	for name: StringName in WeltSchema.EREIGNISSE_KOPF.keys():
		if not abschnitt.has(String(name)):
			return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_FELD_FEHLT, ABSCHNITT, name)
	if not (liste is Array):
		return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_FELD_FEHLT, ABSCHNITT, WeltSchema.EREIGNISSE_ANLASS_LISTE)
	if (liste as Array).is_empty():
		return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_TABELLE_LEER, ABSCHNITT, WeltSchema.EREIGNISSE_ANLASS_LISTE)
	for roh: Variant in liste as Array:
		var eintrag: Dictionary = roh as Dictionary if roh is Dictionary else {}
		for name: StringName in WeltSchema.EREIGNISSE_ANLASS.keys():
			var def: Dictionary = WeltSchema.EREIGNISSE_ANLASS[name] as Dictionary
			var da: bool = eintrag.has(String(name))
			if da and def[WeltSchema.ART] != WeltSchema.ART_ZAHL:
				da = typeof(eintrag[String(name)]) == TYPE_STRING and eintrag[String(name)] != ""
			if not da:
				return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_FELD_FEHLT, ABSCHNITT, name, str(eintrag.get("schluessel", "")))
	for art: StringName in [&"nicht_ganzzahlig", &"bereich"]:
		for feld: Array in _zahlfelder(abschnitt):
			var z: GanzzahlErgebnis = Ganzzahl.lesen(feld[1])
			if not z.ok and (z.art == art):
				var v_art: StringName = Verstoss.ART_BEREICH if art == &"bereich" else Verstoss.ART_NICHT_GANZZAHLIG
				return Verstoss.neu(_STUFE_INHALT, v_art, ABSCHNITT, feld[0], feld[2])
	return null


# Alle Zahlfelder als [Name, roher Wert, Kennung] in Prüfreihenfolge: Kopf, dann Anlässe in Dateireihenfolge.
static func _zahlfelder(abschnitt: Dictionary) -> Array:
	var ergebnis: Array = []
	for name: StringName in WeltSchema.EREIGNISSE_KOPF.keys():
		ergebnis.append([name, abschnitt[String(name)], ""])
	for roh: Variant in abschnitt[String(WeltSchema.EREIGNISSE_ANLASS_LISTE)] as Array:
		var eintrag: Dictionary = roh as Dictionary
		for name: StringName in WeltSchema.EREIGNISSE_ANLASS.keys():
			if (WeltSchema.EREIGNISSE_ANLASS[name] as Dictionary)[WeltSchema.ART] == WeltSchema.ART_ZAHL:
				ergebnis.append([name, eintrag[String(name)], str(eintrag["schluessel"])])
	return ergebnis


static func _verstoss(stufe: int, nummer: int, feld: StringName, kennung: String) -> Verstoss:
	return Verstoss.neu(stufe, Verstoss.ART_REGEL, ABSCHNITT, feld, kennung, nummer)


# Prüfung 1: vorlauf_s > horizont_s (Querprüfung INV-2 gegen die Vorgabe der Klasse B) und <= 604 800.
static func _pruefung_1(kopf: Dictionary, horizont_s: int) -> Verstoss:
	var vorlauf: int = kopf[&"vorlauf_s"]
	if vorlauf <= horizont_s or vorlauf > _VORLAUF_MAX:
		return _verstoss(_STUFE_QUER, 1, &"vorlauf_s", "vorlauf_s=%d horizont_s=%d" % [vorlauf, horizont_s])
	return null


# Prüfung 2: Richtung, Faktorgrenzen, Schub über und Flaute unter 1000.
static func _pruefung_2(anlaesse: Array) -> Verstoss:
	for a: Dictionary in anlaesse:
		var schluessel: String = a["schluessel"]
		var richtung: String = a["richtung"]
		var f_min: int = a["f_min"]
		var f_max: int = a["f_max"]
		if richtung != WeltSchema.RICHTUNG_SCHUB and richtung != WeltSchema.RICHTUNG_FLAUTE:
			return _verstoss(_STUFE_INHALT, 2, &"richtung", schluessel)
		if f_min < _F_GRENZE_MIN or f_max > _F_GRENZE_MAX or f_min > f_max:
			return _verstoss(_STUFE_INHALT, 2, &"f_min" if f_min < _F_GRENZE_MIN or f_min > f_max else &"f_max", schluessel)
		if richtung == WeltSchema.RICHTUNG_SCHUB and f_min <= _F_MITTE:
			return _verstoss(_STUFE_INHALT, 2, &"f_min", schluessel)
		if richtung == WeltSchema.RICHTUNG_FLAUTE and f_max >= _F_MITTE:
			return _verstoss(_STUFE_INHALT, 2, &"f_max", schluessel)
	return null


# Prüfung 3: Schrittweiten und Dauergrenzen; die Spannen sind durch den Schritt teilbar.
static func _pruefung_3(anlaesse: Array) -> Verstoss:
	for a: Dictionary in anlaesse:
		var schluessel: String = a["schluessel"]
		var f_schritt: int = a["f_schritt"]
		var d_schritt: int = a["d_schritt"]
		if f_schritt < 1 or f_schritt > _F_SCHRITT_MAX:
			return _verstoss(_STUFE_INHALT, 3, &"f_schritt", schluessel)
		if d_schritt < _D_SCHRITT_MIN or d_schritt > _D_SCHRITT_MAX:
			return _verstoss(_STUFE_INHALT, 3, &"d_schritt", schluessel)
		if ((a["f_max"] as int) - (a["f_min"] as int)) % f_schritt != 0:
			return _verstoss(_STUFE_INHALT, 3, &"f_schritt", schluessel)
		if (a["d_min"] as int) < _D_MIN_UNTEN or (a["d_min"] as int) > (a["d_max"] as int):
			return _verstoss(_STUFE_INHALT, 3, &"d_min", schluessel)
		if (a["d_max"] as int) > _D_MAX_OBEN:
			return _verstoss(_STUFE_INHALT, 3, &"d_max", schluessel)
		if ((a["d_max"] as int) - (a["d_min"] as int)) % d_schritt != 0:
			return _verstoss(_STUFE_INHALT, 3, &"d_schritt", schluessel)
	return null


# Prüfung 4: Gewichte >= 0 (und je Gewicht <= 2^31), Summe G von 1 bis 2^31, Schlüssel eindeutig.
static func _pruefung_4(anlaesse: Array) -> Verstoss:
	var summe: int = 0
	for a: Dictionary in anlaesse:
		var gewicht: int = a["gewicht"]
		if gewicht < 0 or gewicht > _G_MAX:
			return _verstoss(_STUFE_INHALT, 4, &"gewicht", a["schluessel"])
		summe += gewicht
	if summe < 1 or summe > _G_MAX:
		return _verstoss(_STUFE_INHALT, 4, &"gewicht", "G=%d" % summe)
	var gesehen: Dictionary = {}
	for a: Dictionary in anlaesse:
		if gesehen.has(a["schluessel"]):
			return _verstoss(_STUFE_INHALT, 4, &"schluessel", a["schluessel"])
		gesehen[a["schluessel"]] = true
	return null


# Prüfung 5: ereignis_takt_s, streu_pm und a_lo = rund_div(takt * (1000 - streu), 1000) >= 1.
static func _pruefung_5(kopf: Dictionary) -> Verstoss:
	var takt: int = kopf[&"ereignis_takt_s"]
	var streu: int = kopf[&"streu_pm"]
	if takt < _TAKT_MIN or takt > _TAKT_MAX:
		return _verstoss(_STUFE_INHALT, 5, &"ereignis_takt_s", "ereignis_takt_s=%d" % takt)
	if streu < 0 or streu > _STREU_MAX:
		return _verstoss(_STUFE_INHALT, 5, &"streu_pm", "streu_pm=%d" % streu)
	if (takt * (1000 - streu) + 500) / 1000 < 1:
		return _verstoss(_STUFE_INHALT, 5, &"streu_pm", "streu_pm=%d" % streu)
	return null


# Prüfung 6: nachlauf_s >= 0 und mindestens ein Hafen in den Weltdaten.
static func _pruefung_6(kopf: Dictionary, hafen_zahl: int) -> Verstoss:
	if (kopf[&"nachlauf_s"] as int) < 0:
		return _verstoss(_STUFE_INHALT, 6, &"nachlauf_s", "nachlauf_s=%d" % (kopf[&"nachlauf_s"] as int))
	if hafen_zahl < 1:
		return _verstoss(_STUFE_INHALT, 6, &"haefen", "haefen=%d" % hafen_zahl)
	return null


# Prüfung 7 (Warnung): kein Schub oder keine Flaute mit Gewicht > 0. Genau ein Eintrag, auch wenn beides fehlt.
static func _pruefung_7(anlaesse: Array, warnungen: Array[Verstoss]) -> void:
	var schub: bool = false
	var flaute: bool = false
	for a: Dictionary in anlaesse:
		if (a["gewicht"] as int) > 0:
			if a["richtung"] == WeltSchema.RICHTUNG_SCHUB:
				schub = true
			else:
				flaute = true
	if not (schub and flaute):
		warnungen.append(_verstoss(_STUFE_INHALT, 7, &"richtung", "schub=%s flaute=%s" % [schub, flaute]))
