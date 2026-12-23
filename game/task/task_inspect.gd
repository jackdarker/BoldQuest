class_name TaskInspect extends Task

## inspecting an item or interactable 

var target

func _init() -> void:
	super()
	ID="Inspecting"
	duration=5*60

func getName()->String:
	return "Inspect "+target.getName()

func getResult()->Result:
	var _res:=Result.create(true,"")
	if(result==TASKRESULT.DONE):
		_res.Msg=char.getName()+" is done inspecting"
	else:
		_res.Msg=char.getName()+" is inspecting"
	return _res
	
func onDone():
	if char.isPlayer:
		Global.main.runScene("interaction_scene",
		["generic_inspecting",null,target],
		Global.main.getCurrentScene().uniqueSceneID)
