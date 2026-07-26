class_name TaskLeave extends Task

var target:String	#ID of room or scene

func _init() -> void:
	super()
	ID="Leaving"
	duration=1*60

func get_label()->String:
	return ("exit to "+target)

func getResult()->Result:
	var _res:=Result.create(true,"")
	if(result==TASKRESULT.DONE):
		_res.Msg=char.getName()+" is now in "+target
	else:
		_res.Msg=char.getName()+" is moving to "+target
		
	return _res

func onDone():
	var _room=Global.World.getRoomByID(target)
	if(_room):
		_room._onEnter()
	else:
		Global.main.runScene(target)
