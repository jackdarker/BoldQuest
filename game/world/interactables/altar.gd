## Altars can be used to uncurse/unseal equipment or items
class_name Altar extends RoomInteractable

## TODO using the altar greedily could detoriate its effect
## f.e the seal is not permanently removed 

@export var restockTime:=30*60
var power:=1 # energy left
var timeSinceLooted:=-1

func _ready() -> void:
	super()
	if(label=="" || label=="some action"):
		label= "enchanted altar"

func saveData()->Variant:
	var data = super()
	data["timeSinceLooted"]=timeSinceLooted
	data["power"]=power
	return(data)

func postLoad():
	pass

func getIconOffset()->Vector2:
	return Vector2(-1,-1)
	

func getAvailableActions(_char:Character)->Array[Task]:
	var _task=TaskUnseal.new()
	_task.target=self
	if(_char.interuptableByTask(_task) ):
		return [_task]
	else:
		return[]

func processTime(_delta:int):
	if(timeSinceLooted>0 && ((Global.main.getTime()-timeSinceLooted)>restockTime)):
		timeSinceLooted=-1
		power=1

func useCharge():
	timeSinceLooted=Global.main.getTime()
	power=-1
