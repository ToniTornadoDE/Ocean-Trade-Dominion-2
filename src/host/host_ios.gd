## Erkennung von iOS und iPadOS für die Texte der Installationsanleitung (einstieg/008; ADR-0009 §6).
##
## Nur im Web-Build und nur über die Browser-Brücke; sonst `false`. `ist_ios` steuert nur Texte, nie Spiellogik oder Speicherwege:
## Eine falsche Erkennung kostet höchstens einen unpassenden Hinweistext. Der Host reicht das Ergebnis an die Darstellung weiter;
## sie ruft die Brücke nie selbst (ADR-0007 §1). Eine spätere `WebPlattform` (ADR-0009 §2) ersetzt diese kleine Quelle.
class_name HostIos
extends RefCounted

## Ausdruck nach ADR-0009 §6: `navigator.standalone` kennt nur WebKit auf iOS, dazu die Geräte im User-Agent und ein iPad,
## das sich als Mac meldet (Berührungspunkte über 1).
const AUSDRUCK: String = "(typeof navigator.standalone !== 'undefined') || /iPhone|iPad|iPod/.test(navigator.userAgent) " \
		+ "|| (navigator.userAgent.indexOf('Macintosh') >= 0 && navigator.maxTouchPoints > 1)"


## `true` auf iOS und iPadOS im Web-Build; außerhalb des Web `false`.
static func erkennen() -> bool:
	if not OS.has_feature("web"):
		return false
	return bool(JavaScriptBridge.eval(AUSDRUCK, true))
