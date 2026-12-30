class_name Cuef_ClothChange extends CurseEffect

var newID:=""	## f.e. Panties_Plain

static func generateItem(oldItem:EquipmentBase)->Dictionary:
	var newItem=null
	var msg=""
	if(oldItem.getID()=="shorts_plain"):
		newItem=GR.createItem("panties_plain")
		msg="Your shorts tighten up until they appear like some panties."
	return {"item":newItem,"msg":msg}
	
func _init():
	ID="cuef_clothchange"

func get_desc():
	return("This curse causes the item to change into something else.")

func apply(unapply:bool=false):
	if(unapply):
		pass
	else:
		var _res=generateItem(self.curse.item)
		if(_res["item"]):
			self.curse.item.user.outfit.addItem(_res["item"],Outfit.MODE_ADDITEM.FORCE | Outfit.MODE_ADDITEM.DESTROY)
			Global.hud.say("The item transforms by itself ! "+_res["msg"])
		else:
			pass #TODO
		

func saveData()->Variant:
	var data =super()
	return data

func loadData(data:Dictionary):
	super(data)
