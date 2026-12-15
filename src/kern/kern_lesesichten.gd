## Lesesicht-Register des Kerns: ein Register je Verlauf, gebaut über Spielzeit und Module des Verlaufs.
##
## Hauptverlauf und [KernFork] nutzen dieselbe Klasse. Fachsysteme planen beim Gründen ihre ersten Ereignisse
## relativ zur Laufzeit (fracht/026 AC-B2); darum meldet [method laufzeit_s] die Spielzeit des Verlaufs.
class_name KernLesesichten
extends LesesichtRegister
