## Fixture `ST` des Spielstands (GDD Spielstand, Fixtures): der Standardstand aus den
## Stub-Systemen `alpha` (Version 2, Migration 1→2 liegt im Stub) und `beta`
## (Version 1) sowie den Abschnitten `log`, `verwaltung` und `messung`.
## Die Kommandos im Abschnitt `log` tragen die Kommandoart als Namen, nie als Nummer
## (Befund K1, ADR-0002 §8). Die Fake-Uhr `U` steht auf [constant UHR_SEKUNDE].
class_name StFixture
extends RefCounted

## Fester Wert der Fake-Uhr `U` für `platz_st.bin` (Unix-Sekunden, 2026-12-13 12:00:00 UTC).
const UHR_SEKUNDE: int = 1797163200
## Pfad der goldenen Datei.
const GOLDEN_PFAD: String = "res://tests/fixtures/spielstand/platz_st.bin"
## `ST` als Platz der Formatversionen 0 (ohne Sicherungs- und Gründungszeit) und 1 (ohne Gründungszeit). `platz_st_v1.bin`
## und `export_st_v1.lws` sind die goldenen Dateien vor der Formatversion 2, `platz_st_v0.bin` rechnete ein Python-Skript.
const ALT_PFADE: Array[String] = ["res://tests/fixtures/spielstand/platz_st_v0.bin",
		"res://tests/fixtures/spielstand/platz_st_v1.bin"]
## Export von `ST` mit einem Platz der Formatversion 1.
const EXPORT_V1_PFAD: String = "res://tests/fixtures/spielstand/export_st_v1.lws"


## Kopffelder von `ST`.
static func kopf() -> PlatzFormat.Kopf:
	var k: PlatzFormat.Kopf = PlatzFormat.Kopf.new()
	k.schema_version = 2
	k.regeldaten_version = 1
	k.generation = 3
	k.journal_basis = 2
	k.sicherungsnummer = 7
	k.spielzeit = 1200
	k.gruendungszeit = 200
	return k


## Die Fake-Uhr `U`, auf den festen Wert gestellt.
static func uhr() -> FakeUhr:
	return FakeUhr.new(UHR_SEKUNDE)


## Baut die Abschnitte von `ST`. Bei [param umgekehrt] stehen Abschnitte und Tabellenpaare
## in umgekehrter Einfügefolge; der Inhalt ist derselbe.
static func abschnitte(umgekehrt: bool) -> Dictionary:
	var liste: Array = [
		["alpha", PlatzFormat.Abschnitt.new(2, _tabelle([["stand", 5], ["name", "Nord"], ["roh", PackedByteArray([1, 2, 255])]], umgekehrt))],
		["beta", PlatzFormat.Abschnitt.new(1, _tabelle([[3, "c"], [-2, "a"], [0, "b"]], umgekehrt))],
		["log", PlatzFormat.Abschnitt.new(1, [
			_tabelle([["art", "takt_setzen"], ["zeit", 600], ["linie", 1]], umgekehrt),
			_tabelle([["art", "schiff_kaufen"], ["zeit", 900], ["typ", "kutter"]], umgekehrt),
		])],
		["verwaltung", PlatzFormat.Abschnitt.new(1, _tabelle([["prognose", _tabelle([["stand", 0]], umgekehrt)], ["seed", 4611686018427387905]], umgekehrt))],
		["messung", PlatzFormat.Abschnitt.new(1, _tabelle([["besuche", 2], ["sekunden", 340]], umgekehrt))],
	]
	if umgekehrt:
		liste.reverse()
	var d: Dictionary = {}
	for eintrag: Array in liste:
		d[eintrag[0]] = eintrag[1]
	return d


## Der Abschnitt `kern` in Anfangsform (E 0, frische Zähler, leere Warteschlange). Ein Platz mit Zustandsabschnitten
## braucht ihn; fehlt er, scheitert das Laden mit L5 (Story spielstand/046, AC-6).
static func kern_abschnitt() -> PlatzFormat.Abschnitt:
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	KernAbschnitt.schreiben(schreiber, 0, Besitz.new(), EreignisWarteschlange.new())
	return PlatzFormat.Abschnitt.new(KernAbschnitt.VERSION, schreiber.werte())


## Die Abschnitte von `ST` samt `kern` (ein ladbarer Platz, Story spielstand/046, AC-6).
static func abschnitte_mit_kern() -> Dictionary:
	var d: Dictionary = abschnitte(false)
	d["kern"] = kern_abschnitt()
	return d


## Baut den Block von `ST`.
static func bauen(umgekehrt: bool = false) -> PlatzFormat.Ergebnis:
	return PlatzFormat.bauen(kopf(), abschnitte(umgekehrt), uhr())


static func _tabelle(paare: Array, umgekehrt: bool) -> Dictionary:
	var p: Array = paare.duplicate()
	if umgekehrt:
		p.reverse()
	var d: Dictionary = {}
	for paar: Array in p:
		d[paar[0]] = paar[1]
	return d
