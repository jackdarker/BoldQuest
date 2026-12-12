extends DungeonFloor

var RoomScene=load("res://game/world/dungeon_room.tscn")
var LootScene=load("res://game/world/interactables/lootcontainer.tscn")
var ExitScene=load("res://game/world/interactables/exit.tscn")
var BedScene=load("res://game/world/interactables/bed.tscn")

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
				var exit:RoomExit=ExitScene.instantiate()
				exit.target="MuseumEntry"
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
		pieces.push_back(p)
	return pieces

func _ready() -> void:
	self.ID="map_castle"
	self.floorName="Castle"
	super()

func beforeEnter():
	if(get_children().size()<=0):
		var pieces=_prepPieces()
		var _b=DungeonBuilder.new()
		_b.build(self,pieces,RandomNumberGenerator.new())
		for _r in _b.grid.keys():
			add_child(_b.grid[_r])
		for _p in pieces:
			if(!_p.placed):
				_p.free() 
		Global.World.setupMap(self.ID)
