## Szenario `IN` und Verdrahtung des Testgerüsts von Investitionen und Netzstile (Story investitionen/004, GDD
## "Testvoraussetzungen"). Fabrikfunktionen liefern je Aufruf frische Objekte, nie geteilten Zustand.
##
## Szenario `IN`: Regeldaten `IN-Welt` mit `IN0`, Besitzer 1 und 2, `aufkommen` 0, 7 Tage; Kaufkommandos von Besitzer 1
## bei +3600 `region_erschliessen(2)`, +7200 `linie_kaufen([1, 3], 0)`, +10 800 `kai_kaufen(3, 2)` und an Tag 2
## `schiff_kaufen(1, K)`; das `KI-Double` gibt an Tag 3 `region_erschliessen(1)`. "Tag n" ist der Beginn des n-ten
## Tages, also +(n-1)·86 400 (Annahme der Story, GDD nennt keine Sekunde). Die Nutzdaten-Schlüssel von `schiff_kaufen`
## (`hafen`, `klasse`, dazu `stammobjekte_neu` für die `quelle`) legt Story 005 fest ([InvestitionenKauf]); die übrigen
## (`region`, `haefen`, `stufe`, `zahl`) sind vorläufig, bis die Stories 007 bis 009 sie festlegen.
extends RefCounted

const AufrufprotokollKlasse := preload("res://tests/support/investitionen/in_aufrufprotokoll.gd")
const WirtschaftProtokollKlasse := preload("res://tests/support/investitionen/in_wirtschaft_protokoll.gd")
const SrDoubleKlasse := preload("res://tests/support/investitionen/in_sr_double.gd")
const EgDoubleKlasse := preload("res://tests/support/investitionen/in_eg_double.gd")
const LtDoubleKlasse := preload("res://tests/support/investitionen/in_lt_double.gd")
const FrachtDoubleKlasse := preload("res://tests/support/investitionen/in_fracht_double.gd")
const KiDoubleKlasse := preload("res://tests/support/investitionen/in_ki_double.gd")

## Weltsekunde "+0" (00:00 Weltzeit).
const T_W: int = 1_794_096_000
## Sekunden je Tag.
const TAG_S: int = 86_400
## Dauer des Szenarios: 7 Tage.
const DAUER_S: int = 7 * TAG_S
## Besitzer 1 (Spieler) und 2 (KI-Reederei).
const SPIELER: int = 1
const KI: int = 2
## Schiffsklassen: K (Küstenfrachter), H (Hochseefrachter) und eine unbekannte Kennung.
const KLASSE_K: int = 1
const KLASSE_H: int = 2
const UNBEKANNT: int = 99
## Kaufarten der Wirtschaft (Argument `art` von `kauf_buchen`) sind Sache der Wirtschaft; hier nur die Namen.
const ART_SCHIFF_KAUFEN: StringName = &"schiff_kaufen"
const ART_LINIE_KAUFEN: StringName = &"linie_kaufen"
const ART_KAI_KAUFEN: StringName = &"kai_kaufen"
const ART_REGION_ERSCHLIESSEN: StringName = &"region_erschliessen"
## Nutzdaten-Schlüssel: die der Hülle ([Investitionen], String). Die Kaufnutzdaten baut `spieler_kommandos` mit den Fabriken der
## Hülle: `linie_kaufen` braucht `stammobjekte_neu`, sonst scheitert die Anwendung (E, kein Abbuchen).
const NUTZ_REGION: String = Investitionen.NUTZ_REGION
const NUTZ_HAEFEN: String = Investitionen.NUTZ_HAEFEN
const NUTZ_STUFE: String = Investitionen.NUTZ_STUFE
const NUTZ_HAFEN: String = InvestitionenKauf.NUTZ_HAFEN
const NUTZ_ZAHL: String = Investitionen.NUTZ_ZAHL
const NUTZ_KLASSE: String = InvestitionenKauf.NUTZ_KLASSE
## Preise des Szenarios `IN` (Regeldaten `IN-Welt`): `linie_preis` und `kai_preis`; der Kaufpreis steht in den Nutzdaten
## ([constant Investitionen.NUTZ_KAUFPREIS]), sonst lehnt die Prüfung die Kommandos ab.
const NUTZ_KAUFPREIS: String = Investitionen.NUTZ_KAUFPREIS
## Aus der Fixture `IN-Welt` gelesen (2 000 000 und 3 000 000).
static var PREIS_LINIE: int = _preis("linie_preis")
static var PREIS_KAI: int = _preis("kai_preis")
## Pfade der Regeldaten-Bündel (Fixtures).
const PFAD_IN0: String = "res://tests/fixtures/investitionen-und-netzstile/regeldaten_in0.json"
const PFAD_IN_WELT: String = "res://tests/fixtures/investitionen-und-netzstile/regeldaten_in_welt.json"
const PFAD_IN_GLEICH: String = "res://tests/fixtures/investitionen-und-netzstile/regeldaten_in_gleich.json"
const PFAD_IN_GLEICH_90: String = "res://tests/fixtures/investitionen-und-netzstile/regeldaten_in_gleich_90.json"
const PFAD_IN_SOLO: String = "res://tests/fixtures/investitionen-und-netzstile/regeldaten_in_solo.json"


## Die Doubles der drei Zielsysteme und die protokollierende Wirtschaft mit einem gemeinsamen Protokoll.
class Geruest:
	extends RefCounted
	var protokoll: AufrufprotokollKlasse = null
	var wirtschaft: WirtschaftProtokollKlasse = null
	var schiffe: SrDoubleKlasse = null
	var liniennetz: LtDoubleKlasse = null
	var engpass: EgDoubleKlasse = null
	var fracht: FrachtDoubleKlasse = null

	## Angebot für [ApiRegister] (Schlüssel aus [method ApiRegister.angebot_schluessel]).
	func angebot() -> Dictionary:
		return {
			ApiRegister.angebot_schluessel(&"wirtschaft", &"WirtschaftApi"): wirtschaft,
			ApiRegister.angebot_schluessel(&"schiffe", &"SchiffeApi"): schiffe,
			ApiRegister.angebot_schluessel(&"liniennetz", &"LiniennetzApi"): liniennetz.api,
			ApiRegister.angebot_schluessel(&"engpass", &"EngpassApi"): engpass,
			ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi"): fracht,
		}

	## Verdrahtet [param system] über [method register] wie der Kern in `apis_verdrahten` (Matrix ADR-0005 §8).
	func verdrahten(system: Fachsystem) -> void:
		system.apis_verdrahten(register())

	## Register wie das, das der Kern [param aufrufer] gibt (Investitionen in `apis_verdrahten`).
	func register(aufrufer: StringName = &"investitionen") -> ApiRegister:
		return ApiRegister.new(aufrufer, angebot())


## Baut ein frisches Gerüst: alle Doubles mit Grund `ok` und Kasse 10 000 000 (`WA0`).
static func geruest_bauen() -> Geruest:
	var g: Geruest = Geruest.new()
	g.protokoll = AufrufprotokollKlasse.new()
	g.wirtschaft = WirtschaftProtokollKlasse.new(g.protokoll)
	g.schiffe = SrDoubleKlasse.new(g.protokoll)
	g.liniennetz = LtDoubleKlasse.new(g.protokoll)
	g.engpass = EgDoubleKlasse.new(g.protokoll)
	g.fracht = FrachtDoubleKlasse.new(g.protokoll)
	return g


## Ein Kommando [param art] von [param besitzer] zur Sekunde [param zeit] mit [param nutzdaten].
static func kommando(zeit: int, besitzer: int, art: StringName, nutzdaten: Dictionary) -> Kommando:
	var k: Kommando = Kommando.new()
	k.zeitstempel = zeit
	k.besitzer = besitzer
	k.art = art
	k.nutzdaten = nutzdaten.duplicate(true)
	return k


## Sekunde des Beginns von Tag [param tag] (1 = erster Tag, +0).
static func tag_beginn(tag: int) -> int:
	return T_W + (tag - 1) * TAG_S


## Kaufkommandos von Besitzer 1 im Szenario `IN`, aufsteigend nach Sekunde.
static func spieler_kommandos() -> Array[Kommando]:
	var haefen: Array[int] = [1, 3]
	return [
		kommando(T_W + 3600, SPIELER, ART_REGION_ERSCHLIESSEN, {NUTZ_REGION: 2}),
		kommando(T_W + 7200, SPIELER, ART_LINIE_KAUFEN,
				Investitionen.linie_nutzdaten(haefen, 0, PREIS_LINIE)),
		kommando(T_W + 10_800, SPIELER, ART_KAI_KAUFEN,
				Investitionen.kai_nutzdaten(3, 2, PREIS_KAI)),
		kommando(tag_beginn(2), SPIELER, ART_SCHIFF_KAUFEN, InvestitionenKauf.schiff_nutzdaten(1, KLASSE_K)),
	]


## Kaufkommando der KI im Szenario `IN` (Tag 3, `region_erschliessen(1)`).
static func ki_kommandos() -> Array[Kommando]:
	return [kommando(tag_beginn(3), KI, ART_REGION_ERSCHLIESSEN, {NUTZ_REGION: 1})]


## Das `KI-Double` mit den KI-Kommandos des Szenarios `IN`, gesendet über [param port].
static func ki_double_bauen(port: KommandoPort) -> KiDoubleKlasse:
	return KiDoubleKlasse.new(port, ki_kommandos())


## Beschreibung des Szenarios `IN` als Werte: Bündelpfad, Besitzer, Dauer, Kommandos.
static func szenario_in() -> Dictionary:
	return {
		&"regeldaten_pfad": PFAD_IN_WELT,
		&"besitzer": [SPIELER, KI] as Array[int],
		&"aufkommen": 0,
		&"start_s": T_W,
		&"dauer_s": DAUER_S,
		&"spieler_kommandos": spieler_kommandos(),
		&"ki_kommandos": ki_kommandos(),
	}


## Regeldaten-Bündel als Text; für [method RegeldatenLader.laden].
static func buendel_text(pfad: String) -> String:
	return FileAccess.get_file_as_string(pfad)


static func _preis(schluessel: String) -> int:
	var baum: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PFAD_IN_WELT)) as Dictionary
	return int((baum["investitionen"] as Dictionary)[schluessel])
