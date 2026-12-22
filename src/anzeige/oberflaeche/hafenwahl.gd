## Hafenwahl als Zustand des Investieren-Blatts (EO Story 011; GDD Entscheidungs-Oberfläche Regel 19, Edge Cases
## „nicht erschlossen“, „fünfter Hafen“, „Hafen mit Brennpunkt“; ADR-0007 §1; TR-oberflaeche-009).
##
## Häfen wählt der Spieler nur auf der Karte. Die Hafenwahl hält die Folge, wertet die Treffer der Karte und ruft die Karte
## mit einer von drei Formen: [constant FORM_WAEHLEN] (Linie anlegen, Folge in Reihenfolge), [constant FORM_EIN_HAFEN]
## (Schiffs- und Kaikauf, genau ein Platz) und [constant FORM_NUR_ZEIGEN] (Region erschließen, kein Treffer wirkt).
## Wählbare und nicht erschlossene Häfen kommen fertig aus der Lesesicht von Investitionen; die Grenzen der Hafenzahl
## aus den Regeldaten von Liniennetz und Takt. Die Sätze sind Schlüssel des besitzenden Systems, aufgelöst über die
## Textquelle. Die Hafenwahl sendet nie ein Kommando.
##
## Der Karten-Ruf ist injiziert: `func(form: StringName, folge: PackedInt64Array, hohl: PackedInt64Array) -> void`.
## [method karten_ruf_zu] baut ihn für die [Karte].
class_name Hafenwahl
extends RefCounted

## Keine Hafenwahl aktiv.
const FORM_KEINE: StringName = &""
## Form „Wählen“ (Linie anlegen): Folge von Häfen in Reihenfolge.
const FORM_WAEHLEN: StringName = &"waehlen"
## Form „ein Hafen“ (Schiffs- und Kaikauf): genau ein wählbarer Platz.
const FORM_EIN_HAFEN: StringName = &"ein_hafen"
## Form „nur zeigen“ (Region erschließen): Häfen der Region frei und hohl, kein Treffer wirkt.
const FORM_NUR_ZEIGEN: StringName = &"nur_zeigen"
## Satzschlüssel von Liniennetz und Takt: Hafen nicht erschlossen.
const S_NICHT_ERSCHLOSSEN: StringName = &"hafen_nicht_erschlossen"
## Satzschlüssel von Liniennetz und Takt: Hafenzahl einer Linie.
const S_HAEFEN_ZAHL: StringName = &"haefen_zahl"
## Satzschlüssel des Kopfs: „Nochmal tippen entfernt.“
const S_NOCHMAL_TIPPEN: StringName = &"oberflaeche.hafenwahl.nochmal_tippen"
## Kein Hafen gewählt (Form „ein Hafen“) oder Treffer ohne Hafen.
const KEIN_HAFEN: int = -1
## Treffer-Art der Karte: Hafen.
const TREFFER_HAFEN: StringName = &"hafen"
## Treffer-Art der Karte: Brennpunkt.
const TREFFER_BRENNPUNKT: StringName = &"brennpunkt"

## Folge, Wahl oder Satz haben sich geändert; das Sheet zeichnet neu.
signal geaendert

var _ruf: Callable
var _texte: Callable
var _brennpunkt_hafen: Callable
var _form: StringName = FORM_KEINE
var _waehlbar: PackedInt64Array = PackedInt64Array()
var _hohl: PackedInt64Array = PackedInt64Array()
var _folge: PackedInt64Array = PackedInt64Array()
var _min: int = 0
var _max: int = 0
var _satz_schluessel: StringName = &""


## [param karten_ruf] ruft die Karte (siehe Klassentext), [param texte] löst Satzschlüssel auf
## (`func(schluessel: StringName) -> String`), [param brennpunkt_hafen] liefert zum Brennpunkt den Hafen oder
## [constant KEIN_HAFEN] für einen Brennpunkt an einer Linie (`func(brennpunkt: int) -> int`).
func _init(karten_ruf: Callable, texte: Callable, brennpunkt_hafen: Callable) -> void:
	_ruf = karten_ruf
	_texte = texte
	_brennpunkt_hafen = brennpunkt_hafen


## Standard-Ruf für [param karte]: reicht Folge (Form „nur zeigen“: die Häfen der Region), Form und Hohl-Liste an
## [method Karte.hafenwahl]. Das Ende geht als leere Folge mit Form [constant FORM_KEINE]; die Karte unterscheidet es so
## von „Wählen ohne Startfolge und ohne hohle Häfen“.
static func karten_ruf_zu(karte: Karte) -> Callable:
	return func(form: StringName, folge: PackedInt64Array, hohl: PackedInt64Array) -> void:
		if karte == null:
			return
		if form == FORM_KEINE:
			karte.hafenwahl(PackedInt64Array(), FORM_KEINE)
		else:
			karte.hafenwahl(hohl if form == FORM_NUR_ZEIGEN else folge, form, hohl)


## Beginnt die Form „Wählen“ mit den wählbaren Häfen [param waehlbar], den nicht erschlossenen [param nicht_erschlossen]
## und der Startfolge [param start] (etwa der Hafen des Brennpunkts bei „Direkte Linie planen“). [param haefen_min] und
## [param haefen_max] sind die Grenzen der Hafenzahl einer Linie (Liniennetz und Takt).
func waehlen_beginnen(waehlbar: PackedInt64Array, nicht_erschlossen: PackedInt64Array, start: PackedInt64Array,
		haefen_min: int, haefen_max: int) -> void:
	_form = FORM_WAEHLEN
	_waehlbar = waehlbar.duplicate()
	_hohl = nicht_erschlossen.duplicate()
	_min = haefen_min
	_max = haefen_max
	_folge = PackedInt64Array()
	for h: int in start:
		if _waehlbar.has(h) and not _folge.has(h) and _folge.size() < _max:
			_folge.append(h)
	_satz_schluessel = &""
	_rufen()


## Beginnt die Form „ein Hafen“: [param waehlbar] sind die wählbaren Plätze, [param hohl] die nicht wählbaren (beim Kaikauf
## etwa Häfen mit voller Kaizahl; die Liste kommt fertig aus Investitionen und Netzstile).
func ein_hafen_beginnen(waehlbar: PackedInt64Array, hohl: PackedInt64Array) -> void:
	_form = FORM_EIN_HAFEN
	_waehlbar = waehlbar.duplicate()
	_hohl = hohl.duplicate()
	_folge = PackedInt64Array()
	_satz_schluessel = &""
	_rufen()


## Beginnt die Form „nur zeigen“ mit den Häfen [param region_haefen] der Region; kein Treffer wirkt.
func nur_zeigen_beginnen(region_haefen: PackedInt64Array) -> void:
	_form = FORM_NUR_ZEIGEN
	_waehlbar = PackedInt64Array()
	_hohl = region_haefen.duplicate()
	_folge = PackedInt64Array()
	_satz_schluessel = &""
	_rufen()


## Beendet die Hafenwahl ohne Kauf und ruft die Karte mit leerer Folge (Ende des Rufs). Ohne aktive Form wirkungslos.
func beenden() -> void:
	if _form == FORM_KEINE:
		return
	_form = FORM_KEINE
	_folge = PackedInt64Array()
	_waehlbar = PackedInt64Array()
	_hohl = PackedInt64Array()
	_satz_schluessel = &""
	if _ruf.is_valid():
		_ruf.call(FORM_KEINE, PackedInt64Array(), PackedInt64Array())
	geaendert.emit()


## Wertet einen Kartentreffer (Regel 19): „Hafen“ und „Brennpunkt an einem Hafen“ zählen als Treffer dieses Hafens, alle
## anderen Treffer ändern nichts und schließen nichts. Jeder gewertete Hafentreffer ruft die Karte erneut, auch wenn die
## Folge unverändert bleibt (dann mit Satz). Liefert true, wenn sich die Folge oder Wahl geändert hat.
func treffer(art: StringName, kennungen: PackedInt64Array) -> bool:
	if _form == FORM_KEINE or _form == FORM_NUR_ZEIGEN or kennungen.is_empty():
		return false
	var hafen: int = _hafen_zu(art, kennungen[0])
	if hafen == KEIN_HAFEN:
		return false
	var geaendert_: bool = false
	if _form == FORM_WAEHLEN:
		geaendert_ = _waehlen_treffer(hafen)
	elif _waehlbar.has(hafen) and not _folge.has(hafen):
		_folge = PackedInt64Array([hafen])
		_satz_schluessel = &""
		geaendert_ = true
	elif not _waehlbar.has(hafen):
		return false
	_rufen()
	return geaendert_


## Aktive Form ([constant FORM_KEINE] ohne Hafenwahl).
func form() -> StringName:
	return _form


## Wahr, solange eine Form aktiv ist.
func aktiv() -> bool:
	return _form != FORM_KEINE


## Gewählte Häfen in Reihenfolge (Kopie).
func folge() -> PackedInt64Array:
	return _folge.duplicate()


## Der gewählte Hafen der Form „ein Hafen“, sonst [constant KEIN_HAFEN].
func gewaehlt() -> int:
	return _folge[0] if _form == FORM_EIN_HAFEN and not _folge.is_empty() else KEIN_HAFEN


## Wahr, wenn „Weiter: Takt wählen“ (Form „Wählen“, 2 bis 4 Häfen) oder „Weiter“ (Form „ein Hafen“, ein Hafen gewählt) frei ist.
func weiter_frei() -> bool:
	match _form:
		FORM_WAEHLEN:
			return _folge.size() >= _min and _folge.size() <= _max
		FORM_EIN_HAFEN:
			return not _folge.is_empty()
	return false


## Satz im Sheet nach dem letzten Treffer (aufgelöst), leer ohne Satz.
func satz() -> String:
	if _satz_schluessel == &"" or not _texte.is_valid():
		return ""
	return _texte.call(_satz_schluessel)


## Zweite Kopfzeile der Form „Wählen“ („Nochmal tippen entfernt.“), sonst leer.
func kopf_hinweis() -> String:
	if _form != FORM_WAEHLEN or not _texte.is_valid():
		return ""
	return _texte.call(S_NOCHMAL_TIPPEN)


func _waehlen_treffer(hafen: int) -> bool:
	var i: int = _folge.find(hafen)
	if i >= 0:
		_folge.remove_at(i)
		_satz_schluessel = &""
		return true
	if _waehlbar.has(hafen):
		if _folge.size() >= _max:
			_satz_schluessel = S_HAEFEN_ZAHL
			return false
		_folge.append(hafen)
		_satz_schluessel = &""
		return true
	if _hohl.has(hafen):
		_satz_schluessel = S_NICHT_ERSCHLOSSEN
	return false


func _hafen_zu(art: StringName, kennung: int) -> int:
	if art == TREFFER_HAFEN:
		return kennung
	if art == TREFFER_BRENNPUNKT and _brennpunkt_hafen.is_valid():
		return _brennpunkt_hafen.call(kennung)
	return KEIN_HAFEN


func _rufen() -> void:
	if _ruf.is_valid():
		_ruf.call(_form, _folge.duplicate(), _hohl.duplicate())
	geaendert.emit()
