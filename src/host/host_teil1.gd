## Teil 1 der Führung im Spiel (einstieg/014 bis 017 und 020; GDD Einstieg Regeln 4 bis 8 und 13): verbindet [EinstiegTeil1]
## und [Textkarte] mit Karte und Entscheidungs-Oberfläche.
##
## Der Teil beginnt erst, wenn die Karte die Welt gezeichnet hat und Regel 9 („Schließen abwarten“) keinen Nachweis mehr
## sieht: Die Rechtecke der Elemente stammen aus dem letzten Bild, und mit ihnen steht die Zahl der Schritte fest.
class_name HostTeil1
extends HostFuehrungEbene

var _einstieg: Einstieg
var _karte: Karte
var _oberflaeche: Oberflaeche
var _teil2: Teil2Bedingung
var _lesesicht: LesesichtPort
var _anschluss: Anschluss
var _teil: EinstiegTeil1
var _ab_snapshot: int = -1


## Alles, was der Host schon gebaut hat. [member hafen_name] ist `func(hafen: int) -> String`.
class Quellen extends RefCounted:
	var einstieg: Einstieg
	var karte: Karte
	var oberflaeche: Oberflaeche
	var zeitraffer: ZeitrafferZustand
	var lesesicht: LesesichtPort
	var plattform: PlattformPort
	var sperre: HostEinstiegSperre
	## Ruhe, Lauf, Nachweis und Kern-Zustand (GDD Regel 9).
	var ruhe: HostTeil2Quellen
	## Wartezeit nach einem Nachweis; dieselbe Bedingung beginnt Teil 2.
	var teil2: Teil2Bedingung
	var hafen_name: Callable
	var teu_je_punkt: int = 0
	## `func() -> int`: Textgröße in Promille (Geräte-Einstellung).
	var schrift_faktor_pm: Callable


## [param werte] sind gültig.
func _init(q: Quellen, werte: TextkarteWerte) -> void:
	super(q.plattform, q.ruhe, werte, q.schrift_faktor_pm)
	name = "FuehrungTeil1"
	_einstieg = q.einstieg
	_karte = q.karte
	_oberflaeche = q.oberflaeche
	_teil2 = q.teil2
	_lesesicht = q.lesesicht
	_anschluss = Anschluss.new(q)
	_teil = EinstiegTeil1.new(_einstieg, _anschluss, werte)
	_teil.schritt_gezeigt.connect(_auf_schritt)
	_teil.beendet.connect(karte_verbergen)
	q.zeitraffer.zustand_geaendert.connect(func(_alt: ZeitrafferZustand.Zustand, _neu: ZeitrafferZustand.Zustand) -> void:
		if _ruhe.lauf_aktiv():
			_teil.abbrechen())
	_textkarte.weiter_getippt.connect(_teil.weiter)
	_textkarte.ueberspringen_getippt.connect(_teil.ueberspringen)


## Der Ablauf (Diagnose und Tests).
func teil() -> EinstiegTeil1:
	return _teil


func _process(_delta: float) -> void:
	_teil2.tick()
	# Uhr-Rückfrage und „woanders geöffnet“ stehen allein (GDD Edge Cases, AC-20).
	if _teil.laeuft() and _ruhe.verdeckt():
		_teil.abbrechen()
	if _teil.laeuft():
		_lage()
	elif _darf_beginnen():
		_teil.beginnen()


# Nach Gründung oder Laden, in Ruhe und mit einem Kartenbild, das nicht älter ist als der Beginn.
func _darf_beginnen() -> bool:
	if not _einstieg.teil1_steht_an() or not _ruhe.kern_ist_live() or _ruhe.lauf_aktiv() \
			or not _ruhe.entscheidung_in_ruhe() or _plattform.lage().querformat or _teil2.ist_schliessen_aktiv() \
			or _ruhe.nachweis_bereit():
		_ab_snapshot = -1
		return false
	if _ab_snapshot < 0:
		_ab_snapshot = _lesesicht.snapshot().snapshot_id
		return false
	return _karte.bild() != null and _karte.bild().snapshot_id > _ab_snapshot


func _auf_schritt(schritt: EinstiegTeil1.Schritt) -> void:
	karte_zeigen(schritt)
	_lage()


func _lage() -> void:
	lage_abgleichen(_oberflaeche.leiste().get_global_rect().position.y - _werte.abstand_leiste,
			_anschluss.umriss_rechteck(_teil.schritt().art))


## Rufe des Ablaufs an Karte und Oberfläche; liest nur Lesesichten.
class Anschluss extends Teil1Anschluss:
	const _KARTE: Dictionary = {
		EinstiegTeil1.ART_HEIMATHAFEN: Karte.EINSTIEG_HAFEN,
		EinstiegTeil1.ART_STARTLINIE: Karte.EINSTIEG_LINIE,
		EinstiegTeil1.ART_STARTSCHIFF: Karte.EINSTIEG_RUMPF,
		EinstiegTeil1.ART_FRACHTPUNKTE: Karte.EINSTIEG_FRACHTPUNKTE,
	}
	const _OBERFLAECHE: Dictionary = {
		EinstiegTeil1.ART_LEISTE: Oberflaeche.HERVORHEBEN_LEISTE,
		EinstiegTeil1.ART_HINWEISBAND: Oberflaeche.HERVORHEBEN_HINWEISBAND,
	}

	var _q: Quellen


	func _init(q: Quellen) -> void:
		_q = q


	func welt_zeigen() -> void:
		_q.karte.welt()


	func vorhanden(art: StringName) -> bool:
		if _KARTE.has(art):
			return _q.karte.element_rechteck(_KARTE[art], _kennung(art)).has_area()
		return umriss_rechteck(art).has_area()


	func zeigen(art: StringName) -> void:
		_q.sperre.setzen(HostEinstiegSperre.SCHRITT, true)
		_q.karte.einstieg({"art": _KARTE.get(art, Karte.EINSTIEG_KEINS), "kennung": _kennung(art)})
		_q.oberflaeche.hervorheben(_OBERFLAECHE.get(art, Oberflaeche.KEINE))


	func beenden() -> void:
		_q.karte.einstieg({})
		_q.oberflaeche.hervorheben(Oberflaeche.KEINE)
		_q.sperre.setzen(HostEinstiegSperre.SCHRITT, false)


	func werte() -> Teil1Anschluss.Werte:
		var w: Teil1Anschluss.Werte = Teil1Anschluss.Werte.new()
		var s: Snapshot = _q.lesesicht.snapshot()
		var identitaet: IdentitaetLesesicht = s.sicht(Karte.SICHT_IDENTITAET) as IdentitaetLesesicht
		w.hafen = _q.hafen_name.call(identitaet.heimathafen)
		w.reederei = identitaet.name
		var linie: LiniennetzLesesicht.LinienSicht = _startlinie(s)
		if linie != null:
			w.hafen_a = _q.hafen_name.call(linie.haefen.front())
			w.hafen_b = _q.hafen_name.call(linie.haefen.back())
		w.teu_je_punkt = _q.teu_je_punkt
		w.wartend = (s.sicht(Karte.SICHT_FRACHT) as FrachtLesesicht).wartend_gesamt(identitaet.heimathafen)
		w.kasse_roh = (s.sicht(&"wirtschaft") as WirtschaftLesesicht).kasse_von(KommandoDienst.BESITZER_SPIELER)
		return w


	## Rechteck der Pillenreihe oder des Bands „Probe im Browser“ in Bildschirm-dp; leer für Elemente der Karte und wenn
	## ein anderes oder kein Band steht.
	func umriss_rechteck(art: StringName) -> Rect2:
		if art == EinstiegTeil1.ART_LEISTE:
			var pillen: Array[Button] = _q.oberflaeche.leiste().pillen()
			var r: Rect2 = pillen[0].get_global_rect()
			for p: Button in pillen:
				r = r.merge(p.get_global_rect())
			return r
		var band: Hinweisband = _q.oberflaeche.hinweisband()
		if art == EinstiegTeil1.ART_HINWEISBAND and band.steht() and band.band() == SpielstandLesesicht.BAND_PROBE_IM_BROWSER:
			return Rect2(band.global_position + band.pillen_rechteck().position, band.pillen_rechteck().size)
		return Rect2()


	func _kennung(art: StringName) -> int:
		var s: Snapshot = _q.lesesicht.snapshot()
		match art:
			EinstiegTeil1.ART_HEIMATHAFEN, EinstiegTeil1.ART_FRACHTPUNKTE:
				return (s.sicht(Karte.SICHT_IDENTITAET) as IdentitaetLesesicht).heimathafen
			EinstiegTeil1.ART_STARTLINIE:
				var linie: LiniennetzLesesicht.LinienSicht = _startlinie(s)
				return linie.quelle if linie != null else 0
			EinstiegTeil1.ART_STARTSCHIFF:
				return _startschiff(s)
		return 0


	# Eigene aktive Linie mit der kleinsten `quelle` (GDD Regel 7).
	func _startlinie(s: Snapshot) -> LiniennetzLesesicht.LinienSicht:
		var erste: LiniennetzLesesicht.LinienSicht = null
		for l: LiniennetzLesesicht.LinienSicht in (s.sicht(Karte.SICHT_LINIENNETZ) as LiniennetzLesesicht).linien():
			if l.besitzer == KommandoDienst.BESITZER_SPIELER and l.status == Linie.Status.AKTIV \
					and (erste == null or l.quelle < erste.quelle):
				erste = l
		return erste


	# Das erste Schiff des Spielers: das eigene mit der kleinsten `quelle`.
	func _startschiff(s: Snapshot) -> int:
		var erstes: int = 0
		for schiff: SchiffeLesesicht.SchiffSicht in (s.sicht(Karte.SICHT_SCHIFFE) as SchiffeLesesicht).schiffe():
			if schiff.besitzer == KommandoDienst.BESITZER_SPIELER and (erstes == 0 or schiff.quelle < erstes):
				erstes = schiff.quelle
		return erstes
