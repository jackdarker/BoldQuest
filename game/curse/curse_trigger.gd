class_name CurseTrigger extends Object

# each curse has a trigger that evaluates if the curse gets triggered

func _init():
	pass

var wrefCurse:WeakRef=null 
var curse:Curse:
	set(value):
		wrefCurse=weakref(value)
	get:
		return(wrefCurse.get_ref())

func onEquip():
	return(false)

func onUnequip():
	return(true) #by default trigger unapply when unequipped
	
func onTimeChange(_time):
	return(false)
	
func get_desc():
	return("")
