class_name CurseTrigger extends Object

# each curse has a trigger that evaluates if the curse gets triggered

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

func onEquip():
	return(false)

func onUnequip():
	return(true) #by default trigger unapply when unequipped
	
func onTimeChange(_time):
	return(false)
	
func get_desc():
	return("")

func saveData()->Variant:
	var data ={	
		"UID":uniqueID,
		"ID":ID,
	}
	return data

func loadData(data:Dictionary):
	uniqueID=data["UID"]
	ID=data["ID"]
