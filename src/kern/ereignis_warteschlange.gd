## Warteschlange der Ereignisse und Terminkalender des Kerns (GDD Regeln 5 und 6).
##
## Geordnetes Array nach `EreignisSchluessel`; die Einfügefolge spielt keine Rolle.
## Bei gleichem Schlüssel gilt die Einfügefolge als stabiler Gleichstandsbruch.
## Ein Ereignis, dessen Schlüssel kleiner oder gleich dem des laufenden ist, wird
## nicht geplant; der Fehlerzähler steigt. Dasselbe gilt für Werte außerhalb des
## Bereichs (Zeit über 2^33−1).
class_name EreignisWarteschlange
extends RefCounted

var _schluessel: Array[EreignisSchluessel] = []
var _ereignisse: Array[Ereignis] = []
var _laufend: EreignisSchluessel = null
# Index der Identitäten `(art, quelle, nummer)` der wartenden Einträge: art -> (quelle · 2^32 + nummer -> Anzahl).
# Reine Ableitung aus `_ereignisse`; er geht weder in Prüfsumme noch in den Abschnitt `kern` ein.
var _index: Dictionary = {}


## Anzahl der wartenden Ereignisse.
func groesse() -> int:
	return _ereignisse.size()


## Wahr, wenn nichts wartet. Eine leere Warteschlange hat keinen Schlüssel.
func ist_leer() -> bool:
	return _ereignisse.is_empty()


## Schlüssel des nächsten Ereignisses, `null` wenn leer.
func naechster_schluessel() -> EreignisSchluessel:
	if _schluessel.is_empty():
		return null
	return _schluessel[0]


## Nächstes Ereignis ohne es zu entnehmen, `null` wenn leer.
func vorschau() -> Ereignis:
	if _ereignisse.is_empty():
		return null
	return _ereignisse[0]


## Schlüssel des laufenden Ereignisses, `null` wenn keines läuft.
func laufender_schluessel() -> EreignisSchluessel:
	return _laufend


## Wahr, wenn ein wartender Eintrag die Identität `(art, quelle, nummer)` trägt (Story 056). Das laufende
## Ereignis wartet nicht mehr. Ein Nachschlagen im Index, kein Durchlauf der Warteschlange.
func enthaelt(art: StringName, quelle: int, nummer: int) -> bool:
	var je_art: Dictionary = _index.get(art, {}) as Dictionary
	return je_art.has((quelle << 32) + nummer)


## Der wartende Eintrag mit der Identität `(art, quelle, nummer)` selbst (keine Kopie), sonst `null`. Nur für die
## Diagnose des Testbaus (Story 064): ein Durchlauf statt eines Index, denn der Index zählt nur und müsste bei
## doppelter Identität die Reihenfolge der Treffer pflegen; die Suche läuft nur im Testbau, nie auf einem Spielpfad.
## Tragen mehrere Einträge die Identität, liefert sie den ersten Treffer in Schlüsselordnung.
## Der Aufrufer darf den Eintrag nicht ändern.
func eintrag_zur_identitaet(art: StringName, quelle: int, nummer: int) -> Ereignis:
	if not enthaelt(art, quelle, nummer):
		return null
	for ereignis: Ereignis in _ereignisse:
		if ereignis.art == art and ereignis.quelle == quelle and ereignis.nummer == nummer:
			return ereignis
	return null


## Die Einträge in Schlüsselordnung als Kopien (Phase steckt im Schlüssel); für den Abschnitt `kern`.
func eintraege_kopieren() -> Array[Ereignis]:
	var kopie: Array[Ereignis] = []
	for ereignis: Ereignis in _ereignisse:
		kopie.append(ereignis_kopieren(ereignis))
	return kopie


## Die Phasen der Einträge, in derselben Reihenfolge wie [method eintraege_kopieren].
func phasen() -> PackedInt64Array:
	var liste: PackedInt64Array = PackedInt64Array()
	for s: EreignisSchluessel in _schluessel:
		liste.append(s.hoch & EreignisSchluessel.PHASE_MAX)
	return liste


## Setzt die untere Grenze des laufenden Ereignisses beim Laden; [param hoch] und [param tief] aus dem Schlüssel.
func laufenden_setzen(hoch: int, tief: int) -> void:
	_laufend = EreignisSchluessel.new()
	_laufend.hoch = hoch
	_laufend.tief = tief


## Plant ein Ereignis mit Phase und der Ordnung aus `ereignis.zeit`, `.quelle`, `.nummer`.
## Liefert `false` und erhöht `fehler`, wenn ein Wert außerhalb seines Bereichs liegt
## oder der Schlüssel kleiner oder gleich dem des laufenden Ereignisses ist.
func planen(ereignis: Ereignis, phase: int, fehler: Fehlerzaehler) -> bool:
	var s: EreignisSchluessel = EreignisSchluessel.bilden(
			ereignis.zeit, phase, ereignis.quelle, ereignis.nummer)
	if s == null:
		fehler.erhoehen()
		return false
	if _laufend != null and EreignisSchluessel.vergleichen(s, _laufend) <= 0:
		fehler.erhoehen()
		return false
	var pos: int = _obere_grenze(s)
	_schluessel.insert(pos, s)
	_ereignisse.insert(pos, ereignis)
	_index_eintragen(ereignis)
	return true


## Entnimmt das nächste Ereignis und macht es zum laufenden. `null` wenn leer.
func entnehmen() -> Ereignis:
	if _ereignisse.is_empty():
		return null
	_laufend = _schluessel.pop_front()
	var ereignis: Ereignis = _ereignisse.pop_front()
	_index_austragen(ereignis)
	return ereignis


## Beendet das laufende Ereignis; danach gilt keine untere Grenze mehr.
func laufendes_beenden() -> void:
	_laufend = null


func _index_eintragen(ereignis: Ereignis) -> void:
	var je_art: Dictionary = _index.get(ereignis.art, {}) as Dictionary
	var kennung: int = (ereignis.quelle << 32) + ereignis.nummer
	je_art[kennung] = int(je_art.get(kennung, 0)) + 1
	_index[ereignis.art] = je_art


func _index_austragen(ereignis: Ereignis) -> void:
	var je_art: Dictionary = _index[ereignis.art] as Dictionary
	var kennung: int = (ereignis.quelle << 32) + ereignis.nummer
	var anzahl: int = int(je_art[kennung]) - 1
	if anzahl > 0:
		je_art[kennung] = anzahl
		return
	je_art.erase(kennung)
	if je_art.is_empty():
		_index.erase(ereignis.art)


## Erste Stelle, an der ein Eintrag mit größerem Schlüssel als `s` steht.
func _obere_grenze(s: EreignisSchluessel) -> int:
	var lo: int = 0
	var hi: int = _schluessel.size()
	while lo < hi:
		var mitte: int = (lo + hi) >> 1
		if EreignisSchluessel.vergleichen(_schluessel[mitte], s) <= 0:
			lo = mitte + 1
		else:
			hi = mitte
	return lo


## Unabhängige Kopie: gleiche Einträge in gleicher Reihenfolge, eigene Schlüssel- und
## Ereignisobjekte und eigener Index der Identitäten, gleiche untere Grenze des laufenden Eintrags (Fork, Story 026).
func duplizieren() -> EreignisWarteschlange:
	var kopie: EreignisWarteschlange = EreignisWarteschlange.new()
	for s: EreignisSchluessel in _schluessel:
		kopie._schluessel.append(_schluessel_kopieren(s))
	for ereignis: Ereignis in _ereignisse:
		var neu: Ereignis = ereignis_kopieren(ereignis)
		kopie._ereignisse.append(neu)
		kopie._index_eintragen(neu)
	kopie._laufend = _schluessel_kopieren(_laufend)
	return kopie


## Kopie eines Ereignisses mit eigenem Werte-Array.
static func ereignis_kopieren(ereignis: Ereignis) -> Ereignis:
	var kopie: Ereignis = Ereignis.new()
	kopie.zeit = ereignis.zeit
	kopie.art = ereignis.art
	kopie.quelle = ereignis.quelle
	kopie.nummer = ereignis.nummer
	kopie.werte = ereignis.werte.duplicate()
	kopie.geplant_s = ereignis.geplant_s
	return kopie


static func _schluessel_kopieren(s: EreignisSchluessel) -> EreignisSchluessel:
	if s == null:
		return null
	var kopie: EreignisSchluessel = EreignisSchluessel.new()
	kopie.hoch = s.hoch
	kopie.tief = s.tief
	return kopie
