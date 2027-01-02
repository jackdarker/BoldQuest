class_name TaskMove extends Task

var target:String  #ID of room
var source:String
var dir:=GameWorld.Direction.NORTH

func _init() -> void:
	super()
	ID="Moving"
	duration=3*60

func getName()->String:
	return (str(GameWorld.Direction.find_key(dir))) #return ("move "+str(GameWorld.Direction.find_key(dir)))

func moveDirection(actualRoomID:String,_dir:GameWorld.Direction):
	dir=_dir
	source=actualRoomID
	#target=Global.World.getRoomByID(Global.World.applyDirectionID(actualRoomID,dir)).roomID

func canRun()->Result:
	var _res:=Result.create(true,"")
	var _room=Global.World.getRoomByID(source)
	if(char.effects.hasItemID("eff_trapped")):
		_res=Result.create(false,"You are stuck in a trap.")
	elif(char.effects.hasItemID("eff_encounter")):
		_res=Result.create(false,"You are busy with someone.")	
	else:
		_res.OK=Global.World.canGo(_room.getFloorID(),_room.getCell(),dir)
	return _res

func getResult()->Result:
	var _res:=Result.create(true,"")
	if(result==TASKRESULT.DONE):
		_res.Msg=char.getName()+" arrived in "+ char.location
	else:
		_res.Msg=char.getName()+" arrived."
		
	return _res


func onDone():
	var room=Global.World.getRoomByID(Global.World.applyDirectionID(source,dir))
	if(char.isPlayer):
		room._onEnter()
	else:
		char.location=target
