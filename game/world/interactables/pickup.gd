class_name Pickup extends RoomInteractable

@export var itemScript:GDScript
var item:ItemBase

func getIconOffset()->Vector2:
	return Vector2(1,1)
	
func getAvailableActions(_char:Character)->Array[Task]:
	var _task=TaskTake.new()
	_task.target=self

	return [_task]

func getItem()->ItemBase:
	if(item):
		return item
	else:
		return itemScript.new()

## called when the item is really taken
func onPickup():
	queue_free()
	pass
