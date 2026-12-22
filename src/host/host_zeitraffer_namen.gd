## Namen für die Zeilen von Rückkehr-Halbblatt und Logbuch und für ihre Ergebniskarten (Zeitraffer Story 014 und 016, GDD
## `design/gdd/zeitraffer-rueckkehr-logbuch.md` Regel 17; UX-Spec `design/ux/zeitraffer.md`, Datenquellen).
##
## Häfen, Regionen und Anlässe tragen in den Weltdaten Textschlüssel; [param texte] löst sie erst beim Aufruf auf, weil die
## Texttabelle der Oberfläche nach dem Zeitraffer eingerichtet wird. Der Name der KI-Reederei ist `ki_name` (Klasse B, im
## MVP eine KI). Ereignisse und Linien stehen nur in den Lesesichten eines Snapshots. Fehlt ein Name, steht ein Wort, nie
## die Kennung: Ein Ereignis verlässt seine Lesesicht `nachlauf_s` nach dem Ende, seine Zeile bleibt länger im Logbuch.
class_name HostZeitrafferNamen
extends RefCounted

## Fächer der Grundsätze in der Reihenfolge ihres Fach-Codes (Engpass: am_kai 0, beim_laden 1, bei_stau 2).
const FAECHER: Array[StringName] = [&"am_kai", &"beim_laden", &"bei_stau"]
## Textschlüssel „{anlass} in {hafen}“.
const TEXT_EREIGNIS_ORT: StringName = &"zr.lb_ereignis_ort"
## Textschlüssel eines Ereignisses, das nicht mehr in der Lesesicht steht.
const TEXT_EREIGNIS_OHNE: StringName = &"zr.lb_ereignis_ohne"
## Textschlüssel einer Reederei ohne Namen.
const TEXT_REEDEREI_OHNE: StringName = &"zr.lb_reederei_ohne"
## Trenner der Häfen einer Linie, wie auf der Infokarte.
const TRENNER_HAEFEN: String = " – "

var _welt: WeltLeser
var _ki_name: String
var _texte: Callable
var _werte: ZeitrafferBildWerte
var _grundsaetze: GrundsaetzeBlatt.Werte


## [param welt] liefert die Textschlüssel (null: keine Hafen- und Regionsnamen), [param texte] ist
## `func(StringName) -> String`, [param werte] trägt die Satzbausteine, [param grundsaetze] die Namen von Fach und Wahl.
func _init(welt: WeltLeser, ki_name: String, texte: Callable, werte: ZeitrafferBildWerte,
		grundsaetze: GrundsaetzeBlatt.Werte) -> void:
	_welt = welt
	_ki_name = ki_name
	_texte = texte
	_werte = werte
	_grundsaetze = grundsaetze


## Namensquelle `func(art: StringName, wert: int) -> String` für [method LogbuchBlatt.zeilen_text], gültig für die
## Ereignisse im [param snapshot].
func zeilen_namen(snapshot: Snapshot) -> Callable:
	var ereignisse: Dictionary[int, String] = {}
	for e: EreignisseLesesicht.EreignisSicht in HostZeitraffer.ereignisse_der_sicht(snapshot):
		ereignisse[e.kennung] = _werte.text(TEXT_EREIGNIS_ORT).replace("{anlass}", _text(StringName(e.anlass_key))) \
				.replace("{hafen}", _welt_name(WeltLeser.ART_HAFEN, e.hafen))
	return func(art: StringName, wert: int) -> String:
		match art:
			LogbuchBlatt.NAME_HAFEN:
				return _welt_name(WeltLeser.ART_HAFEN, wert)
			LogbuchBlatt.NAME_REGION:
				return _welt_name(WeltLeser.ART_REGION, wert)
			LogbuchBlatt.NAME_REEDEREI:
				return _ki_name if _ki_name != "" else _werte.text(TEXT_REEDEREI_OHNE)
			LogbuchBlatt.NAME_EREIGNIS:
				# Bezug B = k · 2^32 + Wert 5 ([LogbuchUebernahme]).
				return ereignisse.get(wert >> 32, _werte.text(TEXT_EREIGNIS_OHNE))
		return ""


## Namensquelle `func(zeile: NachweisLesesicht.Zeile) -> PackedStringArray` für
## [member ErgebniskarteDatenAusFenster.Bausteine.namen]: [Ziel, alter Wert, neuer Wert]; Werte nur beim Grundsatz.
## Linien heißen nach ihren Häfen im [param snapshot].
func karten_namen(snapshot: Snapshot) -> Callable:
	var netz: LiniennetzLesesicht = snapshot.sicht(Karte.SICHT_LINIENNETZ) as LiniennetzLesesicht \
			if snapshot != null else null
	return func(zeile: NachweisLesesicht.Zeile) -> PackedStringArray:
		match zeile.art:
			NachweisSatz.ART_KAI_KAUFEN:
				return PackedStringArray([_welt_name(WeltLeser.ART_HAFEN, zeile.ziel)])
			NachweisSatz.ART_GRUNDSATZ:
				return PackedStringArray([_fach_name(zeile.ziel), _wahl_name(zeile.ziel, zeile.alter_wert),
						_wahl_name(zeile.ziel, zeile.neuer_wert)])
			NachweisLesesicht.ART_REST:
				return PackedStringArray()
		var linie: LiniennetzLesesicht.LinienSicht = netz.linie(zeile.ziel) if netz != null else null
		var haefen: PackedStringArray = PackedStringArray()
		if linie != null:
			for h: int in linie.haefen:
				haefen.append(_welt_name(WeltLeser.ART_HAFEN, h))
		return PackedStringArray([TRENNER_HAEFEN.join(haefen)])


## Was die Namen im [param snapshot] bestimmt; ändert es sich, sind die Zeilen neu zu schreiben (der Abschnitt `logbuch`
## kommt beim Laden vor den Lesesichten des Kerns an).
static func stand(snapshot: Snapshot) -> Array:
	var s: Array = []
	for e: EreignisseLesesicht.EreignisSicht in HostZeitraffer.ereignisse_der_sicht(snapshot):
		s.append(e.kennung)
	var netz: LiniennetzLesesicht = snapshot.sicht(Karte.SICHT_LINIENNETZ) as LiniennetzLesesicht \
			if snapshot != null else null
	s.append(netz.anzahl() if netz != null else -1)
	return s


func _fach_name(code: int) -> String:
	var i: int = _grundsaetze.faecher.find(FAECHER[code]) if _grundsaetze != null and code >= 0 and code < FAECHER.size() \
			else -1
	return _grundsaetze.reiter_namen[i] if i >= 0 else ""


func _wahl_name(fach: int, code: int) -> String:
	if _grundsaetze == null or fach < 0 or fach >= FAECHER.size():
		return ""
	var wahlen: Array[StringName] = EngpassZustand.wahlen_des_fachs(FAECHER[fach])
	return _grundsaetze.namen.get(String(wahlen[code]), "") if code >= 0 and code < wahlen.size() else ""


func _welt_name(art: StringName, id: int) -> String:
	return _text(_welt.text_schluessel(art, id)) if _welt != null else ""


func _text(schluessel: StringName) -> String:
	return String(_texte.call(schluessel)) if schluessel != &"" and _texte.is_valid() else ""
