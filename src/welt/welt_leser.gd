## Lesesicht auf den Abschnitt `welt` der Regeldaten (ADR-0004, Weltdaten Regeln 2, 4, 5).
## Unveränderlich: kein Setter, Rückgaben sind Ganzzahlen oder frische Kopien. Alle Durchläufe laufen
## aufsteigend nach Kennung, Distanzpaare nach (`hafen_a`, `hafen_b`). Die Sortierung geschieht
## beim Bau, nicht beim Lesen.
class_name WeltLeser
extends RegelLeser

## Distanz für ein Hafenpaar ohne Eintrag, wo eine Ordnung „unbekannt hinter bekannt“ braucht
## (Zuteilung). [method distanz] selbst liefert für ein unbekanntes Paar 0; eine echte Distanz ist
## nie 0. Der Wegplan lässt Abschnitte über ein unbekanntes Paar weg ([method hat_distanz]).
const DISTANZ_UNBEKANNT: int = 0x7FFFFFFF
## Art für Regionen in `hat_kennung` und `feld`.
const ART_REGION: StringName = &"region"
## Art für Häfen in `hat_kennung` und `feld`.
const ART_HAFEN: StringName = &"hafen"
## Art für Schiffsklassen in `hat_kennung` und `feld`.
const ART_KLASSE: StringName = &"klasse"

# Listenschlüssel im Abschnitt je Art.
const _LISTEN: Dictionary = {
	ART_REGION: "regionen",
	ART_HAFEN: "haefen",
	ART_KLASSE: "schiffsklassen",
}

# Art -> aufsteigende Kennungen (PackedInt64Array).
var _kennungen: Dictionary = {}
# Art -> Kennung -> Feldname (StringName) -> Ganzzahl.
var _felder: Dictionary = {}
# Art -> Kennung -> Textschlüssel (StringName) aus `name_key`; fehlt das Feld, gibt es keinen Eintrag.
var _textschluessel: Dictionary = {}
# Aufsteigend sortierte Distanzpaare.
var _paare: Array[Vector2i] = []
# Vector2i(hafen_a, hafen_b) -> distanz.
var _distanzen: Dictionary = {}


## Baut den Leser aus dem geprüften Abschnitt `welt` (Dictionary, Zahlen als Strings, Aufbau wie
## Fixture `M`). Der Lader hat Aufbau und Zahlen geprüft; ein Wert, der keine Ganzzahl ist, wird
## als 0 gelesen. Die Eingabe bleibt unverändert, der Leser teilt keinen Container mit ihr.
static func aus_abschnitt(abschnitt: Dictionary) -> WeltLeser:
	var leser: WeltLeser = WeltLeser.new()
	for art: StringName in _LISTEN.keys():
		leser._eintraege_lesen(art, abschnitt.get(_LISTEN[art], []) as Array)
	leser._distanzen_lesen(abschnitt.get("distanzen", []) as Array)
	return leser


## Schlüssel des Abschnitts: `&"welt"`.
func schluessel() -> StringName:
	return &"welt"


## Gibt es einen Eintrag `id` der Art `art` (`&"region"`, `&"hafen"`, `&"klasse"`)? Unbekannte Art: falsch.
func hat_kennung(art: StringName, id: int) -> bool:
	if not _felder.has(art):
		return false
	return (_felder[art] as Dictionary).has(id)


## Kennungen der Regionen, aufsteigend; frische Kopie.
func regionen() -> PackedInt64Array:
	return _kennungen_von(ART_REGION)


## Kennungen der Häfen, aufsteigend; frische Kopie.
func haefen() -> PackedInt64Array:
	return _kennungen_von(ART_HAFEN)


## Kennungen der Schiffsklassen, aufsteigend; frische Kopie.
func klassen() -> PackedInt64Array:
	return _kennungen_von(ART_KLASSE)


## Distanzpaare (x = `hafen_a`, y = `hafen_b`), aufsteigend nach (`hafen_a`, `hafen_b`); frische Kopie.
func distanz_paare() -> Array[Vector2i]:
	return _paare.duplicate()


## Distanz zwischen zwei Häfen in sm. Vertrag: `hafen_a` < `hafen_b`; die Umkehrung liefert denselben
## Wert (die Tabelle ist symmetrisch). 0 für ein unbekanntes Paar (gültige Distanzen sind >= 30).
func distanz(hafen_a: int, hafen_b: int) -> int:
	var paar: Vector2i = Vector2i(mini(hafen_a, hafen_b), maxi(hafen_a, hafen_b))
	return _distanzen.get(paar, 0)


## Gibt es zum Paar eine Distanz? Falsch bei einem unbekannten Paar und für einen Hafen mit sich selbst
## ohne Eintrag; die Reihenfolge der Häfen ist gleichgültig. Eine 0 aus [method distanz] heißt „unbekannt“.
func hat_distanz(hafen_a: int, hafen_b: int) -> bool:
	return distanz(hafen_a, hafen_b) > 0


## Ganzzahlfeld `feld` des Eintrags `id` der Art `art` (Kennung, Verweis, Zahl oder Geld; Textfelder
## sind nicht lesbar). 0 für unbekannte Art, Kennung oder Feld (gültige Werte sind >= 1 oder Geld,
## das Wirtschaft festlegt; prüfen mit `hat_kennung`).
func feld(art: StringName, id: int, feld_name: StringName) -> int:
	if not hat_kennung(art, id):
		return 0
	return ((_felder[art] as Dictionary)[id] as Dictionary).get(feld_name, 0)


## Textschlüssel `name_key` des Eintrags `id` der Art `art` (Weltdaten Regel 7), etwa `hafen.hamburg`; leer für
## unbekannte Art, Kennung oder fehlendes Feld. Der Text selbst steht in der Texttabelle, nicht hier.
func text_schluessel(art: StringName, id: int) -> StringName:
	return (_textschluessel.get(art, {}) as Dictionary).get(id, &"")


## Betriebskosten je Tag der Schiffsklasse [param klasse] als Ganzzahl in Geld (Feld `betriebskosten_tag`,
## Wirtschaft und Abrechnung legen den Wert fest). Eine unbekannte Klasse liefert 0 und meldet
## `&"klasse_unbekannt"` mit der Klasse als Schlüssel an [param fehler] (Fehlerzähler E des Verlaufs);
## ohne Port bleibt die Meldung aus, der Aufrufer prüft dann mit [method hat_kennung]. Es gibt keinen
## stillen Standardwert: ein Aufrufer, der den Port übergibt, sieht jeden Fehlgriff.
func betriebskosten_tag(klasse: int, fehler: FehlerPort = null) -> int:
	if not hat_kennung(ART_KLASSE, klasse):
		if fehler != null:
			fehler.melden(&"klasse_unbekannt", klasse)
		return 0
	return feld(ART_KLASSE, klasse, &"betriebskosten_tag")


func _kennungen_von(art: StringName) -> PackedInt64Array:
	var liste: PackedInt64Array = _kennungen.get(art, PackedInt64Array())
	return liste.duplicate()


func _eintraege_lesen(art: StringName, liste: Array) -> void:
	var je_id: Dictionary = {}
	var je_schluessel: Dictionary = {}
	for roh: Variant in liste:
		var eintrag: Dictionary = roh as Dictionary
		var felder: Dictionary = {}
		for name: Variant in eintrag.keys():
			var gelesen: GanzzahlErgebnis = Ganzzahl.lesen(eintrag[name])
			if gelesen.ok:
				felder[StringName(String(name))] = gelesen.wert
		var kennung: int = _zahl(eintrag.get("id"))
		je_id[kennung] = felder
		var schluessel: Variant = eintrag.get("name_key")
		if schluessel is String and not (schluessel as String).is_empty():
			je_schluessel[kennung] = StringName(schluessel as String)
	var ids: Array = je_id.keys()
	ids.sort()
	var packed: PackedInt64Array = PackedInt64Array()
	for id: int in ids:
		packed.append(id)
	_kennungen[art] = packed
	_felder[art] = je_id
	_textschluessel[art] = je_schluessel


func _distanzen_lesen(liste: Array) -> void:
	for roh: Variant in liste:
		var zeile: Dictionary = roh as Dictionary
		var paar: Vector2i = Vector2i(_zahl(zeile.get("hafen_a")), _zahl(zeile.get("hafen_b")))
		_distanzen[paar] = _zahl(zeile.get("distanz"))
	var paare: Array = _distanzen.keys()
	paare.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return a.x < b.x or (a.x == b.x and a.y < b.y))
	for p: Vector2i in paare:
		_paare.append(p)


static func _zahl(roh: Variant) -> int:
	return Ganzzahl.lesen(roh).wert
