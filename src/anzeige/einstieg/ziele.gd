## Zielauswahl und Fortschritt (einstieg/025; GDD Einstieg Regeln 15 und 17, Formulas `ziel_fortschritt`; UX-Spec
## `einstieg.md`, „Texte der Ziele“).
##
## Reine Rechnung: [method waehlen] leitet aus einem [Eingang] (Lesesichten eines Snapshots, `teil2_fertig`) das eine aktuelle
## Ziel ab, dazu Stufe, Textschlüssel, Segmente und die rohen Textwerte. Nichts wird gespeichert, nichts gesendet. Ein Wert,
## den keine Lesesicht liefert, ist [constant KEIN_WERT], nie 0. Beträge sind Rohbeträge, Zeiten Sekunden der Spielzeit; Namen
## und Formate setzt der Aufrufer ein.
class_name EinstiegZiele
extends RefCounted

## Marke „kein Wert“ in allen Zahlenfeldern von [Wahl].
const KEIN_WERT: int = -1

## Dichterer Takt.
const Z1: StringName = &"Z1"
## Erster Brennpunkt.
const Z2: StringName = &"Z2"
## Erste Fernlinie mit eigenem Schiff.
const Z3: StringName = &"Z3"
## Alle Ziele von `ziel_reihenfolge`.
const ALLE: Array[StringName] = [Z1, Z2, Z3]
## Kein Ziel ist offen; die Wahl trägt den Schlusstext.
const KEINES: StringName = &""
## Ersatzkarte ohne Speicher (Regel 17).
const OHNE_SPEICHER: StringName = &"ohne_speicher"

## Stufen (a) bis (d) von Z1 und Z3.
const STUFE_A: StringName = &"a"
const STUFE_B: StringName = &"b"
const STUFE_C: StringName = &"c"
const STUFE_D: StringName = &"d"
## Z2 mit leerer Brennpunktliste.
const STUFE_RUHIG: StringName = &"ruhig"
## Z2 mit einem Brennpunkt in der Liste.
const STUFE_ANSEHEN: StringName = &"ansehen"
## Erfüllt-Text eines Ziels ([method erfuellt]).
const STUFE_ERFUELLT: StringName = &"erfuellt"

## Textschlüssel, je Zeile der Tabelle „Texte der Ziele“ einer.
const TEXT_TAKT_WARTET: StringName = &"ei_ziel_takt_wartet"
const TEXT_TAKT_ABFAHRT: StringName = &"ei_ziel_takt_abfahrt"
const TEXT_TAKT_OHNE_ZEIT: StringName = &"ei_ziel_takt_ohne_zeit"
const TEXT_TAKT_KEINE_LINIE: StringName = &"ei_ziel_takt_keine_linie"
const TEXT_TAKT_OHNE_SCHIFF: StringName = &"ei_ziel_takt_ohne_schiff"
const TEXT_TAKT_ERFUELLT_DOPPELT: StringName = &"ei_ziel_takt_erfuellt_doppelt"
const TEXT_TAKT_ERFUELLT: StringName = &"ei_ziel_takt_erfuellt"
const TEXT_TAKT_ERFUELLT_BEDARF: StringName = &"ei_ziel_takt_erfuellt_bedarf"
const TEXT_BRENNPUNKT_RUHIG: StringName = &"ei_ziel_brennpunkt_ruhig"
const TEXT_BRENNPUNKT_ANSEHEN: StringName = &"ei_ziel_brennpunkt_ansehen"
const TEXT_FERN_SPAREN: StringName = &"ei_ziel_fern_sparen"
const TEXT_FERN_REGION: StringName = &"ei_ziel_fern_region"
const TEXT_FERN_LINIE_UND_SCHIFF: StringName = &"ei_ziel_fern_linie_und_schiff"
const TEXT_FERN_LINIE: StringName = &"ei_ziel_fern_linie"
const TEXT_FERN_SCHIFF: StringName = &"ei_ziel_fern_schiff"
const TEXT_FERN_ZUTEILEN: StringName = &"ei_ziel_fern_zuteilen"
const TEXT_ALLE_ERFUELLT: StringName = &"ei_ziel_alle_erfuellt"
const TEXT_OHNE_SPEICHER: StringName = &"ei_ziel_ohne_speicher"

const _STUNDE_S: int = 3600
# Kürzer als zwei Stunden nennt der Text keine Wartezeit (UX-Spec, erste Zeile zu Z1).
const _WARTEN_MIN_S: int = 2 * _STUNDE_S
const _VOLL_PM: int = 1000


## Alles, was die Auswahl liest. Der Host füllt es je Snapshot; die Regeldaten ändern sich im Lauf nicht.
class Eingang extends RefCounted:
	## Der Spieler.
	var besitzer: int = 0
	## Einstieg-Abschnitt, `teil2_fertig`.
	var teil2_fertig: bool = false
	## L10: Es wird nichts gesichert (Regel 17).
	var ohne_speicher: bool = false
	## Zahl der Brennpunkte in der Liste.
	var brennpunkte: int = 0
	## Fracht je Punkt am Hafen, wie die Karte sie zeichnet.
	var teu_je_punkt: int = KEIN_WERT

	## Spielzeit des Snapshots in Sekunden.
	var jetzt_s: int = 0
	## Alle Linien und Schiffe des Snapshots, auch fremde.
	var linien: Array[LiniennetzLesesicht.LinienSicht] = []
	var schiffe: Array[SchiffeLesesicht.SchiffSicht] = []
	## Sicht des Spielers auf Regionen, Preise und Kasse; `null` ohne Sicht.
	var investitionen: InvestitionenLesesicht.BesitzerSicht = null
	## Erlöse der laufenden Periode, die erst zum Stichtag in die Kasse gehen.
	var erloese_offen: int = KEIN_WERT
	var heimathafen: int = KEIN_WERT
	var heimatregion: int = KEIN_WERT

	## Schwelle von Z1: `takt_stufen_s[start_takt_stufe]`; 0 ohne Regeldaten.
	var schwelle_s: int = 0
	## `takt_stufen_s`, längster Takt zuerst.
	var takt_stufen_s: Array[int] = []
	## Region je Hafen der Weltdaten.
	var hafen_region: Dictionary[int, int] = {}
	## `region_preis(1)`: Preis der ersten zugekauften Region, auch nach ihrem Kauf.
	var preis_region_erste: int = KEIN_WERT


	## Liest, was für die ganze Partie gilt.
	func regeldaten_lesen(welt: WeltLeser, netz: LiniennetzRegeldaten, kauf: InvestitionenRegeldaten) -> void:
		takt_stufen_s = netz.takt_stufen_s()
		schwelle_s = takt_stufen_s[kauf.start_takt_stufe()]
		preis_region_erste = InvestitionenFormeln.region_preis(kauf, 1)
		hafen_region.clear()
		for hafen: int in welt.haefen():
			hafen_region[hafen] = welt.feld(WeltLeser.ART_HAFEN, hafen, &"region_id")


	## Liest die Lesesichten eines Snapshots. Eine fehlende Sicht (`null`) lässt ihre Werte ohne Wert.
	func sichten_lesen(netz: LiniennetzLesesicht, flotte: SchiffeLesesicht, kauf: InvestitionenLesesicht,
			wirtschaft: WirtschaftLesesicht, identitaet: IdentitaetLesesicht) -> void:
		linien.clear()
		schiffe.clear()
		if netz != null:
			jetzt_s = netz.gueltig_ab_s
			linien = netz.linien()
		if flotte != null:
			schiffe = flotte.schiffe()
		investitionen = kauf.besitzer_sicht(besitzer) if kauf != null else null
		erloese_offen = wirtschaft.erloese if wirtschaft != null and wirtschaft.besitzer == besitzer else KEIN_WERT
		heimathafen = identitaet.heimathafen if identitaet != null else KEIN_WERT
		heimatregion = identitaet.heimatregion if identitaet != null else KEIN_WERT


## Ergebnis der Auswahl. Zahlenfelder ohne Aussage für dieses Ziel stehen auf [constant KEIN_WERT].
class Wahl extends RefCounted:
	## [constant Z1], [constant Z2], [constant Z3], [constant KEINES] oder [constant OHNE_SPEICHER].
	var ziel: StringName = KEINES
	var stufe: StringName = &""
	## Textschlüssel `ei_ziel_*`.
	var text: StringName = &""
	## Erste Fahrt und die drei Ziele in der Reihenfolge der Daten, `true` ist gefüllt; leer ohne Speicher.
	var segmente: Array[bool] = []
	## Die Kasse deckt den nächsten Kauf, „Investieren“ darf stehen.
	var kauf_gedeckt: bool = false
	## `quelle` der Linie, die der Knopf öffnet oder von der der Text spricht.
	var linie: int = KEIN_WERT
	## Hafen, an dem das Schiff wartet, Hafen der nächsten Abfahrt oder Heimathafen bei Z3.
	var hafen: int = KEIN_WERT
	## Volle Stunden, die das Schiff sicher noch wartet.
	var stunden: int = KEIN_WERT
	## Nächste freie Abfahrt.
	var abfahrt_s: int = KEIN_WERT
	## Geltender Takt der Linie.
	var takt_alt_h: int = KEIN_WERT
	## Nächste dichtere Stufe; im Erfüllt-Text der neue Takt.
	var takt_neu_h: int = KEIN_WERT
	## Schiffe, die die Linie für ihren Takt braucht, und die zugeteilten.
	var bedarf: int = KEIN_WERT
	var schiffe: int = KEIN_WERT
	var teu_je_punkt: int = KEIN_WERT
	var fernhafen: int = KEIN_WERT
	## Erschlossene weitere Region mit der kleinsten Kennung.
	var region: int = KEIN_WERT
	var preis_region: int = KEIN_WERT
	var preis_linie: int = KEIN_WERT
	## Preis der günstigsten Klasse.
	var preis_schiff: int = KEIN_WERT
	## `ziel_fortschritt_pm`, nur bei Z3.
	var fortschritt_pm: int = KEIN_WERT
	## Bezahlte Teile und Kasse, höchstens [member summe].
	var gespart: int = KEIN_WERT
	## Preis von Region, Linie und Schiff zusammen.
	var summe: int = KEIN_WERT
	## Offene Erlöse; zählen nie zu [member gespart].
	var offen: int = KEIN_WERT


## Das aktuelle Ziel zu [param e] mit den Stellschrauben [param werte]. Sind alle erfüllt, ist es [constant KEINES] mit dem
## Schlusstext; ohne Speicher die Ersatzkarte.
static func waehlen(e: Eingang, werte: ZieleWerte) -> Wahl:
	var w: Wahl = Wahl.new()
	if e.ohne_speicher:
		w.ziel = OHNE_SPEICHER
		w.text = TEXT_OHNE_SPEICHER
		return w
	w.segmente = _segmente(e, werte)
	w.text = TEXT_ALLE_ERFUELLT
	for i: int in werte.reihenfolge.size():
		if not w.segmente[i + 1]:
			w.ziel = werte.reihenfolge[i]
			break
	match w.ziel:
		Z1:
			_z1(w, e)
		Z2:
			_z2(w, e)
		Z3:
			_z3(w, e, werte)
	return w


## Erfüllt-Text zum bisherigen Ziel [param vorher], wenn [param e] es erfüllt; sonst `null`. Nur Z1 hat einen eigenen: Z2
## schließt Teil 2 ab, und nach dem letzten Ziel trägt [method waehlen] den Schlusstext.
static func erfuellt(vorher: Wahl, e: Eingang, werte: ZieleWerte) -> Wahl:
	if vorher.ziel != Z1:
		return null
	var linie: LiniennetzLesesicht.LinienSicht = null
	for l: LiniennetzLesesicht.LinienSicht in _eigene_linien(e):
		if _dicht(l, e) and (linie == null or l.quelle == vorher.linie):
			linie = l
	if linie == null:
		return null
	var w: Wahl = Wahl.new()
	w.ziel = Z1
	w.stufe = STUFE_ERFUELLT
	w.segmente = _segmente(e, werte)
	w.linie = linie.quelle
	w.takt_neu_h = linie.takt_h
	w.bedarf = linie.schiffe_bedarf if linie.schiffe_bedarf > 0 else KEIN_WERT
	w.schiffe = _zugeteilt(linie.quelle, e)
	w.text = TEXT_TAKT_ERFUELLT
	if w.bedarf > w.schiffe:
		w.text = TEXT_TAKT_ERFUELLT_BEDARF
	elif w.bedarf != KEIN_WERT and vorher.stufe == STUFE_A and vorher.linie == linie.quelle \
			and vorher.takt_alt_h == 2 * linie.takt_h:
		w.text = TEXT_TAKT_ERFUELLT_DOPPELT
	return w


static func _segmente(e: Eingang, werte: ZieleWerte) -> Array[bool]:
	var stand: Dictionary[StringName, bool] = {
		Z1: _eigene_linien(e).any(func(l: LiniennetzLesesicht.LinienSicht) -> bool: return _dicht(l, e)),
		Z2: e.teil2_fertig,
		Z3: _fernlinien(e).any(func(l: LiniennetzLesesicht.LinienSicht) -> bool: return _zugeteilt(l.quelle, e) > 0),
	}
	# Das erste Segment ist die Eröffnungsfahrt.
	var aus: Array[bool] = [true]
	for ziel: StringName in werte.reihenfolge:
		aus.append(stand[ziel])
	return aus


static func _z1(w: Wahl, e: Eingang) -> void:
	var eigene: Array[LiniennetzLesesicht.LinienSicht] = _eigene_linien(e)
	if eigene.is_empty():
		w.stufe = STUFE_B
		w.text = TEXT_TAKT_KEINE_LINIE
		_preise(w, e)
		w.kauf_gedeckt = e.investitionen != null and e.investitionen.gedeckt_linie
		return
	# Die Startlinie hat unter den eigenen die kleinste `quelle`; hat sie ein Schiff, ist sie die erste mit Schiff.
	for l: LiniennetzLesesicht.LinienSicht in eigene:
		if _zugeteilt(l.quelle, e) > 0:
			_z1_takt(w, l, e)
			return
	w.stufe = STUFE_C
	w.text = TEXT_TAKT_OHNE_SCHIFF
	w.linie = eigene[0].quelle


# Stufe (a): Eine Zeit steht nur da, wenn sie belegt ist (Regel 15, „Ehrliche Texte“).
static func _z1_takt(w: Wahl, l: LiniennetzLesesicht.LinienSicht, e: Eingang) -> void:
	w.stufe = STUFE_A
	w.linie = l.quelle
	if l.takt_h > 0:
		w.takt_alt_h = l.takt_h
	if l.takt_stufe >= 0 and l.takt_stufe + 1 < e.takt_stufen_s.size():
		w.takt_neu_h = e.takt_stufen_s[l.takt_stufe + 1] / _STUNDE_S
	var wartend: SchiffeLesesicht.SchiffSicht = null
	for s: SchiffeLesesicht.SchiffSicht in e.schiffe:
		# Am Kai ist `t_abfahrt` nur eine Voraussage; erst danach wartet das Schiff wirklich.
		if s.linie == l.quelle and not s.ausscheidend and s.zustand == SchiffeLesesicht.ZUSTAND_WARTET_AUF_ABFAHRT \
				and s.t_abfahrt - e.jetzt_s > _WARTEN_MIN_S and (wartend == null or s.t_abfahrt < wartend.t_abfahrt):
			wartend = s
	if wartend != null:
		w.text = TEXT_TAKT_WARTET
		w.hafen = wartend.hafen
		w.stunden = (wartend.t_abfahrt - e.jetzt_s - 1) / _STUNDE_S
	elif l.frei_ab_hin > e.jetzt_s:
		w.text = TEXT_TAKT_ABFAHRT
		w.hafen = l.haefen[0]
		w.abfahrt_s = l.frei_ab_hin
	else:
		w.text = TEXT_TAKT_OHNE_ZEIT


static func _z2(w: Wahl, e: Eingang) -> void:
	if e.brennpunkte > 0:
		w.stufe = STUFE_ANSEHEN
		w.text = TEXT_BRENNPUNKT_ANSEHEN
		return
	w.stufe = STUFE_RUHIG
	w.text = TEXT_BRENNPUNKT_RUHIG
	w.teu_je_punkt = e.teu_je_punkt


static func _z3(w: Wahl, e: Eingang, werte: ZieleWerte) -> void:
	_preise(w, e)
	var kauf: InvestitionenLesesicht.BesitzerSicht = e.investitionen
	var fern: Array[LiniennetzLesesicht.LinienSicht] = _fernlinien(e)
	var frei: bool = e.schiffe.any(func(s: SchiffeLesesicht.SchiffSicht) -> bool:
		return s.besitzer == e.besitzer and s.linie == 0 and not s.ausscheidend)
	if kauf != null:
		for r: int in kauf.regionen:
			if r != e.heimatregion and (w.region == KEIN_WERT or r < w.region):
				w.region = r
	if not fern.is_empty():
		w.linie = fern[0].quelle
		w.stufe = STUFE_D if frei else STUFE_C
		w.text = TEXT_FERN_ZUTEILEN if frei else TEXT_FERN_SCHIFF
		w.kauf_gedeckt = not frei and _schiff_gedeckt(kauf)
	elif w.region != KEIN_WERT:
		w.stufe = STUFE_B
		w.text = TEXT_FERN_LINIE if frei else TEXT_FERN_LINIE_UND_SCHIFF
		w.kauf_gedeckt = kauf.gedeckt_linie
	else:
		w.stufe = STUFE_A
		w.kauf_gedeckt = kauf != null and kauf.gedeckt_region
		w.text = TEXT_FERN_REGION if w.kauf_gedeckt else TEXT_FERN_SPAREN
		w.hafen = e.heimathafen
		# Ein Beispielhafen in der Heimatregion wäre keine Fernlinie.
		if e.hafen_region.get(werte.fernhafen, e.heimatregion) != e.heimatregion:
			w.fernhafen = werte.fernhafen
	_fortschritt(w, e, not fern.is_empty(), frei)


# `ziel_fortschritt` (GDD Formulas): Bezahlt sind Region und Linie, sobald es sie gibt, und das Schiff, solange eines frei ist.
static func _fortschritt(w: Wahl, e: Eingang, hat_fernlinie: bool, frei: bool) -> void:
	w.offen = e.erloese_offen
	if w.preis_region == KEIN_WERT or w.preis_linie == KEIN_WERT or w.preis_schiff == KEIN_WERT:
		return
	w.summe = w.preis_region + w.preis_linie + w.preis_schiff
	if not e.investitionen.kasse_bekannt:
		return
	var bezahlt: int = (w.preis_region if w.region != KEIN_WERT else 0) + (w.preis_linie if hat_fernlinie else 0) \
			+ (w.preis_schiff if frei else 0)
	w.gespart = bezahlt + clampi(e.investitionen.kasse, 0, w.summe - bezahlt)
	# Wegwerfzähler: Die Summe ist größer als 0, und Lesen meldet nichts.
	w.fortschritt_pm = Festkomma.rund_div(_VOLL_PM * w.gespart, w.summe, Fehlerzaehler.new())


static func _preise(w: Wahl, e: Eingang) -> void:
	if e.investitionen == null:
		return
	w.preis_region = e.preis_region_erste
	w.preis_linie = e.investitionen.preis_linie
	var klasse: int = _klasse(e.investitionen)
	if klasse != KEIN_WERT:
		w.preis_schiff = e.investitionen.preis_schiff[klasse]


static func _schiff_gedeckt(kauf: InvestitionenLesesicht.BesitzerSicht) -> bool:
	return kauf != null and kauf.schiff_gedeckt(_klasse(kauf))


# Die günstigste Klasse (GDD Formulas, `preis_schiff`: der Küstenfrachter).
static func _klasse(kauf: InvestitionenLesesicht.BesitzerSicht) -> int:
	var beste: int = KEIN_WERT
	for klasse: int in kauf.preis_schiff:
		if beste == KEIN_WERT or kauf.preis_schiff[klasse] < kauf.preis_schiff[beste]:
			beste = klasse
	return beste


# Eigene aktive Linien, aufsteigend nach `quelle`.
static func _eigene_linien(e: Eingang) -> Array[LiniennetzLesesicht.LinienSicht]:
	var aus: Array[LiniennetzLesesicht.LinienSicht] = e.linien.filter(
			func(l: LiniennetzLesesicht.LinienSicht) -> bool:
				return l.besitzer == e.besitzer and l.status == LiniennetzApi.Status.AKTIV)
	aus.sort_custom(func(a: LiniennetzLesesicht.LinienSicht, b: LiniennetzLesesicht.LinienSicht) -> bool:
		return a.quelle < b.quelle)
	return aus


# Eigene aktive Linien mit Häfen in mindestens zwei Regionen.
static func _fernlinien(e: Eingang) -> Array[LiniennetzLesesicht.LinienSicht]:
	return _eigene_linien(e).filter(func(l: LiniennetzLesesicht.LinienSicht) -> bool:
		var regionen: Dictionary[int, bool] = {}
		for hafen: int in l.haefen:
			if e.hafen_region.has(hafen):
				regionen[e.hafen_region[hafen]] = true
		return regionen.size() > 1)


# Zugeteilte Schiffe; ausscheidende zählen nicht (Schiffe und Reisen Regel 4).
static func _zugeteilt(linie: int, e: Eingang) -> int:
	return e.schiffe.filter(func(s: SchiffeLesesicht.SchiffSicht) -> bool:
		return s.linie == linie and not s.ausscheidend).size()


# Z1 je Linie: dichter als der Starttakt und mit Schiff. Ein unbekannter Takt steht negativ in der Sicht.
static func _dicht(l: LiniennetzLesesicht.LinienSicht, e: Eingang) -> bool:
	return l.takt_h > 0 and l.takt_h * _STUNDE_S < e.schwelle_s and _zugeteilt(l.quelle, e) > 0
