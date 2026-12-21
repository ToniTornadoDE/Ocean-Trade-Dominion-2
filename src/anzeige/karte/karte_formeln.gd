## Reine Formeln des Ausschnitts der Karte (Karte Regeln 3 bis 5, 7, 14; Formeln `massstab_ue`, `nah_versatz`,
## `auto_versatz`, `ringe_ueberlappen`; Story karte/003). Keine Knoten, kein Zustand: Alle Eingaben kommen als Parameter,
## Darstellungswerte aus [KarteWerte], Safe Area aus der [PlattformLage] des Hosts (ADR-0009 §4), `leiste_h` von System 17.
## Alle Längen in dp. Wann die Formeln laufen, legen die Stories 010 und 011 fest.
class_name KarteFormeln
extends RefCounted

## Referenzraum der Weltdaten in dp (Regel 3).
const REFERENZ: Vector2 = Vector2(390.0, 844.0)
## Halber Viererstapel der Taktringe in dp (Konstante aus Liniennetz und Takt, 38 dp Stapel).
const R_STAPEL: float = 19.0
## Unter `kf_oben` plus diesem Wert gilt ein Fokus-Rechteck als „passt nicht“ (Formel `auto_versatz`, Output Range).
const PASST_MIN: float = 44.0


## Gesperrter Rand oben: `rand_oben_band`, solange ein Hinweisband steht, sonst `rand_oben` (Regel 14, W3).
static func rand_o(werte: KarteWerte, hinweisband: bool) -> float:
	return werte.rand_oben_band if hinweisband else werte.rand_oben


## Kartenfläche (Regel 3) im Bild der Größe [param bild]: links und rechts ohne [param rand_seite], oben ohne Safe Area
## [param safe_o] und [param rand_oben], unten ohne Leiste [param leiste_h] und Safe Area [param safe_u].
static func kartenflaeche(bild: Vector2, safe_o: float, safe_u: float, leiste_h: float, rand_seite: float,
		rand_oben: float) -> Rect2:
	var oben: float = safe_o + rand_oben
	var unten: float = bild.y - leiste_h - safe_u
	return Rect2(rand_seite, oben, bild.x - 2.0 * rand_seite, unten - oben)


## `massstab_ue = min((B − 2·rand_seite) / 390, (H − safe_o − rand_o − leiste_h − safe_u) / 844)` aus der Kartenfläche
## [param kf]. Keine Untergrenze (Entscheidung des Nutzers).
static func massstab_ue(kf: Rect2) -> float:
	return minf(kf.size.x / REFERENZ.x, kf.size.y / REFERENZ.y)


## Versatz der Übersicht: Die Welt mit Maßstab [param massstab] steht mittig in [param kf] (Regel 4). Liefert die Bildlage
## der Referenz-Ecke (0, 0).
static func uebersicht_versatz(kf: Rect2, massstab: float) -> Vector2:
	return kf.position + (kf.size - REFERENZ * massstab) * 0.5


## `nah_versatz`: Klemmt die gewünschte Bildlage [param v] der Referenz-Ecke bei Maßstab [param s_n] so, dass die Welt die
## Kartenfläche [param kf] ganz bedeckt; ist sie in einer Richtung schmaler, steht sie dort mittig. Harte Klemmung.
static func nah_versatz(v: Vector2, kf: Rect2, s_n: float) -> Vector2:
	return Vector2(_klemmen(v.x, kf.position.x, kf.end.x, REFERENZ.x * s_n),
			_klemmen(v.y, kf.position.y, kf.end.y, REFERENZ.y * s_n))


## Versatz der Nahsicht mit der Referenzlage [param mitte] in der Mitte der Kartenfläche [param kf] bei Maßstab
## [param s_n], danach mit [method nah_versatz] geklemmt (Regel 5, Formel `nah_versatz`, Output Range; Story 010).
static func nah_versatz_mitte(mitte: Vector2, kf: Rect2, s_n: float) -> Vector2:
	return nah_versatz(kf.get_center() - mitte * s_n, kf, s_n)


## Referenzlage, die bei Versatz [param v] und Maßstab [param s_n] in der Mitte der Kartenfläche [param kf] liegt.
static func mitte_aus_versatz(v: Vector2, kf: Rect2, s_n: float) -> Vector2:
	return (kf.get_center() - v) / s_n if s_n > 0.0 else REFERENZ * 0.5


## `auto_versatz`: senkrechte Verschiebung `dy` des Fokus-Rechtecks [param r_oben] bis [param r_unten] über die Sheet-Oberkante
## [param sheet_oben] mit Abstand [param fokus_luft]. Passt es nicht unter `kf_oben` ([param kf_oben]), steht seine Oberkante
## dort. Liegt die Sheet-Oberkante unter `kf_oben + 44`, gilt „passt nicht“.
static func auto_versatz(r_oben: float, r_unten: float, kf_oben: float, sheet_oben: float, fokus_luft: float) -> float:
	var frei_u: float = sheet_oben - fokus_luft
	var passt: bool = sheet_oben >= kf_oben + PASST_MIN and r_unten - r_oben <= frei_u - kf_oben
	if not passt:
		return kf_oben - r_oben
	return clampf(0.0, kf_oben - r_oben, frei_u - r_unten)


## `ringe_ueberlappen`: Die Ringstapel der Hafenkerne an [param p1] und [param p2] (Bild-dp) überlappen, wenn ihr Abstand
## kleiner als `2 · r_stapel + ring_luft` ist. Gilt nur für Hafenpaare mit mindestens einer dort wendenden eigenen Linie
## ([param wendende_linie]); sonst immer `false`.
static func ringe_ueberlappen(p1: Vector2, p2: Vector2, ring_luft: float, wendende_linie: bool = true) -> bool:
	if not wendende_linie:
		return false
	return p1.distance_to(p2) < 2.0 * R_STAPEL + ring_luft


static func _klemmen(wert: float, kf_a: float, kf_b: float, welt: float) -> float:
	if welt >= kf_b - kf_a:
		return clampf(wert, kf_b - welt, kf_a)
	return kf_a + (kf_b - kf_a - welt) * 0.5
