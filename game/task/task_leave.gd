class_name TaskLeave extends Task

var target:String	#ID of room or scene
var floorID:String

func _init() -> void:
	super()
	ID="Leaving"
	duration=1*60

func getName()->String:
	return ("exit to "+target)

func getResult()->Result:
	var _res:=Result.create(true,"")
	if(result==TASKRESULT.DONE):
		_res.Msg=char.getName()+" is now in "+target
	else:
		_res.Msg=char.getName()+" is moving to "+target
		
	return _res

func onDone():
	var _room=Global.World.getRoomByID(target) # is it existing room?
	if(_room):
		_room._onEnter()
	elif floorID!="": # but it might also be a room in a map that wasnt generated yet
		#Global.main.runScene(floorID) #TODO teleport to room after map was generated
		Global.main.runScene("dungeon_scene",[floorID])
	
	else:	# is it a scene
		Global.main.runScene(target)
