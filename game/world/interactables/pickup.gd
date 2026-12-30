class_name Pickup extends RoomInteractable

@export var itemRef:GDScript
var item:ItemBase:
	set(value):
		item=value
		itemRef=null
	get():
		return item
		
@warning_ignore("unused_variable")
var _item:Dictionary:	#hack for save/load
	set(value):
		var _itemInst=GR.createItem(value["ID"])
		_itemInst.loadData(value)
		item=_itemInst

func saveData()->Variant:
	var data = super()
	data["itemRef"]=itemRef
	if(item):
		data["_item"]=item.saveData()
	return(data)

func postLoad():
	pass

func getIconOffset()->Vector2:
	return Vector2(1,-1)
	
func getAvailableActions(_char:Character)->Array[Task]:
	var _task=TaskTake.new()
	_task.target=self
	return [_task]

func getItem()->ItemBase:
	if(!item):
		item=itemRef.new()
	return item
	
## called when the item is really taken
func onPickup():
	queue_free()
	pass
