## S4 im echten Kern (KI Story 007, AC-40): die `quelle` des ersten gekauften Stammobjekts der KI.
## Integrationstest, weil er Regeldaten-Dateien liest und den echten Kern baut.
extends GdUnitTestSuite

const Szenarien := preload("res://tests/fixtures/ki-reederei/ki_szenarien.gd")

const KI: int = 2
## `besitzer · 2^23 + laufnummer` mit Laufnummer 2 (0: Startlinie, 1: Startschiff).
const ERSTE_QUELLE: int = 20_971_522


# AC-40: KI-Kette, die KI kauft bei +3600 ihr erstes Stammobjekt (Schiff) mit der `quelle` 20 971 522.
func test_ac40_erstes_stammobjekt_hat_quelle_20971522() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_kette()
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	assert_array(l.a.startfehler).is_empty()
	var ki: KiReederei = l.a.system(&"ki") as KiReederei
	ki.kommando_port_setzen(l.a.kern.kommando_dienst())
	var aufrufe: Array = []
	ki.aufruf_beobachter = func(b: int, name: StringName, _a: Array) -> void: aufrufe.append([b, name])
	Szenarien.laufen(l, s, 3600)
	assert_array(aufrufe).is_equal([[KI, &"kauf_vorpruefen"], [KI, &"kommando_pruefen"]])
	assert_int(ki.fehlerzaehler()).is_equal(0)
	var schiffe: SchiffeLesesicht = l.a.kern.lesesicht_register().sicht(&"schiffe") as SchiffeLesesicht
	var quellen: Array[int] = []
	for sicht: SchiffeLesesicht.SchiffSicht in schiffe.schiffe():
		if sicht.besitzer == KI:
			quellen.append(sicht.quelle)
	assert_bool(quellen.has(ERSTE_QUELLE)).is_true()
	var kauf: Array[LogEintrag] = []
	for e: LogEintrag in l.a.kern.lesesicht_register().log_lesen(0, 100):
		if e.art == &"schiff_kaufen" and e.besitzer == KI:
			kauf.append(e)
	assert_int(kauf.size()).is_equal(1)
	assert_int(kauf[0].zeit - l.s0).is_equal(3600)
	assert_int(kauf[0].eingriff_id).is_equal(0)


# AC-40: Die Nutzdaten des Eintrags im Kommando-Log des Kerns tragen die vorgemerkte `quelle` (Schlüssel `neue_quellen`);
# die Lesesicht blendet sie nach ADR-0005 §7 Nachtrag 2026-12-15 aus. Der Kern bietet keinen öffentlichen Zugriff auf das
# Log, der Test liest darum das Feld `_log` des Kerns.
func test_ac40_kommando_log_traegt_die_quelle() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_kette()
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	var ki: KiReederei = l.a.system(&"ki") as KiReederei
	ki.kommando_port_setzen(l.a.kern.kommando_dienst())
	Szenarien.laufen(l, s, 3600)
	var log: KommandoLog = l.a.kern.get(&"_log") as KommandoLog
	var gefunden: Array = []
	for i: int in log.groesse():
		var k: Kommando = log.eintrag(i)
		if k.art == &"schiff_kaufen" and k.besitzer == KI:
			gefunden = k.nutzdaten.get(KommandoDienst.NUTZ_NEUE_QUELLEN, [])
	assert_array(gefunden).is_equal([ERSTE_QUELLE])


# AC-40: `region_erschliessen` vergibt keine `quelle` (kein `stammobjekte_neu`, keine `neue_quellen`).
func test_ac40_region_erschliessen_vergibt_keine_quelle() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_lauf()
	s.aufkommen = 0
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	var ki: KiReederei = l.a.system(&"ki") as KiReederei
	ki.kommando_port_setzen(l.a.kern.kommando_dienst())
	Szenarien.laufen(l, s, 3600)
	var log: KommandoLog = l.a.kern.get(&"_log") as KommandoLog
	var n: int = 0
	for i: int in log.groesse():
		var k: Kommando = log.eintrag(i)
		if k.art == &"region_erschliessen" and k.besitzer == KI:
			n += 1
			assert_bool(k.nutzdaten.has(KommandoDienst.NUTZ_NEUE_QUELLEN)).is_false()
	assert_int(n).is_equal(1)
