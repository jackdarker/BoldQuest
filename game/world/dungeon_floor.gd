class_name DungeonFloor extends Node2D

## a world can have multiple floors (DungeonFloor). 
## each floor has multiple rooms (DungeonRoom)
## rooms need to be arranged in quadratic grid with possible connection in 4 directions
## a room can also connect to a room in a different floor (stairs)
## A floor (aka Map) can either be pre-designed (as a .tscn;) 
## or randomized on first visit (by defining rooms and using DungeonBuilder for layout)
# TODO make possible to add/destroy floors at runtime; when are they destroid?

@export var ID:=""	## needs to be unique in the game; usually like "map_xxx.tscn"
@export var floorName:=""	## name for display
@export var randomized:=false
@export var reuse:=true	## Usually a floor will not be re-created unless reuse=false

var Mobs:Array=[]	#Array[String] #HACK: use untyped array or set fails when loading  https://github.com/godotengine/godot/issues/58285

func _ready() -> void:
	add_to_group("Persist") # Because the fllors are created dynaical, we need to add group per code
	if(!ID):
		ID = name
	if(!floorName):
		floorName = ID

func getMob(mobID:String)->Character:
	return(GR.getUniqueCharacter(mobID))

func getMobs()->Array[Character]:
	var _Mobs:Array[Character]=[]
	for mobid in Mobs:
		var _Mob=GR.getUniqueCharacter(mobid)
		_Mobs.push_back(_Mob)
	return _Mobs

func getRoomIds()->Array:
	var _ids:Array=getRooms().map(func(x):return(x.roomID))
	return _ids

func processTime(_dt:int):
	for mobid in Mobs:
		GR.getUniqueCharacter(mobid).processTime(_dt)
	for room in getRooms():
		room.processTime(_dt)	

func getRoomByCell(cell:Vector2i)->Variant:
	for r:DungeonRoom in getRooms():
		if(r.getCell()==cell):
			return r
	return null
		
func getRooms()->Array[DungeonRoom]:
	var result:Array[DungeonRoom] = []
	
	for r in get_children():
		#if(r is SubGameWorld):
		#	result.append_array(getRoomsRecursive(r))
		#elif(r is MapDecoration):
		#	continue
		if(r is DungeonRoom):
			result.append(r)
		
	return result
			
#func getRoomsRecursive(node):
#	var result = []
#	for r in node.get_children():
#			result.append(r)
#		elif(r is MapDecoration):
#			continue
#		else:
#			result.append_array(getRoomsRecursive(r))
#	
#	return result

func saveData()->Variant:
	var data ={	
		#"item":self.get_script().resource_path,	#get_script().get_global_name(),
		"scene" : get_scene_file_path(),
		"parent" : get_parent().get_path(),
		"pos_X": position.x,
		"pos_Y": position.y,
		"floorName":floorName,
		"ID": ID,
		"Mobs": Mobs,
		"randomiized":randomized,
		"reuse":reuse
	}
	return(data)

func beforeEnter():
	pass

func postLoad():
	pass
