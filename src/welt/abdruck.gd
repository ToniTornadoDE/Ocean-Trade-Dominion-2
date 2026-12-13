## Abdruck eines Abschnitts der Regeldaten (ADR-0004 Abschnitt 3, Weltdaten Regel 14).
## SHA-256 über die kanonische Kodierung des normalisierten Abschnitts, 64 Hex-Zeichen klein.
## Lader und Bauwerkzeug rechnen mit diesem Code.
##
## Normalisierung:
## - Ein Zahlen-String, den `Ganzzahl.lesen` annimmt, wird zur Ganzzahl (`"65"` und `"65.0"` gleich).
## - Jeder andere Wert bleibt Text; Fließkomma, Wahrheitswert und null (Defekte) werden zu einem
##   Text mit Artmarke, damit auch ungültiger Inhalt einen Abdruck hat.
## - Eine Liste von Einträgen (nur Tabellen) wird nach der Kodierung ihrer Einträge sortiert; die
##   Reihenfolge in der Datei ist bedeutungslos. Eine Liste mit anderen Elementen (etwa `takt_stufen_s`)
##   behält ihre Reihenfolge, denn sie kann Bedeutung tragen (ADR-0004 Abschnitt 3).
## - Die Schlüssel `regeldaten_version` und `abdruck` auf oberster Ebene des Abschnitts zählen nicht.
class_name Abdruck
extends RefCounted

## Schlüssel, die auf oberster Ebene des Abschnitts nicht in den Abdruck eingehen.
const AUSGENOMMEN: Array[String] = ["regeldaten_version", "abdruck"]
## Text für Inhalt unterhalb von `WertbaumKodierer.MAX_TIEFE`; der Abdruck bleibt berechenbar.
const _ZU_TIEF: String = "<zu_tief>"


## Abdruck von `abschnitt_roh` (Abschnitt als Dictionary, Zahlen als Strings). Nimmt auch
## ungültigen Inhalt an und verändert die Eingabe nicht. Liefert "" nur, wenn das Kodieren scheitert.
static func rechnen(abschnitt_roh: Dictionary) -> String:
	var inhalt: Dictionary = {}
	for schluessel: Variant in abschnitt_roh.keys():
		if schluessel is String and AUSGENOMMEN.has(schluessel):
			continue
		inhalt[str(schluessel)] = abschnitt_roh[schluessel]
	var norm: Variant = _normalisieren(inhalt, 0)
	var kodiert: WertbaumKodierer.Ergebnis = WertbaumKodierer.kodieren(norm)
	if not kodiert.ok:
		return ""
	return _sha256_hex(kodiert.bytes)


static func _sha256_hex(bytes: PackedByteArray) -> String:
	var ctx: HashingContext = HashingContext.new()
	if ctx.start(HashingContext.HASH_SHA256) != OK:
		return ""
	ctx.update(bytes)
	return ctx.finish().hex_encode()


static func _normalisieren(wert: Variant, tiefe: int) -> Variant:
	if tiefe >= WertbaumKodierer.MAX_TIEFE:
		return _ZU_TIEF
	match typeof(wert):
		TYPE_STRING, TYPE_STRING_NAME:
			var gelesen: GanzzahlErgebnis = Ganzzahl.lesen(String(wert))
			if gelesen.ok:
				return gelesen.wert
			return String(wert)
		TYPE_INT:
			return wert
		TYPE_DICTIONARY:
			var tabelle: Dictionary = wert
			var ergebnis: Dictionary = {}
			for schluessel: Variant in tabelle.keys():
				ergebnis[str(schluessel)] = _normalisieren(tabelle[schluessel], tiefe + 1)
			return ergebnis
		TYPE_ARRAY:
			return _liste_sortiert(wert, tiefe)
		_:
			return "<%s>%s" % [type_string(typeof(wert)), str(wert)]


# Normalisiert jeden Eintrag; eine Liste aus lauter Tabellen wird nach der kanonischen Kodierung
# (Bytes lexikographisch) sortiert, jede andere Liste behält ihre Reihenfolge.
static func _liste_sortiert(liste: Array, tiefe: int) -> Array:
	var nur_tabellen: bool = true
	for eintrag: Variant in liste:
		if typeof(eintrag) != TYPE_DICTIONARY:
			nur_tabellen = false
	if not nur_tabellen:
		var unsortiert: Array = []
		for eintrag: Variant in liste:
			unsortiert.append(_normalisieren(eintrag, tiefe + 1))
		return unsortiert
	var paare: Array[Array] = []
	for eintrag: Variant in liste:
		var norm: Variant = _normalisieren(eintrag, tiefe + 1)
		paare.append([WertbaumKodierer.kodieren(norm).bytes, norm])
	paare.sort_custom(func(a: Array, b: Array) -> bool:
		return WertbaumKodierer.bytes_kleiner(a[0], b[0]))
	var ergebnis: Array = []
	for paar: Array in paare:
		ergebnis.append(paar[1])
	return ergebnis
