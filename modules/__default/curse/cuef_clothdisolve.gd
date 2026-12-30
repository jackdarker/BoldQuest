class_name Cuef_ClothDisolve extends CurseEffect
	
func _init():
	ID="cuef_clothdisolve"

func get_desc():
	return("This curse causes the item to disolve on its own.")

func apply(unapply:bool=false):
	if(unapply):
		pass
	else:
		Global.hud.say("The "+curse.item.getName()+" dilsolves by itself ! ")
		curse.item.user.outfit.removeItem(curse.item.ID,Outfit.MODE_ADDITEM.FORCE | Outfit.MODE_ADDITEM.DESTROY)

func saveData()->Variant:
	var data =super()
	return data

func loadData(data:Dictionary):
	super(data)
