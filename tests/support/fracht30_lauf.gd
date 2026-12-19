## 30-Tage-Lauf mit dem echten Kern und den echten Fachsystemen für die Kosten je Ereignisart
## (Story fracht/029 AC-B1, Hintergrund production/qa/evidence/fracht-ereignisbudget.md).
## Aufbau wie der Spielstart: Regeldaten aus `assets/data/`, [HostSysteme], [HostStart] mit [Startweg],
## danach die Gründung. Der Messbau ist eingeschaltet ([member KernEinstellungen.messbau]); die
## [EreignisKostenSonde] des Kerns bucht je Ereignisart Anzahl, Summe und Maximum der Kosten, die Messung des
## Einreihens läuft zusätzlich über `einreihen_messung_setzen(true)` (eigene Zeile, nicht in den Werten je Art).
## Die Szene `tests/web/fracht30_szene.tscn` rechnet tageweise ([method tag_laufen]) und gibt zwischen den Tagen
## Bilder frei; der Headless-Test ruft dieselbe Logik über [method komplett].
class_name Fracht30Lauf
extends RefCounted

const DATEN: String = "res://assets/data/"
const KLASSE_B_FIXTURE: String = "res://tests/fixtures/simulationskern/kern_regeln.json"
const KLASSE_B_DATEI: String = "res://assets/data/regeldaten/kern_klasse_b.json"
## Beginn der Spielzeit des Laufs in Sekunden.
const UHR_START_S: int = 1_700_000_000
## Feste Gründung: Welt-Seed und Heimathafen.
const WELT_SEED: int = 20261215
const HEIMATHAFEN: int = 1
const TAGE: int = 30
const TAG_S: int = 86400
const EREIGNISSE_JE_SEKUNDE: int = 7000
## Obergrenze der Bilder je Tag (Schutz vor Endlosschleife).
const BILDER_JE_TAG_MAX: int = 200000
## Urteile der Anzeige.
const URTEIL_OK: String = "UNTER c_max_us"
const URTEIL_DURCHGEFALLEN: String = "DURCHGEFALLEN"
const URTEIL_KEINE_WERTE: String = "KEINE WERTE"
const ART_ENTSTEHT: StringName = &"fracht_entsteht"


## Echte Wanduhr als Uhr der Sonde. Sie dient nur der Messung.
class WanduhrScheibe extends ScheibenPort:
	func budget_us() -> int:
		return 8667

	func messen_us() -> int:
		return Time.get_ticks_usec()

	func gedrosselt() -> bool:
		return false


## Ereigniskosten je Art, gelesen aus der Sonde.
var kern: Kern = null
## Fehlerarten des Starts (leer bei gutem Start).
var startfehler: Array[StringName] = []
## Zahl der gerechneten Tage.
var tage: int = 0

var _uhr: FakeUhr = null
var _scheibe: ScheibenPort = null
var _gestartet: bool = false


## [param scheibe] ist die Uhr der Sonde; `null` heißt echte Wanduhr.
func _init(scheibe: ScheibenPort = null) -> void:
	_scheibe = scheibe if scheibe != null else WanduhrScheibe.new()


## Baut Kern und Systeme, übernimmt die Klasse-B-Werte, schaltet die Messung des Einreihens ein und gründet.
## Liefert true, wenn alles gelang; sonst steht der Grund in [member startfehler].
func aufbauen() -> bool:
	var befund: LadeBefund = RegeldatenLader.new().laden(
			FileAccess.get_file_as_string(DATEN + "regeldaten/regeldaten.json"),
			FileAccess.get_file_as_string(DATEN + "stellschrauben/vorgaben.json"),
			FileAccess.get_file_as_string(DATEN + "stellschrauben/stellschrauben.json"),
			FileAccess.get_file_as_string(DATEN + "darstellung/weltkarte.json"))
	if not befund.ist_gueltig():
		startfehler.append(&"regeldaten")
		return false
	var einstellungen: KernEinstellungen = KernEinstellungen.new()
	einstellungen.messbau = true
	einstellungen.einfrieren()
	_uhr = FakeUhr.new(UHR_START_S)
	kern = Kern.new(_uhr, _scheibe, FakeSpeicher.new(), befund.regeln, null, einstellungen)
	kern.ereignisse_je_sekunde_setzen(EREIGNISSE_JE_SEKUNDE)
	if not kern.klasse_b_uebernehmen(klasse_b_lesen()):
		startfehler.append(&"klasse_b")
		return false
	if kern.kosten_sonde() == null:
		startfehler.append(&"keine_sonde")
		return false
	kern.kosten_sonde().einreihen_messung_setzen(true)
	var e: Host.Ergebnis = Host.Ergebnis.new()
	e.kern = kern
	e.befund = befund
	var senke: Callable = func(art: StringName) -> void: startfehler.append(art)
	if not HostStart.starten(e, HostSysteme.bauen(befund, einstellungen, UnicodeFixture.tabellen()), befund.regeln.welt, senke):
		return false
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = HEIMATHAFEN
	g.welt_seed = WELT_SEED
	if kern.welt_gruenden(g) < 0:
		startfehler.append(&"gruendung")
		return false
	_gestartet = true
	return true


## Der Block `klasse_b` für den Kern: Fixture des Kerns, Sondenwerte aus `kern_klasse_b.json`
## (die Datei trägt nur `messschwelle_us` und `c_max_us`; `klasse_b_uebernehmen` braucht mehr).
static func klasse_b_lesen() -> Dictionary:
	var block: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string(KLASSE_B_FIXTURE)) as Dictionary)["klasse_b"]
	var sonde: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string(KLASSE_B_DATEI)) as Dictionary)["klasse_b"]
	for name: String in ["messschwelle_us", "c_max_us"]:
		block[name] = sonde[name]
	return block


## Rechnet einen Spieltag und arbeitet den Rückstand ab. Liefert false, wenn der Lauf nicht gestartet ist.
func tag_laufen() -> bool:
	if not _gestartet:
		return false
	_uhr.vorwaerts(TAG_S)
	kern.zeit_pruefen()
	var n: int = 0
	while kern.arbeit_offen() and n < BILDER_JE_TAG_MAX:
		kern.bild()
		n += 1
	tage += 1
	return true


## Rechnet alle [constant TAGE] Tage am Stück (Headless und Tests).
func komplett() -> bool:
	if not aufbauen():
		return false
	for _tag: int in TAGE:
		tag_laufen()
	return true


## Das Ergebnis als Wertebaum (JSON-fähig). Fehlt die Sonde, die Gründung oder jede Messung von
## `fracht_entsteht`, lautet das Urteil [constant URTEIL_KEINE_WERTE] und nie „unter Grenze“.
func ergebnis(umgebung: StringName) -> Dictionary:
	var sonde: EreignisKostenSonde = kern.kosten_sonde() if kern != null else null
	var arten: Array = []
	var durchgefallen: Array = []
	var entsteht_anzahl: int = 0
	if sonde != null:
		for art: StringName in sonde.arten():
			arten.append({"art": str(art), "anzahl": sonde.anzahl(art), "summe_us": sonde.summe_us(art),
					"maximum_us": sonde.maximum_us(art), "mittel_us": sonde.mittel_us(art)})
		for art: StringName in sonde.durchgefallen():
			durchgefallen.append(str(art))
		entsteht_anzahl = sonde.anzahl(ART_ENTSTEHT)
	var fehler: int = kern.fehler_wert() if kern != null else -1
	var urteil: String = URTEIL_KEINE_WERTE
	if sonde != null and _gestartet and tage > 0 and entsteht_anzahl > 0:
		urteil = URTEIL_DURCHGEFALLEN if not durchgefallen.is_empty() else URTEIL_OK
	return {
		"umgebung": str(umgebung),
		"tage": tage,
		"welt_seed": WELT_SEED,
		"e": fehler,
		"sonde_vorhanden": sonde != null,
		"startfehler": startfehler.map(func(a: StringName) -> String: return str(a)),
		"arten": arten,
		"einreihen": {
			"anzahl": sonde.einreihen_anzahl() if sonde != null else 0,
			"summe_us": sonde.einreihen_summe_us() if sonde != null else 0,
			"maximum_us": sonde.einreihen_maximum_us() if sonde != null else 0,
		},
		"durchgefallen": durchgefallen,
		"urteil": urteil,
	}


## Lesbare Kurzfassung für die Anzeige: Urteil zuerst, dann je Art Anzahl, Summe, Maximum und Mittel.
static func zusammenfassung(erg: Dictionary) -> String:
	var zeilen: PackedStringArray = []
	zeilen.append("Urteil: %s" % erg["urteil"])
	zeilen.append("Tage %s, E %s, Sonde %s" % [erg["tage"], erg["e"], "ja" if erg["sonde_vorhanden"] else "NEIN"])
	if not (erg["startfehler"] as Array).is_empty():
		zeilen.append("Startfehler: %s" % ", ".join(erg["startfehler"] as Array))
	for a: Dictionary in erg["arten"]:
		zeilen.append("%s\n  Anzahl %s\n  Summe %s us\n  Maximum %s us\n  Mittel %s us" % [a["art"], a["anzahl"],
				a["summe_us"], a["maximum_us"], a["mittel_us"] if int(a["mittel_us"]) >= 0 else "nicht gemessen"])
	var r: Dictionary = erg["einreihen"]
	zeilen.append("Einreihen: Anzahl %s, Summe %s us, Maximum %s us" % [r["anzahl"], r["summe_us"], r["maximum_us"]])
	zeilen.append("durchgefallen: %s" % (", ".join(erg["durchgefallen"] as Array) if not (erg["durchgefallen"] as Array).is_empty() else "keine"))
	return "\n".join(zeilen)


## Protokollzeile für den Server: `versuch` ist die ID, das Ergebnis hängt darunter.
static func protokollzeile(erg: Dictionary, zeitstempel: int) -> Dictionary:
	return {"versuch": "fracht30-%s-%d" % [erg["umgebung"], zeitstempel], "ergebnis": erg}
