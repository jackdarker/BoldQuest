## dispenses food or drinks 
class_name Dispenser extends LootContainer

# food is added to inventory
# for drinks you need vessel

@export var content:String = "fluid_blue"
@export var amount:int=3	#Note the content instance is generated in getLoot; if you take loot, you should decrease amount too

func _ready() -> void:
	if(label=="" || label=="some action"):
		label= "food dispenser"
	super()

func getLoot()->Array:
	timeSinceLooted=Global.main.getTime()
	if amount>0:
		var _item=GR.createItem(content)
		_item.amount=amount
		return [_item] 
	return ([])

# TODO some containers get hidden and respawn, others completly vanish
func lootContainer():
	timeSinceLooted=Global.main.getTime()
	#set_hidden(255)
