## Szenarien `KI-Kette` und `KI-Lauf` der KI-Reederei (Story ki/002, GDD "Testvoraussetzungen"). Fabrikfunktionen liefern je
## Aufruf ein frisches [Szenario]; [method aufbauen] und [method laufen] führen es auf dem echten Kern aus (Fake-Uhr,
## Fake-Speicher, Regeldaten `KI0`). Das Szenario `IN` mit echter KI baut ki/013.
## `KI-Kette`: `aufkommen` 0; +100 `region_erschliessen(4)`, +200 `takt_setzen(20 971 520, 2)` als Besitzer 2 (KI-Double);
## +300 setzt ein Seam die `kasse` von Besitzer 2 auf 30 000 000 und legt Welt-Ladung an (70 TEU an 7 nach 5, 50 TEU an 5
## nach 7). `KI-Lauf`: 8 Tage, fester `welt_seed`, keine Kommandos von Besitzer 1, Startwerte von Fracht und Nachfrage.
## Kommandos laufen über den [KommandoDienst] des Kerns, weil das Double keine Ereignisart mit Phase besitzt (Vorbild:
## investitionen_determinismus_test). Keine `static var` mit Dateizugriff: das Skript lädt ohne Datei-I/O.
extends RefCounted

const KiWeltKlasse := preload("res://tests/fixtures/ki-reederei/ki_welt.gd")
const KiDoubleKlasse := preload("res://tests/support/ki/ki_double.gd")

const TAG_S: int = 86_400
## Fester Weltseed beider Szenarien.
const WELT_SEED: int = 20_261_220
const LINIE_KI: int = 20_971_520
const KASSE_KI: int = 30_000_000
const ART_REGION: StringName = &"region_erschliessen"
const ART_TAKT: StringName = &"takt_setzen"
const SEAM_KASSE: StringName = &"kasse_setzen"
const SEAM_LADUNG: StringName = &"ladung_anlegen"
## Seam: entfernt alle Welt-Ladung (Besitzer 0) an den Häfen `haefen` (Array[int]).
const SEAM_LADUNG_ENTFERNEN: StringName = &"ladung_entfernen"
## Seam: erzwingt einen Kai-Engpass von `besitzer` an `hafen`: ein wartendes Schiff in der Warteschlange mit `stau_seit` gleich
## Sekunde des Seams minus `stau_dauer_s` (der Engpass steht sofort) (Engpass-Zustand, so wie ihn ein Stau erzeugt); optional `kais` setzt die Kaizahl des Paars.
const SEAM_ENGPASS_KAI: StringName = &"engpass_kai_erzwingen"
## Seam: nimmt den erzwungenen Kai-Engpass von `besitzer` an `hafen` zurück (Eintrag des Paars entfällt).
const SEAM_ENGPASS_ENTFERNEN: StringName = &"engpass_entfernen"
## Seam: setzt den Laufnummernzähler von `besitzer` im Bereich 1 auf `LAUFNUMMER_MAX` (alle vergebbaren Laufnummern sind
## vergeben, nur die Konto-`quelle` bleibt; der Bereich ist erschöpft, ADR-0005 §6, simulationskern/034).
const SEAM_LAUFNUMMERN_ERSCHOEPFEN: StringName = &"laufnummern_erschoepfen"
const PFAD_FLOTTE_1: String = "res://tests/fixtures/ki-reederei/regeldaten_ki0_flotte1.json"
const DATEN: String = "res://assets/data/"


## Beschreibung eines Szenarios als Werte.
class Szenario:
	extends RefCounted
	var name: StringName = &""
	var regeldaten_pfad: String = ""
	var welt_seed: int = 0
	var aufkommen: int = 0
	var dauer_s: int = 0
	var besitzer: Array[int] = []
	## Kommandos des KI-Doubles: Einträge {offset, art, nutzdaten}.
	var ki_kommandos: Array[Dictionary] = []
	## Seam-Schritte: Einträge {offset, art, ...}.
	var seams: Array[Dictionary] = []
	## Kommandos von Besitzer 1 (immer leer in diesen Szenarien).
	var spieler_kommandos: Array[Dictionary] = []

	## Das KI-Double mit den Kommandos des Szenarios.
	func ki_double() -> KiDoubleKlasse:
		var d: KiDoubleKlasse = KiDoubleKlasse.new()
		for k: Dictionary in ki_kommandos:
			d.kommando_planen(k["offset"] as int, k["art"] as StringName, k["nutzdaten"] as Dictionary)
		return d


## Ein laufender Aufbau: Kern, Uhr, Speicher und Beginn des Szenarios.
class Lauf:
	extends RefCounted
	var a: EchterKernAufbau = null
	var s0: int = 0
	var ki: KiDoubleKlasse = null
	var seams_erledigt: int = 0
	var seam_ok: Array[bool] = []


static func _kommando(offset: int, art: StringName, nutzdaten: Dictionary) -> Dictionary:
	return {"offset": offset, "art": art, "nutzdaten": nutzdaten}


## `KI-Kette`: siehe Kopf der Datei.
static func ki_kette() -> Szenario:
	var s: Szenario = Szenario.new()
	s.name = &"KI-Kette"
	s.regeldaten_pfad = KiWeltKlasse.PFAD_KI0
	s.welt_seed = WELT_SEED
	s.aufkommen = 0
	s.dauer_s = 400
	s.besitzer = [KiWeltKlasse.SPIELER, KiWeltKlasse.KI] as Array[int]
	s.ki_kommandos = [
		_kommando(100, ART_REGION, {Investitionen.NUTZ_REGION: 4}),
		_kommando(200, ART_TAKT, {Liniennetz.NUTZ_LINIE: LINIE_KI, Liniennetz.NUTZ_STUFE: 2}),
	]
	s.seams = [
		{"offset": 300, "art": SEAM_KASSE, "besitzer": KiWeltKlasse.KI, "betrag": KASSE_KI},
		{"offset": 300, "art": SEAM_LADUNG, "herkunft": 7, "ziel": 5, "menge": 70, "hafen": 7},
		{"offset": 300, "art": SEAM_LADUNG, "herkunft": 5, "ziel": 7, "menge": 50, "hafen": 5},
	]
	return s


## `KI-Lauf`: 8 Tage, fester `welt_seed`, Startwerte von Fracht und Nachfrage, keine Kommandos von Besitzer 1.
static func ki_lauf() -> Szenario:
	var s: Szenario = Szenario.new()
	s.name = &"KI-Lauf"
	s.regeldaten_pfad = KiWeltKlasse.PFAD_KI0
	s.welt_seed = WELT_SEED
	s.aufkommen = -1
	s.dauer_s = 8 * TAG_S
	s.besitzer = [KiWeltKlasse.SPIELER, KiWeltKlasse.KI] as Array[int]
	return s


## Baut den echten Kern mit den Regeldaten des Szenarios, gründet die Welt (Heimathafen 1, `welt_seed`) und setzt bei
## `aufkommen` >= 0 das Aufkommen jedes Hafens auf diesen Wert (Seam des Testbaus). Liest Dateien: nur aus Integrationstests.
static func aufbauen(s: Szenario) -> Lauf:
	var l: Lauf = Lauf.new()
	var a: EchterKernAufbau = EchterKernAufbau.new()
	a.befund = RegeldatenLader.new().laden(FileAccess.get_file_as_string(s.regeldaten_pfad),
			FileAccess.get_file_as_string(DATEN + "stellschrauben/vorgaben.json"),
			FileAccess.get_file_as_string(DATEN + "stellschrauben/stellschrauben.json"),
			FileAccess.get_file_as_string(DATEN + "darstellung/weltkarte.json"))
	if not a.befund.ist_gueltig():
		a.startfehler.append(&"regeldaten")
		l.a = a
		return l
	var einstellungen: KernEinstellungen = KernEinstellungen.new()
	einstellungen.einfrieren()
	a.uhr = FakeUhr.new(KiWeltKlasse.T_W)
	a.speicher = FakeSpeicher.new()
	a.kern = Kern.new(a.uhr, FakeScheibe.new(), a.speicher, a.befund.regeln, null, einstellungen)
	a.kern.ereignisse_je_sekunde_setzen(EchterKernAufbau.EREIGNISSE_JE_SEKUNDE)
	if not a.kern.klasse_b_uebernehmen(Fracht30Lauf.klasse_b_lesen()):
		a.startfehler.append(&"klasse_b")
		l.a = a
		return l
	var e: Host.Ergebnis = Host.Ergebnis.new()
	e.kern = a.kern
	e.befund = a.befund
	a.ergebnis = e
	var senke: Callable = func(art: StringName) -> void: a.startfehler.append(art)
	HostStart.starten(e, HostSysteme.bauen(a.befund, einstellungen, UnicodeFixture.tabellen()), a.befund.regeln.welt, senke)
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = KiWeltKlasse.HEIMATHAFEN_SPIELER
	g.welt_seed = s.welt_seed
	if a.kern.welt_gruenden(g) < 0:
		a.startfehler.append(&"gruendung")
	a.abarbeiten()
	if s.aufkommen >= 0:
		var fracht: Fracht = a.system(&"fracht") as Fracht
		for h: int in range(1, KiWeltKlasse.HAEFEN + 1):
			fracht.zustand().aufkommen_setzen(h, s.aufkommen)
	l.a = a
	l.s0 = a.kern.spielzeit_s()
	l.ki = s.ki_double()
	return l


## Rechnet den Lauf bis Offset [param bis_s]: springt von Schritt zu Schritt (KI-Kommandos, Seams), arbeitet ab.
static func laufen(l: Lauf, s: Szenario, bis_s: int) -> void:
	while true:
		var jetzt: int = l.a.kern.spielzeit_s() - l.s0
		if jetzt >= bis_s:
			return
		var ziel: int = mini(jetzt + 3600, bis_s)
		var n: int = l.ki.naechster_offset()
		if n >= 0 and n > jetzt:
			ziel = mini(ziel, n)
		for i: int in range(l.seams_erledigt, s.seams.size()):
			var so: int = (s.seams[i] as Dictionary)["offset"] as int
			if so > jetzt:
				ziel = mini(ziel, so)
				break
		l.a.uhr.vorwaerts(ziel - jetzt)
		l.a.kern.zeit_pruefen()
		l.a.abarbeiten()
		var offset: int = l.a.kern.spielzeit_s() - l.s0
		l.ki.senden_faellige(offset, l.a.kern.spielzeit_s(), l.a.kern.kommando_dienst())
		l.a.abarbeiten()
		while l.seams_erledigt < s.seams.size() and ((s.seams[l.seams_erledigt] as Dictionary)["offset"] as int) <= offset:
			l.seam_ok.append(_seam_anwenden(l, s.seams[l.seams_erledigt] as Dictionary))
			l.seams_erledigt += 1


static func _seam_anwenden(l: Lauf, seam: Dictionary) -> bool:
	if seam["art"] == SEAM_KASSE:
		var wirtschaft: Wirtschaft = l.a.system(&"wirtschaft") as Wirtschaft
		var konto: Konto = wirtschaft.konto(seam["besitzer"] as int)
		if konto == null:
			return false
		return WirtschaftSeams.new(true).kasse_setzen(konto, seam["betrag"] as int)
	if seam["art"] == SEAM_LAUFNUMMERN_ERSCHOEPFEN:
		return l.a.kern.besitz().zaehler_laden(seam["besitzer"] as int, Kennungen.BEREICH_ANDERE, Kennungen.LAUFNUMMER_MAX)
	if seam["art"] == SEAM_ENGPASS_KAI or seam["art"] == SEAM_ENGPASS_ENTFERNEN:
		var engpass: Engpass = l.a.system(&"engpass") as Engpass
		if engpass == null:
			return false
		if seam["art"] == SEAM_ENGPASS_ENTFERNEN:
			engpass.zustand().paar_entfernen(seam["besitzer"] as int, seam["hafen"] as int)
			return true
		var paar: EngpassZustand.EngpassPaar = EngpassZustand.EngpassPaar.new()
		paar.warteschlange.append(EngpassZustand.EngpassAnfrage.neu(1001, 1, l.a.kern.spielzeit_s()))
		# Kai-Grund besteht ab `stau_alter_s >= stau_dauer_s`: der Stau beginnt `stau_dauer_s` vor dem Seam.
		paar.stau_seit = l.a.kern.spielzeit_s() - KiWeltKlasse.STAU_DAUER_S
		if seam.has("kais"):
			paar.kais = seam["kais"] as int
		engpass.zustand().paar_setzen(seam["besitzer"] as int, seam["hafen"] as int, paar)
		return true
	var fracht: Fracht = l.a.system(&"fracht") as Fracht
	if seam["art"] == SEAM_LADUNG_ENTFERNEN:
		var z: FrachtZustand = fracht.zustand()
		var weg: Array[Ladung] = []
		for i: int in z.ladungen_anzahl():
			var ladung: Ladung = z.ladung_an(i)
			if ladung.besitzer == 0 and (seam["haefen"] as Array).has(ladung.hafen):
				weg.append(ladung)
		for ladung: Ladung in weg:
			z.ladung_entfernen(ladung.kennung_quelle, ladung.kennung_zaehler)
		return true
	fracht.zustand().ladung_anlegen(seam["herkunft"] as int, seam["ziel"] as int, seam["menge"] as int, seam.get("besitzer", 0) as int,
			seam["hafen"] as int, l.a.kern.spielzeit_s())
	return true
