## Kontor (EO Story 014; GDD Entscheidungs-Oberfläche Regeln 8, 22; Wirtschaft UI Requirements, AC-51; ADR-0007 §1,
## §2; TR-oberflaeche-006).
##
## Ebene 1 aus der Leiste. Kopf aus der Lesesicht von Wirtschaft: Kasse, nächster Stichtag und bei Kasse unter null das
## Dispo-Band (Regel 22, Umriss-Band in Knochenweiß auf Petrol-Hoch). Einträge unter `daumen_oben`: Abrechnung,
## Logbuch, Investieren, Grundsätze der Reederei, Kredit, Tilgen (nur bei offener Schuld), Darstellung, Einstieg
## wiederholen, Was ist neu (nur mit gültiger Datei), Spielstand. Keine Knopfzeile. Die Wahl führt [method an_oberflaeche] über die [Oberflaeche] aus.
## Wortlaute aus [Abrechnungsbogen.Werte].
class_name Kontor
extends VBoxContainer

## Ein Eintrag wurde getippt.
signal eintrag_getippt(eintrag: StringName)

## Eintrag: Abrechnungsbogen als Ebene 2 (ohne „Weiter“).
const EINTRAG_ABRECHNUNG: StringName = &"abrechnung"
## Eintrag: Logbuch von 16 (ersetzt den Stapel).
const EINTRAG_LOGBUCH: StringName = &"logbuch"
## Eintrag: Investieren-Blatt.
const EINTRAG_INVESTIEREN: StringName = &"investieren"
## Eintrag: Grundsätze-Blatt.
const EINTRAG_GRUNDSAETZE: StringName = &"grundsaetze"
## Eintrag: Kredit-Sheet.
const EINTRAG_KREDIT: StringName = &"kredit"
## Eintrag: Tilgen-Sheet (nur bei offener Schuld).
const EINTRAG_TILGEN: StringName = &"tilgen"
## Eintrag: Darstellung.
const EINTRAG_DARSTELLUNG: StringName = &"darstellung"
## Eintrag: Einstieg wiederholen (Einstieg Regel 13; meldet nur [signal eintrag_getippt]).
const EINTRAG_EINSTIEG: StringName = &"einstieg"
## Eintrag: Was ist neu als Ebene 2, Unterzeile Version (Einstieg Regel 14).
const EINTRAG_NEUIGKEITEN: StringName = &"neuigkeiten"
## Eintrag: Menü Spielstand als Ebene 2.
const EINTRAG_SPIELSTAND: StringName = &"spielstand"


## Inhalt des Kontors aus der Lesesicht.
class Inhalt:
	extends RefCounted

	## Kasse.
	var kasse: String = ""
	## Nächster Stichtag als Uhrzeit.
	var stichtag: String = ""
	## Ob das Dispo-Band steht.
	var dispo: bool = false
	## Satz des Dispo-Bands; leer ohne.
	var dispo_satz: String = ""
	## Einträge in Reihenfolge.
	var eintraege: Array[StringName] = []
	## Unterzeile je Eintrag; fehlt ohne.
	var unterzeilen: Dictionary[StringName, String] = {}


## Rechnet den Inhalt für [param besitzer] aus [param ls]; [param version] ist die Version des Spiels, leer entfällt „Was
## ist neu“.
static func inhalt(ls: WirtschaftLesesicht, besitzer: int, werte: Abrechnungsbogen.Werte, version: String = "") -> Inhalt:
	var i := Inhalt.new()
	var kasse: int = ls.kasse_von(besitzer)
	i.kasse = werte.f("kasse", {"betrag": Abrechnungsbogen.betrag(kasse, werte)})
	i.stichtag = werte.f("stichtag", {"zeit": Abrechnungsbogen.uhrzeit(ls.naechster_stichtag_s, werte)})
	i.dispo = kasse < 0
	i.dispo_satz = werte.f("dispo") if i.dispo else ""
	i.eintraege = [EINTRAG_ABRECHNUNG, EINTRAG_LOGBUCH, EINTRAG_INVESTIEREN, EINTRAG_GRUNDSAETZE, EINTRAG_KREDIT]
	if ls.schuld_von(besitzer) > 0:
		i.eintraege.append(EINTRAG_TILGEN)
	i.eintraege.append_array([EINTRAG_DARSTELLUNG, EINTRAG_EINSTIEG])
	if not version.is_empty():
		i.eintraege.append(EINTRAG_NEUIGKEITEN)
		i.unterzeilen[EINTRAG_NEUIGKEITEN] = werte.f("neuigkeiten_version", {"version": version})
	i.eintraege.append(EINTRAG_SPIELSTAND)
	if i.dispo:
		i.unterzeilen[EINTRAG_INVESTIEREN] = werte.f("dispo_grund")
	return i


## Hülle im Sheet-Stapel: Kopf mit Kasse, Stichtag und Dispo-Band, Einträge im Listenbereich, keine Knopfzeile.
static func huelle(i: Inhalt, werte: Abrechnungsbogen.Werte) -> Sheet:
	var h := Sheet.new(Oberflaeche.KONTOR)
	var kopf := PackedFloat64Array([werte.lesezeile_h, werte.lesezeile_h])
	if i.dispo:
		kopf.append(werte.lesezeile_h)
	h.kopf_lesezeilen = kopf
	for _e: StringName in i.eintraege:
		h.liste_eintraege.append(werte.eintrag_h)
	return h


## Art der Oberfläche, die [param eintrag] als Ebene 2 öffnet; [constant Oberflaeche.KEINE] für Einträge mit eigenem
## Weg (Abrechnung, Logbuch, Spielstand, Einstieg, Was ist neu).
static func ziel(eintrag: StringName) -> StringName:
	match eintrag:
		EINTRAG_INVESTIEREN:
			return Oberflaeche.INVESTIEREN
		EINTRAG_GRUNDSAETZE:
			return Oberflaeche.GRUNDSAETZE
		EINTRAG_KREDIT:
			return Oberflaeche.KREDIT
		EINTRAG_TILGEN:
			return Oberflaeche.TILGEN
		EINTRAG_DARSTELLUNG:
			return Oberflaeche.DARSTELLUNG
	return Oberflaeche.KEINE


## Führt [param eintrag] über [param o] aus: Abrechnung öffnet [param bogen] (aus [method Abrechnungsbogen.huelle]
## ohne „Weiter“) als Ebene 2, Logbuch [method Oberflaeche.kontor_logbuch], Spielstand
## [method Oberflaeche.spielstand_aus_kontor], die übrigen ihr Sheet als Ebene 2. Gibt zurück, ob etwas geschah.
static func an_oberflaeche(o: Oberflaeche, eintrag: StringName, bogen: Sheet = null) -> bool:
	match eintrag:
		EINTRAG_ABRECHNUNG:
			if bogen == null:
				return false
			o.ebene_aufsetzen(bogen)
			return true
		EINTRAG_LOGBUCH:
			o.kontor_logbuch()
			return true
		EINTRAG_SPIELSTAND:
			o.spielstand_aus_kontor()
			return true
	var art: StringName = ziel(eintrag)
	if art == Oberflaeche.KEINE:
		return false
	o.ebene_aufsetzen(Sheet.new(art))
	return true


var _inhalt: Inhalt = null
var _werte: Abrechnungsbogen.Werte = null
var _knoepfe: Dictionary[StringName, Button] = {}
var _band: EoDispoBand = null


## Richtet das Kontor ein: [param i] aus [method inhalt], [param werte] geprüft.
func einrichten(i: Inhalt, werte: Abrechnungsbogen.Werte) -> void:
	_inhalt = i
	_werte = werte
	_aufbauen()


## Tipp auf [param eintrag]; meldet [signal eintrag_getippt].
func tippen(eintrag: StringName) -> void:
	if _knoepfe.has(eintrag):
		eintrag_getippt.emit(eintrag)


## Der Knopf des Eintrags [param eintrag]; `null`, wenn er fehlt.
func knopf(eintrag: StringName) -> Button:
	return _knoepfe.get(eintrag)


## Das Dispo-Band; `null` ohne.
func band() -> EoDispoBand:
	return _band


## Der Inhalt.
func inhalt_lesen() -> Inhalt:
	return _inhalt


func _aufbauen() -> void:
	for k: Node in get_children():
		remove_child(k)
		k.queue_free()
	_knoepfe.clear()
	_band = null
	_zeile(_werte.f("titel_kontor"))
	_zeile(_inhalt.kasse)
	_zeile(_inhalt.stichtag)
	if _inhalt.dispo:
		_band = EoDispoBand.new(_inhalt.dispo_satz, _werte.knochenweiss, _werte.band_luecke)
		add_child(_band)
	# Kein Eintrag steht über `daumen_oben`: Die Liste scrollt, Titel und Lesezeilen stehen fest (KO-1).
	var rolle := RollBereich.new()
	add_child(rolle)
	for e: StringName in _inhalt.eintraege:
		var b := Button.new()
		b.text = _werte.f(String(e))
		if _inhalt.unterzeilen.has(e):
			b.text += "\n" + _inhalt.unterzeilen[e]
		b.custom_minimum_size = Vector2(0.0, _werte.eintrag_h)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.pressed.connect(tippen.bind(e))
		rolle.inhalt().add_child(b)
		_knoepfe[e] = b


func _zeile(text: String) -> void:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override(&"font_color", _werte.knochenweiss)
	add_child(l)
