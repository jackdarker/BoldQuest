extends DungeonFloor


func _ready() -> void:
	self.ID="map_museum"
	self.floorName="Museum"
	super()
	var _char= GR.createCharacter("Lizardman")  #MobLizardman.new()
	_char.uniqueID+=str(GR.generateUniqueID())
	GR.addCharacterAsUnique(_char)
	_char.location="MuseumExhibit1"
	Mobs.push_back(_char.uniqueID)
