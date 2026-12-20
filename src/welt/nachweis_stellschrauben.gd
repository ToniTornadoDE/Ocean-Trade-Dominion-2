## Übrige Klasse-B-Werte des Nachweises (Story nachweis/004, GDD Nachweis Tuning Knobs): Mindestanteil der Ursache `ursache_min_pm`,
## die Gewichte `gew_wz_pm` (Wartezeit) und `gew_wt_pm` (Wartende) und die Zahl gehaltener Fenster `nachweis_fenster_max`.
## Unveränderlich nach dem Bau, nur Getter. Der Lader baut das Objekt aus den geltenden Werten; der Host gibt es mit den
## Stufen-Schwellen aus [PrognoseEinstellungen] an den Nachweis (der Nachweis hält keine eigene Kopie der Schwellen). Die
## Schließzeiten stehen in [NachweisSchliesszeiten] und gehen nie an den Nachweis (ADR-0013). Keine Größe des Spielzustands.
class_name NachweisStellschrauben
extends RefCounted

var _ursache_min_pm: int = 0
var _gew_wz_pm: int = 0
var _gew_wt_pm: int = 0
var _fenster_max: int = 0


func _init(p_ursache_min_pm: int, p_gew_wz_pm: int, p_gew_wt_pm: int, p_fenster_max: int) -> void:
	_ursache_min_pm = p_ursache_min_pm
	_gew_wz_pm = p_gew_wz_pm
	_gew_wt_pm = p_gew_wt_pm
	_fenster_max = p_fenster_max


## Mindestanteil der Ursache in Promille (100 bis 500, Start 200).
func ursache_min_pm() -> int:
	return _ursache_min_pm


## Gewicht der Wartezeit in Promille (0 bis 2000, Start 1000).
func gew_wz_pm() -> int:
	return _gew_wz_pm


## Gewicht `wt` (GDD Formel `c_wt`) in Promille (0 bis 2000, Start 500).
func gew_wt_pm() -> int:
	return _gew_wt_pm


## Höchstzahl gehaltener Fenster (7 bis 60, Start 21).
func fenster_max() -> int:
	return _fenster_max
