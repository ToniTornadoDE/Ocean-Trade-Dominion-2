## KI-Käufe im Ereignisstrom (KI Story 016, ADR-0007 §3, TR-ki-011): Lauf wie GDD AC-22 im Fall 7 200 000
## (`region_erschliessen(4)` bei +3600, `kredit_aufnehmen` bei +7200, `linie_kaufen([5, 7], 0)` bei +10 800) mit echter KI
## und echtem Kern. Der Test liest den Strom des Hauptverlaufs und prüft nur die Einträge; die Logbuch-Zeilen (AC-48)
## baut das Presentation-Epic. Integrationstest, weil er Regeldaten-Dateien liest und den echten Kern baut.
extends GdUnitTestSuite

const Szenarien := preload("res://tests/fixtures/ki-reederei/ki_szenarien.gd")

const KI: int = 2
const ZEITRAFFER_US: int = 1000
const PUFFER_MAX: int = 65536
const EREIGNISSE_PRO_TAG: int = 1000
## Schrittweite der Fahrt in Spielsekunden.
const SCHRITT_S: int = 10
const WERTE: int = Ereignisstrom.WERTE_JE_EINTRAG
## Kommandoart-Nummern der Tabelle (Klasse A, hier vom Test gesetzt; auch `kredit_aufnehmen` hat eine, damit nur der Filter
## des Stroms es ausschließen kann und nicht eine fehlende Nummer).
const NR_REGION: int = 11
const NR_LINIE: int = 12
const NR_KREDIT: int = 13
## `quelle` der ersten KI-Linie: `region_erschliessen` vergibt keine (GDD AC-40).
const QUELLE_LINIE: int = 20_971_522


# Baut `KI-Lauf` mit Seams für Kasse und Welt-Ladung wie AC-22, setzt die Tabellen und meldet den Abnehmer an.
func _lauf(kasse: int, abonnieren: bool = true) -> Array:
	var s: Szenarien.Szenario = Szenarien.ki_lauf()
	s.aufkommen = 0
	s.seams = [
		{"offset": 3700, "art": Szenarien.SEAM_KASSE, "besitzer": KI, "betrag": kasse},
		{"offset": 3700, "art": Szenarien.SEAM_LADUNG, "herkunft": 7, "ziel": 5, "menge": 120, "hafen": 7},
	] as Array[Dictionary]
	s.vor_gruendung = func(a: EchterKernAufbau) -> void:
		var kb: Dictionary = Fracht30Lauf.klasse_b_lesen()
		kb["puffer_max"] = str(PUFFER_MAX)
		kb["ereignisse_pro_tag"] = str(EREIGNISSE_PRO_TAG)
		assert_bool(a.kern.klasse_b_uebernehmen(kb)).is_true()
		a.kern.ereignis_tabellen_setzen({}, {
			&"region_erschliessen": NR_REGION, &"linie_kaufen": NR_LINIE, &"kredit_aufnehmen": NR_KREDIT})
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	assert_array(l.a.startfehler).is_empty()
	var ki: KiReederei = l.a.system(&"ki") as KiReederei
	ki.kommando_port_setzen(l.a.kern.kommando_dienst())
	if abonnieren:
		assert_bool(l.a.kern.ereignisstrom().abonnieren(ZEITRAFFER_US)).is_true()
	return [s, l]


# Entnimmt alles, was der Strom zurzeit hält, als Liste von 6er-Einträgen.
func _lesen(l: Szenarien.Lauf) -> Array[PackedInt64Array]:
	var st: Ereignisstrom = l.a.kern.ereignisstrom() as Ereignisstrom
	var roh: PackedInt64Array = st.entnehmen(st.eintraege())
	assert_int(roh.size() % WERTE).is_equal(0)
	var liste: Array[PackedInt64Array] = []
	for i: int in range(0, roh.size(), WERTE):
		liste.append(roh.slice(i, i + WERTE))
	return liste


# Fährt bis `bis_s` in kleinen Schritten und entnimmt den Strom nach jedem Schritt. Der Puffer des Stroms ist klein (Bemessung
# nach Abwesenheit); ein voller Puffer hielte das Rechnen an (Gegendruck), und die Fahrt käme nie ans Ziel.
func _fahren(l: Szenarien.Lauf, s: Szenarien.Szenario, bis_s: int) -> Array[PackedInt64Array]:
	var alle: Array[PackedInt64Array] = []
	while l.a.kern.spielzeit_s() - l.s0 < bis_s:
		var jetzt: int = l.a.kern.spielzeit_s() - l.s0
		Szenarien.laufen(l, s, mini(jetzt + SCHRITT_S, bis_s))
		alle.append_array(_lesen(l))
		assert_bool(l.a.kern.spielzeit_s() - l.s0 > jetzt).is_true()
	return alle


# Nur die Kommando-Einträge (Art ab 65 536).
func _kommandos(eintraege: Array[PackedInt64Array]) -> Array[PackedInt64Array]:
	var k: Array[PackedInt64Array] = []
	for e: PackedInt64Array in eintraege:
		if e[1] >= Ereignisstrom.KOMMANDO_VERSATZ:
			k.append(e)
	return k


func _kern_arten(l: Szenarien.Lauf) -> Array[String]:
	var log: KommandoLog = l.a.kern.get(&"_log") as KommandoLog
	var arten: Array[String] = []
	for i: int in log.groesse():
		var k: Kommando = log.eintrag(i)
		if k.besitzer == KI:
			arten.append(String(k.art))
	return arten


func _kern_kommandos(l: Szenarien.Lauf, art: StringName) -> Array[Kommando]:
	var log: KommandoLog = l.a.kern.get(&"_log") as KommandoLog
	var treffer: Array[Kommando] = []
	for i: int in log.groesse():
		var k: Kommando = log.eintrag(i)
		if k.besitzer == KI and k.art == art:
			treffer.append(k)
	return treffer


func _erwartet(l: Szenarien.Lauf, offset: int, nr: int, quelle: int, w4: int, w5: int) -> PackedInt64Array:
	return PackedInt64Array([l.s0 + offset, Ereignisstrom.KOMMANDO_VERSATZ + nr, quelle, KI, w4, w5])


# E-1: nach +3600 steht genau der Eintrag der Regionserschließung im Strom.
func test_e1_region_erschliessen_nach_3600() -> void:
	var t: Array = _lauf(7_200_000)
	var s: Szenarien.Szenario = t[0]
	var l: Szenarien.Lauf = t[1]
	var k: Array[PackedInt64Array] = _kommandos(_fahren(l, s, 3600))
	assert_int(k.size()).is_equal(1)
	assert_array(k[0]).is_equal(_erwartet(l, 3600, NR_REGION, 0, 4, 0))


# E-2 und E-3: nach +10 800 kommt genau der Linienkauf dazu; der Kredit bei +7200 steht nicht im Strom, obwohl er im Log
# steht und eine Nummer hat.
func test_e2_e3_linie_kaufen_dazu_kredit_nicht() -> void:
	var t: Array = _lauf(7_200_000)
	var s: Szenarien.Szenario = t[0]
	var l: Szenarien.Lauf = t[1]
	var erste: Array[PackedInt64Array] = _fahren(l, s, 3600)
	var rest: Array[PackedInt64Array] = _fahren(l, s, 10_800)
	var k: Array[PackedInt64Array] = _kommandos(rest)
	assert_int(k.size()).is_equal(1)
	assert_array(k[0]).is_equal(_erwartet(l, 10_800, NR_LINIE, QUELLE_LINIE, 5, 7))
	var linien: Array[Kommando] = _kern_kommandos(l, &"linie_kaufen")
	assert_int(linien.size()).is_equal(1)
	assert_array(linien[0].nutzdaten.get(KommandoDienst.NUTZ_NEUE_QUELLEN, []) as Array).is_equal([QUELLE_LINIE])
	# Gegenprobe: der Kredit lief wirklich (Log, Reihenfolge) und ist nicht im Strom.
	assert_array(_kern_arten(l)).is_equal(["region_erschliessen", "kredit_aufnehmen", "linie_kaufen"])
	for e: PackedInt64Array in erste + rest:
		assert_int(e[1]).is_not_equal(Ereignisstrom.KOMMANDO_VERSATZ + NR_KREDIT)
	# Gesamt: genau zwei KI-Kommando-Einträge.
	assert_int(_kommandos(erste).size() + k.size()).is_equal(2)
	assert_int((l.a.kern.get(&"_log") as KommandoLog).groesse()).is_greater_equal(3)


# Gegenlauf: ohne Abnehmer entsteht kein Eintrag, die KI handelt trotzdem gleich.
func test_ohne_abnehmer_kein_eintrag_aber_gleiche_kommandos() -> void:
	var t: Array = _lauf(7_200_000, false)
	var s: Szenarien.Szenario = t[0]
	var l: Szenarien.Lauf = t[1]
	Szenarien.laufen(l, s, 10_800)
	assert_int((l.a.kern.ereignisstrom() as Ereignisstrom).eintraege()).is_equal(0)
	assert_array(_kern_arten(l)).is_equal(["region_erschliessen", "kredit_aufnehmen", "linie_kaufen"])


# Gegenlauf: bei 7 199 999 gibt es keinen Kredit und keinen Linienkauf; im Strom bleibt nur die Region.
func test_ohne_kauf_der_ki_kein_linien_eintrag() -> void:
	var t: Array = _lauf(7_199_999)
	var s: Szenarien.Szenario = t[0]
	var l: Szenarien.Lauf = t[1]
	var k: Array[PackedInt64Array] = _kommandos(_fahren(l, s, 10_800))
	assert_int(k.size()).is_equal(1)
	assert_array(k[0]).is_equal(_erwartet(l, 3600, NR_REGION, 0, 4, 0))
	assert_array(_kern_arten(l)).is_equal(["region_erschliessen"])
