## Rechnung des Golden-Runs (Story simulationskern/043, ADR-0008 §5). Headless-Test und Szene
## tests/web/golden_run_szene.tscn rufen dieselbe Rechnung; das Ergebnis geht als Text ins JSON.
## Es gibt keine festgeschriebenen Referenzwerte: Der Vergleich der Umgebungen laeuft ueber die
## Ergebnis-JSON (siehe Completion Notes der Story).
class_name GoldenRun
extends RefCounted

const SEEDS_DATEI: String = "golden_seeds.json"
const VEKTOREN_DATEI: String = "murmur3_vektoren.json"
## Zielzeit des Laufs in Sekunden: hinter dem letzten Termin von SZ (86 500).
const ZIEL_S: int = 90000
## Obergrenze der Einträge, die [method lauf] aus dem Log liest.
const LOG_MAX: int = 100000


## Die drei festen Welt-Seeds aus der Fixture.
static func seeds() -> Array[int]:
	var ergebnis: Array[int] = []
	var daten: Dictionary = _json(SEEDS_DATEI)
	for roh: Variant in daten.get("seeds", []) as Array:
		var gelesen: GanzzahlErgebnis = Ganzzahl.lesen(roh)
		assert(gelesen.ok, "Seed kein String nach Grammatik")
		ergebnis.append(gelesen.wert)
	return ergebnis


## Sonden von AC-49 als Text.
static func sonden() -> Dictionary:
	var vektoren: Array[String] = []
	var alle_gleich: bool = true
	for roh: Variant in _json(VEKTOREN_DATEI).get("vektoren", []) as Array:
		var v: Dictionary = roh as Dictionary
		var wert: int = Zufall.zufall_wert(int(v["welt_seed"]), int(v["quelle"]),
				int(v["ereignisart"]), int(v["index"]))
		vektoren.append(str(wert))
		if wert != int(v["erwartet"]):
			alle_gleich = false
	var zwei_hoch_62: int = 1 << 62
	return {
		"breite_64": str(zwei_hoch_62 + (zwei_hoch_62 - 1)),
		"murmur3_vektoren": vektoren,
		"murmur3_alle_gleich": alle_gleich,
		"grenzen": ["0", "4294967295", str(0x7FFFFFFFFFFFFFFF), str(-0x7FFFFFFFFFFFFFFF - 1)],
	}


## Ein Lauf von SZ mit festem Log ohne UI bis [param ziel_s] (Standard [constant ZIEL_S]); Zahlen als Text.
## Das Ergebnis trägt unter `kommando_log` die angenommenen Kommandos des Kern-Logs als Textzeilen (nur für Vergleiche
## im Headless-Test; [method ergebnis] nimmt den Schlüssel nicht ins JSON).
static func lauf(welt_seed: int, ziel_s: int = ZIEL_S) -> Dictionary:
	var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	# Eigener Kern: das Log von SZ braucht die Kommandoart test_kommando_b (System wirtschaft).
	sz.kern = Kern.new(sz.uhr, sz.scheibe, sz.speicher, sz.regeln, null, KernEinstellungen.new())
	# `identitaet` haelt die Zufallsziehung des Laufs: Ohne sie erreicht der Seed die Summe nie (er ist
	# Eingabe und steht nicht im Abschnitt `kern`; nur Systemzustand zaehlt).
	var seed_zeuge: TestSystemBasis = TestSystemBasis.new(&"identitaet")
	var vorgaben: Dictionary = {sz.termine.schluessel(): sz.termine, sz.ki.schluessel(): sz.ki,
			&"wirtschaft": TestSystemKommandos.new(&"wirtschaft", 77), &"identitaet": seed_zeuge}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		sz.kern.modul_registrieren(system)
	sz.kern.welt_seed_setzen(welt_seed)
	sz.kern.ereignis_tabellen_setzen({}, {})
	sz.kern.ereignisplan_anmelden(sz.termine.schluessel())
	# Rueckstand 0 zwingt jeden Sprung der Fake-Uhr ins Nachholen: derselbe Rechenweg fuer alle Umgebungen.
	sz.kern.rueckstand_max_setzen(0)
	var gestartet: bool = sz.kern.starten()
	sz.kern.stand_uebernehmen(sz.uhr.jetzt_s())
	var angenommen: int = 0
	for kommando: Kommando in sz.kommandos:
		_vorruecken(sz, kommando.zeitstempel)
		var r: PruefErgebnis = sz.kern.kommando_dienst().kommando_senden(kommando)
		if r.angenommen:
			angenommen += 1
	_vorruecken(sz, ziel_s)
	# Eine Ziehung am Ende des Laufs aus dem Zufall des Kerns: Der Wert haengt vom Welt-Seed ab und
	# geht ueber den Abschnitt von `identitaet` in die Pruefsumme.
	seed_zeuge.zustandswert = sz.kern.zufall_ziehen(1, 1, 0)
	var abschnitte: Array[AbschnittSchreiber] = sz.kern.abschnitte_schreiben()
	var summe: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(abschnitte)
	var zaehler: Dictionary = {}
	for system: Fachsystem in sz.kern.module_in_ordnung():
		zaehler[str(system.schluessel())] = str(system.fehlerzaehler())
	return {
		"welt_seed": str(welt_seed),
		"pruefsumme": str(summe.wert) if gestartet and summe.ok else "",
		"e": str(sz.kern.fehler_wert()),
		"system_zaehler": zaehler,
		"spielzeit_s": sz.kern.spielzeit_s(),
		"angenommen": angenommen,
		"kommando_log": _log_zeilen(sz.kern),
	}


## Das Ergebnis-JSON (Wertebaum, Form nach golden_run_ergebnis.schema.json).
static func ergebnis(umgebung: StringName) -> Dictionary:
	var laeufe: Array = []
	for welt_seed: int in seeds():
		var eintrag: Dictionary = lauf(welt_seed)
		eintrag.erase("spielzeit_s")
		eintrag.erase("angenommen")
		eintrag.erase("kommando_log")
		laeufe.append(eintrag)
	return {"umgebung": str(umgebung), "sonden": sonden(), "laeufe": laeufe}


## Das Kommando-Log des Kerns als Textzeilen: Index, Zeit, Art, Besitzer, Eingriffs-ID, Betrag, Nutzdaten.
static func _log_zeilen(kern: Kern) -> Array[String]:
	var zeilen: Array[String] = []
	for e: LogEintrag in kern.lesesicht_port().log_lesen(0, LOG_MAX):
		zeilen.append("%d|%d|%s|%d|%d|%d|%s" % [e.log_index, e.zeit, e.art, e.besitzer, e.eingriff_id, e.betrag,
				var_to_str(e.nutzdaten)])
	return zeilen


static func _vorruecken(sz: SzFabrik.SzAufbau, ziel_s: int) -> void:
	if ziel_s > sz.uhr.jetzt_s():
		sz.uhr.vorwaerts(ziel_s - sz.uhr.jetzt_s())
	sz.kern.zeit_pruefen()
	sz.kern.auf_zielzeit_vorruecken()


static func _json(datei: String) -> Dictionary:
	var text: String = FileAccess.get_file_as_string(SzFabrik.FIXTURE_ORDNER + datei)
	return JSON.parse_string(text) as Dictionary
