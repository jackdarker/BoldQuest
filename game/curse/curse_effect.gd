class_name CurseEffect extends Object

#TODO a effect that infects other items with its curse
# a effect that changes multiple colth items at once (Maid-outfit curse)


var uniqueID:int = 0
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
	
func apply(_unapply:bool=false):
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
