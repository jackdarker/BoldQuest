class_name TaskMove extends Task

var target:String  #ID of room
var source:String
var dir:GameWorld.Direction

func _init() -> void:
	super()
	ID="Moving"
	duration=3*60

func get_label()->String:
	return ("move "+str(GameWorld.Direction.find_key(dir)))

func moveDirection(actualRoomID:String,_dir:GameWorld.Direction):
	dir=_dir
	source=actualRoomID
	#target=Global.World.getRoomByID(Global.World.applyDirectionID(actualRoomID,dir)).roomID

func canRun()->Result:
	var _res:=Result.create(true,"")
	var _room=Global.World.getRoomByID(source)
	_res.OK=Global.World.canGo(_room.getFloorID(),_room.getCell(),dir)
	return _res

func getResult()->Result:
	var _res:=Result.create(true,"")
	if(result==TASKRESULT.DONE):
		_res.Msg=char.getName()+" is now in "+target
	else:
		_res.Msg=char.getName()+" is moving to "+target
		
	return _res


func onDone():
	var room=Global.World.getRoomByID(Global.World.applyDirectionID(source,dir))
	if(char.isPlayer):
		room._onEnter()
	else:
		char.location=target
