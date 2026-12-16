class_name CurseEffect extends Object

var uniqueID:int = -1
var ID:String = "Unknown"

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

func saveData()->Variant:
	var data ={	
		"UID":uniqueID,
		"ID":ID,
	}
	return data

func loadData(data:Dictionary):
	uniqueID=data["UID"]
	ID=data["ID"]
