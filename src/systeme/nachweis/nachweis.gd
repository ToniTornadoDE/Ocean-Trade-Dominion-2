## Modulhülle des Nachweises (Nachweis Story 003, ADR-0006 §3, ADR-0005 §7): setzt den [NachweisPort] um, den der Kern
## als einzigen Weg zum Nachweis ruft. Der Nachweis ist kein registriertes Fachsystem ([Fachsystem]) und hat keinen
## Zustandsabschnitt; er sendet und prüft keine Kommandos und schreibt nie in Simulationszustand, Log oder Prüfsumme.
## Der Host meldet ihn vor dem Laden mit `Kern.nachweis_anmelden` an, höchstens einmal. Die Fensterdaten holt der Kern
## mit [method fensterdaten_lesen] und gibt sie nach dem Laden mit [method zuruecksetzen] zurück (nach der Gründung: null).
## Story 006: Bei jedem angenommenen Eingriff legt er einen [NachweisEintrag] an und gibt die Kontrollaufträge zurück.
## Fachlogik folgt in den Stories 007 bis 018; Eingaben, die der Nachweis braucht, kommen über den Konstruktor.
class_name Nachweis
extends NachweisPort

## Schlüssel der Liste offener Aufträge in den Fensterdaten (Port-Doku, simulationskern/054 AC-B15).
const SCHLUESSEL_AUFTRAEGE: StringName = &"auftraege"
## Rückgabe von [method naechste_grenze_s], wenn kein Fenster offen ist.
const KEINE_GRENZE: int = -1

## Kommandoarten (Namen; der Scan verbietet fremde Klassen, ADR-0005 §8).
const ART_TAKT_SETZEN: StringName = &"takt_setzen"
const ART_SCHIFFSZAHL_SETZEN: StringName = &"schiffszahl_setzen"
const ART_GRUNDSATZ_SETZEN: StringName = &"grundsatz_setzen"
const ART_LINIE_KAUFEN: StringName = &"linie_kaufen"
const ART_KAI_KAUFEN: StringName = &"kai_kaufen"
const ART_LINIE_AUFLOESEN: StringName = &"linie_aufloesen"
## Nutzdaten-Schlüssel. Belegt: `linie`, `stufe` (Liniennetz), `soll` (Schiffe), `fach`, `wahl` (Engpass) und die vom Kern
## vorgemerkten Quellen unter [constant KommandoDienst.NUTZ_NEUE_QUELLEN] (Liste; die Linie von `linie_kaufen` steht an
## erster Stelle, `kommando_dienst.gd` `kommando_senden`). VORLÄUFIG, nicht belegt: `hafen` und `zahl` von `kai_kaufen`;
## das GDD Investitionen und Netzstile (Kommandotabelle) nennt nur „Hafen, Zahl, Kaufpreis“, und `kai_kaufen` ist noch
## nicht gebaut (investitionen/009). Dort abgleichen; bis dahin ist das Ziel eines Kaikaufs 0, wenn der Schlüssel fehlt.
const NUTZ_LINIE: String = "linie"
const NUTZ_STUFE: String = "stufe"
const NUTZ_SOLL: String = "soll"
const NUTZ_FACH: String = "fach"
const NUTZ_WAHL: String = "wahl"
const NUTZ_HAFEN: String = "hafen"
const NUTZ_ZAHL: String = "zahl"
## Code eines Grundsatz-Fachs oder einer Wahl, die in den übergebenen Listen fehlt.
const CODE_UNBEKANNT: int = -1

## Die Fensterdaten als Wertbaum; `auftraege` ist eine Liste von Paaren `[t_z, eingriff_id]`.
var _fensterdaten: Dictionary = {}
## Gleiche Kontingentgrenzen wie der Kern ([KontrollPlaner]); der Nachweis zählt die Plätze nie anders.
var _planer: KontrollPlaner
## Liefert den Planer des Kerns zum Zeitpunkt der Meldung (`func() -> KontrollPlaner`); hat Vorrang vor [member _planer].
## Der Kern baut seinen Planer bei `klasse_b_uebernehmen` neu, deshalb liest der Nachweis ihn je Aufruf.
var _planer_quelle: Callable = Callable()
## Wahr, sobald die Warnung „ohne Planer“ ausgegeben wurde (einmal je Nachweis).
var _warnung_planer: bool = false
## Wahr, wenn der Konstruktor einen Planer erhielt.
var _planer_gegeben: bool = false
## `takt_stufen_s` der Liniennetz-Regeldaten (Index 0 der längste Takt), um die Stufe in Sekunden zu lesen.
var _takt_stufen_s: Array[int]
## Fach (StringName) auf die Wahlliste des Fachs; Reihenfolge der Schlüssel und Listen = Code (Engpass: Index der Wahl).
var _grundsatz_wahlen: Dictionary
## Übrige Klasse-B-Werte des Nachweises (Story nachweis/004); `null`, bis der Host sie setzt.
var _stellschrauben: NachweisStellschrauben = null
## Liefert die Stufen-Schwellen in Promille (`func() -> Array[int]`: klein, mittel, groß) frisch je Aufruf. Die Prognose besitzt die
## Werte; der Host bindet die Quelle und reicht Zahlen durch (keine Klasse eines anderen Systems, keine Kopie im Nachweis).
var _schwellen_quelle: Callable = Callable()
## Alle Einträge in Annahmereihenfolge.
var _eintraege: Array[NachweisEintrag] = []
## `t_z` des Fensters, dessen Zwischenstand zuletzt angelegt wurde; -1 vor dem ersten.
var _t_z_aktuell: int = -1
## `t_z` auf den Plan des Fensters.
var _plaene: Dictionary[int, FensterPlan] = {}


## Eingriffe eines Fensters in Log-Reihenfolge, für die Kontingente.
class FensterPlan:
	extends RefCounted
	var ids: Array[int] = []
	var arten: Array[StringName] = []
	## Wahr, wenn der Auftrag ohne alle Eingriffe schon zurückgegeben wurde.
	var ohne_alle_gemeldet: bool = false


## [param planer] trägt die Kontingentgrenzen des Kerns (null: Vorgaben). [param takt_stufen_s] übersetzt die Stufe von
## `takt_setzen` in Sekunden (leer: der neue Takt lautet 0). [param grundsatz_wahlen] bildet je Fach (StringName) die
## Wahlliste ab; der Index des Fachs unter den Schlüsseln und der Index der Wahl in der Liste sind die Codes.
func _init(planer: KontrollPlaner = null, takt_stufen_s: Array[int] = [], grundsatz_wahlen: Dictionary = {}) -> void:
	_planer_gegeben = planer != null
	_planer = planer if planer != null else KontrollPlaner.new()
	_takt_stufen_s = takt_stufen_s.duplicate()
	_grundsatz_wahlen = grundsatz_wahlen.duplicate(true)
	_leeren()


## Bindet den Planer des Kerns: [param quelle] ist `func() -> KontrollPlaner` (der Host übergibt
## `func() -> KontrollPlaner: return kern.kontroll_planer()`). Der Nachweis zählt die Plätze dann mit denselben Grenzen
## wie der Kern (Klasse B, [method KontrollPlaner.aus_klasse_b]).
func planer_quelle_setzen(quelle: Callable) -> void:
	_planer_quelle = quelle


## Setzt die Tabellen, die Stufe und Grundsatz in Zahlen übersetzen (siehe [method _init]); der Host liest sie aus den
## Regeldaten von Liniennetz (`takt_stufen_s`) und Engpass (Wahllisten je Fach).
func zieltabellen_setzen(takt_stufen_s: Array[int], grundsatz_wahlen: Dictionary) -> void:
	_takt_stufen_s = takt_stufen_s.duplicate()
	_grundsatz_wahlen = grundsatz_wahlen.duplicate(true)


## Übernimmt die übrigen Klasse-B-Werte des Nachweises. Der Host ruft das beim Aufbau. Die Schließzeiten der Darstellung
## bekommt der Nachweis nie (ADR-0013).
func stellschrauben_setzen(stellschrauben: NachweisStellschrauben) -> void:
	_stellschrauben = stellschrauben


## Die übrigen Klasse-B-Werte des Nachweises; `null`, solange der Host sie nicht gesetzt hat.
func stellschrauben() -> NachweisStellschrauben:
	return _stellschrauben


## Bindet die Quelle der Stufen-Schwellen: [param quelle] ist `func() -> Array[int]` (klein, mittel, groß in Promille). Der Host
## bindet eine Methode, die die Werte je Aufruf aus den Einstellungen der Prognose liest.
func schwellen_quelle_setzen(quelle: Callable) -> void:
	_schwellen_quelle = quelle


## Die Stufen-Schwellen (klein, mittel, groß) in Promille, frisch aus der Quelle; leer ohne gültige Quelle.
func schwellen_lesen() -> Array[int]:
	var ergebnis: Array[int] = []
	if _schwellen_quelle.is_valid():
		ergebnis.assign(_schwellen_quelle.call() as Array)
	return ergebnis


## Die Einträge in Annahmereihenfolge (Kopie der Liste, die Einträge selbst sind geteilt).
func eintraege() -> Array[NachweisEintrag]:
	return _eintraege.duplicate()


## Der Eintrag zur Eingriffs-ID, null wenn keiner besteht.
func eintrag_finden(eingriff_id: int) -> NachweisEintrag:
	for e: NachweisEintrag in _eintraege:
		if e.eingriff_id == eingriff_id:
			return e
	return null


## Ohne offenes Fenster -1 (Story 008 liefert das Fensterende).
func naechste_grenze_s() -> int:
	return KEINE_GRENZE


## Story 008.
func fensterende_erreicht(_t_ende: int, _vor_log_index: int, _sichten: LesesichtRegister) -> void:
	return


## Story 008.
func zielzeit_bestaetigt(_t_ziel: int) -> void:
	return


## Merkt `t_z` als Fenster der folgenden Eingriffe (Story 006); der Rest folgt in Story 008.
func zwischenstand_angelegt(t_z: int, _eingriff_log_index: int, _sichten: LesesichtRegister) -> void:
	_t_z_aktuell = t_z


## Legt für einen Eingriff (Besitzer Spieler, Eingriffs-ID ≠ 0) einen [NachweisEintrag] an und gibt die neuen
## Kontrollaufträge zurück: einen für den Eingriff, wenn er einen Platz hat, und genau einmal je Fenster den Auftrag ohne
## alle (Eingriffs-ID 0), sobald zwei Eingriffe einen Platz haben. Alles andere (ID 0, KI, Platzhalter, bekannte ID)
## liefert eine leere Liste ohne Eintrag. Betrag aus [member Wirkung.betrag], alter Wert
## aus [member Wirkung.alter_wert] (Story 007). `erl_ti` liest der Nachweis je Aufruf aus [param sichten] zur Sekunde [param zeit]
## und hält die Sicht nie darüber hinaus (ADR-0005 §3); ohne Register oder bei ungültiger Messung ist `erl_ti_gueltig` falsch.
func kommando_angenommen(kommando: Kommando, log_index: int, zeit: int, wirkung: Wirkung,
		sichten: LesesichtRegister) -> Array[KontrollAuftrag]:
	var auftraege: Array[KontrollAuftrag] = []
	if kommando == null or kommando.besitzer != KommandoDienst.BESITZER_SPIELER or kommando.eingriff_id == Kennungen.KEIN_EINGRIFF \
			or kommando.platzhalter or kommando.verworfen or eintrag_finden(kommando.eingriff_id) != null:
		return auftraege
	if _t_z_aktuell < 0:
		push_warning("Nachweis: Eingriff %d ohne vorherigen Zwischenstand; t_z ist unbekannt (-1)" % kommando.eingriff_id)
	var plan: FensterPlan = _plaene.get(_t_z_aktuell, null)
	if plan == null:
		plan = FensterPlan.new()
		_plaene[_t_z_aktuell] = plan
	plan.ids.append(kommando.eingriff_id)
	plan.arten.append(kommando.art)
	var plaetze: Array[int] = _aktueller_planer().plaene(plan.ids, plan.arten)
	var eintrag: NachweisEintrag = NachweisEintrag.new()
	eintrag.eingriff_id = kommando.eingriff_id
	eintrag.kommando_art = kommando.art
	eintrag.ziel = _ziel(kommando)
	eintrag.neuer_wert = _neuer_wert(kommando)
	eintrag.betrag = wirkung.betrag if wirkung != null else 0
	eintrag.alter_wert = wirkung.alter_wert if wirkung != null else 0
	_erloes_lesen(eintrag, sichten, zeit)
	eintrag.t_i = zeit
	eintrag.log_index = log_index
	eintrag.t_z = _t_z_aktuell
	eintrag.platz = plaetze.has(kommando.eingriff_id)
	eintrag.grund = NachweisEintrag.GRUND_KEIN if eintrag.platz else NachweisEintrag.GRUND_GRENZE_ERREICHT
	_eintraege.append(eintrag)
	if eintrag.platz:
		auftraege.append(_auftrag(eintrag))
	if not plan.ohne_alle_gemeldet and plaetze.has(Kennungen.KEIN_EINGRIFF):
		plan.ohne_alle_gemeldet = true
		# Der Verlauf ohne alle trägt nur Fenster und ID 0: Er lässt alle Eingriffe weg, hat also keine Art, kein Ziel, keinen
		# Wert und keinen Betrag (ADR-0001 KontrollAuftrag: „Eingriffs-ID 0 für den Verlauf ohne alle“).
		var ohne_alle: KontrollAuftrag = KontrollAuftrag.new()
		ohne_alle.t_z = _t_z_aktuell
		ohne_alle.eingriff_id = Kennungen.KEIN_EINGRIFF
		auftraege.append(ohne_alle)
	return auftraege


## Story 010 ff.
func kontrolle_gestartet(_t_z: int, _ohne_eingriff: int, _versuch: int) -> void:
	return


## Story 018 (Einträge auf Gesehen werden Im Logbuch).
func besuch_begonnen(_spielzeit_s: int) -> void:
	return


## Story 010 ff.
func kontrolle_am_halt(_t_z: int, _ohne_eingriff: int, _t_ende: int, _sichten: LesesichtRegister) -> void:
	return


## Story 010 ff.
func kontrolle_nicht_ermittelt(_t_z: int, _ohne_eingriff: int, _grund: StringName) -> void:
	return


## Setzt die Fensterdaten nach dem Laden oder leert sie nach der Gründung ([param fensterdaten] = null). Ein Wert, der
## kein Wertbaum im Format von [method fensterdaten_lesen] ist, leert ebenfalls; unbrauchbare Paare in `auftraege` entfallen.
func zuruecksetzen(fensterdaten: Variant) -> void:
	_leeren()
	if not fensterdaten is Dictionary:
		return
	var roh: Dictionary = fensterdaten as Dictionary
	var kopie: Dictionary = roh.duplicate(true)
	var auftraege: Array = []
	var liste: Variant = kopie.get(SCHLUESSEL_AUFTRAEGE, null)
	if liste is Array:
		for paar: Variant in (liste as Array):
			if _ist_paar(paar):
				auftraege.append([(paar as Array)[0], (paar as Array)[1]])
	kopie[SCHLUESSEL_AUFTRAEGE] = auftraege
	_fensterdaten = kopie


## Liefert eine Kopie der Fensterdaten; ändert nichts. Solange kein Auftrag und kein weiterer Schlüssel vorliegt, liefert
## sie `null` („keine Fensterdaten“): Der Kern schreibt den Platz-Abschnitt `fenster` nur bei einem Dictionary und
## lässt ihn sonst weg (`Kern._fenster_abschnitt_anhaengen`).
func fensterdaten_lesen() -> Variant:
	if _ist_leer():
		return null
	return _fensterdaten.duplicate(true)


func _ist_leer() -> bool:
	return _fensterdaten.size() == 1 and (_fensterdaten[SCHLUESSEL_AUFTRAEGE] as Array).is_empty()


func _leeren() -> void:
	_fensterdaten = {SCHLUESSEL_AUFTRAEGE: []}
	_eintraege.clear()
	_plaene.clear()
	_t_z_aktuell = -1


# Der Planer des Kerns, sonst der übergebene, sonst die Vorgaben (mit einer Warnung, weil der Kern dann andere Grenzen
# haben kann).
func _aktueller_planer() -> KontrollPlaner:
	if _planer_quelle.is_valid():
		var geliefert: KontrollPlaner = _planer_quelle.call() as KontrollPlaner
		if geliefert != null:
			return geliefert
	if not _planer_gegeben and not _warnung_planer:
		_warnung_planer = true
		push_warning("Nachweis: kein Planer des Kerns gebunden; es gelten die Vorgaben der Kontingente")
	return _planer


# Liest `erl_ti` über die Messfunktion (Besitzer 1, Sekunde der Annahme); schätzt nie. Die Gültigkeit der Messung ist hier
# streng: Sie verlangt auch eine Schiffe-Sicht zur Sekunde und gültigen Betrieb, damit nie ein halb belastbarer Wert gilt.
func _erloes_lesen(eintrag: NachweisEintrag, sichten: LesesichtRegister, zeit: int) -> void:
	if sichten == null:
		return
	var messwerte: Messwerte = NachweisMessung.messwerte_lesen(sichten, zeit)
	eintrag.erl_ti_gueltig = messwerte.gueltig
	if messwerte.gueltig:
		eintrag.erl_ti = messwerte.erloes


# Der Kern besitzt Versuche und Status; der Nachweis füllt nur die fachlichen Felder (ADR-0006 §3).
func _auftrag(eintrag: NachweisEintrag) -> KontrollAuftrag:
	var auftrag: KontrollAuftrag = KontrollAuftrag.new()
	auftrag.t_z = eintrag.t_z
	auftrag.eingriff_id = eintrag.eingriff_id
	auftrag.kommando_art = eintrag.kommando_art
	auftrag.ziel = eintrag.ziel
	auftrag.alter_wert = eintrag.alter_wert
	auftrag.neuer_wert = eintrag.neuer_wert
	auftrag.betrag = eintrag.betrag
	return auftrag


func _nutz(kommando: Kommando, schluessel: String, vorgabe: int) -> int:
	var wert: Variant = kommando.nutzdaten.get(schluessel, vorgabe)
	return wert as int if typeof(wert) == TYPE_INT else vorgabe


func _ziel(kommando: Kommando) -> int:
	match kommando.art:
		ART_TAKT_SETZEN, ART_SCHIFFSZAHL_SETZEN, ART_LINIE_AUFLOESEN:
			return _nutz(kommando, NUTZ_LINIE, 0)
		ART_LINIE_KAUFEN:
			var quellen: Variant = kommando.nutzdaten.get(KommandoDienst.NUTZ_NEUE_QUELLEN, [])
			if quellen is Array and not (quellen as Array).is_empty() and typeof((quellen as Array)[0]) == TYPE_INT:
				return (quellen as Array)[0] as int
			return 0
		ART_KAI_KAUFEN:
			return _nutz(kommando, NUTZ_HAFEN, 0)
		ART_GRUNDSATZ_SETZEN:
			return _grundsatz_wahlen.keys().find(StringName(str(kommando.nutzdaten.get(NUTZ_FACH, ""))))
	return 0


func _neuer_wert(kommando: Kommando) -> int:
	match kommando.art:
		ART_TAKT_SETZEN:
			var stufe: int = _nutz(kommando, NUTZ_STUFE, -1)
			return _takt_stufen_s[stufe] if stufe >= 0 and stufe < _takt_stufen_s.size() else 0
		ART_SCHIFFSZAHL_SETZEN:
			return _nutz(kommando, NUTZ_SOLL, 0)
		ART_KAI_KAUFEN:
			return _nutz(kommando, NUTZ_ZAHL, 0)
		ART_GRUNDSATZ_SETZEN:
			var fach: StringName = StringName(str(kommando.nutzdaten.get(NUTZ_FACH, "")))
			var wahlen: Variant = _grundsatz_wahlen.get(fach, null)
			if wahlen is Array:
				return (wahlen as Array).find(StringName(str(kommando.nutzdaten.get(NUTZ_WAHL, ""))))
			return CODE_UNBEKANNT
	return 0


func _ist_paar(paar: Variant) -> bool:
	if not paar is Array:
		return false
	var a: Array = paar as Array
	return a.size() == 2 and typeof(a[0]) == TYPE_INT and typeof(a[1]) == TYPE_INT
