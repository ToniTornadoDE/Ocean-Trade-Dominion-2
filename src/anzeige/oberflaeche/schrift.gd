## Textgröße der Entscheidungs-Oberfläche (EO Story 020; GDD Regel 25, AC-48): skaliert geprüfte Darstellungswerte mit dem
## Schriftfaktor der [GeraeteEinstellungen]. Die Vorlage bleibt unverändert, damit jede neue Stufe vom Grundwert ausgeht.
class_name EoSchrift
extends RefCounted

## Schriftfaktor ohne Skalierung in Promille.
const NORMAL_PM: int = 1000
## Felder der [ErgebniskarteWerte], die mit der Schrift wachsen: die Schriftrollen und die Pille um ihren Text.
const FELDER_KARTE: Array[StringName] = [&"groesse_satz", &"groesse_pille", &"groesse_klein", &"pille_hoehe",
		&"pille_klein_hoehe"]
## Felder der [Abrechnungsbogen.Werte], die mit der Schrift wachsen.
const FELDER_BOGEN: Array[StringName] = [&"schrift_kasse", &"schrift_titel", &"schrift_zeile", &"schrift_feld"]
## Felder der [SpielstandMeldungenWerte], die mit der Schrift wachsen.
const FELDER_MELDUNGEN: Array[StringName] = [&"titel_groesse", &"text_groesse"]
## Felder der [SpielstandSheetsWerte], die mit der Schrift wachsen.
const FELDER_SPIELSTAND: Array[StringName] = [&"feld_schrift"]
## Felder der [MessungTeilenWerte], die mit der Schrift wachsen.
const FELDER_MESSUNG: Array[StringName] = [&"untertitel_groesse", &"vorschau_schrift"]

## Schmalste Textspalte neben einer Zeitspalte in Vielfachen der Schriftgröße; darunter steht die Zeit über dem Text.
const SPALTE_MIN_EM: int = 10


## [param groesse] mal [param faktor_pm] Promille, auf ganze dp gerundet.
static func dp(groesse: float, faktor_pm: int) -> int:
	return roundi(groesse * float(faktor_pm) / float(NORMAL_PM))


## Kopie von [param werte], in der [param felder] mit [param faktor_pm] skaliert sind; bei [constant NORMAL_PM] und ohne
## Werte die Vorlage selbst.
static func skaliert(werte: RefCounted, felder: Array[StringName], faktor_pm: int) -> RefCounted:
	if werte == null or faktor_pm == NORMAL_PM:
		return werte
	var neu: RefCounted = (werte.get_script() as GDScript).new()
	for feld: Dictionary in werte.get_property_list():
		if int(feld["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE:
			neu.set(feld["name"], werte.get(feld["name"]))
	for feld: StringName in felder:
		neu.set(feld, dp(float(werte.get(feld)), faktor_pm))
	return neu


## Theme, dessen Schriftgröße für Texte ohne eigene Größe mit [param faktor_pm] skaliert ist; `null` bei
## [constant NORMAL_PM].
static func thema(faktor_pm: int) -> Theme:
	if faktor_pm == NORMAL_PM:
		return null
	var t := Theme.new()
	t.default_font_size = dp(ThemeDB.fallback_font_size, faktor_pm)
	return t


## Höhe einer einzeiligen Fläche in dp: [param basis] ohne Skalierung, sonst mindestens die Zeilenhöhe von
## [param schrift] in der mit [param faktor_pm] skalierten Größe [param groesse].
static func zeilenhoehe(basis: int, groesse: int, faktor_pm: int, schrift: Font) -> int:
	if faktor_pm == NORMAL_PM or schrift == null:
		return basis
	return maxi(basis, ceili(schrift.get_height(dp(groesse, faktor_pm))))


## true, wenn neben den übrigen Spalten nur [param text_b] dp für Text der Größe [param text_groesse] bleiben und die
## Zeit deshalb über dem Text steht ([constant SPALTE_MIN_EM]).
static func zeit_ueber_text(text_b: float, text_groesse: int) -> bool:
	return text_b < float(text_groesse * SPALTE_MIN_EM)
