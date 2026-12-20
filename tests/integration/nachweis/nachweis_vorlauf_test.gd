## Nachweis Story 027: Neun Tage Abwesenheit und Nachweis-Vorlauf (GDD nachweis.md AC-55; TR-nachweis-007, TR-nachweis-004).
## Kern und Fachsysteme sind echt ([EchterKernAufbau]); Uhr, Scheibe und Speicher sind Fakes. Der echte [Nachweis] hängt wie beim
## Host am Kern. Die Abwesenheit entsteht wie im Host: Tab verstecken, Uhr 9 Tage vor, Tab zeigen, Bilder bis keine Arbeit mehr
## offen ist. Die [FakeScheibe] des Aufbaus zählt je Messung 100 µs; ein Kontrollverlauf kostet also 100 µs gegen
## `nachweis_vorlauf_us`. Das Kontingent steuert die Klasse-B-Datei.
## Das Fenster hat drei Kontrollaufträge: E1, E2 und den Verlauf ohne alle (Eingriffs-ID 0, zuletzt). Der [NachweisVorlauf] prüft das
## Budget nur zwischen zwei Verläufen (src/kern/nachweis_vorlauf.gd:67-70), ein begonnener Verlauf läuft ganz. Fall 1: Kontingent groß,
## alle drei Verläufe sind im Vorlauf fertig. Fall 2: Kontingent 1 µs; der Verlauf von E1 läuft ganz (100 µs), dann ist das Kontingent
## verbraucht; E2 und der Verlauf ohne alle (offen: [2, 0], gelesen aus der Verwaltung) rechnen neben Live. Der Nachweis gibt die
## Ergebnisse eines Fensters erst frei, wenn alle seine Verläufe fertig sind (GDD Regel 7): Beim Übergang nach Live ist deshalb kein
## Eintrag Bereit, obwohl der Verlauf von E1 schon steht. Ein Rest braucht also mindestens zwei fällige Verläufe im Fenster.
extends GdUnitTestSuite

const SPIELER: int = 1
const VORLAUF_S: int = 86_400
const SCHRITT_S: int = 3_600
## Besitzerfaktor der Schiffskennung (wie `EchterKernAufbau.schiff_quelle`).
const SCHIFF_BESITZER_FAKTOR: int = 8_388_608
const NEUN_TAGE_S: int = 9 * 86_400
const FENSTER_MAX_S: int = 172_800
## Kontingent, das beide Verläufe des Fensters deckt.
const KONTINGENT_GROSS_US: int = 2_000_000
## Kontingent, das nach dem ersten Verlauf verbraucht ist.
const KONTINGENT_KLEIN_US: int = 1
const BILD_GRENZE: int = 200_000

var _eingaben: NachweisFertigstellen.FertigEingaben


## Ein Lauf: Kern, Nachweis und die Beobachtungen während des Öffnens.
class Lauf extends RefCounted:
	var a: EchterKernAufbau
	var nachweis: Nachweis
	var t_z: int = -1
	var eingriff: PruefErgebnis = null
	## E2: zweiter Eingriff im selben Fenster, damit das Fenster mehr als einen Kontrollauftrag hat.
	var eingriff2: PruefErgebnis = null
	## Wahr, sobald im Nachholen ein Eintrag (E1 oder E2) auf Wird gerechnet oder weiter stand (Kontrolle gestartet).
	var kontrolle_im_nachholen: bool = false
	## Beim ersten Bild in Live: Eingriffs-IDs der noch offenen Aufträge in Rechenfolge und Zahl der fertigen Verläufe des Vorlaufs.
	var live_offene_ids: Array[int] = []
	var live_vorlauf_fertige: int = -1
	## Beobachtung beim ersten Bild in Live; `live_gesehen` ist dann wahr.
	var live_gesehen: bool = false
	var live_zustand: int = -1
	var live_sicht: NachweisLesesicht = null
	var live_fertig_zahl: int = -1
	## Zahl der Bilder des Öffnens.
	var bilder: int = 0


func before_test() -> void:
	_eingaben = NachweisFertigstellen.FertigEingaben.new()


func _lauf(kontingent_us: int) -> Lauf:
	var l: Lauf = Lauf.new()
	l.a = EchterKernAufbau.bauen()
	assert_array(l.a.startfehler).is_empty()
	var kb: Dictionary = Fracht30Lauf.klasse_b_lesen()
	kb["nachweis_vorlauf_us"] = str(kontingent_us)
	assert_bool(l.a.kern.klasse_b_uebernehmen(kb)).is_true()
	l.nachweis = Nachweis.new()
	l.a.kern.nachweis_anmelden(l.nachweis)
	l.nachweis.planer_quelle_setzen(l.a.kern.kontroll_planer)
	l.nachweis.stellschrauben_setzen(l.a.befund.nachweis_stellschrauben)
	var p: PrognoseEinstellungen = l.a.befund.prognose_einstellungen
	var pm: Array[int] = [p.stufe_klein_pm, p.stufe_mittel_pm, p.stufe_gross_pm]
	l.nachweis.fenster_max_quelle_setzen(func() -> int: return FENSTER_MAX_S)
	l.nachweis.schwellen_quelle_setzen(func() -> Array[int]: return pm)
	_eingaben.messpunkte_s = p.messpunkte_s
	_eingaben.bk_min = 1
	_eingaben.erloes_grund = 1
	_eingaben.n_je_klasse = [1]
	_eingaben.kosten_tag_je_klasse = [1]
	l.nachweis.fertig_quelle_setzen(func() -> NachweisFertigstellen.FertigEingaben: return _eingaben)
	assert_bool(l.a.gruenden()).is_true()
	l.a.bestuecken()
	# Fünf Schiffe auf der Linie, damit `schiffszahl_setzen` auf 3 mindert (der Aufbau legt nur eines an).
	var schiffe: SchiffeSystem = l.a.system(&"schiffe") as SchiffeSystem
	for nr: int in range(2, 6):
		schiffe.api().schiff_anlegen(SPIELER * SCHIFF_BESITZER_FAKTOR + nr, SPIELER, EchterKernAufbau.HEIMATHAFEN, EchterKernAufbau.KLASSE_K)
	schiffe.schiffszahl_teilwirkung(SPIELER, EchterKernAufbau.LINIE, 5)
	l.a.abarbeiten()
	l.a.live(VORLAUF_S, SCHRITT_S)
	# E1: Takt der Linie auf Stufe 2 zur aktuellen Spielzeit; er eröffnet das Fenster.
	l.t_z = l.a.kern.spielzeit_s()
	var k: Kommando = Kommando.new()
	k.art = Liniennetz.ART_TAKT_SETZEN
	k.besitzer = SPIELER
	k.nutzdaten = {Liniennetz.NUTZ_LINIE: EchterKernAufbau.LINIE, Liniennetz.NUTZ_STUFE: 2, KommandoDienst.NUTZ_EINGRIFF: true}
	l.eingriff = l.a.kern.zwischenstand_ablauf().senden(k, l.t_z)
	assert_bool(l.eingriff.angenommen).is_true()
	# E2: Schiffszahl der Linie auf 3, eine Minute später, im selben Fenster.
	l.a.live(60, 60)
	var k2: Kommando = Kommando.new()
	k2.art = SchiffeSystem.ART_SCHIFFSZAHL_SETZEN
	k2.besitzer = SPIELER
	k2.nutzdaten = {SchiffeSystem.NUTZ_LINIE: EchterKernAufbau.LINIE, SchiffeSystem.NUTZ_SOLL: 3, KommandoDienst.NUTZ_EINGRIFF: true}
	l.eingriff2 = l.a.kern.zwischenstand_ablauf().senden(k2, l.a.kern.spielzeit_s())
	assert_bool(l.eingriff2.angenommen).is_true()
	return l


## Öffnen nach neun Tagen Abwesenheit: Tab verstecken, Uhr vor, Tab zeigen, Bilder bis keine Arbeit mehr offen ist. Nach jedem
## Bild wird beobachtet, in welchem Zustand Kern und Eintrag stehen.
func _oeffnen(l: Lauf) -> void:
	l.a.kern.sichtbarkeit_setzen(false)
	l.a.uhr.vorwaerts(NEUN_TAGE_S)
	l.a.kern.sichtbarkeit_setzen(true)
	while l.a.kern.arbeit_offen() and l.bilder < BILD_GRENZE:
		l.a.kern.bild()
		l.bilder += 1
		_beobachten(l)
	l.a.abarbeiten()


func _beobachten(l: Lauf) -> void:
	var z: int = l.nachweis.eintrag_zustand(l.eingriff.eingriff_id)
	var zustand: StringName = l.a.kern.zustand()
	if zustand == &"nachholen":
		var z2: int = l.nachweis.eintrag_zustand(l.eingriff2.eingriff_id)
		if z >= NachweisZustand.Wert.WIRD_GERECHNET and z2 >= NachweisZustand.Wert.WIRD_GERECHNET:
			l.kontrolle_im_nachholen = true
	elif zustand == &"live" and not l.live_gesehen:
		l.live_gesehen = true
		l.live_zustand = z
		l.live_sicht = l.nachweis.lesesicht() as NachweisLesesicht
		for auftrag: KontrollAuftrag in l.a.kern.kontroll_verwaltung().offene_in_reihenfolge():
			l.live_offene_ids.append(auftrag.eingriff_id)
		l.live_vorlauf_fertige = l.a.kern.nachweis_vorlauf().fertige()
		l.live_fertig_zahl = 0
		for id: int in [l.eingriff.eingriff_id, l.eingriff2.eingriff_id]:
			var e: NachweisEintrag = l.nachweis.eintrag_finden(id)
			if e != null and e.fertig:
				l.live_fertig_zahl += 1


## Alle Werte beider Einträge, zum Vergleich zweier Zeitpunkte oder Läufe.
func _werte(l: Lauf) -> Array:
	var alle: Array = []
	for id: int in [l.eingriff.eingriff_id, l.eingriff2.eingriff_id]:
		var e: NachweisEintrag = l.nachweis.eintrag_finden(id)
		assert_object(e).is_not_null()
		if e == null:
			return []
		alle.append([e.fertig, String(e.grund), e.ergebnis, e.se, e.sp, e.abstand, e.vergleich, e.ursache, e.beitraege.duplicate(),
				l.nachweis.eintrag_zustand(id)])
	return alle


func _fenster_sicht(sicht: NachweisLesesicht, t_z: int) -> NachweisLesesicht.FensterSicht:
	for f: NachweisLesesicht.FensterSicht in sicht.fenster:
		if f.beginn_s == t_z:
			return f
	return null


## AC-1 (und AC-3 danach): Alle Verläufe rechnen im Vorlauf (Zustand Nachholen); im ersten Bild in Live steht der Eintrag auf Bereit, die
## Lesesicht zeigt 172 800 s und kein "Wird gerechnet".
func test_ac1_kontrolle_rechnet_im_nachholen_und_ist_in_live_bereit() -> void:
	var l: Lauf = _lauf(KONTINGENT_GROSS_US)
	_oeffnen(l)
	assert_bool(l.bilder < BILD_GRENZE).is_true()
	assert_bool(l.kontrolle_im_nachholen).is_true()
	assert_bool(l.live_gesehen).is_true()
	assert_int(l.live_zustand).is_equal(NachweisZustand.Wert.BEREIT)
	assert_int(l.live_fertig_zahl).is_equal(2)
	# Alle drei Verläufe (E1, E2, ohne alle) sind im Vorlauf fertig, nichts ist offen.
	assert_int(l.live_vorlauf_fertige).is_equal(3)
	assert_array(l.live_offene_ids).is_empty()
	assert_object(l.live_sicht).is_not_null()
	if l.live_sicht == null:
		return
	var f: NachweisLesesicht.FensterSicht = _fenster_sicht(l.live_sicht, l.t_z)
	assert_object(f).is_not_null()
	if f == null:
		return
	assert_int(f.zustand).is_not_equal(NachweisZustand.Wert.WIRD_GERECHNET)
	assert_bool(f.ergebnisse_da).is_true()
	assert_int(f.laenge_s).is_equal(FENSTER_MAX_S)
	for z: NachweisLesesicht.Zeile in f.zeilen:
		assert_int(z.zustand).is_not_equal(NachweisZustand.Wert.WIRD_GERECHNET)
	var e: NachweisEintrag = l.nachweis.eintrag_finden(l.eingriff.eingriff_id)
	assert_object(e).is_not_null()
	if e != null:
		assert_str(String(e.grund)).is_equal("")
		assert_bool(e.fertig).is_true()
	# AC-3 nach AC-1: Ein zweites Öffnen ändert keinen Wert.
	_zweites_oeffnen_aendert_nichts(l)


## AC-2: Ist `nachweis_vorlauf_us` nach dem ersten Verlauf verbraucht, steht der Eintrag beim Übergang nach Live auf "Wird
## gerechnet"; der Rest rechnet neben Live und liefert dasselbe `ergebnis_BE` wie im Fall des großen Kontingents.
func test_ac2_kleines_kontingent_laesst_rest_neben_live_rechnen_mit_gleichem_ergebnis() -> void:
	var gross: Lauf = _lauf(KONTINGENT_GROSS_US)
	_oeffnen(gross)
	var klein: Lauf = _lauf(KONTINGENT_KLEIN_US)
	_oeffnen(klein)
	assert_bool(klein.bilder < BILD_GRENZE).is_true()
	assert_bool(klein.live_gesehen).is_true()
	# Im Vorlauf ist genau ein Verlauf fertig (E1, der erste in der Rechenfolge; ein begonnener Verlauf läuft ganz,
	# src/kern/nachweis_vorlauf.gd:67-70). Offen bleiben E2 und der Verlauf ohne alle (ID 0).
	assert_int(klein.live_vorlauf_fertige).is_equal(1)
	assert_array(klein.live_offene_ids).is_equal([klein.eingriff2.eingriff_id, 0])
	# Der Nachweis gibt ein Fenster erst frei, wenn alle seine Verläufe fertig sind: Beim Übergang ist kein Eintrag Bereit und
	# keiner fertig, obwohl der Verlauf von E1 schon steht (GDD Regel 7, keine Teilergebnisse).
	assert_int(klein.live_zustand).is_equal(NachweisZustand.Wert.WIRD_GERECHNET)
	assert_int(klein.live_fertig_zahl).is_equal(0)
	assert_object(klein.live_sicht).is_not_null()
	if klein.live_sicht != null:
		var f: NachweisLesesicht.FensterSicht = _fenster_sicht(klein.live_sicht, klein.t_z)
		assert_object(f).is_not_null()
		if f != null:
			assert_int(f.zustand).is_equal(NachweisZustand.Wert.WIRD_GERECHNET)
			assert_bool(f.ergebnisse_da).is_false()
	# Neben Live fertig geworden: Bereit mit demselben Ergebnis wie im großen Fall.
	assert_int(klein.nachweis.eintrag_zustand(klein.eingriff.eingriff_id)).is_equal(NachweisZustand.Wert.BEREIT)
	for id: int in [klein.eingriff.eingriff_id, klein.eingriff2.eingriff_id]:
		assert_bool((klein.nachweis.eintrag_finden(id) as NachweisEintrag).fertig).is_true()
	var werte_klein: Array = _werte(klein)
	var werte_gross: Array = _werte(gross)
	assert_int(werte_klein.size()).is_equal(2)
	if werte_klein.size() == 2 and werte_gross.size() == 2:
		assert_int((werte_klein[0] as Array)[2] as int).is_equal((werte_gross[0] as Array)[2] as int)
		assert_int((werte_klein[1] as Array)[2] as int).is_equal((werte_gross[1] as Array)[2] as int)
	assert_array(werte_klein).is_equal(werte_gross)


## Zweites Öffnen nach [method _oeffnen]: weitere neun Tage Abwesenheit; prüft, dass kein Wert des Eintrags und keine Zahl der
## Fenster sich ändert und dass das Nachholen endet.
func _zweites_oeffnen_aendert_nichts(l: Lauf) -> void:
	var davor: Array = _werte(l)
	var fenster_davor: int = l.nachweis.fenster_anzahl()
	l.a.kern.sichtbarkeit_setzen(false)
	l.a.uhr.vorwaerts(NEUN_TAGE_S)
	l.a.kern.sichtbarkeit_setzen(true)
	var n: int = 0
	while l.a.kern.arbeit_offen() and n < BILD_GRENZE:
		l.a.kern.bild()
		n += 1
	l.a.abarbeiten()
	assert_int(n).is_less(BILD_GRENZE)
	assert_int(l.nachweis.fenster_anzahl()).is_equal(fenster_davor)
	assert_array(_werte(l)).is_equal(davor)


## AC-3 nach AC-2: Ein zweites Öffnen ändert keinen Wert des Eintrags, auch wenn der Rest neben Live gerechnet wurde.
func test_ac3_zweites_oeffnen_nach_rest_neben_live_aendert_keinen_wert() -> void:
	var l: Lauf = _lauf(KONTINGENT_KLEIN_US)
	_oeffnen(l)
	assert_int(l.live_zustand).is_equal(NachweisZustand.Wert.WIRD_GERECHNET)
	_zweites_oeffnen_aendert_nichts(l)
