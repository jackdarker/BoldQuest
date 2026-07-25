class_name TaskTake extends Task

## pickup an item 

var target:Pickup

func _init() -> void:
	super()
	ID="Taking"
	duration=5*60

func getResult()->Result:
	var _res:=Result.create(true,"")
	if(result==TASKRESULT.DONE):
		_res.Msg=char.getName()+" is done taking"
	else:
		_res.Msg=char.getName()+" is picking something up"
	return _res

func start():
	Global.main.processTimeUntilTaskDone()
	
func onDone():
	if char.isPlayer:	# call a scene where the player choose to pickup or not
		Global.main.runScene("interaction_scene",
		["generic_pickup",null,target],
		Global.main.getCurrentScene().uniqueSceneID)
