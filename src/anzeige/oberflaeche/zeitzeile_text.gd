## Texte der Zeitzeile oben (EO Story 033; GDD Regel 26; UX-Spec `hauptbildschirm.md`, „Texte der Zeitzeile“): Uhrzeit
## und nächstes Ereignis der eigenen Flotte, ohne Knoten und ohne Zustand.
##
## Alle Zeiten kommen aus der Spielzeit des Snapshots und stehen in Ortszeit; umrechnen darf nur [Ortszeit], hier über
## [method ZeitrafferBildWerte.zeit_text], [method ZeitrafferBildWerte.uhr_text] und [method ZeitrafferBildWerte.tag_nr].
class_name ZeitzeileText
extends RefCounted

const _MINUTE_S: int = 60
const _STUNDE_MIN: int = 60


## Quellen der Zeile, vom Host gesetzt.
class Quellen extends RefCounted:
	## `func(snapshot: Snapshot) -> Array[SchiffeLesesicht.SchiffSicht]`: alle Schiffe; leer ohne Sicht.
	var schiffe: Callable = Callable()
	## Besitzer, dessen Schiffe zählen.
	var besitzer: int = 0
	## Zeittexte in Ortszeit.
	var zeiten: ZeitrafferBildWerte = null
	## `func(schluessel: StringName) -> String`.
	var texte: Callable = Callable()
	## `func(klasse: int) -> String`.
	var klasse_name: Callable = Callable()
	## `func(hafen: int) -> String`.
	var hafen_name: Callable = Callable()


## Wochentag und Uhrzeit, z. B. „Di 22:14“.
var uhr: String = ""
## Ereignis mit Schiffsklasse; leer ohne kommendes Ereignis.
var lang: String = ""
## Ereignis ohne Schiffsklasse, für schmale Bilder.
var kurz: String = ""
## Hafen einer Ankunft, leer bei einer Abfahrt; [method kurz_mit] setzt ihn gekürzt ein.
var hafen: String = ""
var _kurz_vorlage: String = ""


## Bildet die Texte zur Spielzeit [param jetzt_s] aus [param quellen] und [param snapshot].
static func bilden(quellen: Quellen, snapshot: Snapshot, jetzt_s: int) -> ZeitzeileText:
	var t: ZeitzeileText = ZeitzeileText.new()
	t.uhr = quellen.zeiten.zeit_text(jetzt_s)
	var schiff: SchiffeLesesicht.SchiffSicht = null
	var zeit: int = Linie.KEINE
	for s: SchiffeLesesicht.SchiffSicht in quellen.schiffe.call(snapshot):
		var z: int = _ereigniszeit(s)
		# Ohne Zielhafen gibt es keinen Satz zur Ankunft.
		if s.besitzer != quellen.besitzer or z == Linie.KEINE or (_faehrt(s) and s.ziel_hafen <= 0):
			continue
		if schiff == null or z < zeit or (z == zeit and s.quelle < schiff.quelle):
			schiff = s
			zeit = z
	if schiff == null:
		return t
	var ankunft: bool = _faehrt(schiff)
	var minuten: int = maxi(minute(zeit) - minute(jetzt_s), 0)
	var form: String = "tag"
	var zeit_text: String = quellen.zeiten.zeit_text(zeit)
	if minuten == 0:
		form = "jetzt"
	elif minuten < _STUNDE_MIN:
		form = "min"
	elif quellen.zeiten.tag_nr(zeit) == quellen.zeiten.tag_nr(jetzt_s):
		form = "uhr"
		zeit_text = quellen.zeiten.uhr_text(zeit)
	var schluessel: String = "eo_zz_%s_%s" % ["an" if ankunft else "ab", form]
	t.hafen = String(quellen.hafen_name.call(schiff.ziel_hafen)) if ankunft else ""
	var klasse: String = String(quellen.klasse_name.call(int(String(schiff.klasse))))
	t._kurz_vorlage = String(quellen.texte.call(StringName(schluessel + "_kurz"))).replace("{n}", str(minuten)) \
			.replace("{zeit}", zeit_text)
	t.kurz = t.kurz_mit(t.hafen)
	t.lang = String(quellen.texte.call(StringName(schluessel))).replace("{n}", str(minuten)) \
			.replace("{zeit}", zeit_text).replace("{klasse}", klasse).replace("{hafen}", t.hafen)
	return t


## [member kurz] mit [param name] statt des vollen Hafennamens.
func kurz_mit(name: String) -> String:
	return _kurz_vorlage.replace("{hafen}", name)


## Volle Spielminute zu [param t_s]; in ihr ändert sich kein Text.
static func minute(t_s: int) -> int:
	return floori(float(t_s) / _MINUTE_S)


# Nächste Ankunft eines fahrenden, sonst nächste Abfahrt des Schiffs. Ein liegendes Schiff kann noch die Ankunft der
# letzten Reise tragen, sie zählt nicht.
static func _ereigniszeit(s: SchiffeLesesicht.SchiffSicht) -> int:
	return s.t_ankunft if _faehrt(s) else s.t_abfahrt


static func _faehrt(s: SchiffeLesesicht.SchiffSicht) -> bool:
	return s.zustand == SchiffZustand.Wert.FAEHRT or s.zustand == SchiffZustand.Wert.UEBERFUEHRUNG
