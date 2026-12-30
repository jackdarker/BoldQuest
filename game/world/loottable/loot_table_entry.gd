class_name LootTableEntry extends Resource
@export var price:float
@export var ID:String

#TODO: it should be possible to distribute some unique items (the player can find only 1 of them)
# either check whats in player inventory + check what is placed in rooms/lootcontainers
# or pre-create those items in a stash and pull them from this stash
# or inject/remove from table dynamically

static func create(_price:float,_ID:String)->LootTableEntry:
	var _x=LootTableEntry.new()
	_x.price=_price
	_x.ID=_ID
	return(_x)
