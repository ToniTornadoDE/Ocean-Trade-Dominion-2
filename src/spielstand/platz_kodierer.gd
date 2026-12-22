## Kodiert einen Platz in Scheiben (Spielstand-Story 041, ADR-0002 §10, TR-spielstand-015). Das Ergebnis ist
## byteweise dasselbe wie das von [method PlatzFormat.bauen]; nur die Arbeit verteilt sich auf viele kleine Einheiten.
##
## Ausweichweg für den Fall, dass das Kodieren in einem Zug über `c_max_us` liegt (Kern, Klasse B): Am Ereignisrand
## entsteht im Konstruktor eine tiefe Kopie der Abschnitte (die Zustandskopie gehört zum Ereignisrand, nicht zu den
## Scheiben, ADR-0002 §10), danach kodiert [method schritt] Scheibe für Scheibe aus dem Restbudget.
##
## Jede Einheit ist durch [constant KOSTEN_JE_EINHEIT_MAX] begrenzt, gezählt in Schritten (ein Knoten, ein Byte eines
## Teilstücks, ein Schlüssel beim Sammeln oder ein Zug beim Sortieren, ein Wort der Prüfsumme):
## - Text und Bytes gehen in Teilstücken von [constant TEILSTUECK_BYTES] in den Puffer.
## - Eine Tabelle sammelt und sortiert ihre Schlüssel in Stücken von [constant SCHRITTE_JE_EINHEIT]
##   (Bottom-up-Mergesort); ein Schlüssel und sein Wert sind getrennte Einheiten.
## - Der Block entsteht aus Kopf und Abschnittsteilen in Teilstücken; die Prüfsumme läuft in Blöcken von
##   [constant WORTE_JE_EINHEIT] Wörtern direkt über den Block (die Bytes des Prüfsummenfelds zählen als Null).
## Bewusste Ausnahmen (nicht unterteilt): der Fehlerpfad ([method _scheitern]) kodiert den Abschnitt noch einmal in einem
## Zug, um Pfad und Text von [method PlatzFormat.bauen] zu erhalten; er ist selten und sein Ergebnis ist kein Platz.
## Ein einzelner Schlüsseltext wird für den Vergleich ganz gelesen; seine Länge ist nicht begrenzt.
##
## Die Scheibe endet, sobald [method ScheibenPort.messen_us] seit ihrem Beginn das Budget erreicht; das Budget ist
## höchstens `c_max_us` (der Konstruktor deckelt es). Ist es 0 oder kleiner, läuft genau eine Einheit je Aufruf
## (gegen Stillstand). Die Zeit dient nur dem Abbruch und dem Bericht ([method groesste_scheibe_us]), nie als Urteil.
## Scheitert das Kodieren, nennt [method ergebnis] Abschnitt, Pfad und Text wie [method PlatzFormat.bauen].
class_name PlatzKodierer
extends RefCounted

## Wörter der Prüfsumme je Einheit.
const WORTE_JE_EINHEIT: int = 64
## Größe eines Teilstücks für Text, Bytes und den Zusammenbau des Blocks.
const TEILSTUECK_BYTES: int = 4096
## Schlüssel beim Sammeln oder Züge beim Sortieren je Einheit.
const SCHRITTE_JE_EINHEIT: int = 256
## Obergrenze der Kosten einer Einheit (in Schritten): ein Teilstück plus der Knoten, der es einleitet.
const KOSTEN_JE_EINHEIT_MAX: int = TEILSTUECK_BYTES + 1

enum _Phase { ABSCHNITT, ZUSAMMENSETZEN, PRUEFSUMME, FERTIG }
enum _TabellenZustand { SAMMELN, SORTIEREN, AUSGABE }


## Bottom-up-Mergesort in Schritten; Ganzzahlen nach Wert, Texte nach UTF-8-Bytes (wie [WertbaumKodierer]).
class _Sortierer:
	extends RefCounted
	var quelle: Array = []
	var ziel: Array = []
	var text: bool = false
	var breite: int = 1
	var start: int = 0
	var a: int = 0
	var a_ende: int = 0
	var b: int = 0
	var b_ende: int = 0
	var aus: int = 0
	var offen: bool = false

	func _init(werte: Array, ist_text: bool) -> void:
		quelle = werte
		ziel = werte.duplicate()
		text = ist_text

	func fertig() -> bool:
		return breite >= quelle.size()

	func _kleiner(x: Variant, y: Variant) -> bool:
		if text:
			return WertbaumKodierer.bytes_kleiner((x as String).to_utf8_buffer(), (y as String).to_utf8_buffer())
		return (x as int) < (y as int)

	## Führt höchstens [param maximal] Züge aus; liefert die Zahl der Züge (mindestens 1, solange noch Arbeit offen ist).
	func schritt(maximal: int) -> int:
		var getan: int = 0
		var n: int = quelle.size()
		while getan < maximal and breite < n:
			if not offen:
				if start >= n:
					var t: Array = quelle
					quelle = ziel
					ziel = t
					breite *= 2
					start = 0
					getan += 1
					continue
				a = start
				a_ende = mini(start + breite, n)
				b = a_ende
				b_ende = mini(start + 2 * breite, n)
				aus = start
				offen = true
			while getan < maximal and aus < b_ende:
				var nimm_a: bool = a < a_ende and (b >= b_ende or not _kleiner(quelle[b], quelle[a]))
				if nimm_a:
					ziel[aus] = quelle[a]
					a += 1
				else:
					ziel[aus] = quelle[b]
					b += 1
				aus += 1
				getan += 1
			if aus >= b_ende:
				offen = false
				start = b_ende
		return maxi(getan, 1)


## Ein offener Container beim Abstieg durch den Wertbaum.
class _Rahmen:
	extends RefCounted
	var liste: Array = []
	var tabelle: Dictionary = {}
	var ist_tabelle: bool = false
	var ganz: bool = false
	var zustand: int = _TabellenZustand.SAMMELN
	var alle: Array = []
	var gesammelt: int = 0
	var ganze: Array = []
	var texte: Array = []
	var sortierer: _Sortierer = null
	var schluessel: Array = []
	var wert_faellig: bool = false
	var i: int = 0

var _kopf: PlatzFormat.Kopf
var _abschnitte: Dictionary = {}
var _namen: Array[String] = []
var _sicherungszeit: int = 0
var _c_max_us: int = 0
var _phase: _Phase = _Phase.ABSCHNITT
var _abschnitt_index: int = 0
var _wurzel_offen: bool = true
var _puffer: PackedByteArray = PackedByteArray()
var _stapel: Array[_Rahmen] = []
var _roh: PackedByteArray = PackedByteArray()
var _roh_pos: int = 0
## Fertig kodierte Abschnitte: je [name, version, bytes].
var _fertige: Array = []
var _teile: Array = []
var _teil_index: int = 0
var _teil_pos: int = 0
var _zusammen_vorbereitet: bool = false
var _block: PackedByteArray = PackedByteArray()
var _pos: int = 0
var _h1: int = 1
var _h2: int = 1
var _ergebnis: PlatzFormat.Ergebnis = PlatzFormat.Ergebnis.new()
var _scheiben: int = 0
var _einheiten: int = 0
var _groesste_us: int = 0
var _kosten: int = 0
var _groesste_kosten: int = 0


## Legt die Zustandskopie an: [param abschnitte] (Schlüssel auf [PlatzFormat.Abschnitt]) wird tief kopiert, der Kopf
## und die Sicherungszeit aus [param uhr] gelten ab diesem Aufruf (dem Ereignisrand). [param c_max_us] (Kern, Klasse B)
## ist die Obergrenze jeder Scheibe.
func _init(kopf: PlatzFormat.Kopf, abschnitte: Dictionary, uhr: UhrPort, c_max_us: int) -> void:
	_kopf = _kopf_kopieren(kopf)
	_c_max_us = c_max_us
	_sicherungszeit = PlatzFormat.sicherungszeit_aus(uhr.jetzt_s())
	for s: Variant in abschnitte.keys():
		var a: PlatzFormat.Abschnitt = abschnitte[s] as PlatzFormat.Abschnitt
		_abschnitte[String(s)] = PlatzFormat.Abschnitt.new(a.version, _tief(a.inhalt))
		_namen.append(String(s))
	_namen.sort_custom(func(x: String, y: String) -> bool:
		return WertbaumKodierer.bytes_kleiner(x.to_utf8_buffer(), y.to_utf8_buffer()))


## true, sobald das Ergebnis feststeht (gebaut oder gescheitert).
func fertig() -> bool:
	return _phase == _Phase.FERTIG


## Das Ergebnis; erst nach [method fertig] gültig.
func ergebnis() -> PlatzFormat.Ergebnis:
	return _ergebnis


## Anzahl der Aufrufe von [method schritt].
func scheiben_zahl() -> int:
	return _scheiben


## Anzahl der Arbeitseinheiten über alle Scheiben.
func einheiten_zahl() -> int:
	return _einheiten


## Die längste gemessene Scheibe in Mikrosekunden (Bericht, kein Urteil).
func groesste_scheibe_us() -> int:
	return _groesste_us


## Die größten Kosten einer Einheit in Schritten (deterministisch; Grenze [constant KOSTEN_JE_EINHEIT_MAX]).
func groesste_einheit_kosten() -> int:
	return _groesste_kosten


## Eine Scheibe: arbeitet, bis das Budget (höchstens `c_max_us`) seit dem Beginn nach [param scheibe] erreicht ist.
## Bei [param budget_us] ≤ 0 läuft genau eine Einheit. Liefert [method fertig].
func schritt(scheibe: ScheibenPort, budget_us: int) -> bool:
	if _phase == _Phase.FERTIG:
		return true
	var budget: int = mini(budget_us, _c_max_us)
	var anfang_us: int = scheibe.messen_us()
	var jetzt_us: int = anfang_us
	while _phase != _Phase.FERTIG:
		_kosten = 1
		_einheit()
		_groesste_kosten = maxi(_groesste_kosten, _kosten)
		_einheiten += 1
		jetzt_us = scheibe.messen_us()
		if jetzt_us - anfang_us >= budget:
			break
	_scheiben += 1
	_groesste_us = maxi(_groesste_us, jetzt_us - anfang_us)
	return _phase == _Phase.FERTIG


## Kodiert den Rest in einem Zug, ohne Messung und ohne Grenze (Verstecken, ADR-0002 §10). Danach gilt [method fertig].
func abschliessen() -> void:
	while _phase != _Phase.FERTIG:
		_einheit()


func _einheit() -> void:
	match _phase:
		_Phase.ABSCHNITT:
			_abschnitt_einheit()
		_Phase.ZUSAMMENSETZEN:
			_zusammensetzen_einheit()
		_Phase.PRUEFSUMME:
			_pruefsumme_einheit()


func _abschnitt_einheit() -> void:
	if _roh_pos < _roh.size():
		_roh_teilstueck()
		return
	if _abschnitt_index >= _namen.size():
		_phase = _Phase.ZUSAMMENSETZEN
		return
	var name: String = _namen[_abschnitt_index]
	var abschnitt: PlatzFormat.Abschnitt = _abschnitte[name]
	if _wurzel_offen:
		_wurzel_offen = false
		_puffer = PackedByteArray()
		_stapel.clear()
		if not _schreibe_wert(abschnitt.inhalt):
			_scheitern(name, abschnitt)
		return
	if _stapel.is_empty():
		_fertige.append([name, abschnitt.version, _puffer])
		_puffer = PackedByteArray()
		_abschnitt_index += 1
		_wurzel_offen = true
		return
	var rahmen: _Rahmen = _stapel.back()
	var ok: bool = true
	if rahmen.ist_tabelle:
		ok = _tabellen_einheit(rahmen)
	else:
		if rahmen.i >= rahmen.liste.size():
			_stapel.pop_back()
			return
		var wert: Variant = rahmen.liste[rahmen.i]
		rahmen.i += 1
		ok = _schreibe_wert(wert)
	if not ok:
		_scheitern(name, abschnitt)


## Eine Einheit einer Tabelle: Sammeln, Sortieren, dann Schlüssel und Wert je für sich. false bei einem Fehler.
func _tabellen_einheit(rahmen: _Rahmen) -> bool:
	match rahmen.zustand:
		_TabellenZustand.SAMMELN:
			var ende: int = mini(rahmen.gesammelt + SCHRITTE_JE_EINHEIT, rahmen.alle.size())
			_kosten = maxi(1, ende - rahmen.gesammelt)
			while rahmen.gesammelt < ende:
				var schluessel: Variant = rahmen.alle[rahmen.gesammelt]
				rahmen.gesammelt += 1
				match typeof(schluessel):
					TYPE_INT:
						rahmen.ganze.append(schluessel)
					TYPE_STRING, TYPE_STRING_NAME:
						rahmen.texte.append(String(schluessel))
					_:
						return false
			if rahmen.gesammelt >= rahmen.alle.size():
				if not rahmen.ganze.is_empty() and not rahmen.texte.is_empty():
					return false
				rahmen.ganz = not rahmen.ganze.is_empty()
				rahmen.sortierer = _Sortierer.new(rahmen.ganze if rahmen.ganz else rahmen.texte, not rahmen.ganz)
				rahmen.zustand = _TabellenZustand.SORTIEREN
			return true
		_TabellenZustand.SORTIEREN:
			if rahmen.sortierer.fertig():
				rahmen.schluessel = rahmen.sortierer.quelle
				rahmen.sortierer = null
				rahmen.zustand = _TabellenZustand.AUSGABE
				return true
			_kosten = rahmen.sortierer.schritt(SCHRITTE_JE_EINHEIT)
			return true
	# AUSGABE
	if rahmen.i >= rahmen.schluessel.size():
		_stapel.pop_back()
		return true
	var s: Variant = rahmen.schluessel[rahmen.i]
	if rahmen.wert_faellig:
		rahmen.wert_faellig = false
		rahmen.i += 1
		return _schreibe_wert(rahmen.tabelle[s])
	rahmen.wert_faellig = true
	if rahmen.ganz:
		_puffer.append(WertbaumKodierer.TYP_GANZZAHL)
		_int64(s as int)
	else:
		_text_schreiben((s as String).to_utf8_buffer())
	return true


## Schreibt Text mit Kopf; lange Texte gehen in Teilstücken nach ([method _roh_teilstueck]).
func _text_schreiben(utf8: PackedByteArray) -> void:
	_puffer.append(WertbaumKodierer.TYP_TEXT)
	_int64(utf8.size())
	_roh_beginnen(utf8)


func _roh_beginnen(bytes: PackedByteArray) -> void:
	if bytes.size() <= TEILSTUECK_BYTES:
		_puffer.append_array(bytes)
		_kosten += bytes.size()
		return
	_roh = bytes
	_roh_pos = 0
	_roh_teilstueck()


func _roh_teilstueck() -> void:
	var ende: int = mini(_roh_pos + TEILSTUECK_BYTES, _roh.size())
	_puffer.append_array(_roh.slice(_roh_pos, ende))
	_kosten += ende - _roh_pos
	_roh_pos = ende
	if _roh_pos >= _roh.size():
		_roh = PackedByteArray()
		_roh_pos = 0


## Schreibt einen Wert; Container legen einen Rahmen an. false bei jedem Fehler (Art, Tiefe).
func _schreibe_wert(wert: Variant) -> bool:
	if _stapel.size() > WertbaumKodierer.MAX_TIEFE:
		return false
	match typeof(wert):
		TYPE_INT:
			_puffer.append(WertbaumKodierer.TYP_GANZZAHL)
			_int64(wert as int)
		TYPE_STRING, TYPE_STRING_NAME:
			_text_schreiben(String(wert).to_utf8_buffer())
		TYPE_PACKED_BYTE_ARRAY:
			var roh: PackedByteArray = wert
			_puffer.append(WertbaumKodierer.TYP_BYTES)
			_int64(roh.size())
			_roh_beginnen(roh)
		TYPE_ARRAY:
			var liste: Array = wert
			_puffer.append(WertbaumKodierer.TYP_LISTE)
			_int64(liste.size())
			var r: _Rahmen = _Rahmen.new()
			r.liste = liste
			_stapel.append(r)
		TYPE_DICTIONARY:
			var tabelle: Dictionary = wert
			_puffer.append(WertbaumKodierer.TYP_TABELLE)
			_int64(tabelle.size())
			var t: _Rahmen = _Rahmen.new()
			t.ist_tabelle = true
			t.tabelle = tabelle
			t.alle = tabelle.keys()
			_stapel.append(t)
		_:
			return false
	return true


## Der Abschnitt [param name] ist nicht kodierbar: der Einzug-Kodierer liefert Pfad und Text, damit die Meldung
## dieselbe ist wie in [method PlatzFormat.bauen]. Bewusste Ausnahme vom Budget (selten, kein Platz entsteht).
func _scheitern(name: String, abschnitt: PlatzFormat.Abschnitt) -> void:
	var kodiert: WertbaumKodierer.Ergebnis = WertbaumKodierer.kodieren(abschnitt.inhalt)
	_ergebnis.ok = false
	_ergebnis.fehler_abschnitt = name
	if kodiert.ok:
		_ergebnis.fehler_text = "Abschnitt \"%s\": Kodieren in Scheiben scheiterte, im Zug nicht (Programmfehler)" % name
	else:
		_ergebnis.fehler_pfad = kodiert.fehler_pfad
		_ergebnis.fehler_text = "Abschnitt \"%s\": %s" % [name, kodiert.fehler_text]
	_phase = _Phase.FERTIG


## Setzt den Block aus Kopf und Abschnittsteilen zusammen: die erste Einheit baut Kopf und Teileliste, jede weitere
## hängt ein Teilstück an.
func _zusammensetzen_einheit() -> void:
	if not _zusammen_vorbereitet:
		var laenge: int = PlatzFormat.KOPF_BYTES
		for f: Array in _fertige:
			var rahmen: PackedByteArray = PlatzFormat.abschnitt_rahmen(f[0] as String, f[1] as int, (f[2] as PackedByteArray).size())
			_teile.append(rahmen)
			_teile.append(f[2])
			laenge += rahmen.size() + (f[2] as PackedByteArray).size()
		_block = PlatzFormat.kopf_bytes(_kopf, _sicherungszeit, laenge, _namen.size())
		_kosten = _block.size()
		_zusammen_vorbereitet = true
		return
	if _teil_index >= _teile.size():
		_hash_vorbereiten()
		return
	var teil: PackedByteArray = _teile[_teil_index]
	var ende: int = mini(_teil_pos + TEILSTUECK_BYTES, teil.size())
	_block.append_array(teil.slice(_teil_pos, ende))
	_kosten = maxi(1, ende - _teil_pos)
	_teil_pos = ende
	if _teil_pos >= teil.size():
		_teil_index += 1
		_teil_pos = 0


func _hash_vorbereiten() -> void:
	var n: int = _block.size()
	_h1 = _schritt_hash(_schritt_hash(1, Pruefsumme.B1, Pruefsumme.P1, n & 0xFFFFFFFF), Pruefsumme.B1, Pruefsumme.P1, (n >> 32) & 0xFFFFFFFF)
	_h2 = _schritt_hash(_schritt_hash(1, Pruefsumme.B2, Pruefsumme.P2, n & 0xFFFFFFFF), Pruefsumme.B2, Pruefsumme.P2, (n >> 32) & 0xFFFFFFFF)
	_pos = 0
	_phase = _Phase.PRUEFSUMME


func _pruefsumme_einheit() -> void:
	var n: int = _block.size()
	var ende: int = mini(_pos + WORTE_JE_EINHEIT * 4, n)
	_kosten = maxi(1, (ende - _pos + 3) / 4)
	var feld_von: int = PlatzFormat.OFFSET_PRUEFSUMME
	var feld_bis: int = feld_von + DatenPruefsumme.FELD_BYTES
	while _pos < ende:
		var wort: int = 0
		if _pos < feld_von or _pos >= feld_bis:
			for k: int in 4:
				if _pos + k < n:
					wort |= _block[_pos + k] << (8 * k)
		_h1 = _schritt_hash(_h1, Pruefsumme.B1, Pruefsumme.P1, wort)
		_h2 = _schritt_hash(_h2, Pruefsumme.B2, Pruefsumme.P2, wort)
		_pos += 4
	if _pos >= n:
		_block.encode_s64(PlatzFormat.OFFSET_PRUEFSUMME, (_h1 << Pruefsumme.VERSCHIEBUNG) + _h2)
		_ergebnis.ok = true
		_ergebnis.bytes = _block
		_phase = _Phase.FERTIG


static func _schritt_hash(h: int, basis: int, modul: int, wort: int) -> int:
	return (h * basis + wort) % modul


func _int64(wert: int) -> void:
	var o: int = _puffer.size()
	_puffer.resize(o + 8)
	_puffer.encode_s64(o, wert)


static func _tief(wert: Variant) -> Variant:
	if wert is Array:
		return (wert as Array).duplicate(true)
	if wert is Dictionary:
		return (wert as Dictionary).duplicate(true)
	if wert is PackedByteArray:
		return (wert as PackedByteArray).duplicate()
	return wert


static func _kopf_kopieren(kopf: PlatzFormat.Kopf) -> PlatzFormat.Kopf:
	var k: PlatzFormat.Kopf = PlatzFormat.Kopf.new()
	k.formatversion = kopf.formatversion
	k.schema_version = kopf.schema_version
	k.regeldaten_version = kopf.regeldaten_version
	k.generation = kopf.generation
	k.journal_basis = kopf.journal_basis
	k.sicherungsnummer = kopf.sicherungsnummer
	k.spielzeit = kopf.spielzeit
	k.gruendungszeit = kopf.gruendungszeit
	return k
