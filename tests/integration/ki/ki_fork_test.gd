## KI im Prognose-Fork (KI Story ki/015, GDD Regel 9, AC-34; TR-ki-003, TR-ki-005): Ein Fork des echten Kerns rechnet die KI
## auf seinem eigenen [KommandoPort] neu (`fork_verdrahten`), nie auf dem des Hauptverlaufs. Integrationstest:
## Regeldaten-Dateien, echter Kern, Fake-Uhr und Fake-Speicher. Jeder Vergleich "gleich" hat einen Gegenlauf, der zeigt, dass
## eine echte Abweichung erkannt wird.
##
## Der Hauptverlauf wird nach fünf Größen beobachtet: Log-Länge, Ereignisstrom (Zahl der Einträge), Fehlerzähler E und die
## Prüfsumme P aller Abschnitte. Dass diese Größen etwas messen, zeigt der Lauf des Hauptverlaufs selbst (Gegenlauf).
extends GdUnitTestSuite

const Szenarien := preload("res://tests/fixtures/ki-reederei/ki_szenarien.gd")

const KI: int = 2
const FORK_AB_S: int = 3000
const FORK_BIS_S: int = 18_000
const PUFFER_MAX: int = 65536
const EREIGNISSE_PRO_TAG: int = 1000
const ZEITRAFFER_US: int = 1000
## Ersatz-Seed eines zweiten Forks (ein Wert ungleich [constant KernFork.KEIN_ERSATZ]).
const ANDERER_SEED: int = 777_123

## Die fünf KI-Kommandos von AC-15 (Offset, Art, `quelle` des neuen Stammobjekts, 0: keines).
const AC15: Array[Dictionary] = [
	{"offset": 3600, "art": &"schiff_kaufen", "quelle": 20_971_522},
	{"offset": 7200, "art": &"schiffszahl_setzen", "quelle": 0},
	{"offset": 10_800, "art": &"linie_kaufen", "quelle": 20_971_523},
	{"offset": 14_400, "art": &"schiff_kaufen", "quelle": 20_971_524},
	{"offset": 18_000, "art": &"schiffszahl_setzen", "quelle": 0},
]


## Der Hauptverlauf, wie ein Fork ihn sieht: Größen, die ein Fork nicht ändern darf.
class Hauptbild:
	extends RefCounted
	var log_laenge: int = -1
	## Ereignisstrom: Einträge, verworfene, unbekannte und fehlende Meldungen.
	var strom: String = ""
	var fehler: int = -1
	var summe: String = ""
	var zeit_s: int = -1


# Baut `KI-Kette` (optional mit zusätzlichen Seams) und fährt live bis +3000; der Kern hat einen Ereignisstrom.
func _kette(extra_seams: Array[Dictionary] = []) -> Array:
	var s: Szenarien.Szenario = Szenarien.ki_kette()
	s.seams.append_array(extra_seams)
	s.seams.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return (a["offset"] as int) < (b["offset"] as int))
	s.vor_gruendung = func(a: EchterKernAufbau) -> void:
		var kb: Dictionary = Fracht30Lauf.klasse_b_lesen()
		kb["puffer_max"] = str(PUFFER_MAX)
		kb["ereignisse_pro_tag"] = str(EREIGNISSE_PRO_TAG)
		assert_bool(a.kern.klasse_b_uebernehmen(kb)).is_true()
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	assert_array(l.a.startfehler).is_empty()
	assert_bool(l.a.kern.ereignisstrom().abonnieren(ZEITRAFFER_US)).is_true()
	Szenarien.laufen(l, s, FORK_AB_S)
	assert_int(l.a.kern.spielzeit_s() - l.s0).is_equal(FORK_AB_S)
	return [s, l]


func _bild(l: Szenarien.Lauf) -> Hauptbild:
	var b: Hauptbild = Hauptbild.new()
	b.log_laenge = l.a.kern.log_laenge()
	var st: Ereignisstrom = l.a.kern.ereignisstrom() as Ereignisstrom
	b.strom = "%d/%d/%d/%d" % [st.eintraege(), st.verworfene(), st.unbekannte(), st.fehlende()]
	b.fehler = l.a.kern.fehler_wert()
	b.summe = l.a.summe()
	assert_bool(b.summe.begins_with(EchterKernAufbau.SUMME_UNGUELTIG)).is_false()
	b.zeit_s = l.a.kern.spielzeit_s()
	return b


func _gleich(a: Hauptbild, b: Hauptbild) -> void:
	assert_int(b.log_laenge).is_equal(a.log_laenge)
	assert_str(b.strom).is_equal(a.strom)
	assert_int(b.fehler).is_equal(a.fehler)
	assert_str(b.summe).is_equal(a.summe)
	assert_int(b.zeit_s).is_equal(a.zeit_s)


# Textform der KI-Einträge (Besitzer 2) aus einem Log ab [param ab] (Offset, Art, Eingriffs-ID, Betrag, Nutzdaten).
func _ki_texte(eintraege: Array[LogEintrag], s0: int) -> Array[String]:
	var liste: Array[String] = []
	for e: LogEintrag in eintraege:
		if e.besitzer == KI:
			liste.append("%d|%s|%d|%d|%s" % [e.zeit - s0, e.art, e.eingriff_id, e.betrag, str(e.nutzdaten)])
	return liste


func _log_ab(port: LesesichtPort, ab: int) -> Array[LogEintrag]:
	var ergebnis: Array[LogEintrag] = []
	var index: int = ab
	while true:
		var seite: Array[LogEintrag] = port.log_lesen(index, 500)
		if seite.is_empty():
			break
		ergebnis.append_array(seite)
		index += seite.size()
	return ergebnis


# Die KI-Kommandos, die der Fork nach seinem Start in sein Log gelegt hat.
func _fork_ki(fork: KernFork, ab: int, s0: int) -> Array[String]:
	return _ki_texte(_log_ab(fork.lesesichten, ab), s0)


# Die KI-Kommandos des Hauptverlaufs ab Log-Index [param ab].
func _haupt_ki(l: Szenarien.Lauf, ab: int) -> Array[String]:
	return _ki_texte(_log_ab(l.a.kern.lesesicht_port(), ab), l.s0)


# Prüft die KI-Kommandos des Logs ab Index [param ab] gegen die Tabelle von AC-15 (mit `quelle` aus den Roh-Nutzdaten des
# Kommandos; der Log-Eintrag der Lesesicht trägt sie nicht).
func _tabelle(log: KommandoLog, ab: int) -> void:
	var zug: Array[Kommando] = []
	for i: int in range(ab, log.groesse()):
		if log.eintrag(i).besitzer == KI:
			zug.append(log.eintrag(i))
	assert_int(zug.size()).is_equal(AC15.size())
	for i: int in AC15.size():
		var soll: Dictionary = AC15[i]
		assert_str(String(zug[i].art)).is_equal(String(soll["art"] as StringName))
		assert_int(zug[i].eingriff_id).is_equal(0)
		if (soll["quelle"] as int) != 0:
			assert_array(zug[i].nutzdaten.get(KommandoDienst.NUTZ_NEUE_QUELLEN, [])).is_equal([soll["quelle"] as int])


# AC-34: Der Fork bis +18 000 enthält die fünf KI-Kommandos von AC-15; der Hauptverlauf bleibt unberührt.
func test_ac34_fork_rechnet_die_fuenf_ki_kommandos_und_laesst_den_hauptverlauf_unberuehrt() -> void:
	var gerueste: Array = _kette()
	var l: Szenarien.Lauf = gerueste[1]
	var vorher: Hauptbild = _bild(l)
	var ab: int = l.a.kern.log_laenge()
	var fork: KernFork = l.a.kern.fork(&"prognose", KernFork.KEIN_ERSATZ)
	assert_object(fork).is_not_null()
	assert_int(fork.log_groesse()).is_equal(ab)
	fork.bis(l.s0 + FORK_BIS_S)
	assert_int(fork.spielzeit_s() - l.s0).is_equal(FORK_BIS_S)
	var neu: Array[LogEintrag] = _log_ab(fork.lesesichten, ab)
	_tabelle(fork.get(&"_log") as KommandoLog, ab)
	assert_int(fork.fehler_wert()).is_equal(0)
	# Der Fork hat sein eigenes Log gefüllt; der Hauptverlauf nicht.
	assert_int(fork.log_groesse()).is_equal(ab + AC15.size())
	_gleich(vorher, _bild(l))
	# Hauptverlauf rechnet jetzt selbst weiter (Port nie vom Fork übernommen): dieselben fünf Kommandos im echten Log.
	Szenarien.laufen(l, gerueste[0], FORK_BIS_S)
	assert_int(l.a.kern.log_laenge()).is_equal(ab + AC15.size())
	assert_array(_haupt_ki(l, ab)).is_equal(_ki_texte(neu, l.s0))
	assert_int(l.a.kern.fehler_wert()).is_equal(0)
	# Gegenlauf der Messung: Der Hauptverlauf ändert sich, wenn er selbst rechnet (die vier Größen sind nicht leer wahr).
	var nachher: Hauptbild = _bild(l)
	assert_int(nachher.log_laenge).is_not_equal(vorher.log_laenge)
	assert_str(nachher.strom).is_not_equal(vorher.strom)
	assert_str(nachher.summe).is_not_equal(vorher.summe)
	assert_int(nachher.zeit_s).is_not_equal(vorher.zeit_s)


# AC-34: Ein zweiter Fork mit demselben Startzustand ergibt dieselben Kommandos, auch unter anderem Seed (aufkommen 0).
func test_ac34_zweiter_fork_ergibt_dieselben_kommandos_auch_mit_anderem_seed() -> void:
	var l: Szenarien.Lauf = _kette()[1]
	var ab: int = l.a.kern.log_laenge()
	var vorher: Hauptbild = _bild(l)
	var eins: KernFork = l.a.kern.fork(&"prognose", KernFork.KEIN_ERSATZ)
	var zwei: KernFork = l.a.kern.fork(&"prognose", KernFork.KEIN_ERSATZ)
	var drei: KernFork = l.a.kern.fork(&"prognose", ANDERER_SEED)
	for f: KernFork in [eins, zwei, drei]:
		f.bis(l.s0 + FORK_BIS_S)
		assert_int(f.fehler_wert()).is_equal(0)
	var ki_eins: Array[String] = _fork_ki(eins, ab, l.s0)
	assert_int(ki_eins.size()).is_equal(AC15.size())
	assert_array(_fork_ki(zwei, ab, l.s0)).is_equal(ki_eins)
	assert_array(_fork_ki(drei, ab, l.s0)).is_equal(ki_eins)
	assert_str(str(eins.zustand_pruefsumme())).is_equal(str(zwei.zustand_pruefsumme()))
	assert_str(str(eins.zustand_pruefsumme())).is_not_equal("-1")
	_gleich(vorher, _bild(l))


# Gegenlauf: Die Kommandos hängen vom Zustand ab. Ein Fork aus einem Hauptverlauf mit leerer Kasse der KI gibt andere
# Kommandos (der Vergleich "gleich" erkennt also eine Abweichung).
func test_ac34_gegenlauf_anderer_startzustand_ergibt_andere_kommandos() -> void:
	var basis: Szenarien.Lauf = _kette()[1]
	var ab_basis: int = basis.a.kern.log_laenge()
	var fork_basis: KernFork = basis.a.kern.fork(&"prognose", KernFork.KEIN_ERSATZ)
	fork_basis.bis(basis.s0 + FORK_BIS_S)
	var arm: Szenarien.Lauf = _kette([{"offset": 2000, "art": Szenarien.SEAM_KASSE, "besitzer": KI, "betrag": 1_000_000}])[1]
	var ab_arm: int = arm.a.kern.log_laenge()
	var fork_arm: KernFork = arm.a.kern.fork(&"prognose", KernFork.KEIN_ERSATZ)
	fork_arm.bis(arm.s0 + FORK_BIS_S)
	assert_int(_fork_ki(fork_basis, ab_basis, basis.s0).size()).is_equal(AC15.size())
	assert_array(_fork_ki(fork_arm, ab_arm, arm.s0)).is_not_equal(_fork_ki(fork_basis, ab_basis, basis.s0))
	assert_str(str(fork_arm.zustand_pruefsumme())).is_not_equal(str(fork_basis.zustand_pruefsumme()))


# Der Seed wirkt dort, wo die Welt zufällig ist: Mit `aufkommen` -1 (Fracht zieht) ändert ein anderer Ersatz-Seed den Fork.
# Damit ist "seed-unabhängig" in `KI-Kette` (aufkommen 0) ein Befund und keine leere Aussage.
func test_ac34_gegenlauf_seed_wirkt_bei_zufaelliger_welt() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_kette()
	s.aufkommen = -1
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	assert_array(l.a.startfehler).is_empty()
	Szenarien.laufen(l, s, FORK_AB_S)
	var eins: KernFork = l.a.kern.fork(&"prognose", KernFork.KEIN_ERSATZ)
	var zwei: KernFork = l.a.kern.fork(&"prognose", ANDERER_SEED)
	eins.bis(l.s0 + 2 * 86_400)
	zwei.bis(l.s0 + 2 * 86_400)
	assert_str(str(eins.zustand_pruefsumme())).is_not_equal(str(zwei.zustand_pruefsumme()))


# Die Kopie der KI im Fork sendet nur auf den Port des Forks: Ein Fork ohne Verdrahtung (nur `kopieren()`) sendet nichts,
# ein verdrahteter Fork sendet in sein eigenes Log, und der Port des Hauptverlaufs bleibt Quelle des Hauptverlaufs.
func test_ac34_fork_port_ist_der_des_forks() -> void:
	var l: Szenarien.Lauf = _kette()[1]
	var haupt_ki: KiReederei = l.a.system(&"ki") as KiReederei
	var fork: KernFork = l.a.kern.fork(&"prognose", KernFork.KEIN_ERSATZ)
	var fork_ki: KiReederei = null
	for sys: Fachsystem in fork.systeme():
		if sys is KiReederei:
			fork_ki = sys as KiReederei
	assert_object(fork_ki).is_not_null()
	assert_bool(fork_ki == haupt_ki).is_false()
	# Port des Forks: ein Kommando der KI-Kopie landet im Log des Forks, nicht im Log des Hauptverlaufs.
	var log_haupt: int = l.a.kern.log_laenge()
	var log_fork: int = fork.log_groesse()
	assert_int(log_fork).is_equal(log_haupt)
	var k: Kommando = Kommando.new()
	k.besitzer = KI
	k.art = &"region_erschliessen"
	k.nutzdaten = {Investitionen.NUTZ_REGION: 5}
	k.zeitstempel = fork.spielzeit_s()
	assert_bool(fork.kommandos.kommando_senden(k).angenommen).is_true()
	assert_int(fork.log_groesse()).is_equal(log_fork + 1)
	assert_int(l.a.kern.log_laenge()).is_equal(log_haupt)
	# Ohne `fork_verdrahten` sendet eine Kopie nichts: Zug im Hauptverlauf wäre sonst im falschen Log.
	var kopie: KiReederei = haupt_ki.kopieren() as KiReederei
	assert_object(kopie).is_not_null()
	assert_bool(kopie.get(&"_kommandos") == null).is_true()
	assert_bool(haupt_ki.get(&"_kommandos") == null).is_true() # Hauptverlauf hält die Quelle, nicht den Port
	assert_bool(haupt_ki.get(&"_port_quelle") is Callable and (haupt_ki.get(&"_port_quelle") as Callable).is_valid()).is_true()
	var port_fork: KommandoPort = fork.kommandos
	kopie.fork_verdrahten(port_fork)
	assert_bool(kopie.get(&"_kommandos") == port_fork).is_true()
	assert_bool(kopie.get(&"_kommandos") == l.a.kern.kommando_dienst()).is_false()
