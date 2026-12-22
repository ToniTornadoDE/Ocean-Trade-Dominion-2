## Verteilung des Ladeergebnisses auf den Bildschirm (einstieg/004; GDD Einstieg Regel 2, Tabelle L1 bis L10 und L12).
##
## Reine Zuordnung ohne Knoten: [method waehlen] liest den Code des Ladeergebnisses (`&"L1"` bis `&"L10"` und `&"L12"`) und
## liefert Bildschirm, Zustand und Knöpfe der Zeile aus [constant TABELLE]. Die Liste ist abschließend; ein anderer
## Code hat keine Wahl (Programmfehler, [method waehlen] gibt `null` zurück). Tab oder App kommt vom Aufrufer
## (der Einstieg ruft nie selbst die Browser-Brücke, ADR-0007 §1). L2 gilt nur in der App, L3 nur im Tab; die
## andere Kombination ist ebenfalls ein Programmfehler.
class_name Verteilung
extends RefCounted

## Bildschirme, die der Einstieg nach dem Laden zeigt. Die echten Bildschirme entstehen in anderen Stories;
## hier stehen feste Kennungen.
enum Bildschirm {
	## Kein Bildschirm (kein Folgebildschirm).
	KEINER,
	## Karte (L1).
	KARTE,
	## Gründungsblatt von Reederei-Identität (L2; nach dem Sheet bei L10).
	GRUENDUNGSBLATT,
	## Installationsanleitung (L3, nur Tab).
	ANLEITUNG,
	## Meldebildschirm mit Grund (L4 bis L7, L12).
	MELDUNG,
	## Uhr-Rückfrage (L8, L9).
	UHR_RUECKFRAGE,
	## Sheet „Speichern nicht möglich“ (L10), danach das Gründungsblatt.
	SHEET_SPEICHERN_NICHT_MOEGLICH,
	## Ladebildschirm (nach gescheitertem Schreiben der neuen Welt, einstieg/010; kein Ergebnis der Tabelle).
	LADEBILDSCHIRM,
}

## Zeilen aus GDD Einstieg Regel 2. `bildschirm` und `zustand` nach der Spalte „Bildschirm“ und „Zustand“;
## `knoepfe` in der Reihenfolge der Meldung; `folge` der Bildschirm danach; `import_link` für „Spielstand importieren“;
## `folge_zustand` der Zustand nach dem Bildschirm (L10: danach „Ohne Speicher“); `modus` `&"beide"`, `&"app"` oder `&"tab"`
## (L2 nur App, L3 nur Tab).
const TABELLE: Dictionary = {
	&"L1": {&"bildschirm": Bildschirm.KARTE, &"zustand": &"bereit", &"knoepfe": [], &"folge": Bildschirm.KEINER,
			&"import_link": false, &"folge_zustand": &"", &"modus": &"beide"},
	&"L2": {&"bildschirm": Bildschirm.GRUENDUNGSBLATT, &"zustand": &"gruendung", &"knoepfe": [],
			&"folge": Bildschirm.KEINER, &"import_link": true, &"folge_zustand": &"", &"modus": &"app"},
	&"L3": {&"bildschirm": Bildschirm.ANLEITUNG, &"zustand": &"anleitung", &"knoepfe": [],
			&"folge": Bildschirm.KEINER, &"import_link": false, &"folge_zustand": &"", &"modus": &"tab"},
	&"L4": {&"bildschirm": Bildschirm.MELDUNG, &"zustand": &"meldung",
			&"knoepfe": [&"export", &"neu_laden", &"neue_welt"], &"folge": Bildschirm.KEINER, &"import_link": false, &"folge_zustand": &"", &"modus": &"beide"},
	&"L5": {&"bildschirm": Bildschirm.MELDUNG, &"zustand": &"meldung",
			&"knoepfe": [&"export", &"neu_laden", &"neue_welt"], &"folge": Bildschirm.KEINER, &"import_link": false, &"folge_zustand": &"", &"modus": &"beide"},
	&"L6": {&"bildschirm": Bildschirm.MELDUNG, &"zustand": &"meldung",
			&"knoepfe": [&"rohexport", &"neu_laden", &"neue_welt"], &"folge": Bildschirm.KEINER, &"import_link": false, &"folge_zustand": &"", &"modus": &"beide"},
	&"L7": {&"bildschirm": Bildschirm.MELDUNG, &"zustand": &"meldung", &"knoepfe": [&"export", &"neu_laden"],
			&"folge": Bildschirm.KEINER, &"import_link": false, &"folge_zustand": &"", &"modus": &"beide"},
	&"L8": {&"bildschirm": Bildschirm.UHR_RUECKFRAGE, &"zustand": &"meldung", &"knoepfe": [&"nein", &"ja"],
			&"folge": Bildschirm.KEINER, &"import_link": false, &"folge_zustand": &"", &"modus": &"beide"},
	&"L9": {&"bildschirm": Bildschirm.UHR_RUECKFRAGE, &"zustand": &"meldung", &"knoepfe": [],
			&"folge": Bildschirm.KEINER, &"import_link": false, &"folge_zustand": &"", &"modus": &"beide"},
	&"L10": {&"bildschirm": Bildschirm.SHEET_SPEICHERN_NICHT_MOEGLICH, &"zustand": &"gruendung", &"knoepfe": [],
			&"folge": Bildschirm.GRUENDUNGSBLATT, &"import_link": false, &"folge_zustand": &"ohne_speicher",
			&"modus": &"beide"},
	# Lesen gescheitert: kein Export, weil nichts lesbar ist, und kein „Neue Welt“, weil der Stand heil sein kann.
	&"L12": {&"bildschirm": Bildschirm.MELDUNG, &"zustand": &"meldung", &"knoepfe": [&"neu_laden"],
			&"folge": Bildschirm.KEINER, &"import_link": false, &"folge_zustand": &"", &"modus": &"beide"},
}


## Die gewählte Zeile für einen Code.
class Wahl extends RefCounted:
	## Code L1 bis L10 und L12.
	var code: StringName = &""
	## `true` in der installierten App, `false` im Tab; vom Aufrufer, unverändert weitergereicht.
	var ist_app: bool = false
	## Der erste Bildschirm.
	var bildschirm: Bildschirm = Bildschirm.KEINER
	## Zustand des Einstiegs: `&"bereit"`, `&"gruendung"`, `&"anleitung"` oder `&"meldung"`.
	var zustand: StringName = &""
	## Knöpfe des Bildschirms: `&"export"`, `&"rohexport"`, `&"neu_laden"`, `&"neue_welt"`, `&"ja"`, `&"nein"`.
	var knoepfe: Array[StringName] = []
	## Zustand nach dem Bildschirm: bei L10 `&"ohne_speicher"`, sonst leer.
	var folge_zustand: StringName = &""
	## Bildschirm nach dem ersten (bei L10 das Gründungsblatt), sonst [constant Verteilung.Bildschirm.KEINER].
	var folge_bildschirm: Bildschirm = Bildschirm.KEINER
	## Das Gründungsblatt trägt den Link „Spielstand importieren“ (L2).
	var import_link: bool = false


	## `true`, wenn der Bildschirm den Knopf [param name] trägt.
	func hat_knopf(name: StringName) -> bool:
		return knoepfe.has(name)


## `true`, wenn [param code] in Tab oder App ([param ist_app]) vorkommen darf: bekannt, und L2 nur in der App,
## L3 nur im Tab (GDD Regel 2; die Anleitung gilt nur im Tab, Regel 3).
static func ist_gueltig(code: StringName, ist_app: bool) -> bool:
	if not TABELLE.has(code):
		return false
	var modus: StringName = TABELLE[code][&"modus"]
	return modus == &"beide" or (modus == &"app") == ist_app


## `true` für L1 bis L10 und L12.
static func ist_bekannt(code: StringName) -> bool:
	return TABELLE.has(code)


## Die Wahl für [param code] in Tab oder App ([param ist_app]); `null` bei einem Code außerhalb von L1 bis L10 und L12
## oder bei L2 im Tab und L3 in der App ([method ist_gueltig]; Programmfehler, der Aufrufer meldet ihn). Jeder Aufruf liefert ein eigenes Objekt.
static func waehlen(code: StringName, ist_app: bool) -> Wahl:
	if not ist_gueltig(code, ist_app):
		return null
	var zeile: Dictionary = TABELLE[code]
	var w: Wahl = Wahl.new()
	w.code = code
	w.ist_app = ist_app
	w.bildschirm = zeile[&"bildschirm"]
	w.zustand = zeile[&"zustand"]
	for k: StringName in zeile[&"knoepfe"]:
		w.knoepfe.append(k)
	w.folge_bildschirm = zeile[&"folge"]
	w.folge_zustand = zeile[&"folge_zustand"]
	w.import_link = zeile[&"import_link"]
	return w
