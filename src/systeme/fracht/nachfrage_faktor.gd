## Formel und Annahme `nachfrage_faktor` von Fracht und Nachfrage (Fracht Story 010, GDD Regel 6 und
## Formulas, ADR-0005 §8, TR-fracht-008).
##
## Reine Funktionen auf Ganzzahlen und dem [FrachtZustand]. Ereignisse (klein) setzt über die
## [FrachtApi] einen Faktor `faktor_pm` (Promille) für `dauer_s` Sekunden auf einen Hafen. Je Hafen gilt
## höchstens ein Faktor; ein neuer ersetzt den alten. Das Ende wird beim Lesen geprüft: Es gibt kein
## Ereignis dafür, und ein abgelaufener Eintrag bleibt ohne Wirkung im Zustand stehen. Jede Division
## läuft über [method Festkomma.rund_div].
class_name NachfrageFaktor
extends RefCounted

## Untere Grenze von `faktor_pm`.
const FAKTOR_MIN: int = 250
## Obere Grenze von `faktor_pm`.
const FAKTOR_MAX: int = 3000
## Der Faktor ohne Wirkung (Promille).
const NEUTRAL: int = 1000


## Nimmt einen Faktor an. Wirkungsfrei vor dem Schreiben: Bei `dauer_s` unter 1 oder einem Hafen ohne
## Gewichte im Zustand gibt die Funktion false zurück und ändert nichts. Sonst wird `faktor_pm` auf
## [constant FAKTOR_MIN] bis [constant FAKTOR_MAX] geklemmt und für `jetzt_s` bis `jetzt_s + dauer_s`
## (ausschließlich) gesetzt; ein vorhandener Faktor des Hafens entfällt.
static func setzen(zustand: FrachtZustand, hafen: int, faktor_pm: int, dauer_s: int,
		jetzt_s: int) -> bool:
	if dauer_s < 1 or not zustand.gewichts_haefen().has(hafen):
		return false
	zustand.faktor_setzen(hafen, clampi(faktor_pm, FAKTOR_MIN, FAKTOR_MAX), jetzt_s + dauer_s)
	return true


## Wirksamer Faktor `f` in Promille: `faktor_pm`, solange `jetzt_s` unter dem Ende liegt, sonst 1000.
static func faktor(zustand: FrachtZustand, hafen: int, jetzt_s: int) -> int:
	if zustand.faktor_haefen().has(hafen) and jetzt_s < zustand.faktor_ende_s(hafen):
		return zustand.faktor_pm(hafen)
	return NEUTRAL


## `auf_eff = rund_div(aufkommen · f, 1000)`.
static func auf_eff(zustand: FrachtZustand, hafen: int, jetzt_s: int, fehler: Fehlerzaehler) -> int:
	return Festkomma.rund_div(zustand.aufkommen(hafen) * faktor(zustand, hafen, jetzt_s), NEUTRAL, fehler)


## `anz_eff = rund_div(anziehung · f, 1000)`.
static func anz_eff(zustand: FrachtZustand, hafen: int, jetzt_s: int, fehler: Fehlerzaehler) -> int:
	return Festkomma.rund_div(zustand.anziehung(hafen) * faktor(zustand, hafen, jetzt_s), NEUTRAL, fehler)
