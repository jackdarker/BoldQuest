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
	var _room:=Global.World.getRoomByID(target) # is it existing room?
	var _oldRoom:= Global.World.getRoomByID(char.location)
	if(!_oldRoom): # we are not in a dungeon ?!
		Log.error("not in dungeon!")	
	if(_room && _oldRoom.getFloorID()==_room.getFloorID()):
		_room._onEnter()	# already in floor, just teleport
	elif(Global.World.floorDict.has(floorID) || (_room && _oldRoom.getFloorID()!=_room.getFloorID())): 
		# if on different floor need to start the related scene
		# ( it might also be a room in a map that wasnt generated yet)
		Global.pc.location = target
		Global.main.runScene("dungeon_scene",[floorID])
	else:	# is it a scene
		Global.main.runScene(target)
