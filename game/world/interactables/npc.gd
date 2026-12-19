class_name NPCIcon extends RoomInteractable

@export var ID:String=""

func getIconOffset()->Vector2:
	return Vector2(-1,1)
	
func getAvailableActions(_char:Character)->Array[Task]:
	var _mob=get_parent().getFloor().getMob(ID)
	if(_char.ID == _mob.ID):
		return []
	var _task=TaskTalk.new()
	_task.char=_char #Global.pc
	_task.charB=_mob
	var _task2=TaskAttack.new()
	_task2.char=_char #Global.pc
	_task2.charB=_mob
	return [_task,_task2]
