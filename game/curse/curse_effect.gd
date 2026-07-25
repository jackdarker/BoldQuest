class_name CurseEffect extends Object

func _init():
	pass

var wrefCurse:WeakRef=null 
var curse:Curse:
	set(value):
		wrefCurse=weakref(value)
	get:
		return(wrefCurse.get_ref())

func canUnequip():
	return(Result.create(true,"unequipable"))

func get_desc():
	return("")
	
func apply(unapply:bool=false):
	pass # //override to do something!
