extends DungeonFloor

var RoomScene=load("res://game/world/dungeon_room.tscn")

var pieces:Array[DungeonRoom]
func _prepPieces():
	pieces.clear()
	for i in 20:
		var p=RoomScene.instantiate()
		p.mandatory=true
		match(i):
			0:
				p.roomID="CastleEntry"
				p.roomName=p.roomID
				p.roomDescription="Arrival Portal"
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
			_:
				p.mandatory=false
				p.roomID="Room"+str(i)
				p.roomName=p.roomID
				p.roomDescription="some room"
		pieces.push_back(p)


func _ready() -> void:
	self.ID="Castle"
	if(get_children().size()<=0):
		_prepPieces()
		var _b=DungeonBuilder.new()
		_b.build(self,pieces,RandomNumberGenerator.new())
		for _r in _b.grid.keys():
			add_child(_b.grid[_r])
