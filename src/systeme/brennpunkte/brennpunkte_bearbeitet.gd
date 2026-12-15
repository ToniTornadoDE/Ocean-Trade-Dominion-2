## „Bearbeitet“ aus dem Log des laufenden Besuchs (Brennpunkte Story 011; GDD Regel 11, AC-19, AC-20, AC-38;
## TR-brennpunkte-004; ADR-0005 §7, Log-Lesesicht). Reine Funktion von Log, Besuchsgrenze und Katalog-Sichten:
## nichts wird gespeichert, kein Zustandsschlüssel, kein Zähler. Gelesen werden nur die angenommenen
## Spielerkommandos mit Eingriffs-ID ≠ 0 ab [method LesesichtPort.besuch_log_beginn]; KI-Kommandos (ID 0)
## zählen nie. Die Lesung ist ein [BesuchsMassnahmen], das der Aufrufer nur für diese Lesung hält.
class_name BrennpunkteBearbeitet
extends RefCounted

## Größe einer Seite beim Lesen des Logs (`log_lesen(ab, max_n)`).
const SEITE: int = 256
## Nutzdaten-Schlüssel von `kai_kaufen`: der Hafen. ANGENOMMEN, nicht verifiziert: Investitionen und Netzstile
## besitzen die Art, haben aber noch keine Konstante, und das GDD (Kommandotabelle, Regel 13) nennt nur die
## Bezeichnung „Hafen“, keinen Schlüssel. Beim Bau von Investitionen abgleichen.
const NUTZ_HAFEN: String = "hafen"
## Nutzdaten-Schlüssel von `linie_kaufen`: die Hafenfolge. Gestützt durch `Ereignisstrom.kommando_aufnehmen`
## (`src/kern/ereignisstrom.gd`, liest `haefen` für `linie_kaufen`); das GDD nennt keinen Schlüssel.
const NUTZ_HAEFEN: String = "haefen"
const ART_KAI_KAUFEN: StringName = &"kai_kaufen"
const ART_LINIE_KAUFEN: StringName = &"linie_kaufen"
## Die Spielerseite im Log (`LogEintrag.besitzer`).
const BESITZER_SPIELER: int = BrennpunkteQuellenRegister.BESITZER_SPIELER


## Was der laufende Besuch angenommen hat, soweit es Brennpunkte betrifft.
class BesuchsMassnahmen extends RefCounted:
	## Linien, auf die `schiffszahl_setzen` oder `takt_setzen` angenommen wurde.
	var linien: Array[int] = []
	## Fächer, auf die `grundsatz_setzen` angenommen wurde (`bei_stau`, `beim_laden`).
	var faecher: Array[StringName] = []
	## Häfen eines angenommenen `kai_kaufen` oder in der Hafenfolge eines angenommenen `linie_kaufen`.
	var haefen: Array[int] = []


## Wahr, wenn [param e] eine Maßnahme ist (GDD Regel 1, TR-brennpunkte-005): Art `takt_setzen`,
## `schiffszahl_setzen` oder `grundsatz_setzen`, Besitzer Spieler, Eingriffs-ID ≠ 0. Der Kern führt keine eigene
## Markierung. KI-Kommandos (ID 0) und Investitionen (`linie_kaufen`, `kai_kaufen`) sind keine Maßnahmen.
## Einzige Quelle für „Maßnahme“ in Brennpunkte; [method lesen] und [method massnahmen_im_fenster] nutzen sie.
static func ist_massnahme(e: LogEintrag) -> bool:
	if e.besitzer != BESITZER_SPIELER or e.eingriff_id == 0:
		return false
	return e.art == SchiffeApi.ART_SCHIFFSZAHL_SETZEN or e.art == LiniennetzApi.ART_TAKT_SETZEN \
			or e.art == EngpassApi.ART_GRUNDSATZ_SETZEN


## Die Maßnahmen des laufenden Besuchs (= Fenster) in Log-Reihenfolge, von
## [method LesesichtPort.besuch_log_beginn] bis zum Ende des Logs, seitenweise.
static func massnahmen_lesen(lesesicht: LesesichtPort) -> Array[LogEintrag]:
	var ergebnis: Array[LogEintrag] = []
	var ab: int = maxi(0, lesesicht.besuch_log_beginn())
	while true:
		var seite: Array[LogEintrag] = lesesicht.log_lesen(ab, SEITE)
		for e: LogEintrag in seite:
			if ist_massnahme(e):
				ergebnis.append(e)
			ab = maxi(ab, e.log_index + 1)
		if seite.size() < SEITE:
			break
	return ergebnis


## Zahl der angenommenen Maßnahmen im laufenden Fenster. Investitionen zählen nicht (GDD Regel 4).
static func massnahmen_im_fenster(lesesicht: LesesichtPort) -> int:
	return massnahmen_lesen(lesesicht).size()


## Das Flag „Ohne eigenen Nachweis“ (GDD Regel 4, Textschlüssel `bm_ohne_nachweis`): wahr, wenn das laufende
## Fenster schon [param eingriffe_nachweis_max] Maßnahmen hat. Die nächste wirkt normal, bekommt aber keinen
## Kontrollverlauf. Nur ein Flag der Lesung: Es sperrt weder Planen noch Bestätigen. Der Grenzwert ist der
## des Kerns (`KontrollPlaner.eingriffe_nachweis_max`); der Aufrufer reicht ihn herein.
static func ohne_eigenen_nachweis(lesesicht: LesesichtPort, eingriffe_nachweis_max: int) -> bool:
	return massnahmen_im_fenster(lesesicht) >= eingriffe_nachweis_max


## Liest die angenommenen Spielerkommandos des laufenden Besuchs, von [method LesesichtPort.besuch_log_beginn]
## bis zum Ende des Logs, seitenweise. Behält weder Einträge noch Kopien.
static func lesen(lesesicht: LesesichtPort) -> BesuchsMassnahmen:
	var m: BesuchsMassnahmen = BesuchsMassnahmen.new()
	var ab: int = maxi(0, lesesicht.besuch_log_beginn())
	while true:
		var seite: Array[LogEintrag] = lesesicht.log_lesen(ab, SEITE)
		for e: LogEintrag in seite:
			if ist_massnahme(e) or _ist_kauf(e):
				_aufnehmen(e, m)
			ab = maxi(ab, e.log_index + 1)
		if seite.size() < SEITE:
			break
	return m


## Wahr, wenn der Brennpunkt im laufenden Besuch bearbeitet ist (GDD Regel 11): eine angenommene Maßnahme auf
## eine Ziel-Linie oder ein Fach seines ungefilterten Katalogs, auch eine andere als die angebotene, oder ein
## angenommener Kai- oder Linienkauf an seinem Hafen. Der ungefilterte Katalog nennt Ziele auch dann, wenn
## ihr Eintrag an einer Grenze entfiel oder der Wert schon gilt.
static func ist_bearbeitet(brennpunkt: Brennpunkt, m: BesuchsMassnahmen,
		sichten: BrennpunktKatalogSichten) -> bool:
	if brennpunkt.hafen != 0 and m.haefen.has(brennpunkt.hafen):
		return true
	for linie: int in ziel_linien(brennpunkt, sichten):
		if m.linien.has(linie):
			return true
	for fach: StringName in ziel_faecher(brennpunkt, sichten):
		if m.faecher.has(fach):
			return true
	return false


## Die Ziel-Linien des ungefilterten Katalogs (ohne 0). Engpass `kai`: Staulinie und Taktlinie; `umstieg`:
## Weiterlinie; Frachtberg, Takt und leere Linie: die eigene Linie.
static func ziel_linien(brennpunkt: Brennpunkt, sichten: BrennpunktKatalogSichten) -> Array[int]:
	var ergebnis: Array[int] = []
	match brennpunkt.art:
		Brennpunkt.Art.ENGPASS:
			match BrennpunktKatalog.katalog_grund(brennpunkt, sichten):
				&"kai":
					ergebnis = [BrennpunktKatalog.staulinie(brennpunkt.hafen, sichten),
							BrennpunktKatalog.taktlinie(brennpunkt.hafen, sichten)]
				&"umstieg":
					ergebnis = [BrennpunktKatalog.weiterlinie(brennpunkt.hafen, sichten)]
		_:
			ergebnis = [brennpunkt.linie]
	return ergebnis.filter(func(l: int) -> bool: return l != 0)


## Das Fach des Grundsatz-Eintrags des Katalogs: Engpass `kai` `bei_stau`, `umstieg` `beim_laden`; sonst keines.
static func ziel_faecher(brennpunkt: Brennpunkt, sichten: BrennpunktKatalogSichten) -> Array[StringName]:
	var ergebnis: Array[StringName] = []
	if brennpunkt.art != Brennpunkt.Art.ENGPASS:
		return ergebnis
	match BrennpunktKatalog.katalog_grund(brennpunkt, sichten):
		&"kai":
			ergebnis.append(BrennpunktKatalog.FACH_BEI_STAU)
		&"umstieg":
			ergebnis.append(BrennpunktKatalog.FACH_BEIM_LADEN)
	return ergebnis


# Kai- oder Linienkauf des Spielers mit Eingriffs-ID: keine Maßnahme, zählt aber für „bearbeitet“ (Regel 11).
static func _ist_kauf(e: LogEintrag) -> bool:
	return e.besitzer == BESITZER_SPIELER and e.eingriff_id != 0 \
			and (e.art == ART_KAI_KAUFEN or e.art == ART_LINIE_KAUFEN)


static func _aufnehmen(e: LogEintrag, m: BesuchsMassnahmen) -> void:
	match e.art:
		SchiffeApi.ART_SCHIFFSZAHL_SETZEN:
			_linie_vermerken(m, e.nutzdaten.get(SchiffeApi.NUTZ_LINIE, 0))
		LiniennetzApi.ART_TAKT_SETZEN:
			_linie_vermerken(m, e.nutzdaten.get(LiniennetzApi.NUTZ_LINIE, 0))
		EngpassApi.ART_GRUNDSATZ_SETZEN:
			var fach: StringName = StringName(e.nutzdaten.get(EngpassApi.NUTZ_FACH, &""))
			if fach != &"" and not m.faecher.has(fach):
				m.faecher.append(fach)
		ART_KAI_KAUFEN:
			_hafen_vermerken(m, e.nutzdaten.get(NUTZ_HAFEN, 0))
		ART_LINIE_KAUFEN:
			var folge: Variant = e.nutzdaten.get(NUTZ_HAEFEN, [])
			if folge is Array:
				for h: Variant in folge as Array:
					_hafen_vermerken(m, h)


static func _linie_vermerken(m: BesuchsMassnahmen, wert: Variant) -> void:
	var linie: int = int(wert)
	if linie != 0 and not m.linien.has(linie):
		m.linien.append(linie)


static func _hafen_vermerken(m: BesuchsMassnahmen, wert: Variant) -> void:
	var hafen: int = int(wert)
	if hafen != 0 and not m.haefen.has(hafen):
		m.haefen.append(hafen)
