## Lagen für das Hafen-Panel (Story 016): Engpass AC-25 als Lage von AC-41, Fracht AC-65 (Hafen 2) und AC-66 (Fuß an
## Hafen 3 vor und nach 00:00 Weltzeit). Die Texte sind eine Kopie von `assets/data/darstellung/hafen_panel.json`, damit
## Unit-Tests ohne Datei-I/O laufen. Werte stammen aus den GIVEN-Teilen der ACs; T ist der Beginn der Lage.
extends RefCounted

## Beginn der Lage in Weltsekunden (T in Engpass AC-25).
const T: int = 100000
## Regelwert `stau_dauer_s` von Engpass (Alterssicherung 6 h).
const STAU_DAUER_S: int = 21600
## Grenze der Umsteiger in TEU (Engpass AC-41: „von 600 TEU“).
const GRENZE_B: int = 600
## Weltsekunden eines Tages.
const TAG_S: int = 86400

## Kopie der Wertedatei `hafen_panel.json`.
const TEXTE: Dictionary = {
	"titel_zusatz": "{hafen} · {zusatz}",
	"grund_kai": "Kai",
	"grund_umstieg": "Umstieg",
	"gruende_beide": "{erster} und {zweiter}",
	"kais": "Kais: {kais}, belegt {belegt}",
	"kai_last": "Kai-Last {prozent} %",
	"ruhig": "Für ruhigen Betrieb: {kais} Kais",
	"warten_eins": "Warten auf Kai: 1 Schiff",
	"warten_viele": "Warten auf Kai: {n} Schiffe",
	"schiff": "{klasse} · {linie}",
	"vorgehend": " · wartet seit mindestens {stunden} h, geht vor",
	"stau": "Stau seit {stunden} h",
	"stau_kurz": "Stau seit unter 1 h",
	"umsteiger": "Eigene Umsteiger hier: {teu} von {grenze} TEU",
	"umsteiger_gebremst": "Umsteiger gebremst: {teu} von {grenze} TEU",
	"gesamt": "Wartend {teu} TEU",
	"teil_eigen": "eigen {teu}",
	"teil_welt": "Welt {teu}",
	"teil_fremd": "fremd {teu}",
	"ziel": "{ziel}: {teu} TEU · {weg}",
	"ueber": "über {linie}",
	"kein_weg": "kein Weg",
	"schiff_eintrag": "{klasse} · {zustand}, {teu} von {kap} TEU ›",
	"schiff_eintrag_frei": "{klasse} · {zustand} ›",
	"schiff_am_kai": "Am Kai",
	"schiff_wartet_kai": "Wartet auf Kai",
	"schiff_wartet_abfahrt": "Wartet auf Abfahrt",
	"schiff_frei": "Frei auf Reede",
	"aufteilung": "{zustand}: {n}",
	"frei_klasse": "davon {klasse}: {n}",
	"rest": "{n} weitere Ziele: {teu} TEU",
	"rest_eins": "1 weiteres Ziel: {teu} TEU",
	"fuss": "Heute abgeliefert: {teu} TEU",
	"linie": "{linie} ›",
	"linie_lage": "{linie} · {lage} ›",
	"masse": {"eintrag_h": 60, "liste_max_h": 150, "zieh_ab": 12},
}


## Texte aus [constant TEXTE].
static func texte() -> HafenPanel.Texte:
	return HafenPanel.Texte.aus_dict(TEXTE)


## Farben und Größen wie `assets/data/darstellung/ergebniskarte.json`, ohne Datei-I/O.
static func werte() -> ErgebniskarteWerte:
	return ErgebniskarteWerte.aus_text(JSON.stringify({"grund": "#184C58", "schrift": "#ECE4D4",
			"schrift_leise": "#C8C0B0", "schrift_auf_pille": "#0C3440", "radius": 12, "rand": 16, "abstand": 8,
			"spalt": 8, "pille_umriss": 2, "pille_innen": 10, "pille_hoehe": 24, "pille_klein_hoehe": 20,
			"pille_breite": 128, "groesse_satz": 16, "groesse_pille": 14, "groesse_klein": 13, "rest_strich": 1.5,
			"rest_an": 3, "rest_aus": 3}))


## Engpass AC-25: Hafen 3, jetzt T + 32400, 1 Kai belegt, S1 (Z, seit T, geht vor) und S2 (Y), Stau seit T, w 780,
## Bremse, `kai_last_pm` 178, `kais_noetig` 1, Gründe Kai vor Umstieg.
static func ac25() -> HafenPanel.Daten:
	var d: HafenPanel.Daten = HafenPanel.Daten.new()
	d.hafen = "Hafen 3"
	d.gruende = [HafenPanel.Grund.KAI, HafenPanel.Grund.UMSTIEG]
	d.kais = 1
	d.belegt = 1
	d.eigene_linie = true
	d.kai_last_pm = 178
	d.kais_noetig = 1
	d.warteschlange = [_schiff("Feeder", "Linie Z", true), _schiff("Feeder", "Linie Y", false)]
	d.stau_dauer_s = STAU_DAUER_S
	d.stau = true
	d.stau_seit = T
	d.jetzt = T + 32400
	d.wartend_b = 780
	d.grenze_b = GRENZE_B
	d.bremse_greift = true
	return d


## Fracht AC-65: Hafen 2 mit eigen 124, Welt 236, fremd 45 (gesamt 405 laut Lesesicht) und 6 Zielen, eines ohne Weg.
static func ac65() -> HafenPanel.Daten:
	var d: HafenPanel.Daten = HafenPanel.Daten.new()
	d.hafen = "Hafen 2"
	d.kais = 2
	d.wartend_eigen = 124
	d.wartend_welt = 236
	d.wartend_fremd = 45
	d.wartend_gesamt = 405
	d.ziele = [_ziel("Hafen 5", 40, "L4"), _ziel("Hafen 1", 120, "L1"), _ziel("Hafen 7", 15, "L2"),
			_ziel("Hafen 4", 95, ""), _ziel("Hafen 6", 70, "L3"), _ziel("Hafen 8", 65, "L1")]
	return d


## Fracht AC-66: Fuß an Hafen 3; [param nach] wählt 00:01:30 des zweiten Tages (120 TEU) statt 23:59:30 des ersten
## (30 TEU). Die Tagesgrenze liegt in der Lesesicht von Fracht; hier steht ihr Ergebnis.
static func ac66(nach: bool) -> HafenPanel.Daten:
	var d: HafenPanel.Daten = HafenPanel.Daten.new()
	d.hafen = "Hafen 3"
	d.kais = 1
	d.jetzt = TAG_S + 90 if nach else TAG_S - 30
	d.abgeliefert_heute = 120 if nach else 30
	return d


static func _schiff(klasse: String, linie: String, vorgehend: bool) -> HafenPanel.WarteSchiff:
	var s: HafenPanel.WarteSchiff = HafenPanel.WarteSchiff.new()
	s.klasse = klasse
	s.linie = linie
	s.vorgehend = vorgehend
	return s


static func _ziel(name: String, teu: int, linie: String) -> HafenPanel.Ziel:
	var z: HafenPanel.Ziel = HafenPanel.Ziel.new()
	z.name = name
	z.teu = teu
	z.linie = linie
	return z


## Zwei eigene Linien am Hafen: Nord (Kennung 7, hinkt) und Süd (Kennung 9, ohne Lagewort).
static func mit_linien() -> HafenPanel.Daten:
	var d: HafenPanel.Daten = HafenPanel.Daten.new()
	d.hafen = "Rotterdam"
	for w: Array in [[7, "Nord", "hinkt"], [9, "Süd", ""]]:
		var l: HafenPanel.LinienEintrag = HafenPanel.LinienEintrag.new()
		l.id = w[0]
		l.linie = w[1]
		l.lage = w[2]
		d.linien.append(l)
	return d


## Wie [method mit_linien], dazu drei eigene Schiffe am Hafen: am Kai (Kennung 31), auf einen Kai wartend (32), frei (33).
static func mit_schiffen() -> HafenPanel.Daten:
	var d: HafenPanel.Daten = mit_linien()
	for w: Array in [[31, HafenPanel.SchiffLage.AM_KAI, 180], [32, HafenPanel.SchiffLage.WARTET_AUF_KAI, 0],
			[33, HafenPanel.SchiffLage.FREI, 0]]:
		var s: HafenPanel.SchiffEintrag = HafenPanel.SchiffEintrag.new()
		s.id = w[0]
		s.klasse = "Feeder"
		s.lage = w[1]
		s.ladung_teu = w[2]
		s.kapazitaet_teu = 300
		d.schiffe.append(s)
	return d
