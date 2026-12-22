## Teil 2 der Führung im Spiel (einstieg/018 und 019; GDD Einstieg Regeln 9 bis 11): füttert die Prüfzeitpunkte der
## [Teil2Bedingung], zeigt T2-1 über der Karte und T2-2 über dem Brennpunkt-Sheet. Sendet nie ein Kommando.
class_name HostTeil2
extends HostFuehrungEbene

var _einstieg: Einstieg
var _oberflaeche: Oberflaeche
var _bedingung: Teil2Bedingung
var _anschluss: Anschluss
var _teil: EinstiegTeil2
var _daempfung: FuehrungDaempfung
var _war_ruhe: bool = false
var _liste: Array = []


## Alles, was der Host schon gebaut hat.
class Quellen extends RefCounted:
	var einstieg: Einstieg
	var karte: Karte
	var oberflaeche: Oberflaeche
	var zeitraffer: ZeitrafferZustand
	var lesesicht: LesesichtPort
	var plattform: PlattformPort
	var sperre: HostEinstiegSperre
	var ruhe: HostTeil2Quellen
	var bedingung: Teil2Bedingung
	## `func(hafen: int) -> String`.
	var hafen_name: Callable
	## `func(linie: int) -> String`.
	var linie_name: Callable
	## `func() -> int`: Textgröße in Promille.
	var schrift_faktor_pm: Callable


## [param werte] sind gültig.
func _init(q: Quellen, werte: TextkarteWerte) -> void:
	super(q.plattform, q.ruhe, werte, q.schrift_faktor_pm)
	name = "FuehrungTeil2"
	_einstieg = q.einstieg
	_oberflaeche = q.oberflaeche
	_bedingung = q.bedingung
	_umriss.radius_setzen(werte.zeile_radius)
	_daempfung = FuehrungDaempfung.new()
	_daempfung.name = "Daempfung"
	_daempfung.einrichten(werte)
	_daempfung.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_daempfung)
	move_child(_daempfung, 0)
	_anschluss = Anschluss.new(q)
	_teil = EinstiegTeil2.new(_einstieg, _anschluss, werte)
	_teil.schritt_gezeigt.connect(_auf_schritt)
	_teil.beendet.connect(_auf_ende)
	_bedingung.teil2_beginnt.connect(_teil.beginnen)
	q.zeitraffer.zustand_geaendert.connect(func(_alt: ZeitrafferZustand.Zustand, _neu: ZeitrafferZustand.Zustand) -> void:
		if _ruhe.lauf_aktiv():
			_teil.abbrechen())
	_textkarte.weiter_getippt.connect(_teil.weiter)
	_textkarte.ueberspringen_getippt.connect(_teil.ueberspringen)


## Der Ablauf (Diagnose und Tests).
func teil() -> EinstiegTeil2:
	return _teil


## Die Dämpfung des Sheets (Diagnose und Tests).
func daempfung() -> FuehrungDaempfung:
	return _daempfung


func _process(_delta: float) -> void:
	if _teil.laeuft():
		if _ruhe.verdeckt():
			_teil.abbrechen()
		else:
			_teil.liste_pruefen()
		_war_ruhe = false
	else:
		_pruefzeitpunkte()
	if _teil.laeuft():
		_lage()


# Eintritt in Ruhe und Änderung der Liste in Ruhe (GDD Regel 9); Ende von Teil 1 und des Schließens melden sich selbst. Ohne
# anstehenden Teil 2 wird die Liste nicht gelesen.
func _pruefzeitpunkte() -> void:
	if not _bedingung.steht_an() or not _ruhe.entscheidung_in_ruhe() or _ruhe.lauf_aktiv() or not _ruhe.kern_ist_live():
		_war_ruhe = false
		return
	var liste: Array = _ruhe.liste_signatur()
	if not _war_ruhe:
		_war_ruhe = true
		_liste = liste
		_bedingung.ruhe_betreten()
	elif liste != _liste:
		_liste = liste
		_bedingung.brennpunktliste_geaendert()


func _auf_schritt(schritt: EinstiegTeil1.Schritt) -> void:
	if schritt.art == EinstiegTeil2.ART_PROGNOSE:
		# Die Karte von T2-1 geht sofort und kommt nach dem Sheet an ihrem neuen Ort wieder.
		_textkarte.verbergen(true)
	karte_zeigen(schritt)
	_lage()


func _auf_ende() -> void:
	karte_verbergen()
	_daempfung.setzen(Rect2(), Rect2())
	_textkarte.oberkante_min_setzen(0.0)


func _lage() -> void:
	if _teil.schritt().art == EinstiegTeil2.ART_MARKE:
		_anschluss.marke_nachfuehren()
		lage_abgleichen(_oberflaeche.leiste().get_global_rect().position.y - _werte.abstand_leiste, Rect2())
		return
	var sheet: Rect2 = _oberflaeche.sheet().get_global_rect()
	var zeile: Rect2 = _oberflaeche.prognose_zeile_rechteck()
	var unten: float = minf(sheet.end.y, size.y - _plattform.lage().safe_u)
	lage_abgleichen(unten, zeile)
	_daempfung.setzen(sheet, _umriss.aussen())
	if not zeile.has_area():
		_textkarte.oberkante_min_setzen(0.0)
		return
	var oben: float = _umriss.aussen().end.y + _werte.abstand_leiste
	if unten - oben >= _textkarte.mindesthoehe():
		_textkarte.oberkante_min_setzen(oben)
	else:
		# Bei wenigen Maßnahmen steht die Zeile dicht über der Knopfzeile: Die Karte weicht über die Zeile aus.
		_textkarte.oberkante_min_setzen(0.0)
		_textkarte.unterkante_setzen(_umriss.aussen().position.y - _werte.abstand_leiste)


## Rufe des Ablaufs an Karte und Oberfläche.
class Anschluss extends Teil2Anschluss:
	var _q: Quellen
	var _bp: Brennpunkt = null


	func _init(q: Quellen) -> void:
		_q = q


	func waehlen(index: int) -> Teil2Anschluss.Ort:
		_bp = _q.ruhe.brennpunkt(index)
		if _bp == null:
			return null
		var ort: Teil2Anschluss.Ort = Teil2Anschluss.Ort.new()
		match _bp.art:
			Brennpunkt.Art.ENGPASS:
				ort.art = &"engpass"
			Brennpunkt.Art.FRACHTBERG:
				ort.art = &"frachtberg"
			Brennpunkt.Art.TAKT:
				ort.art = _bp.gruende[0]
			Brennpunkt.Art.LEER:
				ort.art = &"leer"
		ort.hafen = _q.hafen_name.call(_bp.hafen) if _bp.hafen != 0 else ""
		ort.linie = _q.linie_name.call(_bp.linie) if _bp.linie != 0 else ""
		return ort


	func steht_noch() -> bool:
		return _q.ruhe.steht_in_liste(_bp)


	func welt_zeigen() -> void:
		_q.karte.welt()


	func marke_zeigen() -> void:
		_q.sperre.setzen(HostEinstiegSperre.SCHRITT, true)
		_q.karte.einstieg({"art": _karten_art(), "kennung": _kennung()})


	## Aus der Nahsicht wandert das Element noch in die Übersicht; der Ring folgt ihm.
	func marke_nachfuehren() -> void:
		if _q.karte.element_rechteck(_karten_art(), _kennung()) != _q.karte.einstieg_rechteck():
			_q.karte.einstieg({"art": _karten_art(), "kennung": _kennung()})


	func sheet_oeffnen() -> void:
		_q.karte.einstieg({})
		_q.oberflaeche.brennpunkt_sheet_oeffnen_zu(_bp)
		_q.oberflaeche.hervorheben(Oberflaeche.HERVORHEBEN_PROGNOSE_ZEILE)


	func beenden() -> void:
		_q.karte.einstieg({})
		_q.oberflaeche.hervorheben(Oberflaeche.KEINE)
		_q.sperre.setzen(HostEinstiegSperre.SCHRITT, false)


	# Nur der Engpass trägt eine Marke; ein Frachtberg steht am Hafen, alles andere an der Linie (UX-Spec, „T2-1 je Art“).
	func _karten_art() -> StringName:
		if _bp.art == Brennpunkt.Art.ENGPASS:
			return Karte.EINSTIEG_MARKE
		return Karte.EINSTIEG_HAFEN if _bp.hafen != 0 else Karte.EINSTIEG_LINIE


	func _kennung() -> int:
		return _bp.hafen if _bp.hafen != 0 else _bp.linie
