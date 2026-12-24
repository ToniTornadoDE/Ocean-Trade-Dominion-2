## Ablauf der Eröffnung, Teil 1 des Einstiegs (einstieg/023; GDD Einstieg Regeln 5, 7 und 8, Formel `eroeffnung_zeit`).
##
## Ohne Knoten: Folge, Dauer, Texte und die Rufe an die Karte stehen hier, gezeichnet wird [signal schritt_gezeigt] von der
## [Textkarte] und [method kopf] von der Kopfzeile. Die Zeit kommt als Dauer je Bild herein, nie aus der Uhr. „Beladen“ und
## „Fahrt“ enden von selbst, „Bereit“, „Ankunft“ und das Band warten auf den Tipp.
class_name Eroeffnung
extends RefCounted

## E1: Das Schiff liegt im Heimathafen.
const ART_BEREIT: StringName = &"bereit"
## E2: Die Ladung geht an Bord.
const ART_BELADEN: StringName = &"beladen"
## E3: Das Schiff fährt die Startlinie.
const ART_FAHRT: StringName = &"fahrt"
## E4: Die Ladung geht an Land, danach steht der Erlös.
const ART_ANKUNFT: StringName = &"ankunft"
## E5: Das Band „Probe im Browser“, nur im Tab mit Speicher.
const ART_BAND: StringName = &"hinweisband"
const _VOLL_PM: int = 1000

## Eine Szene steht; die Textkarte zeigt sie.
signal schritt_gezeigt(schritt: EinstiegTeil1.Schritt)
## Der Teil ist zu Ende, Textkarte und Kopfzeile gehen weg.
signal beendet


## Werte der Kopfzeile in einer Szene, fertig zum Zeichnen.
class Kopf extends RefCounted:
	## Gezeigte Spielzeit.
	var t_s: int = 0
	## Früheste Spielzeit der Szene; mit ihr und [member t_bis_s] misst die Kopfzeile ihre Breite.
	var t_von_s: int = 0
	## Späteste Spielzeit der Szene.
	var t_bis_s: int = 0
	## `true`, solange die Zeit gerafft läuft.
	var zeitraffer: bool = false
	## Kasse als Anzeigebetrag, nie mit dem Erlös verrechnet.
	var kasse: String = ""
	## Offener Erlös als Anzeigebetrag, ohne „+“; leer in Szenen ohne Erlös und wenn er schon gebucht ist.
	var erloes: String = ""
	## `true`, sobald [member erloes] zu sehen ist; vorher hält die Kopfzeile nur seinen Platz frei.
	var erloes_steht: bool = false


var _einstieg: Einstieg
var _anschluss: EroeffnungAnschluss
var _texte: EroeffnungWerte
var _karte: TextkarteWerte
var _fahrt: EroeffnungAnschluss.Werte = null
var _schritt: EinstiegTeil1.Schritt = null
var _ms: float = 0.0
var _t_s: int = 0
var _erloes_steht: bool = false


## [param einstieg] erhält das Ende des Teils, [param anschluss] die Rufe an Karte und Oberfläche. [param karte] trägt die
## Knöpfe, den Text zum Band und die Form der Beträge.
func _init(einstieg: Einstieg, anschluss: EroeffnungAnschluss, texte: EroeffnungWerte, karte: TextkarteWerte) -> void:
	_einstieg = einstieg
	_anschluss = anschluss
	_texte = texte
	_karte = karte


## Liest die Werte der ersten Fahrt und beginnt bei „Bereit“. Zeigen sie keine abgeschlossene Fahrt, entfällt die
## Eröffnung, Teil 1 gilt als fertig, und der Rückgabewert ist `false` (GDD Edge Cases). Läuft der Teil schon, ohne Wirkung.
func beginnen() -> bool:
	if laeuft() or not _einstieg.teil1_beginnen():
		return false
	_fahrt = _anschluss.werte()
	if not _fahrt.fahrt_fertig():
		push_error("Eröffnung entfällt: keine abgeschlossene erste Fahrt")
		_einstieg.teil1_beenden()
		return false
	_erloes_steht = false
	_t_s = _fahrt.t_start
	_anschluss.bereit_zeigen(_fahrt.schiff, _t_s)
	_zeigen(ART_BEREIT, "", _texte.leinen_los)
	return true


## Schreibt die laufende Szene um [param ms] fort. Was über das Ende einer Szene hinausgeht, zählt für die nächste.
func fortschreiben(ms: float) -> void:
	if not laeuft() or _bewegung_ms() == 0:
		return
	_ms += maxf(ms, 0.0)
	while _bewegung_ms() > 0 and _ms >= _bewegung_ms():
		var rest: float = _ms - _bewegung_ms()
		_ms = _bewegung_ms()
		_bild_rufen()
		if _schritt.art == ART_ANKUNFT:
			_erloes_rufen()
			return
		_szene_beginnen(ART_FAHRT if _schritt.art == ART_BELADEN else ART_ANKUNFT)
		_ms = rest
	_bild_rufen()


## Der rechte Knopf: „Leinen los“, „Weiter ›“ oder das Schlusswort. Steht der Erlös noch nicht, zeigt ihn der Tipp zuerst.
func weiter() -> void:
	if not laeuft():
		return
	match _schritt.art:
		ART_BEREIT:
			_anschluss.beginnen(_fahrt.schiff, _fahrt.hafen_a, _fahrt.hafen_b)
			_szene_beginnen(ART_BELADEN)
			_bild_rufen()
		ART_ANKUNFT:
			_schlussbild()
			_anschluss.fahrt_beenden()
			if _anschluss.band_vorhanden():
				_anschluss.band_zeigen()
				_zeigen(ART_BAND, "", _karte.schlusswort)
			else:
				_beenden()
		ART_BAND:
			_beenden()


## „Überspringen“ in „Beladen“ und „Fahrt“: sofort das Schlussbild der Ankunft, nie darüber hinaus.
func ueberspringen() -> void:
	if laeuft() and _schritt.art in [ART_BELADEN, ART_FAHRT]:
		_szene_beginnen(ART_ANKUNFT)
		_schlussbild()


## `true`, solange eine Szene steht.
func laeuft() -> bool:
	return _schritt != null


## Die stehende Szene oder `null`.
func schritt() -> EinstiegTeil1.Schritt:
	return _schritt


## Die Kopfzeile zum jetzigen Bild; `null` ohne Szene und beim Band.
func kopf() -> Kopf:
	if not laeuft() or _schritt.art == ART_BAND:
		return null
	var k: Kopf = Kopf.new()
	k.t_s = _t_s
	k.zeitraffer = _schritt.art == ART_FAHRT
	k.t_von_s = _fahrt.t_start if k.zeitraffer else _t_s
	k.t_bis_s = _fahrt.t_ankunft if k.zeitraffer else _t_s
	k.kasse = _betrag(_fahrt.kasse_roh)
	if _schritt.art == ART_ANKUNFT and _erloes_offen():
		k.erloes = _betrag(_fahrt.erloes_roh)
		k.erloes_steht = _erloes_steht
	return k


# Dauer der Bewegung in der stehenden Szene; 0, wenn nichts (mehr) läuft.
func _bewegung_ms() -> int:
	match _schritt.art:
		ART_BELADEN:
			return _texte.beladen_ms
		ART_FAHRT:
			return _texte.fahrt_ms
		ART_ANKUNFT:
			return 0 if _erloes_steht else _texte.loeschen_ms
	return 0


func _szene_beginnen(art: StringName) -> void:
	_ms = 0.0
	if art == ART_ANKUNFT:
		_zeit_rufen(_fahrt.t_ankunft)
		_zeigen(art, "", _karte.weiter, art if _erloes_offen() else EroeffnungWerte.ANKUNFT_GEBUCHT)
		return
	_zeit_rufen(_fahrt.t_start)
	_zeigen(art, _karte.ueberspringen, "")


func _schlussbild() -> void:
	if _erloes_steht:
		return
	_ms = _texte.loeschen_ms
	_bild_rufen()
	_erloes_rufen()


# Das Bild zur Zeit [member _ms] der stehenden Szene.
func _bild_rufen() -> void:
	match _schritt.art:
		ART_BELADEN:
			_anschluss.umschlag_zeigen(_fahrt.hafen_a, EroeffnungAnschluss.LADEN, _anteil_pm(), _fahrt.menge_teu)
		ART_FAHRT:
			# Formel `eroeffnung_zeit`.
			_zeit_rufen(_fahrt.t_start + Festkomma.rund_div((_fahrt.t_ankunft - _fahrt.t_start) * int(_ms),
					_texte.fahrt_ms, Fehlerzaehler.new()))
		ART_ANKUNFT:
			_anschluss.umschlag_zeigen(_fahrt.hafen_b, EroeffnungAnschluss.LOESCHEN, _anteil_pm(), _fahrt.menge_teu)


func _anteil_pm() -> int:
	return mini(_VOLL_PM, int(_ms * _VOLL_PM / _bewegung_ms()))


func _zeit_rufen(t_s: int) -> void:
	_t_s = t_s
	_anschluss.zeit_zeigen(t_s)


func _erloes_rufen() -> void:
	_erloes_steht = true
	_anschluss.erloes_zeigen(_fahrt.hafen_b, _betrag(_fahrt.erloes_roh))


func _erloes_offen() -> bool:
	return _fahrt.erloes_periode_roh != 0


func _betrag(roh: int) -> String:
	return StufenChips.betrag_text(roh, int(_karte.geld_skala), _karte.tausender_trenner)


func _beenden() -> void:
	_schritt = null
	_anschluss.beenden()
	beendet.emit()
	_einstieg.teil1_beenden()


# Der Name der Reederei steht zuletzt, damit Klammern darin keine Platzhalter sind.
func _zeigen(art: StringName, links: String, rechts: String, text_art: StringName = art) -> void:
	var s: EinstiegTeil1.Schritt = EinstiegTeil1.Schritt.new()
	s.art = art
	if art == ART_BAND:
		s.titel = _karte.titel(art)
		s.text = _karte.text(art, {})
	else:
		var werte: Dictionary = {"hafen_a": _fahrt.hafen_a_name, "hafen_b": _fahrt.hafen_b_name,
				"kasse": _betrag(_fahrt.kasse_roh), "name": _fahrt.reederei}
		s.titel = _texte.titel(text_art, werte)
		s.text = _texte.text(text_art, werte)
	s.links = links
	s.rechts = rechts
	_schritt = s
	schritt_gezeigt.emit(s)
