## Gemeinsame Hilfe der Geraete-Messszenen (host/020, schiffe/033): Protokollzeile und Upload per POST an
## `/protokoll` des Versuchsprotokoll-Servers (Vorbild: [code]golden_run_szene.gd[/code]). Nur im Web-Build.
class_name GeraeteBericht
extends RefCounted

## Umgebungsname nach User-Agent: "safari" fuer iPhone/iPad und WebKit, sonst "chrome".
static func umgebung_aus_user_agent(user_agent: String) -> String:
	if user_agent.contains("iPhone") or user_agent.contains("iPad"):
		return "safari"
	if user_agent.contains("Chrome/") or user_agent.contains("Chromium/"):
		return "chrome"
	if user_agent.contains("Safari/") or user_agent.contains("AppleWebKit/"):
		return "safari"
	return "chrome"


## Die Protokollzeile fuer den Server: `versuch` ist die ID (nur `A-Za-z0-9_-`), das Ergebnis haengt darunter.
static func protokollzeile(praefix: String, umgebung: String, ergebnis: Dictionary, zeitstempel: int) -> Dictionary:
	return {"versuch": "%s-%s-%d" % [praefix, umgebung, zeitstempel], "ergebnis": ergebnis}


## Schickt die Zeile per fetch an `/protokoll` und liefert das Urteil ("OK <Datei>", "FEHLER ..." oder
## "KEINE ANTWORT" nach 10 s). Nur im Web-Build rufen.
static func hochladen(baum: SceneTree, zeile: Dictionary) -> String:
	JavaScriptBridge.eval("window.__geraetPost=null; fetch('/protokoll',{method:'POST',headers:{'Content-Type':'application/json'},body:%s}).then(r=>r.json().then(j=>{window.__geraetPost='OK '+j.datei})).catch(e=>{window.__geraetPost='FEHLER '+e})" % JSON.stringify(JSON.stringify(zeile)), true)
	for _i: int in 100:
		await baum.create_timer(0.1).timeout
		var stand: Variant = JavaScriptBridge.eval("window.__geraetPost", true)
		if stand != null:
			return str(stand)
	return "KEINE ANTWORT"
