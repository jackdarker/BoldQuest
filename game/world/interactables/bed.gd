class_name Bed extends RoomInteractable


func _ready() -> void:
	super()
	if(label=="" || label=="some action"):
		label= "bed"


func getIconOffset()->Vector2:
	return Vector2(1,1)
	

func getAvailableActions(_char:Character)->Array[Task]:
	var _task=TaskRest.new()

	if(_char.interuptableByTask(_task) && !Global.pc.effects.hasItemID("eff_trapped")):
		return [_task]
	else:
		return[]
