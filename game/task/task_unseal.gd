class_name TaskUnseal extends Task

var target:Altar

func get_label()->String:
	return ("use "+target.label)

func _init() -> void:
	super()
	ID="Unseal"
	duration=30*60

func getResult()->Result:
	var _res:=Result.create(true,"")
	if(result==TASKRESULT.DONE):
		_res.Msg=char.getName()+" is done"
	else:
		_res.Msg=char.getName()+" is unsealing"
		
	return _res

	
func onDone():
	if char.isPlayer:
		Global.main.runScene("interaction_scene",
		["generic_unsealing",null,target],
		Global.main.getCurrentScene().uniqueSceneID)
