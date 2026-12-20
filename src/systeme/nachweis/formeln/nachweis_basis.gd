## Formel `basis` des Nachweises (GDD nachweis.md Formel „basis“, Story nachweis/010): Bezug der Stufe,
## `max(min(erloese_fenster_x, deckel), basis_boden)` mit `basis_boden = max(1, rund_div(laenge_s · bk_min, 86 400))`.
## Reine Ganzzahl-Funktionen; Divisionen über [method Festkomma.rund_div]. Nie 0, also nie Division durch null.
## `bk_min` (kleinstes `betriebskosten_tag` aller Klassen) kommt vom Aufrufer aus den Regeldaten.
class_name NachweisBasis
extends RefCounted

## Klemme gegen Überlauf in `stufe`, unter 2^53 (im Spiel nie erreicht). Konstante, kein Regeldatum: Die GDD-Tabelle
## „basis“ führt `deckel` als Konstante, die AC-Regeldatenliste nennt ihn dagegen als Regeldatum (Widerspruch im GDD).
## `basis` und `basis_boden` gleichen [PrognoseMessung] (`basis_m`); die Doppelung ist als Folgearbeit vermerkt.
const DECKEL: int = 9_000_000_000_000_000
## Sekunden je Tag (Nenner der Betriebsrechnung).
const SEKUNDEN_JE_TAG: int = 86_400
## Fehlerart beim FehlerPort, wenn eine Fensterlänge außerhalb von 0 bis `fenster_max_s` liegt.
const ART_LAENGE_AUSSERHALB: StringName = &"nachweis_laenge_ausserhalb"


## `basis_boden = max(1, rund_div(laenge_s · bk_min, 86 400))`: Betrieb eines Schiffs der günstigsten Klasse.
static func basis_boden(laenge_s: int, bk_min: int, fehler: FehlerPort) -> int:
	return maxi(1, Festkomma.rund_div(laenge_s * bk_min, SEKUNDEN_JE_TAG, fehler.zaehler()))


## `basis = max(min(erloese_fenster_x, DECKEL), basis_boden)`; negative Erlöse zählen nicht (der Boden gilt).
static func basis(laenge_s: int, erloese_fenster_x: int, bk_min: int, fehler: FehlerPort) -> int:
	return maxi(mini(erloese_fenster_x, DECKEL), basis_boden(laenge_s, bk_min, fehler))


## `laenge_s` bei Eingriff i: `t_ende − t_i`. Liegt `t_i` nach `t_ende` oder die Länge über [param fenster_max_s],
## zählt [param fehler] einen Fehler und die Länge wird auf 0 bis `fenster_max_s` geklemmt.
static func laenge_eingriff(t_ende: int, t_i: int, fenster_max_s: int, fehler: FehlerPort) -> int:
	return _laenge(t_ende - t_i, fenster_max_s, fehler)


## `laenge_s` beim Rest und bei „zusammen“: `t_ende − t_z`, mit derselben Prüfung wie [method laenge_eingriff].
static func laenge_rest(t_z: int, t_ende: int, fenster_max_s: int, fehler: FehlerPort) -> int:
	return _laenge(t_ende - t_z, fenster_max_s, fehler)


## `erloese_fenster_x` bei Eingriff i: kumulierte Erlöse der Kontrolle_i am Fensterende minus `erl_ti`.
static func erloese_fenster_eingriff(erloes_kontrolle_ende: int, erl_ti: int) -> int:
	return erloes_kontrolle_ende - erl_ti


# Prüft die Länge auf 0 bis fenster_max_s; außerhalb zählt ein Fehler, der Wert wird geklemmt.
static func _laenge(laenge_s: int, fenster_max_s: int, fehler: FehlerPort) -> int:
	if laenge_s < 0 or laenge_s > fenster_max_s:
		fehler.melden(ART_LAENGE_AUSSERHALB, laenge_s)
		return clampi(laenge_s, 0, fenster_max_s)
	return laenge_s
