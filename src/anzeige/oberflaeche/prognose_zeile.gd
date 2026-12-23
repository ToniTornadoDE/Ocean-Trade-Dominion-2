## Prognose-Zeile eines Kandidaten-Felds (EO Story 007; GDD Entscheidungs-Oberfläche Regel 16, AC-20; Prognose Regel 9,
## AC-43). Setzt Zeile 2 aus den Wörtern der Prognose zusammen („Plus · groß · lohnt ab morgen“, „ · vorläufig“ am Ende,
## „wird gerechnet“, „keine Prognose“) und bestimmt die Feldhöhe beim Öffnen (K10, K11). Nie Zahl, Betrag oder Prozent:
## Die Zeile liest nur Stufe, „lohnt ab“-Schlüssel und Zustand aus der [PrognoseLesesicht]. Reine Rechnung ohne Knoten.
##
## Alle Wörter sind Sprachschlüssel aus `assets/data/darstellung/prognose_zeile.json`; die Wortformen gehören der Prognose,
## die Oberfläche setzt sie nur zusammen. Das Messing-Strichmuster steht nur vor einer Stufe und gilt als Dekoration: Der
## Screenreader liest nur [member Inhalt.text] (die Zuordnung prüft Story 023 im Web-Build).
class_name PrognoseZeile
extends RefCounted

## Sprachschlüssel der Zeile (ohne die `prognose.lohnt.*`-Schlüssel, die die Lesesicht je Kandidat trägt).
const S_PLUS: String = "prognose.stufe.plus"
const S_MINUS: String = "prognose.stufe.minus"
const S_GROESSEN: Array[String] = ["prognose.stufe.klein", "prognose.stufe.mittel", "prognose.stufe.gross"]
const S_KAUM: String = "prognose.stufe.kaum"
const S_TRENNER: String = "prognose.trenner"
const S_VORLAEUFIG: String = "prognose.vorlaeufig"
const S_GERECHNET: String = "prognose.wird_gerechnet"
const S_KEINE: String = "prognose.keine"
## Präfix der „lohnt ab“-Schlüssel (Stellschraube `messpunkte_lohnt`).
const S_LOHNT_PRAEFIX: String = "prognose.lohnt."


## Werte aus `assets/data/darstellung/prognose_zeile.json`.
class Werte:
	extends RefCounted

	## Pfad der Werte-Datei.
	const DATEI: String = "res://assets/data/darstellung/prognose_zeile.json"

	## Feldhöhe in dp, wenn Feldname und längste Prognose-Zeile passen (GDD `zeile_h`, 60).
	var zeile_h: float = 0.0
	## Zuwachs um eine Zeile in dp, sonst (GDD Regel 16: 20 dp, also 80).
	var zeile_zuwachs: float = 0.0
	## Ab so vielen ms nach der Anforderung steht vor dem ersten Messpunkt „wird gerechnet“ (GDD Regel 16: 150).
	var rechnet_ab_ms: int = 0
	## Texte nach Sprachschlüssel.
	var texte: Dictionary[String, String] = {}

	## Liest [param roh]; `null` bei ungültigem JSON, fehlendem oder ungültigem Feld oder fehlendem Pflichtschlüssel.
	static func aus_text(roh: String) -> Werte:
		var daten: Variant = JSON.parse_string(roh)
		if not (daten is Dictionary):
			return null
		var d: Dictionary = daten
		for feld: String in ["zeile_h", "zeile_zuwachs", "rechnet_ab_ms"]:
			var wert: Variant = d.get(feld)
			if not (wert is float or wert is int) or float(wert) <= 0.0:
				return null
		if not is_equal_approx(float(d["rechnet_ab_ms"]), roundf(float(d["rechnet_ab_ms"]))):
			return null
		if not (d.get("texte") is Dictionary):
			return null
		var w: Werte = Werte.new()
		w.zeile_h = float(d["zeile_h"])
		w.zeile_zuwachs = float(d["zeile_zuwachs"])
		w.rechnet_ab_ms = int(d["rechnet_ab_ms"])
		for k: Variant in (d["texte"] as Dictionary):
			var v: Variant = d["texte"][k]
			if not (k is String and v is String):
				return null
			w.texte[k] = v
		var pflicht: Array[String] = [S_PLUS, S_MINUS, S_KAUM, S_TRENNER, S_VORLAEUFIG, S_GERECHNET, S_KEINE]
		pflicht.append_array(S_GROESSEN)
		for k: String in pflicht:
			if not w.texte.has(k):
				return null
		return w


## Inhalt von Zeile 2: Text (liest der Screenreader) und ob davor das Messing-Strichmuster steht (Dekoration).
class Inhalt:
	extends RefCounted

	## Text der Zeile; leer vor `rechnet_ab_ms`.
	var text: String = ""
	## Wahr, wenn das Messing-Strichmuster vor dem Text steht (nur vor einer Stufe).
	var muster: bool = false
	## Das Muster ist Dekoration und wird nicht vorgelesen (Prognose AC-43).
	var muster_dekoration: bool = true
	## Stufe des Kandidaten (Vorzeichen: Plus oder Minus; 0: „kaum Wirkung“); gilt nur mit [member muster].
	var stufe_idx: int = 0
	## „ · vorläufig“ am Ende von [member text], solange der Lauf reift; sonst leer.
	var zusatz: String = ""
	## Wahr, solange noch kein Messpunkt da ist (auch bevor „wird gerechnet“ steht).
	var rechnet: bool = false


var _werte: Werte


## [param werte]: geprüfte Werte ([method Werte.aus_text]).
func _init(werte: Werte) -> void:
	_werte = werte


## Zeile 2 zu [param kandidat] (aus einer gültigen Sicht, siehe [method PrognoseSteuerung.kandidat_zu]; `null`, solange
## nichts geliefert ist). [param seit_anforderung_ms]: Zeit seit der letzten Anforderung, vom Aufrufer gemessen.
func inhalt(kandidat: PrognoseLesesicht.Kandidat, seit_anforderung_ms: int) -> Inhalt:
	var aus: Inhalt = Inhalt.new()
	if kandidat != null and kandidat.keine_prognose:
		aus.text = _t(S_KEINE)
		return aus
	if kandidat == null or not kandidat.erreicht:
		aus.rechnet = true
		aus.text = _t(S_GERECHNET) if seit_anforderung_ms >= _werte.rechnet_ab_ms else ""
		return aus
	var lohnt: String = ""
	if kandidat.lohnt_ab_da and kandidat.lohnt_ab_schluessel != &"":
		lohnt = _t(String(kandidat.lohnt_ab_schluessel))
	aus.text = _zusammen(kandidat.stufe_idx, lohnt, kandidat.vorlaeufig)
	aus.muster = true
	aus.stufe_idx = kandidat.stufe_idx
	if kandidat.vorlaeufig:
		aus.zusatz = _t(S_TRENNER) + _t(S_VORLAEUFIG)
	return aus


## Alle Texte, die in Zeile 2 stehen können: jede Stufe, „lohnt ab“ nur bei Plus, je mit und ohne „ · vorläufig“, dazu
## „wird gerechnet“ und „keine Prognose“.
func moegliche_zeilen() -> Array[String]:
	var lohnt: Array[String] = [""]
	for k: String in _werte.texte:
		if k.begins_with(S_LOHNT_PRAEFIX):
			lohnt.append(_werte.texte[k])
	var aus: Array[String] = [_t(S_GERECHNET), _t(S_KEINE)]
	var ohne: Array[String] = [""]
	for stufe: int in range(-S_GROESSEN.size(), S_GROESSEN.size() + 1):
		var je_stufe: Array[String] = lohnt if stufe > 0 else ohne
		for l: String in je_stufe:
			for vorl: bool in [false, true]:
				aus.append(_zusammen(stufe, l, vorl))
	return aus


## Feldhöhe aller Felder des Sheets, einmal beim Öffnen bestimmt (K10, K11): [member Werte.zeile_h], wenn jeder Name aus
## [param namen] in Zeile 1 ([param zeile1_b] dp) und jede mögliche Zeile in Zeile 2 ([param zeile2_b] dp, ohne Muster)
## passt; sonst eine Zeile mehr. Namen werden nie gekürzt. [param messen]: `func(text: String) -> float` liefert die
## Textbreite in dp in der Schrift des Felds; [param messen_zeile2] misst Zeile 2, wenn sie eine andere Schriftgröße hat.
func feld_h(namen: Array[String], zeile1_b: float, zeile2_b: float, messen: Callable,
		messen_zeile2: Callable = Callable()) -> float:
	var messen_2: Callable = messen_zeile2 if messen_zeile2.is_valid() else messen
	for name: String in namen:
		if float(messen.call(name)) > zeile1_b:
			return _werte.zeile_h + _werte.zeile_zuwachs
	for zeile: String in moegliche_zeilen():
		if float(messen_2.call(zeile)) > zeile2_b:
			return _werte.zeile_h + _werte.zeile_zuwachs
	return _werte.zeile_h


func _zusammen(stufe: int, lohnt: String, vorlaeufig: bool) -> String:
	var teile: Array[String] = []
	if stufe == 0:
		teile.append(_t(S_KAUM))
	else:
		teile.append(_t(S_PLUS if stufe > 0 else S_MINUS))
		teile.append(_t(S_GROESSEN[clampi(absi(stufe), 1, S_GROESSEN.size()) - 1]))
	if lohnt != "":
		teile.append(lohnt)
	if vorlaeufig:
		teile.append(_t(S_VORLAEUFIG))
	return _t(S_TRENNER).join(teile)


func _t(schluessel: String) -> String:
	return _werte.texte.get(schluessel, "")
