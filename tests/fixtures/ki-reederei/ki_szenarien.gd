## Szenarien `KI-Kette` und `KI-Lauf` der KI-Reederei (Story ki/002, GDD "Testvoraussetzungen"). Fabrikfunktionen liefern je
## Aufruf ein frisches [Szenario]; [method aufbauen] und [method laufen] führen es auf dem echten Kern aus (Fake-Uhr,
## Fake-Speicher, Regeldaten `KI0`). Das Szenario `IN` mit echter KI baut ki/013.
## `KI-Kette`: `aufkommen` 0; +100 `region_erschliessen(4)`, +200 `takt_setzen(20 971 520, 2)` als Besitzer 2 (KI-Double);
## +300 setzt ein Seam die `kasse` von Besitzer 2 auf 30 000 000 und legt Welt-Ladung an (70 TEU an 7 nach 5, 50 TEU an 5
## nach 7). `KI-Lauf`: 8 Tage, fester `welt_seed`, keine Kommandos von Besitzer 1, Startwerte von Fracht und Nachfrage.
## Kommandos laufen über den [KommandoDienst] des Kerns, weil das Double keine Ereignisart mit Phase besitzt (Vorbild:
## investitionen_determinismus_test). Keine `static var` mit Dateizugriff: das Skript lädt ohne Datei-I/O.
extends RefCounted

## Größter Uhrsprung von [method laufen] in einem durchgehenden Besuch, unter `besuch_pause_s` (300).
const SPRUNG_IM_BESUCH_S: int = 240
const KiWeltKlasse := preload("res://tests/fixtures/ki-reederei/ki_welt.gd")
const KiDoubleKlasse := preload("res://tests/support/ki/ki_double.gd")

const TAG_S: int = 86_400
## Fester Weltseed beider Szenarien.
const WELT_SEED: int = 20_261_220
const LINIE_KI: int = 20_971_520
## `quelle` der Startlinie von Besitzer 1 (Besitzer 1 Gründung, Linie [1, 2]).
const LINIE_SPIELER: int = 12_582_912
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
## Pfad der Regeldaten `IN-Welt` mit dem Abschnitt `ki` (Investitionen-Fixture, Preise Linie 2 000 000, Kai 3 000 000).
const PFAD_IN_WELT: String = "res://tests/fixtures/investitionen-und-netzstile/regeldaten_in_welt.json"
const KASSE_SPIELER_IN: int = 40_000_000
const PREIS_LINIE_IN: int = 2_000_000
const PREIS_KAI_IN: int = 3_000_000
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
	## Kommandos von Besitzer 1: Einträge {offset, art, nutzdaten}; `laufen` sendet sie über den Weg des Hosts
	## (Zwischenstand-Ablauf) in der Sekunde des Offsets, nachdem der Kern diese Sekunde gerechnet hat (Rückstand 0, Live).
	var spieler_kommandos: Array[Dictionary] = []
	## Optional: `func(a: EchterKernAufbau) -> void`, ruft `aufbauen` nach dem Bau des Kerns und vor der Gründung der Welt
	## (etwa für `nachweis_anmelden`, das vor der Gründung stehen muss, weil die Gründung die Maschine neu baut).
	var vor_gruendung: Callable = Callable()
	## `true`: Die KI-Hülle bekommt die leere Besitzerliste der Gründung; die Welt wird ohne KI geführt (ki/017, AC-43 c). Wirtschaft und
	## Investitionen halten Besitzer 2 weiter (ihre Besitzerliste baut der Host fest); ein Spielstand ohne Konto 2 entsteht erst beim Speichern.
	var ohne_ki_konto: bool = false
	## `true`: Der Kern läuft im Messbau (Kostensonde an, ki/018); [member scheibe] ist die Uhr der Sonde (null: [FakeScheibe]).
	var messbau: bool = false
	var scheibe: ScheibenPort = null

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
	var spieler_erledigt: int = 0
	## Ergebnisse der gesendeten Spielerkommandos in Reihenfolge.
	var spieler_ergebnisse: Array[PruefErgebnis] = []


static func _kommando(offset: int, art: StringName, nutzdaten: Dictionary) -> Dictionary:
	return {"offset": offset, "art": art, "nutzdaten": nutzdaten}


## Nutzdaten mit angeforderter Eingriffs-ID (Spielerkommando).
static func eingriff_nutzdaten(nutzdaten: Dictionary) -> Dictionary:
	var d: Dictionary = nutzdaten.duplicate(true)
	d[KommandoDienst.NUTZ_EINGRIFF] = true
	return d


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


## Fixture `KV-1` (GDD AC-35, vorläufig): `KI-Welt` mit `aufkommen` 0, Region 4 über den Zug +3600, Seam `kasse` 20 000 000 und
## Welt-Ladung 140 TEU an 7 mit Ziel 5 bei +3700, Eingriff X (`takt_setzen` der Startlinie von Besitzer 1, ID 1) bei +4000.
## Abweichung vom GDD (meldet der Bericht): Das Laden von 40 TEU durch ein Schiff von Besitzer 1 ist hier der Seam bei +5000,
## der die Welt-Ladung an 7 auf 100 TEU setzt; er läuft nur im Hauptverlauf (ein Kontrollverlauf rechnet ab dem Zwischenstand
## bei +4000 und kennt keine Seams). Der Seam steht für die Wirkung von X im Hauptverlauf.
static func kv_1() -> Szenario:
	var s: Szenario = Szenario.new()
	s.name = &"KV-1"
	s.regeldaten_pfad = KiWeltKlasse.PFAD_KI0
	s.welt_seed = WELT_SEED
	s.aufkommen = 0
	s.dauer_s = 7300
	s.besitzer = [KiWeltKlasse.SPIELER, KiWeltKlasse.KI] as Array[int]
	s.seams = [
		{"offset": 3700, "art": SEAM_KASSE, "besitzer": KiWeltKlasse.KI, "betrag": 20_000_000},
		{"offset": 3700, "art": SEAM_LADUNG, "herkunft": 7, "ziel": 5, "menge": 140, "hafen": 7},
		{"offset": 5000, "art": SEAM_LADUNG_ENTFERNEN, "haefen": [7]},
		{"offset": 5000, "art": SEAM_LADUNG, "herkunft": 7, "ziel": 5, "menge": 100, "hafen": 7},
	]
	s.spieler_kommandos = [
		_kommando(4000, ART_TAKT, eingriff_nutzdaten({Liniennetz.NUTZ_LINIE: LINIE_SPIELER, Liniennetz.NUTZ_STUFE: 2})),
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


## `IN`: Regeldaten `IN-Welt`, `aufkommen` 0, 7 Tage; Besitzer 1 kauft bei +3600 `region_erschliessen(2)`, bei +7200
## `linie_kaufen([1, 3], 0)`, bei +10 800 `kai_kaufen(3, 2)` und an Tag 2 (+86 400) `schiff_kaufen(1, K)`. Statt des Kaufs des
## `KI-Double` an Tag 3 spielt die echte KI mit (kein Double-Kommando).
static func in_szenario() -> Szenario:
	var s: Szenario = Szenario.new()
	s.name = &"IN"
	s.regeldaten_pfad = PFAD_IN_WELT
	s.welt_seed = WELT_SEED
	s.aufkommen = 0
	s.dauer_s = 7 * TAG_S
	s.besitzer = [KiWeltKlasse.SPIELER, KiWeltKlasse.KI] as Array[int]
	var haefen: Array[int] = [1, 3]
	# Abweichung vom GDD (meldet der Bericht): Die Kasse von Besitzer 1 (10 000 000) trägt die vier Käufe von `IN` nicht
	# (6 + 2 + 3 + 7,2 Mio.). Ein Seam setzt sie bei +100 auf 40 000 000; die Kasse der KI bleibt unberührt.
	s.seams = [{"offset": 100, "art": SEAM_KASSE, "besitzer": KiWeltKlasse.SPIELER, "betrag": KASSE_SPIELER_IN}]
	s.spieler_kommandos = [
		_kommando(3600, ART_REGION, {Investitionen.NUTZ_REGION: 2}),
		_kommando(7200, &"linie_kaufen", eingriff_nutzdaten(Investitionen.linie_nutzdaten(haefen, 0, PREIS_LINIE_IN))),
		_kommando(10_800, &"kai_kaufen", eingriff_nutzdaten(Investitionen.kai_nutzdaten(3, 2, PREIS_KAI_IN))),
		_kommando(TAG_S, &"schiff_kaufen", InvestitionenKauf.schiff_nutzdaten(1, 1)),
	]
	return s


## Baut den echten Kern mit den Regeldaten des Szenarios, gründet die Welt (Heimathafen 1, `welt_seed`) und setzt bei
## `aufkommen` >= 0 das Aufkommen jedes Hafens auf diesen Wert (Seam des Testbaus). Liest Dateien: nur aus Integrationstests.
## Mit [param gruenden] `false` bleibt die Welt ungegründet (Zustand Laden, Weg für [method aus_stand_laden]); `s0` bleibt 0.
## [param uhr_start_s] ist die Startzeit der Fake-Uhr.
static func aufbauen(s: Szenario, gruenden: bool = true, uhr_start_s: int = KiWeltKlasse.T_W) -> Lauf:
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
	einstellungen.messbau = s.messbau
	einstellungen.einfrieren()
	a.uhr = FakeUhr.new(uhr_start_s)
	a.speicher = FakeSpeicher.new()
	a.kern = Kern.new(a.uhr, s.scheibe if s.scheibe != null else FakeScheibe.new(), a.speicher, a.befund.regeln, null, einstellungen)
	a.kern.ereignisse_je_sekunde_setzen(EchterKernAufbau.EREIGNISSE_JE_SEKUNDE)
	if not a.kern.klasse_b_uebernehmen(Fracht30Lauf.klasse_b_lesen()):
		a.startfehler.append(&"klasse_b")
		l.a = a
		return l
	if s.vor_gruendung.is_valid():
		s.vor_gruendung.call(a)
	var e: Host.Ergebnis = Host.Ergebnis.new()
	e.kern = a.kern
	e.befund = a.befund
	a.ergebnis = e
	var senke: Callable = func(art: StringName) -> void: a.startfehler.append(art)
	var systeme: Array[Fachsystem] = HostSysteme.bauen(a.befund, einstellungen, UnicodeFixture.tabellen())
	if s.ohne_ki_konto:
		for i: int in systeme.size():
			if systeme[i] is KiReederei:
				systeme[i] = KiReederei.new([] as Array[int], a.befund.ki_regeldaten, a.befund.regeln.welt)
	HostStart.starten(e, systeme, a.befund.regeln.welt, senke)
	# Wie `Host._ki_port_binden`: die KI holt den Port je Zug vom Kern (der baut seinen Dienst bei Gründung und Laden neu).
	var ki_system: KiReederei = a.system(&"ki") as KiReederei
	if ki_system != null:
		ki_system.kommando_port_quelle_setzen(a.kern.kommando_dienst)
	if not gruenden:
		l.a = a
		l.ki = s.ki_double()
		return l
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


## Neuer Kern (Tab-Schließen und Wiederöffnen) mit den Regeldaten des Szenarios, der den [param stand] eines früheren Laufs
## lädt, ohne die Welt zu gründen. Die Fake-Uhr startet auf [param uhr_s]; liegt sie hinter der Spielzeit des Standes, steht
## der Kern danach im Nachholen, bis [method EchterKernAufbau.abarbeiten] ihn auf Live führt (der Aufruf hier arbeitet nur
## das Laden ab). [param s0] ist der Beginn des Szenarios im alten Lauf. Liest Dateien: nur aus Integrationstests.
static func aus_stand_laden(s: Szenario, stand: LadeStand, uhr_s: int, s0: int) -> Lauf:
	var l: Lauf = aufbauen(s, false, uhr_s)
	if not l.a.startfehler.is_empty():
		return l
	# Der Speicher hält einen Platz, damit der Ladeablauf bis zur Übernahme kommt (Inhalt liest der Kern über den Stand).
	Laden.new(l.a.speicher).platz_sichern({"x": [1]}, PlatzKopf.new(), 0)
	if not l.a.kern.laden_starten(func() -> LadeStand: return stand):
		l.a.startfehler.append(&"laden_starten")
	l.s0 = s0
	return l


## Rechnet den Lauf bis Offset [param bis_s]: springt von Schritt zu Schritt (KI-Kommandos, Seams), arbeitet ab.
## [param sprung_max_s] begrenzt einen Uhrsprung. Ab `besuch_pause_s` ist ein Sprung ein Öffnen (Kern Regel 17): Wer
## einen durchgehenden Besuch braucht, nimmt [constant SPRUNG_IM_BESUCH_S].
static func laufen(l: Lauf, s: Szenario, bis_s: int, sprung_max_s: int = 3600) -> void:
	while true:
		var jetzt: int = l.a.kern.spielzeit_s() - l.s0
		if jetzt >= bis_s:
			return
		var ziel: int = mini(jetzt + sprung_max_s, bis_s)
		var n: int = l.ki.naechster_offset()
		if n >= 0 and n > jetzt:
			ziel = mini(ziel, n)
		if l.spieler_erledigt < s.spieler_kommandos.size():
			var po: int = (s.spieler_kommandos[l.spieler_erledigt] as Dictionary)["offset"] as int
			if po > jetzt:
				ziel = mini(ziel, po)
		for i: int in range(l.seams_erledigt, s.seams.size()):
			var so: int = (s.seams[i] as Dictionary)["offset"] as int
			if so > jetzt:
				ziel = mini(ziel, so)
				break
		l.a.uhr.vorwaerts(ziel - jetzt)
		l.a.kern.zeit_pruefen()
		l.a.abarbeiten()
		# Spielerkommandos nach dem Rechnen der Sekunde: der Rückstand ist 0 (Live nimmt nur sie an), der Zug der KI
		# dieser Sekunde (Phase 60) steht schon im Log.
		while l.spieler_erledigt < s.spieler_kommandos.size() \
				and ((s.spieler_kommandos[l.spieler_erledigt] as Dictionary)["offset"] as int) <= ziel:
			var v: Dictionary = s.spieler_kommandos[l.spieler_erledigt]
			l.spieler_ergebnisse.append(spieler_senden(l, v["art"] as StringName, v["nutzdaten"] as Dictionary))
			l.spieler_erledigt += 1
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


## Sendet ein Kommando von Besitzer 1 über den Weg des Hosts (Zwischenstand-Ablauf) und arbeitet ab.
static func spieler_senden(l: Lauf, art: StringName, nutzdaten: Dictionary) -> PruefErgebnis:
	var k: Kommando = Kommando.new()
	k.art = art
	k.besitzer = KiWeltKlasse.SPIELER
	k.nutzdaten = nutzdaten.duplicate(true)
	var e: PruefErgebnis = l.a.kern.zwischenstand_ablauf().senden(k, l.a.uhr.jetzt_s())
	l.a.abarbeiten()
	return e
