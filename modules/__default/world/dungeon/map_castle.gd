extends DungeonFloor

var RoomScene=load("res://game/world/dungeon_room.tscn")
var LootScene=load("res://game/world/interactables/lootcontainer.tscn")
var ExitScene=load("res://game/world/interactables/exit.tscn")
var BedScene=load("res://game/world/interactables/bed.tscn")
var AltarScene=load("res://game/world/interactables/altar.tscn")
var DispenserScene=load("res://game/world/interactables/dispenser.tscn")

func _prepPieces()->Array[DungeonRoom]:
	var pieces:Array[DungeonRoom]=[]
	for i in 20:
		var p=RoomScene.instantiate()
		p.mandatory=true
		match(i):
			0:
				p.roomID="CastleEntry"
				p.roomName=p.roomID
				p.roomDescription="Arrival Portal"
				p.doors=GameWorld.Direction.WEST | GameWorld.Direction.SOUTH
				var exit:RoomExit=ExitScene.instantiate()
				exit.target="CastleExit"
				exit.floorID="map_museum"
				p.add_child(exit)				
			1:
				p.doors=GameWorld.Direction.EAST | GameWorld.Direction.WEST 
				p.roomID="Gallery"
				p.roomName=p.roomID
				p.roomDescription=p.roomID
			2:
				p.doors=GameWorld.Direction.EAST
				p.roomID="Chapel"
				p.roomName=p.roomID
				p.roomDescription=p.roomID
				var altar:Altar=AltarScene.instantiate()
				p.add_child(altar)
			3:
				p.doors=GameWorld.Direction.EAST | GameWorld.Direction.NORTH 
				p.roomID="Smithy"
				p.roomName=p.roomID
				p.roomDescription=p.roomID
			4:
				p.doors=GameWorld.Direction.WEST
				p.roomID="Apothecary"
				p.roomName=p.roomID
				p.roomDescription=p.roomID
				var disp:Dispenser=DispenserScene.instantiate()
				p.add_child(disp)
			5,6,7,8:
				p.roomID="Catacombs"+str(i)
				p.roomName=p.roomID
				p.roomDescription=p.roomID
			9,10:
				p.roomID="Bedroom"+str(i)
				p.roomName=p.roomID
				p.roomDescription=p.roomID
				var lootc:LootContainer=LootScene.instantiate()
				lootc.lootTableID="loot_museum"
				p.add_child(lootc)
				var bed:Bed=BedScene.instantiate()
				p.add_child(bed)
			12,13,14:
				p.roomID="StorageRoom"+str(i)
				p.roomName=p.roomID
				p.roomDescription=p.roomID
				p.doors=GameWorld.Direction.SOUTH
				var lootc:LootContainer=LootScene.instantiate()
				lootc.lootTableID="loot_museum"
				p.add_child(lootc)
			_:
				p.mandatory=false
				p.roomID="Hallway"+str(i)
				p.roomName=p.roomID
				p.roomDescription="some room"
		if(i>0):
			p.roomID=self.ID+"@"+p.roomID
		p.name=p.roomName	#Hack: dont autogenerate node-name as load does not recover them @Node2D@22 -> _Node2D_22
		pieces.push_back(p)
	return pieces

func _ready() -> void:
	self.ID="map_castle"
	self.floorName="Castle"
	super()

func beforeEnter():
	if(GR.getFlag("Default.ResetCastle",false)):
		GR.setFlag("Default.ResetCastle",false)
		Util.delete_children(self)
		for i in Mobs.size():
			i-=1
			GR.deleteUniqueCharacter(Mobs[i])
			Mobs.remove_at(i)
		
	if(get_children().size()<=0):
		var pieces=_prepPieces()
		var _b=DungeonBuilder.new()
		_b.build(self,pieces,GR.rng)
		for _r in _b.grid.keys():
			add_child(_b.grid[_r])
		for _p in pieces:
			if(!_p.placed):
				_p.free() 
		Global.World.setupMap(self.ID)
		Global.pc.inventory.addItem(GR.createItem("vial"))	#TODO
	
	Global.pc.location="CastleEntry"

func processTime(_dt:int):
	super(_dt)
	# add characters
	var _chars=["Lizardman","JellyFish","Lizardman"]
	if(self.Mobs.size()<_chars.size()):
		var _char = GR.createCharacter(_chars[self.Mobs.size()])
		_char.uniqueID+=str(GR.generateUniqueID())
		GR.addCharacterAsUnique(_char)
		var room=pickRoomForMob()
		if(room):
			_char.location=room.roomID
			Mobs.push_back(_char.uniqueID)
			Global.hud.say(_char.ID +" appeared in "+room.roomID)

	# remove some traps and spawn elsewhere
	var _maxTraps = 4
	# check all rooms with traps
	var _traps=get_tree().get_nodes_in_group("Trap")
	var _trapstotal=0
	for i in _traps.size():
		i-=1
		var _trap=_traps[i] as RoomInteractable
		if(!self.is_ancestor_of(_trap)):
			continue
		_trapstotal+=1
	# pick random rooms without traps and add something	


## dont place in player room or close by
func pickRoomForMob()->DungeonRoom:
	var r_pool:=[]
	var player_cell=Global.World.getRoomByID(Global.pc.location)
	for _r in self.getRooms():
		if(player_cell.getCell()-_r.getCell()).abs()<Vector2i(1,1):
			continue
		r_pool.push_back(_r)
	if(r_pool.size()>0):
		var _r =r_pool[GR.rng.randi_range(0, r_pool.size() - 1)]
		return _r
	return null
