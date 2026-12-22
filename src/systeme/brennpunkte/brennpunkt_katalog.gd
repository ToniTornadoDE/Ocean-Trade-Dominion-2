## Katalog der Maßnahmen je Brennpunkt (Brennpunkte Story 009; GDD Regeln 9 und 10, Katalog-Grenzen;
## TR-brennpunkte-007, TR-brennpunkte-001; ADR-0005 §7). Reine Funktion der [BrennpunktKatalogSichten]:
## erzeugt Kandidaten als [Kommando] mit Besitzer 1 und absolutem Ziel, sendet nie und vergibt keine
## Eingriffs-ID. Den Prüfstatus setzt [method geprueft] (Story 010). Der Kai-Grundsatz `am_kai` wird nie angeboten.
class_name BrennpunktKatalog
extends RefCounted

const BESITZER: int = 1
## Einziger Ablehnungsgrund, der einen Eintrag als Gesperrt stehen lässt (GDD Regel 9).
const GRUND_ZU_WENIG_SCHIFFE: StringName = &"zu_wenig_schiffe"
const VERWEIS_KAI_BAUEN: StringName = &"kai_bauen"
const VERWEIS_SCHIFF_KAUFEN: StringName = &"schiff_kaufen"
const VERWEIS_DIREKTE_LINIE: StringName = &"direkte_linie"
const VERWEIS_GROESSERE_KLASSE: StringName = &"groessere_klasse"
const FACH_BEI_STAU: StringName = &"bei_stau"
const FACH_BEIM_LADEN: StringName = &"beim_laden"
const WAHL_KURZ_LADEN: StringName = &"kurz_laden"
const WAHL_DIREKT: StringName = &"direkt"


## Die Einträge des Brennpunkts in Tabellenreihenfolge, höchstens `massnahmen_je_brennpunkt`. Ein
## Eintrag, der an einer Grenze entfällt, lässt den nächsten nachrücken. Nur Engpass mit Grund und die
## drei übrigen Arten haben einen Katalog; ein Engpass ohne Grund liefert eine leere Liste.
static func eintraege(brennpunkt: Brennpunkt, sichten: BrennpunktKatalogSichten,
		regeln: BrennpunkteRegeln) -> Array[KatalogEintrag]:
	var alle: Array[KatalogEintrag] = []
	match brennpunkt.art:
		Brennpunkt.Art.ENGPASS:
			alle = _engpass(brennpunkt, sichten)
		Brennpunkt.Art.FRACHTBERG:
			alle = _linie(brennpunkt.linie, sichten, verweise_je_art(brennpunkt, sichten), true, true)
		Brennpunkt.Art.TAKT:
			alle = _linie(brennpunkt.linie, sichten, verweise_je_art(brennpunkt, sichten),
					not brennpunkt.gruende.has(&"unterbesetzt"), false)
		Brennpunkt.Art.LEER:
			alle = _leer(brennpunkt.linie, sichten)
	var ergebnis: Array[KatalogEintrag] = []
	for e: KatalogEintrag in alle:
		if ergebnis.size() >= regeln.massnahmen_je_brennpunkt:
			break
		ergebnis.append(e)
	return ergebnis


## Der Katalog des Brennpunkts mit Prüfstatus (Story 010; GDD Regeln 3 und 9; ADR-0005 §4 und §7). Jeder
## Eintrag geht einmal durch `kommando_pruefen` (wirkungsfrei, höchstens `massnahmen_je_brennpunkt` Aufrufe).
## Angenommen: Angeboten. Abgelehnt mit `zu_wenig_schiffe`: Gesperrt mit Verweis auf den Schiffskauf, der
## Grund bleibt unverändert; er zählt zum Deckel. Jeder andere Grund: der Eintrag fehlt. Es gibt keinen
## eigenen Grund und kein `kommando_senden`. Ohne bestimmbare Ziel-Linie entfallen die Linien-Einträge
## schon im Katalog.
static func geprueft(brennpunkt: Brennpunkt, sichten: BrennpunktKatalogSichten,
		regeln: BrennpunkteRegeln, kommandos: KommandoPort) -> Array[KatalogEintrag]:
	var ergebnis: Array[KatalogEintrag] = []
	for e: KatalogEintrag in eintraege(brennpunkt, sichten, regeln):
		var antwort: PruefErgebnis = kommandos.kommando_pruefen(e.kommando)
		if antwort.angenommen:
			ergebnis.append(e)
		elif antwort.grund == GRUND_ZU_WENIG_SCHIFFE:
			e.zustand = KatalogEintrag.Zustand.GESPERRT
			e.grund = antwort.grund
			if not e.verweise.has(VERWEIS_SCHIFF_KAUFEN):
				e.verweise.append(VERWEIS_SCHIFF_KAUFEN)
			ergebnis.append(e)
	return ergebnis


## Wahr, wenn kein Eintrag angeboten wird (leer oder nur gesperrt): die Lesesicht meldet dann
## „keine gültige Maßnahme“ (GDD Regel 9, Edge Case „kein Katalog-Eintrag gültig“).
static func ohne_gueltige_massnahme(liste: Array[KatalogEintrag]) -> bool:
	for e: KatalogEintrag in liste:
		if e.zustand == KatalogEintrag.Zustand.ANGEBOTEN:
			return false
	return true


## Verweise auf Investitionen, die [param brennpunkt] nach seiner Art und seinem Grund trägt (GDD Regel 9, Spalte „Verweis
## auf Investitionen“). Sie hängen nicht an gültigen Einträgen (Edge Case „kein Katalog-Eintrag gültig“).
static func verweise_je_art(brennpunkt: Brennpunkt, sichten: BrennpunktKatalogSichten) -> Array[StringName]:
	match brennpunkt.art:
		Brennpunkt.Art.FRACHTBERG, Brennpunkt.Art.TAKT:
			return [VERWEIS_SCHIFF_KAUFEN]
		Brennpunkt.Art.ENGPASS:
			match katalog_grund(brennpunkt, sichten):
				&"kai":
					return [VERWEIS_KAI_BAUEN]
				&"umstieg":
					return [VERWEIS_DIREKTE_LINIE, VERWEIS_GROESSERE_KLASSE]
	return []


## Der Grund, dessen Katalog gilt: der mit der größeren Schwere, bei Gleichstand `kai`
## (Engpass und Grundsätze Regel 13). Leer ohne Grund.
static func katalog_grund(brennpunkt: Brennpunkt, sichten: BrennpunktKatalogSichten) -> StringName:
	var gewaehlt: StringName = &""
	var beste: int = -1
	for grund: StringName in [&"kai", &"umstieg"]:
		if not brennpunkt.gruende.has(grund):
			continue
		var schwere: int = sichten.grund_schwere(brennpunkt.hafen, grund)
		if schwere > beste:
			beste = schwere
			gewaehlt = grund
	return gewaehlt


## Die Weiterlinie am Hafen: größtes `wartend_hl` über 0, bei Gleichstand die kleinere `quelle`; 0 ohne
## Linie mit wartender Fracht (keine Ziel-Linie, GDD Edge Case „keine Ziel-Linie“).
static func weiterlinie(hafen: int, sichten: BrennpunktKatalogSichten) -> int:
	var beste: int = 0
	var bester_wert: int = 0
	for linie: int in sichten.linien_am_hafen(hafen):
		var wert: int = sichten.wartend_hl(hafen, linie)
		if wert <= 0:
			continue
		if wert > bester_wert or (wert == bester_wert and linie < beste):
			beste = linie
			bester_wert = wert
	return beste


## Kai-Ziel-Linie für die Schiffszahl: meiste Schiffe in der Warteschlange (nur Linien mit Wartenden),
## bei Gleichstand die kleinere `quelle`; 0 ohne wartende Linie.
static func staulinie(hafen: int, sichten: BrennpunktKatalogSichten) -> int:
	var beste: int = 0
	var meiste: int = 0
	for linie: int in sichten.linien_am_hafen(hafen):
		var n: int = sichten.kai_wartende(linie, hafen)
		if n > meiste or (n == meiste and n > 0 and linie < beste):
			beste = linie
			meiste = n
	return beste


## Kai-Ziel-Linie für den Takt: kürzester Takt unter den Linien mit Wartenden, bei Gleichstand die
## kleinere `quelle`; 0 ohne wartende Linie.
static func taktlinie(hafen: int, sichten: BrennpunktKatalogSichten) -> int:
	var stufen: Array[int] = sichten.takt_stufen_s()
	var beste: int = 0
	var kuerzester: int = 0
	for linie: int in sichten.linien_am_hafen(hafen):
		if sichten.kai_wartende(linie, hafen) <= 0:
			continue
		var s: int = sichten.stufe(linie)
		if s < 0 or s >= stufen.size():
			continue
		var takt: int = stufen[s]
		if beste == 0 or takt < kuerzester or (takt == kuerzester and linie < beste):
			beste = linie
			kuerzester = takt
	return beste


static func _engpass(b: Brennpunkt, s: BrennpunktKatalogSichten) -> Array[KatalogEintrag]:
	var r: Array[KatalogEintrag] = []
	var grund: StringName = katalog_grund(b, s)
	var verweise: Array[StringName] = verweise_je_art(b, s)
	if grund == &"kai":
		var stau: int = staulinie(b.hafen, s)
		_anhaengen(r, _schiffe_minus(stau, s), verweise)
		_anhaengen(r, _takt_laenger(taktlinie(b.hafen, s), s), verweise)
		if s.grundsatz(FACH_BEI_STAU) != WAHL_KURZ_LADEN:
			_anhaengen(r, _grundsatz(FACH_BEI_STAU, WAHL_KURZ_LADEN), verweise)
	elif grund == &"umstieg":
		var weiter: int = weiterlinie(b.hafen, s)
		_anhaengen(r, _schiffe_plus(weiter, s), verweise)
		_anhaengen(r, _takt_dichter(weiter, s), verweise)
		if s.grundsatz(FACH_BEIM_LADEN) != WAHL_DIREKT:
			_anhaengen(r, _grundsatz(FACH_BEIM_LADEN, WAHL_DIREKT), verweise)
	return r


## Frachtberg und Linie aus dem Takt: +1 Schiff, dann Takt dichter (Frachtberg) oder länger (Takt).
static func _linie(linie: int, s: BrennpunktKatalogSichten, verweise: Array[StringName],
		mit_takt: bool, dichter: bool = true) -> Array[KatalogEintrag]:
	var r: Array[KatalogEintrag] = []
	_anhaengen(r, _schiffe_plus(linie, s), verweise)
	if mit_takt:
		_anhaengen(r, _takt_dichter(linie, s) if dichter else _takt_laenger(linie, s), verweise)
	return r


static func _leer(linie: int, s: BrennpunktKatalogSichten) -> Array[KatalogEintrag]:
	var r: Array[KatalogEintrag] = []
	_anhaengen(r, _schiffe_minus(linie, s), [])
	_anhaengen(r, _takt_laenger(linie, s), [])
	return r


static func _anhaengen(liste: Array[KatalogEintrag], kommando: Kommando,
		verweise: Array[StringName]) -> void:
	if kommando != null:
		liste.append(KatalogEintrag.neu(kommando, verweise))


## `schiffszahl_setzen` auf `zugeteilt + 1`, nur bei `zugeteilt < bedarf`; sonst `null`.
static func _schiffe_plus(linie: int, s: BrennpunktKatalogSichten) -> Kommando:
	if linie == 0 or s.schiffe_zugeteilt(linie) >= s.schiffe_bedarf(linie):
		return null
	return _schiffszahl(linie, s.schiffe_zugeteilt(linie) + 1)


## `schiffszahl_setzen` auf `zugeteilt − 1`, nur bei `zugeteilt >= 2`; sonst `null`.
static func _schiffe_minus(linie: int, s: BrennpunktKatalogSichten) -> Kommando:
	if linie == 0 or s.schiffe_zugeteilt(linie) < 2:
		return null
	return _schiffszahl(linie, s.schiffe_zugeteilt(linie) - 1)


## `takt_setzen` eine Stufe dichter (nächster Index); am Rand `null`.
static func _takt_dichter(linie: int, s: BrennpunktKatalogSichten) -> Kommando:
	var ziel: int = s.stufe(linie) + 1
	if linie == 0 or ziel >= s.takt_stufen_s().size():
		return null
	return _takt(linie, ziel)


## `takt_setzen` eine Stufe länger (voriger Index); am Rand `null`.
static func _takt_laenger(linie: int, s: BrennpunktKatalogSichten) -> Kommando:
	var ziel: int = s.stufe(linie) - 1
	if linie == 0 or ziel < 0:
		return null
	return _takt(linie, ziel)


static func _schiffszahl(linie: int, soll: int) -> Kommando:
	return _kommando(SchiffeApi.ART_SCHIFFSZAHL_SETZEN,
			{SchiffeApi.NUTZ_LINIE: linie, SchiffeApi.NUTZ_SOLL: soll})


static func _takt(linie: int, stufe: int) -> Kommando:
	return _kommando(LiniennetzApi.ART_TAKT_SETZEN,
			{LiniennetzApi.NUTZ_LINIE: linie, LiniennetzApi.NUTZ_STUFE: stufe})


static func _grundsatz(fach: StringName, wahl: StringName) -> Kommando:
	return _kommando(EngpassApi.ART_GRUNDSATZ_SETZEN, {EngpassApi.NUTZ_FACH: fach, EngpassApi.NUTZ_WAHL: wahl})


static func _kommando(art: StringName, nutzdaten: Dictionary) -> Kommando:
	var k: Kommando = Kommando.new()
	k.besitzer = BESITZER
	k.art = art
	k.nutzdaten = nutzdaten
	return k
