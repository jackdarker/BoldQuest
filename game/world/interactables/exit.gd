class_name RoomExit extends RoomInteractable

@export var target:String	## this is some room or scene
@export var floorID:String	## if target is room on different floor, you should enter floor here

func _ready() -> void:
	super()
	if(label=="" || label=="some action"):
		label= "goto "+target
		
func saveData()->Variant:
	var data = super()
	data["target"]=target
	data["floorID"]=floorID
	return(data)

func postLoad():
	pass
	
func getIconOffset()->Vector2:
	return Vector2(-1,-1)

func getAvailableActions(_char:Character)->Array[Task]:
	var _task=TaskLeave.new()
	_task.floorID=floorID
	_task.target=target
	_task.char=_char
	return [_task]
