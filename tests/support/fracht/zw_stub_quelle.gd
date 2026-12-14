## `FrachtZufallsQuelle` über den ZW-Stub: `kopieren()` liefert einen neuen Stub mit gleichem Protokoll,
## damit die Indexfolge von Fork und Hauptverlauf vergleichbar bleibt.
class_name ZwStubQuelle
extends FrachtZufallsQuelle

## Der gehaltene Stub; sein Protokoll ist die Indexfolge dieser Quelle.
var stub: ZwStub = ZwStub.new()


func wert(quelle: int, art: int, index: int) -> int:
	return stub.zufall_wert(quelle, art, index)


func kopieren() -> FrachtZufallsQuelle:
	var k: ZwStubQuelle = ZwStubQuelle.new()
	k.stub.protokoll = stub.protokoll.duplicate()
	return k
