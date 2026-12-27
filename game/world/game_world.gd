class_name GameWorld extends Node2D

## contains all floors

#TODO when zooming out expand darkcenter to cover everything
#TODO func to modify darkness-area

#TODO:depending on "reuse", the map is scrapped after leaving if false or not if true
# this will force recreation when the player visits the map again
# scraping is triggered when switching floor

enum Direction {NORTH=1, EAST=2, SOUTH=4,WEST=8, NORTHEAST=3,SOUTHEAST=6,NORTHWEST=9,SOUTHWEST=12 }	# bitcoded
const AllDirections=[Direction.WEST, Direction.NORTH, Direction.EAST, Direction.SOUTH] # for playernav. only this directions
const GRID:int=64	#room to room grid
const HIGHLIGHT:=Color.CHOCOLATE

signal on_enter_room(room:DungeonRoom)

static func getOppositeDir(theDir):
	if(theDir == Direction.WEST):
		return Direction.EAST
	if(theDir == Direction.NORTH):
		return Direction.SOUTH
	if(theDir == Direction.EAST):
		return Direction.WEST
	if(theDir == Direction.SOUTH):
		return Direction.NORTH
	if(theDir == Direction.SOUTHWEST):
		return Direction.NORTHEAST
	if(theDir == Direction.SOUTHEAST):
		return Direction.NORTHWEST
	if(theDir == Direction.NORTHWEST):
		return Direction.SOUTHEAST
	if(theDir == Direction.NORTHEAST):
		return Direction.SOUTHWEST
	return -1
	
static func DirVector(d: int) -> Vector2i:
	match d:
		Direction.NORTH: return Vector2i(0, -1*GRID)
		Direction.EAST: return Vector2i(1*GRID, 0)
		Direction.SOUTH: return Vector2i(0, 1*GRID)
		Direction.WEST: return Vector2i(-1*GRID, 0)
		Direction.NORTHWEST: return Vector2i(-1*GRID, -1*GRID)
		Direction.NORTHEAST: return Vector2i(1*GRID, -1*GRID)
		Direction.SOUTHWEST: return Vector2i(-1*GRID, 1*GRID)
		Direction.SOUTHEAST: return Vector2i(1*GRID, 1*GRID)
	return Vector2i.ZERO

static func DirLabel(d: int) -> String:
	match d:
		Direction.NORTH: return "north"
		Direction.EAST: return "east"
		Direction.SOUTH: return "south"
		Direction.WEST: return "west"
		Direction.NORTHWEST: return "northwest"
		Direction.SOUTHWEST: return "southwest"
		Direction.NORTHEAST: return "northeNORTH"
		Direction.SOUTHEAST: return "southeast"
	return "?"

var roomScene = preload("res://game/world/dungeon_room.tscn")
var roomConnectionScene = preload("res://game/world/dungeon_connection.tscn")
var worldFloorScene = preload("res://game/world/dungeon_floor.tscn")
@onready var camera=$Camera2D
#@onready var mapview=$SubViewport
var astar:AStar2D
var astarIDToRoomIDMap:={}
var floorDict:={}	# {"floor1":floor1 ,...}		
var roomDict:={}	# {"floor1@room22":room22 ,...}
var cells:={}	# {"floor1":{(0,0):room22, (0,1):room23} ,...}
var lastAimedRoomID:=""
var highlightedRoom:DungeonRoom

func _ready()->void:
	astar = AStar2D.new()
	# load all the (persistent) maps and merge them into world
	var mapFloors = GR.getMapFloors() # {"mapMuseum": "res://modules/__default/world/dungeon/map_museum.tscn",	"mapMansion": "res://modules/__default/world/dungeon/map_mansion.tscn"}
	for mapID in mapFloors:
		var mapPath = mapFloors[mapID]
		var mapObject = load(mapPath).instantiate()
		add_child(mapObject)
	#setupMaps()
	
func setupMaps():	
		#if(mapObject.get("canMeetNPCs")):
		#	newWorldFloor.canMeetNPCs = mapObject.canMeetNPCs
		
	var FluidMap:Dictionary=GR.getModuleFlag("Default","FluidMap",{})
	if FluidMap.is_empty():
		var colors:=["fluid_red","fluid_blue"]
		var fluids:=["eff_arousable","eff_nausea"]
		fluids.shuffle()
		for i in colors.size():
			FluidMap[colors[i]]=fluids[i]
		GR.setModuleFlag("Default","FluidMap",FluidMap)
	
	floorDict={}
	roomDict={}
	cells={}
	for f in get_children():
		if(f.has_method("getRooms")):
			#if(floorDict.has(f.ID)):
			#	assert(false)
			floorDict[f.ID] = f
			if(!cells.has(f.ID)):
				cells[f.ID] = {}
			var _cells = f.getRooms()
			
			for cell in _cells:	#fix position in case wasnt placed accuratly
				cell.global_position.x = round(cell.global_position.x / GRID) * GRID
				cell.global_position.y = round(cell.global_position.y / GRID) * GRID
				
				registerRoom(f.ID, cell)
	#camera.get_viewport()
	addTransitions()
	#aimCamera("room 1",true)

func setupMap(floorID:String):
	clearFloor(floorID)
	for f in get_children():
		if(f.has_method("getRooms") && f.ID==floorID):
			#if(floorDict.has(f.ID)):
			#	assert(false)
			floorDict[f.ID] = f
			if(!cells.has(f.ID)):
				cells[f.ID] = {}
			var _cells = f.getRooms()
			
			for cell in _cells:	#fix position in case wasnt placed accuratly
				cell.global_position.x = round(cell.global_position.x / GRID) * GRID
				cell.global_position.y = round(cell.global_position.y / GRID) * GRID
				
				registerRoom(f.ID, cell)
	addTransitions([floorID])

## ticks all rooms
func processTime(_dt:int):
	for floor in floorDict.values():
		floor.processTime(_dt)
	pass

func hasRoom(floorid: String, pos: Vector2)->bool:
	if(!cells.has(floorid)):
		return false
	
	if(!cells[floorid].has(pos)):
		return false
	if(!cells[floorid][pos]):
		return false
	return true

func getRoomByID(id:String)->DungeonRoom:
	if(!roomDict.has(id)):
		return null
	return roomDict[id]

func applyDirection(pos: Vector2, dir:Direction):
	var newpos = pos
	if(dir == Direction.WEST):
		newpos.x -= 1
	elif(dir == Direction.NORTH):
		newpos.y -= 1
	elif(dir == Direction.EAST):
		newpos.x += 1
	elif(dir == Direction.SOUTH):
		newpos.y += 1
	return newpos

## returns the roomid of the connected room in direction 	
func applyDirectionID(roomid: String, dir:Direction) -> String:
	var room = getRoomByID(roomid)
	if(!room):
		return ""
	var currentFloor = room.getFloorID()
	var newroom
	var newpos = applyDirection(room.getCell(), dir)
	if(hasRoom(currentFloor, newpos)):
		newroom = cells[currentFloor][newpos]
		if room.has_door(dir) && newroom.has_door(GameWorld.getOppositeDir(dir)):
			return newroom.roomID
	return ""
	
func canGoID(roomid: String, dir):
	var room = getRoomByID(roomid)
	if(!room):
		return false
	
	return canGo(room.getFloorID(), room.getCell(), dir)
	
func canGo(floorid: String, pos: Vector2, dir):
	if(!hasRoom(floorid, pos)):
		return false
	var pos2 = applyDirection(pos, dir)
	if(!hasRoom(floorid, pos2)):
		return false
	
	var room1 = cells[floorid][pos]
	var room2 = cells[floorid][pos2]
	return(room1.doors & dir)

func getConnectedRooms(roomid: String)->Array:
	var _rooms:Array=[applyDirectionID(roomid,Direction.WEST),
		applyDirectionID(roomid,Direction.NORTH),
		applyDirectionID(roomid,Direction.EAST),
		applyDirectionID(roomid,Direction.SOUTH)]
	return(_rooms.filter(func(x):return(x!="")))

func registerRoom(floorid, room:DungeonRoom):
	var pos:Vector2 = room.getCell()
	if(hasRoom(floorid, pos)):
		Log.error("Map Error: there is already a room at cell "+str(pos)+" floor: "+str(floorid)+" roomid: "+str(room.roomID))
		room.queue_free()
		return
		
	if(!room.roomID):
		Log.error("Map Error: room at "+str(pos)+" has no roomID")
	else:
		if(roomDict.has(room.roomID) && roomDict[room.roomID]):
			Log.error("Map Error: room with id "+room.roomID+" is already registered")
			room.queue_free()
			return
		roomDict[room.roomID] = room
	
	if(!cells.has(floorid)):
		cells[floorid] = {}
	
	cells[floorid][pos] = room
	room.astarID = astar.get_available_point_id()
	astar.add_point(room.astarID, pos)
	astarIDToRoomIDMap[room.astarID] = room.roomID
	room.onEnter.connect(entering_room)

func clearFloor(floorID:String):
	if(!cells.has(floorID)):
		return
	var floorcells = cells[floorID]
	for pos in floorcells.keys():
		var _room = floorcells[pos]
		
		roomDict.erase(_room.roomID)
		for otherRoomAStarID in _room.astarConnections:
			if(astar.has_point(otherRoomAStarID)):
				astar.disconnect_points(_room.astarID, otherRoomAStarID)
		
		astar.remove_point(_room.astarID)
		astarIDToRoomIDMap.erase(_room.astarID)
		
		_room.queue_free()
		floorcells.erase(pos)
	#floorDict.erase(floorID)	TODO 
	
## builts the connections between rooms
# this checks neighboring rooms and their can... properties
func addTransitions(floorIDs:Array = []):
	if(floorIDs.size()<=0):
		floorIDs = cells.keys()
	
	for floorid in floorIDs:
		var floorcells = cells[floorid]
		var connectors = []
		for pos in floorcells:
			var _room = floorcells[pos]
			for extraAstarConnection in _room.astarConnectedTo:
				var extraRoom = getRoomByID(extraAstarConnection)
				if(extraRoom != null):
					astar.connect_points(_room.astarID, extraRoom.astarID)
					_room.astarConnections.append(extraRoom.astarID)
			#TODO oneway connections
			# update connector for each cell: connectors[[E-Room,W-Room]]={leftToright:true,rightToleft:false}
			# or   connectors[[N-Room,S-Room]]={NToS:false}
			# 
			if(canGo(floorid, pos, Direction.EAST) && canGo(floorid, pos+Vector2(1,0), Direction.WEST)):
				var transitionLine = roomConnectionScene.instantiate()
				_room.add_child(transitionLine)
				transitionLine.global_position = (pos + Vector2(0.5, 0))*GRID
				
				var nextRoomID = applyDirectionID(_room.roomID, Direction.EAST)
				var nextRoom = getRoomByID(nextRoomID)
				astar.connect_points(_room.astarID, nextRoom.astarID)
				_room.astarConnections.append(nextRoom.astarID)
				
			if(canGo(floorid, pos, Direction.SOUTH) && canGo(floorid, pos+Vector2(0,1), Direction.NORTH)):
				#print("ADD TRANSITION FROM "+str(pos)+" TO SOUTH")
				var transitionLine = roomConnectionScene.instantiate()
				transitionLine.rotation_degrees = 90
				_room.add_child(transitionLine)
				transitionLine.global_position = (pos + Vector2(0, 0.5))*GRID
				
				var nextRoomID = applyDirectionID(_room.roomID, Direction.SOUTH)
				var nextRoom = getRoomByID(nextRoomID)
				astar.connect_points(_room.astarID, nextRoom.astarID)
				_room.astarConnections.append(nextRoom.astarID)
			
			if(canGo(floorid, pos, Direction.EAST) && !canGo(floorid, pos+Vector2(1,0), Direction.WEST)):
				_room.doors = _room.doors & (Direction.WEST | Direction.NORTH | Direction.SOUTH)
			if(canGo(floorid, pos, Direction.WEST) && !canGo(floorid, pos+Vector2(-1,0), Direction.EAST)):
				_room.doors = _room.doors & (Direction.EAST | Direction.NORTH | Direction.SOUTH)
			if(canGo(floorid, pos, Direction.SOUTH) && !canGo(floorid, pos+Vector2(0,1), Direction.NORTH)):
				_room.doors = _room.doors & (Direction.EAST | Direction.NORTH | Direction.WEST)
			if(canGo(floorid, pos, Direction.NORTH) && !canGo(floorid, pos+Vector2(0,-1), Direction.SOUTH)):
				_room.doors = _room.doors & (Direction.EAST | Direction.SOUTH | Direction.WEST)

func switchToFloor(floorID):
	var prevfloor
	for myfloorid in floorDict:
		var floor=floorDict[myfloorid]
		if(floor.visible && floorID!=floorID):
			prevfloor=floor
		floor.visible = (myfloorid == floorID)
	
	if(prevfloor && !prevfloor.reuse):
		clearFloor(prevfloor.ID)

#region camera
func aimCamera(roomID, instantly:bool = false) -> bool:
	if(!(roomID is String)): # getRoomByID expects a string
		return false
	var room = getRoomByID(roomID)
	
	if(!room):
		return false
		
	switchToFloor(room.getFloorID())
	camera.global_position = room.global_position
	
	if(highlightedRoom):
		highlightedRoom.setHighlighted(false)
	highlightedRoom = room
	highlightedRoom.setHighlighted(true)
	
	lastAimedRoomID = roomID
	if(instantly):
		camera.reset_smoothing()
	return true

func zoomIn(mult:float = 1.0):
	camera.zoom *= 1.1 * mult
	updateDarknessSize()

func zoomOut(mult:float = 1.0):
	camera.zoom *= 0.9 / mult
	updateDarknessSize()

func zoomRaw(mult:float = 1.0):
	camera.zoom *= mult
	camera.zoom.x = clamp(camera.zoom.x, 0.2, 5.0)
	camera.zoom.y = clamp(camera.zoom.y, 0.2, 5.0)
	updateDarknessSize()

func zoomReset():
	camera.zoom = Vector2(1.0, 1.0)
	updateDarknessSize()

func updateDarknessSize():
	pass #TODO
#endregion

func entering_room(room:DungeonRoom):
	on_enter_room.emit(room)

#func _on_bt_w_pressed() -> void:
#	if(canGoID(highlightedRoom.roomID,Direction.WEST)):
#		aimCamera(applyDirectionID(highlightedRoom.roomID,Direction.WEST))


#func _on_bt_e_pressed() -> void:
#	if(canGoID(highlightedRoom.roomID,Direction.EAST)):
#		aimCamera(applyDirectionID(highlightedRoom.roomID,Direction.EAST))


func _on_bt_zoom_out_pressed() -> void:
	zoomOut()


func _on_bt_zoom_in_pressed() -> void:
	zoomIn()
