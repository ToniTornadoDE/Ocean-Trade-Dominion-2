## Test-Doubles der Karte (Story karte/001): Fake-Snapshot mit Lesesichten und Fake-Port mit Zähler.
class_name KarteFakes
extends RefCounted


## Snapshot mit der Methode `sicht(schluessel)` aus ADR-0007 Key Interfaces (der echte Snapshot hat sie noch nicht).
class FakeSnapshot extends Snapshot:
	var sichten: Dictionary = {}

	func sicht(schluessel: StringName) -> Lesesicht:
		return sichten.get(schluessel) as Lesesicht


## [LesesichtPort], der je Aufruf von `snapshot()` die nächste Kennung aus [member ids] liefert (die letzte bleibt).
class FakePort extends LesesichtPort:
	var ids: Array[int] = [1]
	var aufrufe: int = 0
	var sichten: Dictionary = {}
	## `false`: liefert den Basis-[Snapshot] ohne `sicht`.
	var mit_sicht: bool = true
	## Spielzeit je Aufruf (die letzte bleibt); leer: 0.
	var zeiten: Array[int] = []
	## Lesesicht des Nachweises für [method nachweis_lesen]; null: kein Nachweis (Story 015).
	var nachweis: Lesesicht = null

	func nachweis_lesen(_snapshot: Snapshot) -> Lesesicht:
		return nachweis

	## Lesesicht der Prognose für [method prognose_lesen]; null: keine Prognose (Story 021).
	var prognose: Lesesicht = null
	## Kommando-Log für [method log_lesen] (Story 021: Linie der Prognose-Bahn, Log-Position der Kerbe).
	var log: Array[LogEintrag] = []

	func prognose_lesen(_snapshot: Snapshot) -> Lesesicht:
		return prognose

	## Hängt einen Log-Eintrag an (Position = bisherige Länge) und gibt ihn zurück.
	func log_dazu(eingriff_id: int, art: StringName, nutzdaten: Dictionary = {}) -> LogEintrag:
		var le: LogEintrag = LogEintrag.new()
		le.log_index = log.size()
		le.eingriff_id = eingriff_id
		le.art = art
		le.besitzer = 1
		le.nutzdaten = nutzdaten
		log.append(le)
		return le

	func snapshot() -> Snapshot:
		var s: Snapshot = FakeSnapshot.new() if mit_sicht else Snapshot.new()
		s.snapshot_id = ids[mini(aufrufe, ids.size() - 1)]
		if not zeiten.is_empty():
			s.spielzeit_s = zeiten[mini(aufrufe, zeiten.size() - 1)]
		if mit_sicht:
			(s as FakeSnapshot).sichten = sichten
		aufrufe += 1
		return s

	func kern_status() -> KernStatus:
		return KernStatus.new()

	func log_lesen(ab_index: int, max_n: int) -> Array[LogEintrag]:
		var aus: Array[LogEintrag] = []
		for le: LogEintrag in log:
			if le.log_index >= ab_index and aus.size() < max_n:
				aus.append(le)
		return aus

	func zusammenfassungen_lesen(_ab_folge: int, _max_n: int) -> PackedInt64Array:
		return PackedInt64Array()

	func zusammenfassungen_ende() -> int:
		return 0

	func zusammenfassungen_verworfen() -> int:
		return 0


static func werte() -> KarteWerte:
	return KarteWerte.aus_text(FileAccess.get_file_as_string("res://assets/data/darstellung/karte.json"))


static func identitaet(hex: String) -> IdentitaetLesesicht:
	var sicht: IdentitaetLesesicht = IdentitaetLesesicht.new()
	sicht.hausfarbe_hex = hex
	return sicht


## Karte, deren Zeichenelemente ein Test setzt (Story karte/002): ersetzt nur `_elemente_lesen`.
class KarteMitElementen extends Karte:
	var elemente: Array[Zeichenliste.Element] = []

	func _elemente_lesen(_b: KarteBild) -> Array[Zeichenliste.Element]:
		return elemente


## Lesesicht von Liniennetz und Takt mit festen Linien (Verdrahtung, Stories 004/005).
class FakeLinien extends LiniennetzLesesicht:
	var liste: Array[LiniennetzLesesicht.LinienSicht] = []

	func linien() -> Array[LiniennetzLesesicht.LinienSicht]:
		return liste

	## Fügt eine aktive Linie [param quelle] von [param besitzer] über [param haefen] hinzu; optional mit
	## [param abfahrten] je Tag und [param bedarf] Schiffen (Taktringe und Stundenmarken, Story 017; sonst `KEINE`).
	func linie_dazu(quelle: int, besitzer: int, haefen: Array[int], abfahrten: int = LiniennetzLesesicht.KEINE,
			bedarf: int = LiniennetzLesesicht.KEINE) -> LiniennetzLesesicht.LinienSicht:
		var ls: LiniennetzLesesicht.LinienSicht = LiniennetzLesesicht.LinienSicht.new()
		ls.quelle = quelle
		ls.besitzer = besitzer
		ls.haefen = haefen
		ls.abfahrten_je_tag = abfahrten
		ls.schiffe_bedarf = bedarf
		liste.append(ls)
		return ls


## Lesesicht von Schiffe und Reisen mit festen Schiffen.
class FakeSchiffe extends SchiffeLesesicht:
	var liste: Array[SchiffeLesesicht.SchiffSicht] = []

	func schiffe() -> Array[SchiffeLesesicht.SchiffSicht]:
		return liste

	## Fügt ein fahrendes Schiff von [param von] nach [param nach] hinzu (Abfahrt −100 s, Ankunft 100 s: Mitte bei t 0).
	func fahrend_dazu(quelle: int, besitzer: int, von: int, nach: int) -> void:
		var s: SchiffeLesesicht.SchiffSicht = SchiffeLesesicht.SchiffSicht.new()
		s.quelle = quelle
		s.besitzer = besitzer
		s.zustand = SchiffeLesesicht.ZUSTAND_FAEHRT
		s.hafen = von
		s.ziel_hafen = nach
		s.t_start = -100
		s.t_ankunft = 100
		liste.append(s)


## Lesesicht von Fracht und Nachfrage mit gesetzten Mengen (Story 019): je Hafen wartend je Ziel, Wege des Spielers und
## TEU je Linie, Richtung und Hafen.
class FakeFracht extends FrachtLesesicht:
	## Hafen -> {Ziel: TEU}.
	var je_ziel: Dictionary = {}
	## `Vector2i(von, nach)` mit Weg im Netz des Spielers.
	var wege: Dictionary = {}
	## `Vector3i(linie, richtung, hafen)` -> TEU.
	var linie_teu: Dictionary = {}

	func wartend_gesamt(hafen: int) -> int:
		var n: int = 0
		for z: int in je_ziel.get(hafen, {}):
			n += int(je_ziel[hafen][z])
		return n

	func wartend_je_ziel(hafen: int) -> Dictionary[int, int]:
		var aus: Dictionary[int, int] = {}
		for z: int in je_ziel.get(hafen, {}):
			aus[z] = int(je_ziel[hafen][z])
		return aus

	func weg_besteht(_besitzer: int, von: int, nach: int) -> bool:
		return wege.has(Vector2i(von, nach))

	func linie_wartend(linie: int, richtung: LiniennetzApi.Richtung, hafen: int) -> int:
		return int(linie_teu.get(Vector3i(linie, richtung, hafen), 0))


## Lesesicht von Engpass und Grundsätze mit fester Engpassliste je Besitzer (Story 025): `besitzer_sicht` liefert die
## Häfen aus [member je_besitzer] in ihrer Reihenfolge, gekürzt auf `engpass_max`.
class FakeEngpass extends EngpassRegisterLesesicht:
	## Besitzer -> Array[int] Häfen (schwerster zuerst).
	var je_besitzer: Dictionary = {}

	func _init() -> void:
		super(null)

	## Besitzer -> Array[EngpassBesitzerSicht.Eintrag], fertig gebaut (etwa mit `eintrag_bauen`); geht [member je_besitzer] vor.
	var eintraege: Dictionary = {}

	func besitzer_sicht(besitzer: int) -> EngpassBesitzerSicht:
		var s: EngpassBesitzerSicht = EngpassBesitzerSicht.new()
		var alle: Array[EngpassBesitzerSicht.Eintrag] = []
		if eintraege.has(besitzer):
			alle.assign(eintraege[besitzer])
			s.liste_setzen(alle)
			return s
		for h: int in je_besitzer.get(besitzer, []):
			var e: EngpassBesitzerSicht.Eintrag = EngpassBesitzerSicht.Eintrag.new()
			e.hafen = h
			e.schwere_pm = 1000 - alle.size()
			alle.append(e)
		s.liste_setzen(alle)
		return s


## Weltdaten mit Lagen aus [param lagen] (`{hafen: Vector2}`), Bögen aus [param boegen] (`{Vector2i(a, b): [[A, K, B]]}`
## für das geordnete Paar a < b) und Namen „H<id>“; Spieler 1.
static func weltdaten(lagen: Dictionary, boegen: Dictionary = {}, alle: PackedInt64Array = PackedInt64Array()) -> KarteWeltdaten:
	var haefen: PackedInt64Array = alle
	if haefen.is_empty():
		for h: int in lagen.keys():
			haefen.append(h)
	return KarteWeltdaten.neu(haefen,
			func(h: int) -> Variant: return lagen.get(h),
			func(a: int, b: int) -> Array: return boegen.get(Vector2i(mini(a, b), maxi(a, b)), []),
			func(_h: int) -> StringName: return &"see",
			func(h: int) -> String: return "H%d" % h, 1)
