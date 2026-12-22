## Brücke zum Browser-Skript `window.otdPlattform` über `JavaScriptBridge` (ADR-0009 §1, ADR-0003).
##
## Der einzige Ort neben den anderen Host-Adaptern, der `JavaScriptBridge` für die Plattform nutzt. Der Rückruf wird in
## einem Feld gehalten und hat genau einen Parameter vom Typ `Array` (ADR-0002 §3, ADR-0003 §6). Außerhalb des
## Web-Builds ist [method verfuegbar] falsch und jede andere Methode ohne Wirkung.
class_name WebBruecke
extends PlattformBruecke

## Name des Skript-Objekts am `window`.
const SKRIPT_NAME: String = "otdPlattform"

var _skript: JavaScriptObject = null
var _js_rueckruf: JavaScriptObject = null
var _ziel: Callable = Callable()


## `true`, wenn `window.otdPlattform` ein Objekt ist.
func verfuegbar() -> bool:
	return _skript_holen() != null


## Meldet [param ziel] an und gibt den JS-Rückruf an das Skript weiter.
func rueckruf_anmelden(ziel: Callable) -> void:
	_ziel = ziel
	var skript: JavaScriptObject = _skript_holen()
	if skript == null:
		return
	if _js_rueckruf == null:
		_js_rueckruf = JavaScriptBridge.create_callback(_auf_meldung)
	skript.call("rueckrufSetzen", _js_rueckruf)


## Siehe [method PlattformBruecke.feld_oeffnen].
func feld_oeffnen(feld: int, art: StringName, vorgabe: String, rechteck_css: Rect2) -> void:
	var skript: JavaScriptObject = _skript_holen()
	if skript != null:
		skript.call("feldOeffnen", feld, String(art), vorgabe, rechteck_css.position.x, rechteck_css.position.y,
				rechteck_css.size.x, rechteck_css.size.y)


## Siehe [method PlattformBruecke.feld_setzen].
func feld_setzen(text: String) -> void:
	var skript: JavaScriptObject = _skript_holen()
	if skript != null:
		skript.call("feldSetzen", text)


## Siehe [method PlattformBruecke.feld_schliessen].
func feld_schliessen() -> void:
	var skript: JavaScriptObject = _skript_holen()
	if skript != null:
		skript.call("feldSchliessen")


## Siehe [method PlattformBruecke.fenster_breite_css]: die Breite des Canvas; 0, ohne Skript.
func fenster_breite_css() -> float:
	var skript: JavaScriptObject = _skript_holen()
	if skript == null:
		return 0.0
	var breite: Variant = skript.call("fensterBreite")
	return float(breite) if breite is int or breite is float else 0.0


## Siehe [method PlattformBruecke.geraet_lesen_roh]; `""` ohne Skript.
func geraet_lesen_roh(schluessel: String) -> String:
	var skript: JavaScriptObject = _skript_holen()
	if skript == null:
		return ""
	var wert: Variant = skript.call("geraetLesen", schluessel)
	return wert if wert is String else ""


## Siehe [method PlattformBruecke.geraet_schreiben_roh]; `false` ohne Skript.
func geraet_schreiben_roh(schluessel: String, wert: String) -> bool:
	var skript: JavaScriptObject = _skript_holen()
	if skript == null:
		return false
	return skript.call("geraetSchreiben", schluessel, wert) == true


## Siehe [method PlattformBruecke.tippflaeche_setzen]; der Inhalt geht als Base64 über die Brücke.
func tippflaeche_setzen(kennung: int, art: StringName, rechteck_css: Rect2, beschriftung: String,
		inhalt: PackedByteArray, grenze: int) -> bool:
	var skript: JavaScriptObject = _skript_holen()
	if skript == null:
		return false
	# Ein leerer Puffer wird ohne raw_to_base64 zum leeren Text (wie im IdbAdapter).
	var text: String = Marshalls.raw_to_base64(inhalt) if not inhalt.is_empty() else ""
	return skript.call("tippSetzen", kennung, String(art), rechteck_css.position.x, rechteck_css.position.y,
			rechteck_css.size.x, rechteck_css.size.y, beschriftung, text, grenze) == true


## Siehe [method PlattformBruecke.tippflaeche_bewegen].
func tippflaeche_bewegen(kennung: int, rechteck_css: Rect2) -> void:
	var skript: JavaScriptObject = _skript_holen()
	if skript != null:
		skript.call("tippBewegen", kennung, rechteck_css.position.x, rechteck_css.position.y,
				rechteck_css.size.x, rechteck_css.size.y)


## Siehe [method PlattformBruecke.tippflaeche_entfernen].
func tippflaeche_entfernen(kennung: int) -> void:
	var skript: JavaScriptObject = _skript_holen()
	if skript != null:
		skript.call("tippEntfernen", kennung)


func _skript_holen() -> JavaScriptObject:
	if _skript != null:
		return _skript
	if not OS.has_feature("web"):
		return null
	if str(JavaScriptBridge.eval("typeof window.%s" % SKRIPT_NAME, true)) != "object":
		return null
	_skript = JavaScriptBridge.get_interface(SKRIPT_NAME)
	return _skript


## Liest den JSON-Text einer Meldung `[art, wert, feld]`. Ergibt `[art: StringName, wert: Variant, feld: int]` oder ein
## leeres Array, wenn der Text kein Array mit mindestens einer Art ist; ein fehlendes oder falsches Feld ergibt -1.
static func meldung_lesen(text: String) -> Array:
	var json: JSON = JSON.new()
	if json.parse(text) != OK or not json.data is Array:
		return []
	var felder: Array = json.data
	if felder.is_empty() or not felder[0] is String:
		return []
	var wert: Variant = felder[1] if felder.size() > 1 else null
	var feld: Variant = felder[2] if felder.size() > 2 else null
	return [StringName(felder[0]), wert, int(feld) if feld is int or feld is float else -1]


# Rückruf des Skripts: genau ein Parameter args: Array. Das Skript ruft `rueckruf([json])`; `JavaScriptBridge` reicht
# das JS-Array als [JavaScriptObject] durch (wie beim IdbAdapter), dessen Element 0 der JSON-Text der Meldung ist. Ein
# direkt übergebener String wird ebenso angenommen.
func _auf_meldung(args: Array) -> void:
	if args.is_empty() or not _ziel.is_valid():
		return
	var text: Variant = args[0]
	if text is JavaScriptObject:
		text = (text as JavaScriptObject).get("0")
	if not text is String:
		return
	var gelesen: Array = meldung_lesen(text)
	if not gelesen.is_empty():
		_ziel.call(gelesen[0], gelesen[1], gelesen[2])
