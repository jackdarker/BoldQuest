class_name NPCIcon extends RoomInteractable

@export var ID:String=""

func getIconOffset()->Vector2:
	return Vector2(-1,1)
	
func getAvailableActions(_char:Character)->Array[Task]:
	var _mob=get_parent().getFloor().getMob(ID)
	var _tasks:Array[Task]=[]
	if(_char.ID == _mob.ID):
		return _tasks
		
	var _task=TaskInspect.new()
	_task.target=_mob
	_tasks.push_back(_task)
	if(_mob.effects.hasItemID("eff_knockedout")):
		return _tasks	# no further attacking
		
	_task=TaskTalk.new()
	_task.char=_char #Global.pc
	_task.charB=_mob
	_tasks.push_back(_task)
	_task=TaskAttack.new()
	_task.char=_char #Global.pc
	_task.charB=_mob
	_tasks.push_back(_task)
	return _tasks
