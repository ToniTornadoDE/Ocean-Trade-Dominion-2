## Zwischenwerte der Schritte 1 bis 4 des Stichtags eines Kontos (Story 014, GDD Regel 9).
##
## Reine Werte, die [method Wirtschaft.stichtag_rechnen] füllt; das Ablegen im Hauptbuch
## (Schritte 5 und 6) steht in [method Wirtschaft.stichtag_rechnen] (Story 015).
class_name StichtagErgebnis
extends RefCounted

## Betriebskosten der Periode (Schritt 1).
var betrieb: int = 0
## Erlöse der Periode minus Betrieb (Schritt 2).
var saldo: int = 0
## Kasse nach Schritt 2, Basis der Zinsen.
var kasse_nach_saldo: int = 0
## Zinsen der Periode (Schritt 3).
var zinsen: int = 0
## Kasse nach Schritt 3, Grenze der Tilgung.
var kasse_nach_zinsen: int = 0
## Automatische Tilgung (Schritt 4).
var tilgung: int = 0
