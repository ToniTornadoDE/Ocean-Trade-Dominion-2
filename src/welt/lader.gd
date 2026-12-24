## Lader der Regeldaten (ADR-0004 Abschnitt 5). Nimmt Dateiinhalte als Text, kein Dateizugriff.
## Dieser Stand: Stufe 1 (Abdruck je Abschnitt), Stufe 2 im Abschnitt `welt` bis `distanz_tabelle`
## (`tabelle_leer`, `feld_fehlt`, `nicht_ganzzahlig`, `bereich`, `kennung`, `verweis`,
## `region_ohne_hafen`, `distanz_tabelle`) und die Klasse B von Brennpunkte und Maßnahmen (Stufen 4 und 5).
## Stufe 2 meldet den ersten Verstoß in der Reihenfolge der Weltdaten Regel 13. Die Darstellung (Stufe 6)
## liest `Darstellung.aus_text` außerhalb des Laders. Die Dateireihenfolge ist bedeutungslos: `WeltLeser`
## sortiert beim Bau.
class_name RegeldatenLader
extends RefCounted

const _STUFE_ABDRUCK: int = 1
const _STUFE_INHALT: int = 2
const _STUFE_VORGABEN: int = 4
const _STUFE_STELLSCHRAUBEN: int = 5
const _VORGABEN: StringName = &"vorgaben"
const _STELLSCHRAUBEN: StringName = &"stellschrauben"
const _WELT: StringName = &"welt"
## Gruppen der Klasse B in der Reihenfolge der Prüfung; je Gruppe ein eigener Rückfall.
const _GRUPPEN: Array[StringName] = [&"brennpunkte", &"identitaet", &"prognose", &"nachweis", &"nachweis_stellschrauben",
		&"messung"]
## Stelle der Gruppe in [constant _GRUPPEN] und in den Werte-Listen von `_klasse_b`.
const _G_BRENNPUNKTE: int = 0
const _G_IDENTITAET: int = 1
const _G_PROGNOSE: int = 2
const _G_NACHWEIS: int = 3
const _G_NACHWEIS_STELL: int = 4
const _G_MESSUNG: int = 5
const _VERSION_FELD: String = "regeldaten_version"
## Listenschlüssel des Abschnitts `welt` und Schema-Eintrag je Liste, in der Reihenfolge der Datei.
const _WELT_LISTEN: Array = [
	["regionen", &"region"],
	["haefen", &"hafen"],
	["distanzen", &"distanz"],
	["schiffsklassen", &"schiffsklasse"],
]
## Felder, deren Wert eine Ganzzahl nach der Grammatik sein muss.
const _ZAHLARTEN: Array[StringName] = [
	WeltSchema.ART_KENNUNG, WeltSchema.ART_VERWEIS, WeltSchema.ART_ZAHL, WeltSchema.ART_GELD,
]


## Höchstzahl gleichzeitiger Engpässe aus Klasse A; Bezug der Invariante `brennpunkt_max` <= `engpass_max`.
var engpass_max: int = EngpassRegeldaten.ENGPASS_MAX
## Vorgabe von `horizont_s` der Prognose in Sekunden; Bezug der Prüfung 1 von Ereignisse (INV-2, Stufe 3).
var horizont_vorgabe_s: int = WeltSchema.HORIZONT_S_VORGABE

## Gelesene Werte des Kerns (Klasse B, Simulationskern Tuning Knobs) für die Prüfung der Prognose: `horizont_s` gleicht
## `fenster_max_s` (GDD Prognose, Tuning Knobs), `abschluesse_max` ist mindestens `eingriffe_nachweis_max` (INV-3). Der
## Host setzt beide vor [method laden] aus `kern_klasse_b.json`; die Vorgaben hier gelten nur für Aufrufer ohne diese Datei
## (Tests).
var fenster_max_s: int = WeltSchema.FENSTER_MAX_S_VORGABE
var eingriffe_nachweis_max: int = WeltSchema.EINGRIFFE_NACHWEIS_MAX_VORGABE

# `vorlauf_s` des geprüften Abschnitts `ereignisse`; nur gültig, wenn [member _ereignisse_vorhanden] gesetzt ist.
var _vorlauf_s: int = 0
# Das Bündel trägt den Abschnitt `ereignisse`; nur dann gilt INV-2.
var _ereignisse_vorhanden: bool = false


## Lädt die Regeldaten aus dem Text von `regeldaten.json` und prüft die Klasse B von Brennpunkte und
## Maßnahmen (Stufen 4 und 5, ADR-0004 Abschnitt 5). Sind Vorgaben und Stellschrauben beide leer, bleibt die
## Klasse B ungelesen (`brennpunkte_regeln` null). Verletzen die Vorgaben eine Bedingung, ist das ein Verstoß
## der Stufe 4 und die Regeldaten sind ungültig. Verletzt nur die aktive Datei eine, bleibt sie ungelesen: Die
## Vorgaben gelten, `protokoll` erhält einen Eintrag der Stufe 5, und der Start gelingt. Die Darstellung (Stufe 6) liest
## `Darstellung.aus_text` außerhalb des Laders; `_darstellung_roh` bleibt ungenutzt.
## [param hausfarben_roh] ist der Text von `hausfarben.json` (Story identitaet/003); ist er nicht leer, gleicht der Lader die
## Schlüsselliste `hausfarben` damit ab (Stufe 6, nie blockierend, Einträge in `protokoll`).
func laden(regeldaten_roh: String, vorgaben_roh: String, stellschrauben_roh: String,
		_darstellung_roh: String, hausfarben_roh: String = "") -> LadeBefund:
	var befund: LadeBefund = LadeBefund.new()
	_vorlauf_s = 0
	_ereignisse_vorhanden = false
	var buendel: Variant = JSON.parse_string(regeldaten_roh)
	if typeof(buendel) != TYPE_DICTIONARY:
		befund.verstoss_a = Verstoss.neu(_STUFE_ABDRUCK, Verstoss.ART_FORMAT)
		return befund
	var b: Dictionary = buendel as Dictionary
	befund.verstoss_a = _stufe_1(b)
	if befund.verstoss_a != null:
		return befund
	var horizont: Variant = _horizont_aus_vorgaben(vorgaben_roh)
	if horizont is Verstoss:
		befund.verstoss_a = horizont as Verstoss
		return befund
	befund.verstoss_a = _stufe_2(b, befund.protokoll, horizont as int)
	if befund.verstoss_a != null:
		return befund
	var kern_werte: Dictionary = {}
	befund.verstoss_a = _kern(b, kern_werte)
	if befund.verstoss_a != null:
		return befund
	var fach: Dictionary = {}
	befund.verstoss_a = _fachsysteme(b, fach)
	if befund.verstoss_a != null:
		return befund
	var ereignisse: EreignisRegeln = null
	var phasen: Dictionary = {}
	var ereignisart_ids: Dictionary = {}
	var kommandoart_nummern: Dictionary = {}
	if b.get(String(EreignisRegelnPruefung.ABSCHNITT)) is Dictionary:
		var gelesen: Dictionary = EreignisRegelnPruefung.lesen(b[String(EreignisRegelnPruefung.ABSCHNITT)] as Dictionary)
		_vorlauf_s = (gelesen["kopf"] as Dictionary)[&"vorlauf_s"]
		_ereignisse_vorhanden = true
		ereignisse = EreignisRegeln.new(gelesen)
		ereignisart_ids = gelesen["arten"] as Dictionary
		kommandoart_nummern = gelesen["kommandoarten"] as Dictionary
		phasen = EreignisRegelnPruefung.phasen(b[String(EreignisRegelnPruefung.ABSCHNITT)] as Dictionary)
	if vorgaben_roh != "" or stellschrauben_roh != "":
		_klasse_b(befund, vorgaben_roh, stellschrauben_roh)
		if befund.verstoss_a != null:
			return befund
	var version: GanzzahlErgebnis = Ganzzahl.lesen(b.get(_VERSION_FELD))
	befund.ereignis_regeln = ereignisse
	befund.schiffe_regeldaten = fach.get(SchiffeRegeldaten.ABSCHNITT)
	befund.engpass_regeldaten = fach.get(EngpassRegeldaten.ABSCHNITT)
	befund.fracht_regeln = fach.get(FrachtRegeln.ABSCHNITT)
	befund.liniennetz_regeldaten = fach.get(LiniennetzRegeldaten.ABSCHNITT)
	befund.wirtschaft_regeldaten = fach.get(WirtschaftRegeldaten.ABSCHNITT)
	befund.identitaet_regeldaten = fach.get(IdentitaetRegeldaten.ABSCHNITT)
	befund.investitionen_regeldaten = fach.get(InvestitionenRegeldaten.ABSCHNITT)
	befund.ki_regeldaten = fach.get(KiRegeldaten.ABSCHNITT)
	befund.regeln = Regeldaten.new(version.wert, WeltLeser.aus_abschnitt(b[_WELT] as Dictionary), phasen,
			ereignisart_ids, kommandoart_nummern, kern_werte.get(WeltSchema.KERN_EREIGNISSE_JE_SEKUNDE_MAX, 0))
	if hausfarben_roh != "" and befund.identitaet_regeldaten != null:
		var hausfarben: HausfarbenLeser = HausfarbenLeser.aus_text(hausfarben_roh, befund.protokoll)
		hausfarben.abgleichen(befund.identitaet_regeldaten.hausfarben, befund.protokoll)
	return befund


# Stufe 2 des Abschnitts `kern`: füllt `werte` mit Name -> Ganzzahl oder liefert den ersten Verstoß. Fehlt der ganze
# Abschnitt, bleibt `werte` leer; den Start lehnt dann [HostStart] ab (wie bei den Fachsystemen `Kern.starten`).
func _kern(b: Dictionary, werte: Dictionary) -> Verstoss:
	var abschnitt: Dictionary = _abschnitt(b, WeltSchema.KERN_ABSCHNITT)
	if abschnitt.is_empty():
		return null
	for name: StringName in WeltSchema.KERN_WERTE:
		if not abschnitt.has(String(name)):
			return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_FELD_FEHLT, WeltSchema.KERN_ABSCHNITT, name)
		var z: GanzzahlErgebnis = Ganzzahl.lesen(abschnitt[String(name)])
		if not z.ok:
			return Verstoss.neu(_STUFE_INHALT, _grammatik_art(z), WeltSchema.KERN_ABSCHNITT, name)
		werte[name] = z.wert
	return _stellschrauben_bereiche_pruefen(werte, WeltSchema.KERN_WERTE, _STUFE_INHALT, WeltSchema.KERN_ABSCHNITT)


# Stufe 2 der Fachsystem-Abschnitte in fester Reihenfolge: schiffe, engpass, fracht, liniennetz, wirtschaft
# (Story 030). Ein Abschnitt, den das Bündel nicht trägt, bleibt ungelesen. Die geprüften Objekte kommen
# unter dem Abschnittsschlüssel in `fertig`. Erster Verstoß: Klasse A mit Abschnitt und Wertname.
func _fachsysteme(b: Dictionary, fertig: Dictionary) -> Verstoss:
	var welt: Dictionary = b[_WELT] as Dictionary
	var kapazitaeten: Array[int] = []
	for roh: Variant in welt["schiffsklassen"] as Array:
		kapazitaeten.append(Ganzzahl.lesen((roh as Dictionary)["kapazitaet"]).wert)
	var haefen: Array[int] = []
	for roh: Variant in welt["haefen"] as Array:
		haefen.append(Ganzzahl.lesen((roh as Dictionary)["id"]).wert)
	var kap_max: int = 0
	var kap_min: int = 0
	if not kapazitaeten.is_empty():
		kap_max = kapazitaeten[0]
		kap_min = kapazitaeten[0]
		for k: int in kapazitaeten:
			kap_max = maxi(kap_max, k)
			kap_min = mini(kap_min, k)
	var schiffe: Dictionary = _abschnitt(b, SchiffeRegeldaten.ABSCHNITT)
	var engpass: Dictionary = _abschnitt(b, EngpassRegeldaten.ABSCHNITT)
	if not schiffe.is_empty():
		var ps: SchiffeRegeldaten.Pruefung = SchiffeRegeldaten.aus_abschnitt(schiffe)
		if not ps.ok():
			return _fach_verstoss(SchiffeRegeldaten.ABSCHNITT, ps.fehler, schiffe)
		fertig[SchiffeRegeldaten.ABSCHNITT] = ps.regeldaten
	if not engpass.is_empty():
		var sr: SchiffeRegeldaten = fertig.get(SchiffeRegeldaten.ABSCHNITT)
		if sr == null:
			return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_FELD_FEHLT, EngpassRegeldaten.ABSCHNITT,
					SchiffeRegeldaten.ABSCHNITT)
		var pe: EngpassRegeldaten.Pruefung = EngpassRegeldaten.aus_abschnitt(engpass, sr.grund_s, sr.je_teu_s,
				kap_max, kap_min)
		if not pe.ok():
			return _fach_verstoss(EngpassRegeldaten.ABSCHNITT, pe.fehler, engpass)
		fertig[EngpassRegeldaten.ABSCHNITT] = pe.regeldaten
	var fracht: Dictionary = _abschnitt(b, FrachtRegeln.ABSCHNITT)
	if not fracht.is_empty():
		var pf: FrachtRegeln.Pruefung = FrachtRegeln.aus_abschnitt(fracht, haefen)
		if not pf.ok():
			return _fach_verstoss(FrachtRegeln.ABSCHNITT, pf.fehler, fracht)
		fertig[FrachtRegeln.ABSCHNITT] = pf.regeldaten
	var liniennetz: Dictionary = _abschnitt(b, LiniennetzRegeldaten.ABSCHNITT)
	if not liniennetz.is_empty():
		var pl: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.aus_abschnitt(liniennetz)
		if not pl.ok():
			return _fach_verstoss(LiniennetzRegeldaten.ABSCHNITT, pl.fehler, liniennetz)
		fertig[LiniennetzRegeldaten.ABSCHNITT] = pl.regeldaten
	var wirtschaft: Dictionary = _abschnitt(b, WirtschaftRegeldaten.ABSCHNITT)
	if not wirtschaft.is_empty():
		var pw: WirtschaftRegeldaten.Pruefung = WirtschaftRegeldaten.aus_abschnitt(wirtschaft)
		if not pw.ok():
			return _fach_verstoss(WirtschaftRegeldaten.ABSCHNITT, pw.fehler, wirtschaft)
		fertig[WirtschaftRegeldaten.ABSCHNITT] = pw.regeldaten
	var identitaet: Dictionary = _abschnitt(b, IdentitaetRegeldaten.ABSCHNITT)
	if not identitaet.is_empty():
		var pi: IdentitaetRegeldaten.Pruefung = IdentitaetRegeldaten.aus_abschnitt(identitaet, haefen)
		if not pi.ok():
			return Verstoss.neu(_STUFE_INHALT, pi.art, IdentitaetRegeldaten.ABSCHNITT, pi.fehler[0],
					String(pi.fehler[0]))
		fertig[IdentitaetRegeldaten.ABSCHNITT] = pi.regeldaten
	# Investitionen nach Liniennetz (Story investitionen/002): Taktstufen und `linien_max` kommen von dort, Regionenzahl,
	# `start_kais` je Hafen und die `kapazitaet` des Küstenfrachters aus der Welt. Wie bei den übrigen Fachsystem-Abschnitten ist ein fehlender Abschnitt hier kein
	# Verstoß (ADR-0004 §5 macht keinen Abschnitt außer `welt` zur Pflicht); `Kern.starten` lehnt den Start ohne System ab.
	var investitionen: Dictionary = _abschnitt(b, InvestitionenRegeldaten.ABSCHNITT)
	if not investitionen.is_empty():
		var ln: LiniennetzRegeldaten = fertig.get(LiniennetzRegeldaten.ABSCHNITT)
		if ln == null:
			return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_FELD_FEHLT, InvestitionenRegeldaten.ABSCHNITT,
					LiniennetzRegeldaten.ABSCHNITT)
		var start_kais: Array[int] = []
		# Die Welt ist hier schon in Stufe 2 geprüft: `start_kais` ist je Hafen eine gültige Ganzzahl.
		for roh: Variant in welt["haefen"] as Array:
			var gk: GanzzahlErgebnis = Ganzzahl.lesen((roh as Dictionary)["start_kais"])
			assert(gk.ok, "start_kais der Welt ist nach Stufe 2 lesbar")
			start_kais.append(gk.wert)
		var kapazitaet_k: int = 0
		for roh: Variant in welt["schiffsklassen"] as Array:
			if Ganzzahl.lesen((roh as Dictionary)["id"]).wert == Investitionen.KLASSE_KUESTENFRACHTER:
				kapazitaet_k = Ganzzahl.lesen((roh as Dictionary)["kapazitaet"]).wert
		var pv: InvestitionenRegeldaten.Pruefung = InvestitionenRegeldaten.aus_abschnitt(investitionen,
				(welt["regionen"] as Array).size(), start_kais, ln.takt_stufen_s().size(), ln.linien_max(),
				kapazitaet_k)
		if not pv.ok():
			return _fach_verstoss(InvestitionenRegeldaten.ABSCHNITT, pv.fehler, investitionen)
		fertig[InvestitionenRegeldaten.ABSCHNITT] = pv.regeldaten
	# KI-Reederei (Story ki/003) nach Fracht und Engpass: `deckel_teu`, größte `kapazitaet` und `stau_dauer_s` für die
	# Kreuzprüfungen, Region je Hafen aus der Welt. `ki_name` ist Klasse B und wird hier nicht gelesen.
	var ki: Dictionary = _abschnitt(b, KiRegeldaten.ABSCHNITT)
	if not ki.is_empty():
		var eg: EngpassRegeldaten = fertig.get(EngpassRegeldaten.ABSCHNITT)
		if fracht.is_empty() or eg == null:
			return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_FELD_FEHLT, KiRegeldaten.ABSCHNITT,
					FrachtRegeln.ABSCHNITT if fracht.is_empty() else EngpassRegeldaten.ABSCHNITT)
		var deckel: GanzzahlErgebnis = Ganzzahl.lesen(fracht.get("deckel_teu"))
		assert(deckel.ok, "deckel_teu der Fracht ist nach der Prüfung lesbar")
		var region_je_hafen: Dictionary = {}
		for roh: Variant in welt["haefen"] as Array:
			var eintrag: Dictionary = roh as Dictionary
			region_je_hafen[Ganzzahl.lesen(eintrag["id"]).wert] = Ganzzahl.lesen(eintrag["region_id"]).wert
		var pk: KiRegeldaten.Pruefung = KiRegeldaten.aus_abschnitt(ki, deckel.wert, kap_max, eg.stau_dauer_s,
				region_je_hafen)
		if not pk.ok():
			return _fach_verstoss(KiRegeldaten.ABSCHNITT, pk.fehler, ki)
		fertig[KiRegeldaten.ABSCHNITT] = pk.regeldaten
	return null


# Abschnitt des Bündels oder ein leeres Dictionary, wenn er fehlt.
func _abschnitt(b: Dictionary, name: StringName) -> Dictionary:
	var roh: Variant = b.get(String(name))
	return roh as Dictionary if roh is Dictionary else {}


# Verstoß der Klasse A für den ersten Fehlernamen. Art: fehlender Wert `feld_fehlt`, nicht lesbarer Wert
# `nicht_ganzzahlig` bzw. `bereich`, sonst `bereich` (auch für Kreuzprüfungen und Namen wie `startwerte.7`).
func _fach_verstoss(name: StringName, fehler: Array[StringName], abschnitt: Dictionary) -> Verstoss:
	var feld: StringName = fehler[0]
	var art: StringName = Verstoss.ART_BEREICH
	if abschnitt.has(String(feld)):
		var g: GanzzahlErgebnis = Ganzzahl.lesen(abschnitt[String(feld)])
		if not g.ok and abschnitt[String(feld)] is String:
			art = _grammatik_art(g)
	elif not String(feld).contains("."):
		art = Verstoss.ART_FELD_FEHLT
	var alle: PackedStringArray = PackedStringArray()
	for f: StringName in fehler:
		alle.append(String(f))
	return Verstoss.neu(_STUFE_INHALT, art, name, feld, ",".join(alle))


# Stufen 4 und 5 für die Klasse B. Vier Gruppen mit je eigenem Rückfall (ADR-0004 Abschnitt 5, Muster ADR-0013
# Entscheidung 2): Brennpunkte und Maßnahmen, Reederei-Identität (`name_max`), Prognose, Schließzeiten des Nachweises, übrige
# Stellschrauben des Nachweises (Story nachweis/004), Test-Messung (Story messung/002). Verletzt eine Gruppe der Vorgaben
# eine Bedingung, ist das ein Verstoß der Stufe 4 (`verstoss_a`). Verletzt eine Gruppe der aktiven Datei eine, gelten für
# diese Gruppe die Vorgaben und `protokoll` erhält einen Eintrag der Stufe 5; die anderen Gruppen bleiben aktiv. Ist die
# aktive Datei kein lesbares Objekt, gelten für alle Gruppen die Vorgaben.
func _klasse_b(befund: LadeBefund, vorgaben_roh: String, stellschrauben_roh: String) -> void:
	var vorgaben_daten: Variant = _klasse_b_lesen(vorgaben_roh, _STUFE_VORGABEN, _VORGABEN)
	if vorgaben_daten is Verstoss:
		befund.verstoss_a = vorgaben_daten as Verstoss
		return
	var vorgaben: Array[Dictionary] = []
	for gruppe: StringName in _GRUPPEN:
		var werte: Dictionary = {}
		var v: Verstoss = _gruppe_pruefen(vorgaben_daten as Dictionary, gruppe, _STUFE_VORGABEN, _VORGABEN, werte)
		if v != null:
			befund.verstoss_a = v
			return
		vorgaben.append(werte)
	befund.ki_name = _ki_name(vorgaben_daten as Dictionary, "")
	var aktiv: Array[Dictionary] = vorgaben.duplicate()
	if stellschrauben_roh != "":
		var aktiv_daten: Variant = _klasse_b_lesen(stellschrauben_roh, _STUFE_STELLSCHRAUBEN, _STELLSCHRAUBEN)
		if aktiv_daten is Verstoss:
			befund.protokoll.append(aktiv_daten as Verstoss)
		else:
			befund.ki_name = _ki_name(aktiv_daten as Dictionary, befund.ki_name)
			for i: int in _GRUPPEN.size():
				var werte: Dictionary = {}
				var a: Verstoss = _gruppe_pruefen(aktiv_daten as Dictionary, _GRUPPEN[i], _STUFE_STELLSCHRAUBEN,
						_STELLSCHRAUBEN, werte)
				if a != null:
					befund.protokoll.append(a)
				else:
					aktiv[i] = werte
	var b: Dictionary = aktiv[_G_BRENNPUNKTE]
	befund.brennpunkte_regeln = BrennpunkteRegeln.new(
		b["brennpunkt_max"], b["massnahmen_je_brennpunkt"], b["frachtberg_pm"], b["leer_schwelle_pm"], b["leer_min_schiffe"])
	befund.identitaet_stellschrauben = IdentitaetStellschrauben.new((aktiv[_G_IDENTITAET] as Dictionary)["name_max"])
	befund.prognose_einstellungen = PrognoseEinstellungen.aus_werten(aktiv[_G_PROGNOSE])
	var n: Dictionary = aktiv[_G_NACHWEIS]
	befund.nachweis_schliesszeiten = NachweisSchliesszeiten.new(n[&"schliessen_halten_ms"],
			n[&"schliessen_max_ein_ms"], n[&"schliessen_max_zwei_ms"])
	var ns: Dictionary = aktiv[_G_NACHWEIS_STELL]
	befund.nachweis_stellschrauben = NachweisStellschrauben.new(ns[&"ursache_min_pm"], ns[&"gew_wz_pm"],
			ns[&"gew_wt_pm"], ns[&"nachweis_fenster_max"])
	befund.messung_einstellungen = MessungEinstellungen.aus_werten(aktiv[_G_MESSUNG])


# `ki_name` aus [param daten]; [param ersatz], wenn er fehlt, leer oder kein Text ist. Reine Anzeige, darum kein Verstoß.
func _ki_name(daten: Dictionary, ersatz: String) -> String:
	var roh: Variant = daten.get("ki_name")
	return roh as String if roh is String and not (roh as String).is_empty() else ersatz


# Liest den Text einer Klasse-B-Datei: das Objekt als Dictionary, sonst ein Verstoß der Art `format`.
func _klasse_b_lesen(roh: String, stufe: int, abschnitt: StringName) -> Variant:
	var daten: Variant = JSON.parse_string(roh)
	if typeof(daten) != TYPE_DICTIONARY:
		return Verstoss.neu(stufe, Verstoss.ART_FORMAT, abschnitt)
	return daten


# Prüft eine Gruppe: Felder, Grammatik, Bereiche, dann die Querbedingungen. Bei Erfolg liefert die Funktion null und füllt
# `werte` mit Name -> Wert (Ganzzahl; bei der Prognose auch die Listen). Sonst den ersten Verstoß.
func _gruppe_pruefen(d: Dictionary, gruppe: StringName, stufe: int, abschnitt: StringName, werte: Dictionary) -> Verstoss:
	var felder: Dictionary = WeltSchema.BRENNPUNKTE_STELLSCHRAUBEN
	if gruppe == &"identitaet":
		felder = WeltSchema.IDENTITAET_STELLSCHRAUBEN
	elif gruppe == &"nachweis":
		felder = WeltSchema.NACHWEIS_SCHLIESSZEITEN
		if not d.has(String(WeltSchema.NACHWEIS_SCHLIESSEN_MAX)):
			return Verstoss.neu(stufe, Verstoss.ART_FELD_FEHLT, abschnitt, WeltSchema.NACHWEIS_SCHLIESSEN_MAX)
	elif gruppe == &"nachweis_stellschrauben":
		felder = WeltSchema.NACHWEIS_STELLSCHRAUBEN
	elif gruppe == &"messung":
		felder = WeltSchema.MESSUNG_STELLSCHRAUBEN
	elif gruppe == &"prognose":
		felder = WeltSchema.PROGNOSE_STELLSCHRAUBEN
		for liste: StringName in [WeltSchema.PROGNOSE_MESSPUNKTE, WeltSchema.PROGNOSE_MESSPUNKTE_LOHNT]:
			if not d.has(String(liste)):
				return Verstoss.neu(stufe, Verstoss.ART_FELD_FEHLT, abschnitt, liste)
	for name: StringName in felder.keys():
		if not d.has(String(name)):
			return Verstoss.neu(stufe, Verstoss.ART_FELD_FEHLT, abschnitt, name)
	for name: StringName in felder.keys():
		var z: GanzzahlErgebnis = Ganzzahl.lesen(d[String(name)])
		if not z.ok:
			return Verstoss.neu(stufe, _grammatik_art(z), abschnitt, name)
		werte[name] = z.wert
	var v: Verstoss = _stellschrauben_bereiche_pruefen(werte, felder, stufe, abschnitt)
	if v != null:
		return v
	if gruppe == &"brennpunkte":
		return _invarianten_pruefen(werte, stufe, abschnitt)
	if gruppe == &"prognose":
		return _prognose_pruefen(d, werte, stufe, abschnitt)
	if gruppe == &"nachweis":
		return _nachweis_pruefen(d, werte, stufe, abschnitt)
	return null


# Art des Verstoßes für eine misslungene Ganzzahl: Überlauf aus int64 ist `bereich`, sonst `nicht_ganzzahlig`.
func _grammatik_art(z: GanzzahlErgebnis) -> StringName:
	return Verstoss.ART_BEREICH if z.art == &"bereich" else Verstoss.ART_NICHT_GANZZAHLIG


# Bereiche je Feld nach [param felder] (`WeltSchema.BRENNPUNKTE_STELLSCHRAUBEN` oder `IDENTITAET_STELLSCHRAUBEN`);
# `werte` ist vollständig gelesen.
func _stellschrauben_bereiche_pruefen(werte: Dictionary, felder: Dictionary, stufe: int, abschnitt: StringName) -> Verstoss:
	for name: StringName in felder.keys():
		var def: Dictionary = felder[name] as Dictionary
		var wert: int = werte[name]
		var zu_klein: bool = wert < (def[WeltSchema.MIN] as int)
		var zu_gross: bool = def.has(WeltSchema.MAX) and wert > (def[WeltSchema.MAX] as int)
		if zu_klein or zu_gross:
			return Verstoss.neu(stufe, Verstoss.ART_BEREICH, abschnitt, name, "%s=%d" % [name, wert])
	return null


# Querbedingungen von Brennpunkte: `brennpunkt_max` <= `engpass_max`, `frachtberg_pm` <= 2000.
func _invarianten_pruefen(werte: Dictionary, stufe: int, abschnitt: StringName) -> Verstoss:
	if (werte[&"brennpunkt_max"] as int) > engpass_max:
		return Verstoss.neu(stufe, Verstoss.ART_INVARIANTE, abschnitt, WeltSchema.INV_BRENNPUNKT_MAX,
				"brennpunkt_max=%d engpass_max=%d" % [werte[&"brennpunkt_max"], engpass_max])
	if (werte[&"frachtberg_pm"] as int) > WeltSchema.FRACHTBERG_PM_MAX:
		return Verstoss.neu(stufe, Verstoss.ART_INVARIANTE, abschnitt, WeltSchema.INV_FRACHTBERG_PM,
				"frachtberg_pm=%d" % [werte[&"frachtberg_pm"]])
	return null


# Liste `schliessen_max_ms` des Nachweises (ADR-0013 Entscheidung 2): genau zwei Texte, je einzeln durch `Ganzzahl.lesen`,
# Index 0 (ein Fenster) und Index 1 (zwei Fenster) in ihren Bereichen, dann Index 1 >= Index 0. Schreibt `schliessen_max_ein_ms`
# und `schliessen_max_zwei_ms` in `werte`.
func _nachweis_pruefen(d: Dictionary, werte: Dictionary, stufe: int, abschnitt: StringName) -> Verstoss:
	var feld: StringName = WeltSchema.NACHWEIS_SCHLIESSEN_MAX
	var roh: Variant = d[String(feld)]
	if not (roh is Array) or (roh as Array).size() != 2:
		return Verstoss.neu(stufe, Verstoss.ART_BEREICH, abschnitt, feld)
	var zeiten: Array[int] = []
	for eintrag: Variant in roh as Array:
		var z: GanzzahlErgebnis = Ganzzahl.lesen(eintrag)
		if not z.ok:
			return Verstoss.neu(stufe, _grammatik_art(z), abschnitt, feld)
		zeiten.append(z.wert)
	var bereiche: Array[Dictionary] = [WeltSchema.NACHWEIS_MAX_EIN_FENSTER, WeltSchema.NACHWEIS_MAX_ZWEI_FENSTER]
	for i: int in 2:
		if zeiten[i] < (bereiche[i][WeltSchema.MIN] as int) or zeiten[i] > (bereiche[i][WeltSchema.MAX] as int):
			return Verstoss.neu(stufe, Verstoss.ART_BEREICH, abschnitt, feld, "%s[%d]=%d" % [feld, i, zeiten[i]])
	if zeiten[1] < zeiten[0]:
		return Verstoss.neu(stufe, Verstoss.ART_INVARIANTE, abschnitt, WeltSchema.INV_SCHLIESSEN_MAX,
				"schliessen_max_ms[0]=%d schliessen_max_ms[1]=%d" % [zeiten[0], zeiten[1]])
	werte[&"schliessen_max_ein_ms"] = zeiten[0]
	werte[&"schliessen_max_zwei_ms"] = zeiten[1]
	return null


# Listen und Querbedingungen der Prognose (GDD Tuning Knobs, „Prüfung beim Laden“): INV-2 (`vorlauf_s` > `horizont_s`), die
# Messpunkte (2 bis 5, streng steigend, erster mindestens 900 s, letzter gleich `horizont_s`), `horizont_s` gleich
# `fenster_max_s`, je Messpunkt ein Sprachschlüssel, die Schwellen streng steigend, INV-3 (`abschluesse_max` mindestens
# `eingriffe_nachweis_max`). Die Skalare sind schon gelesen und im Bereich.
func _prognose_pruefen(d: Dictionary, werte: Dictionary, stufe: int, abschnitt: StringName) -> Verstoss:
	var punkte_roh: Variant = d[String(WeltSchema.PROGNOSE_MESSPUNKTE)]
	var punkte: Array[int] = []
	if not (punkte_roh is Array):
		return Verstoss.neu(stufe, Verstoss.ART_NICHT_GANZZAHLIG, abschnitt, WeltSchema.PROGNOSE_MESSPUNKTE)
	for roh: Variant in punkte_roh as Array:
		var z: GanzzahlErgebnis = Ganzzahl.lesen(roh)
		if not z.ok:
			return Verstoss.neu(stufe, _grammatik_art(z), abschnitt, WeltSchema.PROGNOSE_MESSPUNKTE)
		punkte.append(z.wert)
	var lohnt_roh: Variant = d[String(WeltSchema.PROGNOSE_MESSPUNKTE_LOHNT)]
	if not (lohnt_roh is Array):
		return Verstoss.neu(stufe, Verstoss.ART_BEREICH, abschnitt, WeltSchema.PROGNOSE_MESSPUNKTE_LOHNT)
	var lohnt: Array[StringName] = []
	for roh: Variant in lohnt_roh as Array:
		if not (roh is String) or (roh as String).is_empty():
			return Verstoss.neu(stufe, Verstoss.ART_BEREICH, abschnitt, WeltSchema.PROGNOSE_MESSPUNKTE_LOHNT)
		lohnt.append(StringName(roh as String))
	var horizont: int = werte[&"horizont_s"]
	if _ereignisse_vorhanden and _vorlauf_s <= horizont:
		return Verstoss.neu(stufe, Verstoss.ART_INVARIANTE, abschnitt, WeltSchema.INV_VORLAUF,
				"vorlauf_s=%d horizont_s=%d" % [_vorlauf_s, horizont])
	if punkte.size() < WeltSchema.MESSPUNKTE_MIN or punkte.size() > WeltSchema.MESSPUNKTE_MAX:
		return Verstoss.neu(stufe, Verstoss.ART_INVARIANTE, abschnitt, WeltSchema.INV_MESSPUNKTE_ZAHL,
				"messpunkte=%d" % punkte.size())
	for i: int in range(1, punkte.size()):
		if punkte[i] <= punkte[i - 1]:
			return Verstoss.neu(stufe, Verstoss.ART_INVARIANTE, abschnitt, WeltSchema.INV_MESSPUNKTE_STEIGEND,
					"messpunkt_%d=%d messpunkt_%d=%d" % [i, punkte[i - 1], i + 1, punkte[i]])
	if punkte[0] < WeltSchema.MESSPUNKT_ERSTER_MIN_S:
		return Verstoss.neu(stufe, Verstoss.ART_INVARIANTE, abschnitt, WeltSchema.INV_MESSPUNKT_ERSTER,
				"messpunkt_1=%d" % punkte[0])
	if punkte[punkte.size() - 1] != horizont:
		return Verstoss.neu(stufe, Verstoss.ART_INVARIANTE, abschnitt, WeltSchema.INV_MESSPUNKT_LETZTER,
				"messpunkt_letzter=%d horizont_s=%d" % [punkte[punkte.size() - 1], horizont])
	if horizont != fenster_max_s:
		return Verstoss.neu(stufe, Verstoss.ART_INVARIANTE, abschnitt, WeltSchema.INV_HORIZONT_FENSTER,
				"horizont_s=%d fenster_max_s=%d" % [horizont, fenster_max_s])
	if lohnt.size() != punkte.size():
		return Verstoss.neu(stufe, Verstoss.ART_BEREICH, abschnitt, WeltSchema.PROGNOSE_MESSPUNKTE_LOHNT,
				"schluessel=%d messpunkte=%d" % [lohnt.size(), punkte.size()])
	var klein: int = werte[&"stufe_klein_pm"]
	var mittel: int = werte[&"stufe_mittel_pm"]
	var gross: int = werte[&"stufe_gross_pm"]
	if not (klein < mittel and mittel < gross):
		return Verstoss.neu(stufe, Verstoss.ART_INVARIANTE, abschnitt, WeltSchema.INV_SCHWELLEN,
				"stufe_klein_pm=%d stufe_mittel_pm=%d stufe_gross_pm=%d" % [klein, mittel, gross])
	if (werte[&"abschluesse_max"] as int) < eingriffe_nachweis_max:
		return Verstoss.neu(stufe, Verstoss.ART_INVARIANTE, abschnitt, WeltSchema.INV_ABSCHLUESSE,
				"abschluesse_max=%d eingriffe_nachweis_max=%d" % [werte[&"abschluesse_max"], eingriffe_nachweis_max])
	werte[WeltSchema.PROGNOSE_MESSPUNKTE] = punkte
	werte[WeltSchema.PROGNOSE_MESSPUNKTE_LOHNT] = lohnt
	return null


# Stufe 1: Abdruck je Abschnitt, Schlüssel in Byte-Reihenfolge. `welt` ist Pflicht.
func _stufe_1(buendel: Dictionary) -> Verstoss:
	var schluessel: Array[String] = []
	for k: Variant in buendel.keys():
		if k is String and k != _VERSION_FELD and buendel[k] is Dictionary:
			schluessel.append(k as String)
	if not schluessel.has(String(_WELT)):
		schluessel.append(String(_WELT))
	schluessel.sort_custom(_bytes_kleiner)
	for name: String in schluessel:
		var abschnitt: Variant = buendel.get(name)
		var soll: String = ""
		if abschnitt is Dictionary:
			soll = Abdruck.rechnen(abschnitt as Dictionary)
		var ist: Variant = (abschnitt as Dictionary).get("abdruck") if abschnitt is Dictionary else null
		if soll == "" or typeof(ist) != TYPE_STRING or ist != soll:
			return Verstoss.neu(_STUFE_ABDRUCK, Verstoss.ART_ABDRUCK, StringName(name), &"abdruck")
	return null


# `horizont_s` der Vorgaben der Klasse B (Prognose) als int, Bezug von INV-2 gegen `vorlauf_s`. Sind Vorgaben gegeben, aber
# `horizont_s` fehlt oder ist unlesbar, ist das ein Ladefehler der Stufe 4 (`Verstoss`), kein stiller Rückfall. Ohne
# Vorgaben (Klasse B ungelesen) gilt [member horizont_vorgabe_s].
func _horizont_aus_vorgaben(vorgaben_roh: String) -> Variant:
	if vorgaben_roh == "":
		return horizont_vorgabe_s
	var daten: Variant = JSON.parse_string(vorgaben_roh)
	if not (daten is Dictionary):
		return Verstoss.neu(_STUFE_VORGABEN, Verstoss.ART_FORMAT, _VORGABEN)
	if not (daten as Dictionary).has("horizont_s"):
		return Verstoss.neu(_STUFE_VORGABEN, Verstoss.ART_FELD_FEHLT, _VORGABEN, &"horizont_s")
	var h: GanzzahlErgebnis = Ganzzahl.lesen((daten as Dictionary)["horizont_s"])
	if not h.ok:
		return Verstoss.neu(_STUFE_VORGABEN, _grammatik_art(h), _VORGABEN, &"horizont_s")
	return h.wert


# Stufe 2: Inhalt. Erweiterungspunkt: weitere Abschnitte kommen mit den Stories ihrer Systeme.
func _stufe_2(buendel: Dictionary, protokoll: Array[Verstoss], horizont_s: int) -> Verstoss:
	var version: GanzzahlErgebnis = Ganzzahl.lesen(buendel.get(_VERSION_FELD))
	if not buendel.has(_VERSION_FELD):
		return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_FELD_FEHLT, &"", StringName(_VERSION_FELD))
	if not version.ok:
		# Überlauf aus int64 ist `bereich`, jeder Grammatikverstoß `nicht_ganzzahlig` (ADR-0004 Abschnitt 2).
		var art: StringName = Verstoss.ART_BEREICH if version.art == &"bereich" else Verstoss.ART_NICHT_GANZZAHLIG
		return Verstoss.neu(_STUFE_INHALT, art, &"", StringName(_VERSION_FELD))
	var v: Verstoss = _pruefe_welt(buendel[_WELT] as Dictionary)
	if v == null and buendel.get(String(EreignisRegelnPruefung.ABSCHNITT)) is Dictionary:
		var haefen: Array = (buendel[_WELT] as Dictionary)["haefen"] as Array
		v = EreignisRegelnPruefung.pruefen(buendel[String(EreignisRegelnPruefung.ABSCHNITT)] as Dictionary,
				horizont_s, haefen.size(), protokoll)
	return v


# Abschnitt `welt` in der Reihenfolge der Regel 13.
func _pruefe_welt(welt: Dictionary) -> Verstoss:
	var v: Verstoss = _tabellen_pruefen(welt)
	if v == null:
		v = _felder_pruefen(welt)
	if v == null:
		v = _zahlen_pruefen(welt)
	if v == null:
		v = _bereiche_pruefen(welt)
	if v == null:
		v = _kennungen_pruefen(welt)
	if v == null:
		v = _verweise_pruefen(welt)
	if v == null:
		v = _regionen_ohne_hafen_pruefen(welt)
	if v == null:
		v = _distanztabelle_pruefen(welt)
	return v


func _tabellen_pruefen(welt: Dictionary) -> Verstoss:
	for paar: Array in _WELT_LISTEN:
		var liste: Variant = welt.get(paar[0])
		if not (liste is Array) or (liste as Array).is_empty():
			return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_TABELLE_LEER, _WELT, StringName(paar[0]))
	return null


func _felder_pruefen(welt: Dictionary) -> Verstoss:
	for paar: Array in _WELT_LISTEN:
		var felder: Dictionary = WeltSchema.EINTRAEGE[paar[1]]
		for roh: Variant in welt[paar[0]] as Array:
			var eintrag: Dictionary = roh as Dictionary if roh is Dictionary else {}
			for name: StringName in felder.keys():
				if not eintrag.has(String(name)):
					return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_FELD_FEHLT, _WELT, name, _kennung(paar[1], eintrag))
	return null


func _zahlen_pruefen(welt: Dictionary) -> Verstoss:
	for paar: Array in _WELT_LISTEN:
		var felder: Dictionary = WeltSchema.EINTRAEGE[paar[1]]
		for roh: Variant in welt[paar[0]] as Array:
			var eintrag: Dictionary = roh as Dictionary
			for name: StringName in felder.keys():
				if not _ZAHLARTEN.has((felder[name] as Dictionary)[WeltSchema.ART]):
					continue
				# Überlauf (`bereich`) gehört zu Story 009; hier zählt nur die Grammatik.
				if Ganzzahl.lesen(eintrag[String(name)]).art == &"nicht_ganzzahlig":
					return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_NICHT_GANZZAHLIG, _WELT, name, _kennung(paar[1], eintrag))
	return null


# Bereich: jedes Zahlenfeld mit `min`/`max` im Schema, `kennung`/`verweis`/`geld` nur auf int64-Überlauf.
# Kein Klemmen, kein Ersatzwert. Der Befund trägt keine Kennung (GDD Regel 13).
func _bereiche_pruefen(welt: Dictionary) -> Verstoss:
	for paar: Array in _WELT_LISTEN:
		var felder: Dictionary = WeltSchema.EINTRAEGE[paar[1]]
		for roh: Variant in welt[paar[0]] as Array:
			var eintrag: Dictionary = roh as Dictionary
			for name: StringName in felder.keys():
				var def: Dictionary = felder[name] as Dictionary
				if not _ZAHLARTEN.has(def[WeltSchema.ART]):
					continue
				var z: GanzzahlErgebnis = Ganzzahl.lesen(eintrag[String(name)])
				var ausserhalb: bool = not z.ok
				if z.ok and def.has(WeltSchema.MIN):
					ausserhalb = z.wert < (def[WeltSchema.MIN] as int) or z.wert > (def[WeltSchema.MAX] as int)
				if ausserhalb:
					return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_BEREICH, _WELT, name)
	return null


# Kennung: Wert ab 1 und je Liste einmalig. Gemeldet wird der zweite Eintrag mit gleicher Kennung.
func _kennungen_pruefen(welt: Dictionary) -> Verstoss:
	for paar: Array in _WELT_LISTEN:
		if paar[1] == &"distanz":
			continue
		var gesehen: Dictionary = {}
		for roh: Variant in welt[paar[0]] as Array:
			var eintrag: Dictionary = roh as Dictionary
			var id: int = Ganzzahl.lesen(eintrag["id"]).wert
			if id < 1 or gesehen.has(id):
				return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_KENNUNG, _WELT, &"id", _kennung(paar[1], eintrag))
			gesehen[id] = true
	return null


# Verweis: `region_id` muss eine Region, `hafen_a` und `hafen_b` müssen einen Hafen treffen.
func _verweise_pruefen(welt: Dictionary) -> Verstoss:
	var regionen: Dictionary = _kennungen_von(welt["regionen"] as Array)
	var haefen: Dictionary = _kennungen_von(welt["haefen"] as Array)
	var ziele: Array = [
		["haefen", &"hafen", &"region_id", regionen],
		["distanzen", &"distanz", &"hafen_a", haefen],
		["distanzen", &"distanz", &"hafen_b", haefen],
	]
	for ziel: Array in ziele:
		for roh: Variant in welt[ziel[0]] as Array:
			var eintrag: Dictionary = roh as Dictionary
			var wert: int = Ganzzahl.lesen(eintrag[String(ziel[2])]).wert
			if not (ziel[3] as Dictionary).has(wert):
				return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_VERWEIS, _WELT, ziel[2], _kennung(ziel[1], eintrag))
	return null


# Region ohne Hafen: jede Region muss von mindestens einem Hafen per `region_id` getroffen werden.
# Gemeldet wird die kleinste Kennung ohne Hafen (Feld `id`, Kennung der Region).
func _regionen_ohne_hafen_pruefen(welt: Dictionary) -> Verstoss:
	var belegt: Dictionary = {}
	for roh: Variant in welt["haefen"] as Array:
		belegt[Ganzzahl.lesen((roh as Dictionary)["region_id"]).wert] = true
	var ohne: Array[int] = []
	for id: int in _kennungen_von(welt["regionen"] as Array).keys():
		if not belegt.has(id):
			ohne.append(id)
	if ohne.is_empty():
		return null
	ohne.sort()
	return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_REGION_OHNE_HAFEN, _WELT, &"id", str(ohne[0]))


# Distanztabelle: je Zeile `hafen_a` < `hafen_b`, kein Paar doppelt, alle n(n-1)/2 Paare vorhanden.
# Zeilen werden in Dateireihenfolge geprüft (erste fehlerhafte Zeile), fehlende Paare aufsteigend.
# Die Dreiecksregel und das Toleranzband laufen nicht auf dem Gerät (GDD Edge Cases).
func _distanztabelle_pruefen(welt: Dictionary) -> Verstoss:
	var gesehen: Dictionary = {}
	for roh: Variant in welt["distanzen"] as Array:
		var eintrag: Dictionary = roh as Dictionary
		var a: int = Ganzzahl.lesen(eintrag["hafen_a"]).wert
		var b: int = Ganzzahl.lesen(eintrag["hafen_b"]).wert
		if a >= b or gesehen.has(Vector2i(a, b)):
			return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_DISTANZ_TABELLE, _WELT, &"hafen_a", _kennung(&"distanz", eintrag))
		gesehen[Vector2i(a, b)] = true
	var ids: Array = _kennungen_von(welt["haefen"] as Array).keys()
	ids.sort()
	for i: int in ids.size():
		for j: int in range(i + 1, ids.size()):
			if not gesehen.has(Vector2i(ids[i] as int, ids[j] as int)):
				return Verstoss.neu(_STUFE_INHALT, Verstoss.ART_DISTANZ_TABELLE, _WELT, &"distanzen", "%d:%d" % [ids[i], ids[j]])
	return null


func _kennungen_von(liste: Array) -> Dictionary:
	var ergebnis: Dictionary = {}
	for roh: Variant in liste:
		ergebnis[Ganzzahl.lesen((roh as Dictionary)["id"]).wert] = true
	return ergebnis


# Kennung des Eintrags als Text; eine Distanz trägt das Paar `a:b`.
func _kennung(eintragsart: StringName, eintrag: Dictionary) -> String:
	if eintragsart == &"distanz":
		return "%s:%s" % [str(eintrag.get("hafen_a", "")), str(eintrag.get("hafen_b", ""))]
	return str(eintrag.get("id", ""))


static func _bytes_kleiner(a: String, b: String) -> bool:
	return WertbaumKodierer.bytes_kleiner(a.to_utf8_buffer(), b.to_utf8_buffer())
