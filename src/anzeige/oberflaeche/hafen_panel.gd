## Hafen-Panel (Entscheidungs-Oberfläche Story 016; GDD Regel 8, Zeile „Hafen-Panel“; Engpass und Grundsätze, UI
## Requirements „Kai ansehen“ und AC-41; Fracht und Nachfrage, UI Requirements „Hafen-Panel“ und AC-65, AC-66; UX-Spec
## `panels.md`, Wireframe „Hafen-Panel“). Titel und Lesezeilen des Panels: Titel mit Engpass-Zusatz, Abschnitt Kai,
## Kopf der wartenden Fracht mit Balken in drei Stufen, Ziele und Fuß.
##
## Das Panel liest nur über einen injizierten Leser `Callable(snapshot: Snapshot) -> HafenPanel.Daten`, der die Werte
## aus den Lesesichten von Engpass und Fracht in [Daten] überträgt; ein Snapshot je Bild ([method aktualisieren]). Es
## rechnet keine Fachwerte: Schwellen, Bremse, Alterssicherung, Reihenfolge der Gründe, Gesamtmenge, Aufteilung und die
## Tagesgrenze der abgelieferten TEU kommen fertig aus [Daten]. Das Panel formatiert und rundet nur nach den UI
## Requirements der Fachsysteme (`rund_div`, Mengen auf 10 TEU) und ordnet die Ziele für die Anzeige.
## Wortlaute kommen aus [Texte] (Datei `assets/data/darstellung/hafen_panel.json`), Farben und Größen aus
## [ErgebniskarteWerte]. Keine Animation, kein `_process`, kein Ton.
##
## Knotennamen für Oberfläche und Tests: `Titel`, `KaiZeile`, `LastZeile`, `RuhigZeile`, `WartenZeile`, `Schiff0` …
## `SchiffN`, `StauZeile`, `UmsteigerZeile`, `Gesamt`, `Balken`, `Teile` mit `Eigen`, `Welt`, `Fremd`, `Ziel0` …
## `Ziel3` (je mit `Zeichen` und `Text`), `ZielRest`, `Zustand0` … `Zustand3` (Index in [enum SchiffLage]), `FreiKlasse0` …
## `FreiKlasseN`, `Fuss`, `Linien` mit `Eintraege` und darin `Linie0` … `LinieN` und
## `SchiffEintrag0` … `SchiffEintragN`.
## Entfällt eine Zeile, fehlt ihr Knoten.
##
## „Schiffe je Zustand“ (Schiffe und Reisen AC-57, UI Requirements „je Hafen“; UX-Spec `panels.md`, UR5 und UR7) zählt die
## Einträge der Schiffsliste darunter und steht direkt vor der Fußzeile, die freien Schiffe zusätzlich je Klasse. Zeilen mit
## Wert 0 entfallen.
##
## „Linien je Hafen“ (GDD Regel 8; UX-Spec `panels.md`, Linien-Eintrag) ist die Liste unter den Lesezeilen: je eigener
## Linie ein Knopf mit Name und Lage, ein Tipp meldet [signal linie_gewaehlt]. Darunter
## folgt je eigenem Schiff am Hafen ein Knopf mit Klasse, Zustand und Ladung (Schiffe und Reisen AC-54); ein Tipp meldet
## [signal schiff_gewaehlt]. Passt die Liste nicht, scrollt sie in sich.
class_name HafenPanel
extends VBoxContainer

## Tipp auf den Eintrag der Linie [param linie_id] in „Linien je Hafen“.
signal linie_gewaehlt(linie_id: int)
## Tipp auf den Eintrag des Schiffs [param schiff_id].
signal schiff_gewaehlt(schiff_id: int)

## Grund eines Engpasses (Engpass und Grundsätze, UI Requirements „Engpass, Gründe“).
enum Grund {
	## Kai-Engpass.
	KAI,
	## Umstieg-Engpass.
	UMSTIEG,
}

## Lage eines Schiffs am Hafen (Schiffe und Reisen, UI Requirements „je Hafen“).
enum SchiffLage {
	## Am Kai.
	AM_KAI,
	## Wartet auf einen Kai.
	WARTET_AUF_KAI,
	## Wartet auf die Abfahrt.
	WARTET_AUF_ABFAHRT,
	## Unzugeteilt auf Reede; ohne Ladung.
	FREI,
}

## Textschlüssel je [enum SchiffLage].
const SCHIFF_LAGE_TEXT: Dictionary[SchiffLage, String] = {
	SchiffLage.AM_KAI: "schiff_am_kai",
	SchiffLage.WARTET_AUF_KAI: "schiff_wartet_kai",
	SchiffLage.WARTET_AUF_ABFAHRT: "schiff_wartet_abfahrt",
	SchiffLage.FREI: "schiff_frei",
}

## Höchstzahl der Zielzeilen vor der Restzeile (Fracht und Nachfrage, UI Requirements „Hafen-Panel, Ziele“).
const ZIELE_MAX: int = 4
## Teiler der Kai-Last von Promille auf Prozent (Engpass UI Requirements: `rund_div(kai_last_pm, 10)`).
const PROMILLE_JE_PROZENT: int = 10
## Sekunden je Stunde für Stau- und Alterssicherungsdauer (Engpass UI Requirements: `rund_div(…, 3600)`).
const SEKUNDEN_JE_STUNDE: int = 3600
## Rundungsschritt aller Mengen in TEU (Fracht UI Requirements: `rund_div(x, 10) · 10`).
const TEU_SCHRITT: int = 10


## Ein wartendes Schiff der Warteschlange in aktueller Reihenfolge (Engpass `warteschlange`, `vorgehend`).
class WarteSchiff extends RefCounted:
	## Kennung des Schiffs (`quelle`); 0 heißt unbekannt.
	var schiff_id: int = 0
	## Klasse des Schiffs als Anzeigetext (Wortlaut von Schiffe und Reisen).
	var klasse: String = ""
	## Linie des Schiffs als Anzeigetext.
	var linie: String = ""
	## Alterssicherung greift: das Schiff geht vor (Engpass `vorgehend`).
	var vorgehend: bool = false


## Ein Ziel der wartenden Fracht (Fracht `wartend_je_ziel`, erste Linie aus dem Wegplan).
class Ziel extends RefCounted:
	## Name des Zielhafens.
	var name: String = ""
	## Wartende TEU nach diesem Ziel, ungerundet.
	var teu: int = 0
	## Name der ersten Linie des Wegs; leer heißt „kein Weg“ im eigenen Netz.
	var linie: String = ""


## Eine eigene Linie, die den Hafen anläuft (Liniennetz `linien_je_hafen`).
class LinienEintrag extends RefCounted:
	## Kennung der Linie (`quelle`).
	var id: int = 0
	## Name der Linie.
	var linie: String = ""
	## Lage als Wort; leer lässt den Zusatz entfallen.
	var lage: String = ""


## Ein eigenes Schiff, das am Hafen liegt (Lesesicht `schiffe`).
class SchiffEintrag extends RefCounted:
	## Kennung des Schiffs (`quelle`).
	var id: int = 0
	## Klasse des Schiffs als Anzeigetext.
	var klasse: String = ""
	## Lage am Hafen.
	var lage: SchiffLage = SchiffLage.AM_KAI
	## Ladung in TEU.
	var ladung_teu: int = 0
	## Kapazität der Klasse in TEU.
	var kapazitaet_teu: int = 0


## Werte eines Bildes aus den Lesesichten. Alle Fachwerte stehen hier fertig; das Panel leitet keine ab.
class Daten extends RefCounted:
	## Name des Hafens für den Titel.
	var hafen: String = ""
	## Engpass-Gründe, der schwerere zuerst; leer heißt kein Engpass, kein Titelzusatz.
	var gruende: Array[Grund] = []
	## Zahl der Kais.
	var kais: int = 0
	## Belegte Kais.
	var belegt: int = 0
	## Mindestens eine eigene Linie läuft den Hafen an; sonst entfällt die Zeile Kai-Last.
	var eigene_linie: bool = false
	## Kai-Last in Promille.
	var kai_last_pm: int = 0
	## Nötige Kais für ruhigen Betrieb; ≤ [member kais] lässt die Zeile entfallen.
	var kais_noetig: int = 0
	## Warteschlange am Kai in aktueller Reihenfolge.
	var warteschlange: Array[WarteSchiff] = []
	## Dauer der Alterssicherung in Sekunden (Regelwert `stau_dauer_s` von Engpass).
	var stau_dauer_s: int = 0
	## Es besteht ein Stau; sonst entfällt die Zeile „Stau seit“.
	var stau: bool = false
	## Beginn des Staus in Weltsekunden.
	var stau_seit: int = 0
	## Weltzeit des Snapshots in Sekunden.
	var jetzt: int = 0
	## Wartende eigene Umsteiger am Hafen in TEU; 0 lässt die Zeile entfallen.
	var wartend_b: int = 0
	## Grenze der Umsteiger in TEU.
	var grenze_b: int = 0
	## Die Bremse greift (ab der Grenze).
	var bremse_greift: bool = false
	## Wartende TEU gesamt (Fracht `wartend_gesamt`).
	var wartend_gesamt: int = 0
	## Wartende TEU des Spielers.
	var wartend_eigen: int = 0
	## Wartende Welt-Ladung in TEU.
	var wartend_welt: int = 0
	## Wartende TEU fremder Besitzer.
	var wartend_fremd: int = 0
	## Ziele der wartenden Fracht in beliebiger Reihenfolge.
	var ziele: Array[Ziel] = []
	## Heute (ab 00:00 Weltzeit) abgelieferte eigene TEU (Fracht `abgeliefert_heute`).
	var abgeliefert_heute: int = 0
	## Eigene Linien des Hafens in der Reihenfolge der Lesesicht.
	var linien: Array[LinienEintrag] = []
	## Eigene Schiffe am Hafen in der Reihenfolge der Lesesicht.
	var schiffe: Array[SchiffEintrag] = []


## Wortlaute der Fachsysteme Engpass und Fracht für das Panel. Platzhalter in geschweiften Klammern.
class Texte extends RefCounted:
	## Pflichtschlüssel der Wertedatei.
	const SCHLUESSEL: Array[String] = ["titel_zusatz", "grund_kai", "grund_umstieg", "gruende_beide", "kais",
			"kai_last", "ruhig", "warten_eins", "warten_viele", "schiff", "vorgehend", "stau", "stau_kurz",
			"umsteiger", "umsteiger_gebremst", "gesamt", "teil_eigen", "teil_welt", "teil_fremd", "ziel", "ueber",
			"kein_weg", "rest", "rest_eins", "fuss", "linie", "linie_lage",
			"schiff_eintrag", "schiff_eintrag_frei", "schiff_am_kai", "schiff_wartet_kai", "schiff_wartet_abfahrt",
			"schiff_frei", "aufteilung", "frei_klasse"]
	## Pflichtfelder des Blocks `masse`, Zahlen in dp größer 0.
	const MASSE: Array[String] = ["eintrag_h", "liste_max_h", "zieh_ab"]
	## Texte je Schlüssel.
	var t: Dictionary[String, String] = {}
	## Höhe eines Eintrags der Liste in dp (UX-Spec `panels.md`: 60).
	var eintrag_h: float = 0.0
	## Größte Höhe der Liste in dp; darüber scrollt sie. Kein Vielfaches des Eintrags: Der angeschnittene Eintrag
	## zeigt, dass mehr kommt (GDD Edge Cases).
	var liste_max_h: float = 0.0
	## Weg des Fingers in dp, ab dem die Liste scrollt statt den Eintrag zu tippen.
	var zieh_ab: float = 0.0

	## Liest die Texte aus JSON; `null` bei fehlendem Schlüssel oder ungültigem Inhalt.
	static func aus_text(roh: String) -> Texte:
		var daten: Variant = JSON.parse_string(roh)
		if not daten is Dictionary:
			return null
		return aus_dict(daten as Dictionary)

	## Liest die Texte aus einem Dictionary; `null` bei fehlendem oder nicht-textlichem Schlüssel oder ungültigem Maß.
	static func aus_dict(d: Dictionary) -> Texte:
		var texte: Texte = Texte.new()
		for s: String in SCHLUESSEL:
			if not d.get(s) is String:
				return null
			texte.t[s] = d[s]
		var masse: Variant = d.get("masse")
		if not masse is Dictionary:
			return null
		for feld: String in MASSE:
			var wert: Variant = (masse as Dictionary).get(feld)
			if not (wert is float or wert is int) or float(wert) <= 0.0:
				return null
			texte.set(feld, float(wert))
		return texte

	## Setzt die Werte in den Text des Schlüssels [param s] ein.
	func f(s: String, werte: Dictionary = {}) -> String:
		return t[s].format(werte)


var _werte: ErgebniskarteWerte
var _texte: Texte
var _leser: Callable
var _snapshot_id: int = -1
var _liste: ScrollContainer = null
# Abgleich der Lesezeilen zwischen Titel und „Linien je Hafen“; sie scrollen für sich (PN-3).
var _ab: KnotenAbgleich = null


## [param werte]: Farben und Größen; [param texte]: Wortlaute; [param leser]: `Callable(Snapshot) -> Daten`.
func _init(werte: ErgebniskarteWerte, texte: Texte, leser: Callable = Callable()) -> void:
	_werte = werte
	_texte = texte
	_leser = leser
	name = "HafenPanel"
	add_theme_constant_override(&"separation", werte.spalt)


## Liest das Bild [param snapshot] über den Leser und zeigt es; bei unveränderter Snapshot-ID nichts.
func aktualisieren(snapshot: Snapshot) -> void:
	if snapshot == null or snapshot.snapshot_id == _snapshot_id or not _leser.is_valid():
		return
	_snapshot_id = snapshot.snapshot_id
	zeigen(_leser.call(snapshot) as Daten)


## Zeigt Titel, Lesezeilen und Linien-Liste aus [param d]. Bestehende Knoten bleiben: Ein Tipp dauert mehrere Bilder, und
## neue Lesezeilen würden die Scrollstelle verschieben.
func zeigen(d: Daten) -> void:
	var aussen := KnotenAbgleich.new(self)
	_label(aussen, "Titel", _titel(d), _werte.groesse_satz, _werte.schrift)
	_ab = KnotenAbgleich.new(aussen.rolle(_werte.spalt).inhalt())
	# Reihenfolge nach UX `panels.md`, Information Hierarchy (UR7): Fracht und Ziele vor Kai, Warteschlange, Umsteigern.
	_fracht(d)
	_kai(d)
	_aufteilung(d)
	_zeile("Fuss", _texte.f("fuss", {"teu": teu_runden(d.abgeliefert_heute)}), _werte.groesse_klein,
			_werte.schrift_leise)
	_ab.fertig()
	_linien(d)


## `rund_div` für nicht negative Werte: dividiert und rundet Halbe auf (Formel rund_div, Simulationskern).
static func rund_div(p: int, d: int) -> int:
	return (p + d / 2) / d


## Menge in TEU auf 10 gerundet (Fracht UI Requirements: `rund_div(x, 10) · 10`).
static func teu_runden(teu: int) -> int:
	return rund_div(teu, TEU_SCHRITT) * TEU_SCHRITT


## Ziele für die Anzeige: nach Menge absteigend, bei gleicher Menge in Lesereihenfolge.
static func ziele_ordnen(ziele: Array[Ziel]) -> Array[Ziel]:
	var index: Array[int] = []
	for i: int in ziele.size():
		index.append(i)
	index.sort_custom(func(a: int, b: int) -> bool:
		return ziele[a].teu > ziele[b].teu or (ziele[a].teu == ziele[b].teu and a < b))
	var r: Array[Ziel] = []
	for i: int in index:
		r.append(ziele[i])
	return r


func _titel(d: Daten) -> String:
	if d.gruende.is_empty():
		return d.hafen
	return _texte.f("titel_zusatz", {"hafen": d.hafen, "zusatz": gruende_text(d.gruende, _texte)})


## Die Gründe eines Engpasses als Wort, der erste zuerst („Kai und Umstieg“); leer ohne Grund.
static func gruende_text(gruende: Array[Grund], texte: Texte) -> String:
	var namen: Array[String] = []
	for g: Grund in gruende:
		namen.append(texte.f("grund_kai" if g == Grund.KAI else "grund_umstieg"))
	if namen.size() > 1:
		return texte.f("gruende_beide", {"erster": namen[0], "zweiter": namen[1]})
	return namen[0] if namen.size() == 1 else ""


## „Stau seit N h“ zum Stand [param d]; leer ohne Stau.
static func stau_text(d: Daten, texte: Texte) -> String:
	if not d.stau:
		return ""
	var dauer_s: int = d.jetzt - d.stau_seit
	if dauer_s < SEKUNDEN_JE_STUNDE:
		return texte.f("stau_kurz")
	return texte.f("stau", {"stunden": rund_div(dauer_s, SEKUNDEN_JE_STUNDE)})


## „Eigene Umsteiger hier: …“ beziehungsweise „Umsteiger gebremst: …“ zum Stand [param d]; leer ohne eigene Umsteiger.
static func umsteiger_text(d: Daten, texte: Texte) -> String:
	if d.wartend_b <= 0:
		return ""
	return texte.f("umsteiger_gebremst" if d.bremse_greift else "umsteiger", {"teu": d.wartend_b, "grenze": d.grenze_b})


func _kai(d: Daten) -> void:
	_lese("KaiZeile", _texte.f("kais", {"kais": d.kais, "belegt": d.belegt}))
	if d.eigene_linie:
		_lese("LastZeile", _texte.f("kai_last", {"prozent": rund_div(d.kai_last_pm, PROMILLE_JE_PROZENT)}))
	if d.kais_noetig > d.kais:
		_lese("RuhigZeile", _texte.f("ruhig", {"kais": d.kais_noetig}))
	if not d.warteschlange.is_empty():
		var n: int = d.warteschlange.size()
		_lese("WartenZeile", _texte.f("warten_eins" if n == 1 else "warten_viele", {"n": n}))
		for i: int in n:
			var s: WarteSchiff = d.warteschlange[i]
			var text: String = s.klasse + s.linie
			if not s.klasse.is_empty() and not s.linie.is_empty():
				text = _texte.f("schiff", {"klasse": s.klasse, "linie": s.linie})
			if text.is_empty():
				continue
			if s.vorgehend:
				text += _texte.f("vorgehend", {"stunden": rund_div(d.stau_dauer_s, SEKUNDEN_JE_STUNDE)})
			_zeile("Schiff%d" % i, text, _werte.groesse_klein, _werte.schrift_leise)
	if d.stau:
		_lese("StauZeile", stau_text(d, _texte))
	if d.wartend_b > 0:
		_lese("UmsteigerZeile", umsteiger_text(d, _texte))


func _fracht(d: Daten) -> void:
	_lese("Gesamt", _texte.f("gesamt", {"teu": teu_runden(d.wartend_gesamt)}))
	var balken: _Balken = _ab.eigener("Balken", func() -> Node: return _Balken.new(_werte)) as _Balken
	balken.zeigen([d.wartend_eigen, d.wartend_welt, d.wartend_fremd])
	var reihe: BoxContainer = _ab.kasten("Teile", false)
	reihe.add_theme_constant_override(&"separation", _werte.rand)
	var teile := KnotenAbgleich.new(reihe)
	for paar: Array in [["Eigen", "teil_eigen", d.wartend_eigen], ["Welt", "teil_welt", d.wartend_welt],
			["Fremd", "teil_fremd", d.wartend_fremd]]:
		# In der HBox hat ein Label mit Autowrap keine Mindestbreite und bräche Zeichen für Zeichen um: jedes Teil
		# bekommt einen gleichen Anteil der Breite.
		var teil: Label = _label(teile, paar[0], _texte.f(paar[1], {"teu": teu_runden(paar[2])}), _werte.groesse_klein,
				_werte.schrift_leise)
		teil.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var geordnet: Array[Ziel] = ziele_ordnen(d.ziele)
	for i: int in mini(geordnet.size(), ZIELE_MAX):
		_ziel_zeile(i, geordnet[i])
	if geordnet.size() > ZIELE_MAX:
		var rest_teu: int = 0
		for i: int in range(ZIELE_MAX, geordnet.size()):
			rest_teu += geordnet[i].teu
		var rest_n: int = geordnet.size() - ZIELE_MAX
		_lese("ZielRest", _texte.f("rest_eins" if rest_n == 1 else "rest", {"n": rest_n, "teu": teu_runden(rest_teu)}))


# Schiffe je Zustand in der Reihenfolge von [enum SchiffLage], danach die freien je Klasse in Reihenfolge der Schiffsliste.
func _aufteilung(d: Daten) -> void:
	var je_lage: Dictionary[SchiffLage, int] = {}
	var frei_je_klasse: Dictionary[String, int] = {}
	for s: SchiffEintrag in d.schiffe:
		je_lage[s.lage] = je_lage.get(s.lage, 0) + 1
		if s.lage == SchiffLage.FREI:
			frei_je_klasse[s.klasse] = frei_je_klasse.get(s.klasse, 0) + 1
	for lage: SchiffLage in SCHIFF_LAGE_TEXT:
		if je_lage.has(lage):
			_lese("Zustand%d" % lage, _texte.f("aufteilung", {"zustand": _texte.f(SCHIFF_LAGE_TEXT[lage]),
					"n": je_lage[lage]}))
	var i: int = 0
	for klasse: String in frei_je_klasse:
		_zeile("FreiKlasse%d" % i, _texte.f("frei_klasse", {"klasse": klasse, "n": frei_je_klasse[klasse]}),
				_werte.groesse_klein, _werte.schrift_leise)
		i += 1


func _ziel_zeile(i: int, z: Ziel) -> void:
	var zeile: BoxContainer = _ab.kasten("Ziel%d" % i, false)
	zeile.add_theme_constant_override(&"separation", _werte.abstand)
	var ab := KnotenAbgleich.new(zeile)
	var zeichen: _Zeichen = ab.eigener("Zeichen", func() -> Node: return _Zeichen.new(_werte)) as _Zeichen
	zeichen.zeigen(not z.linie.is_empty())
	var weg: String = _texte.f("kein_weg") if z.linie.is_empty() else _texte.f("ueber", {"linie": z.linie})
	var text: Label = _label(ab, "Text", _texte.f("ziel", {"ziel": z.name, "teu": teu_runden(z.teu), "weg": weg}),
			_werte.groesse_satz, _werte.schrift)
	# Wie bei den Teilen: ohne Füllen hätte das Label neben dem Zeichen keine Breite.
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL


# „Linien je Hafen“ und darunter die eigenen Schiffe als letztes Kind; ohne beide entfällt die Liste.
func _linien(d: Daten) -> void:
	var n: int = d.linien.size() + d.schiffe.size()
	if n == 0:
		if _liste != null:
			remove_child(_liste)
			_liste.queue_free()
			_liste = null
		return
	if _liste == null:
		_liste = ScrollContainer.new()
		_liste.name = "Linien"
		_liste.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		_liste.scroll_deadzone = int(_texte.zieh_ab)
		add_child(_liste)
		var kasten := VBoxContainer.new()
		kasten.name = "Eintraege"
		kasten.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		kasten.add_theme_constant_override(&"separation", _werte.spalt)
		_liste.add_child(kasten)
	move_child(_liste, -1)
	_liste.custom_minimum_size.y = minf(n * _texte.eintrag_h + (n - 1) * _werte.spalt, _texte.liste_max_h)
	var ab := KnotenAbgleich.new(_liste.get_node(^"Eintraege"))
	for i: int in d.linien.size():
		var l: LinienEintrag = d.linien[i]
		var id: int = l.id
		_eintrag(ab, "Linie%d" % i, _texte.f("linie" if l.lage.is_empty() else "linie_lage",
				{"linie": l.linie, "lage": l.lage}), func() -> void: linie_gewaehlt.emit(id))
	for i: int in d.schiffe.size():
		var s: SchiffEintrag = d.schiffe[i]
		var id: int = s.id
		_eintrag(ab, "SchiffEintrag%d" % i, _texte.f(
				"schiff_eintrag_frei" if s.lage == SchiffLage.FREI else "schiff_eintrag",
				{"klasse": s.klasse, "zustand": _texte.f(SCHIFF_LAGE_TEXT[s.lage]), "teu": s.ladung_teu,
				"kap": s.kapazitaet_teu}), func() -> void: schiff_gewaehlt.emit(id))
	ab.fertig()


func _eintrag(ab: KnotenAbgleich, knoten: String, text: String, ruf: Callable) -> void:
	var b: Button = ab.knopf(knoten, ruf)
	b.text = text
	b.custom_minimum_size.y = _texte.eintrag_h
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Der Knopf reicht das Ziehen an die Liste weiter.
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.add_theme_font_size_override(&"font_size", _werte.groesse_satz)


func _lese(knoten: String, text: String) -> void:
	_zeile(knoten, text, _werte.groesse_satz, _werte.schrift)


func _zeile(knoten: String, text: String, groesse: int, farbe: Color) -> void:
	_label(_ab, knoten, text, groesse, farbe)


func _label(ab: KnotenAbgleich, knoten: String, text: String, groesse: int, farbe: Color) -> Label:
	var l: Label = ab.label(knoten)
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override(&"font_size", groesse)
	l.add_theme_color_override(&"font_color", farbe)
	return l


## Balken in drei Stufen: eigen gefüllt in Schrift, Welt in leiser Schrift, fremd als Umriss.
class _Balken extends Control:
	var _w: ErgebniskarteWerte
	var _teile: Array = []

	func _init(w: ErgebniskarteWerte) -> void:
		_w = w
		custom_minimum_size = Vector2(0, w.pille_klein_hoehe)
		size_flags_horizontal = Control.SIZE_EXPAND_FILL

	## Zeigt die Mengen [param teile] in der Reihenfolge eigen, Welt, fremd.
	func zeigen(teile: Array) -> void:
		if teile != _teile:
			_teile = teile
			queue_redraw()

	func _draw() -> void:
		var summe: int = 0
		for t: int in _teile:
			summe += t
		if summe <= 0:
			return
		var x: float = 0.0
		for i: int in _teile.size():
			var breite: float = size.x * float(_teile[i]) / float(summe)
			var r: Rect2 = Rect2(x, 0, breite, size.y)
			match i:
				0:
					draw_rect(r, _w.schrift)
				1:
					draw_rect(r, _w.schrift_leise)
				_:
					var innen: Rect2 = r.grow(-_w.pille_umriss / 2.0)
					draw_rect(innen, _w.schrift_leise, false, _w.pille_umriss)
			x += breite


## Zeichen eines Ziels wie auf der Karte: gefüllter Punkt mit Weg, Umriss-Punkt ohne Weg.
class _Zeichen extends Control:
	var _w: ErgebniskarteWerte
	var _gefuellt: bool = false

	func _init(w: ErgebniskarteWerte) -> void:
		_w = w
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(w.groesse_satz, w.groesse_satz)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER

	## Zeichnet den Punkt gefüllt bei [param gefuellt_neu], sonst als Umriss.
	func zeigen(gefuellt_neu: bool) -> void:
		if gefuellt_neu != _gefuellt:
			_gefuellt = gefuellt_neu
			queue_redraw()

	## Gefüllt oder Umriss, für Tests.
	func gefuellt() -> bool:
		return _gefuellt

	func _draw() -> void:
		var mitte: Vector2 = size / 2.0
		var radius: float = minf(size.x, size.y) / 2.0 - _w.pille_umriss
		if _gefuellt:
			draw_circle(mitte, radius, _w.schrift_leise)
		else:
			draw_circle(mitte, radius, _w.schrift_leise, false, _w.pille_umriss)
