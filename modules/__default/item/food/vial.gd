extends ItemBase

# This is a special item that can contain other items and is not destroid on use

var content:ItemBase
var size:int=2

func _init():
	super()
	ID="vial"
	tags.push_back(ItemTagEnum.Consumable)
	tags.push_back(ItemTagEnum.Tool_Vessel)

func getName()->String:
	if content:
		return ("vial ("+str(content.amount)+"x "+content.getName()+")")
	return "vial"

func getDescription()->String:
	if content:
		return ("A small vial that carries "+str(content.amount)+" sips of "+content.getName()+".It could carry "+str(size)+ " sips.")
	return "A small vial that is empty. It could carry "+str(size)+ " sips."

func getPossibleActions():
	return [ 
		{	"name": "drink",
			"description": "drink it",
		}]
		
func canDo(action,_target)->Result:
	if(action=="drink"):
		if content:
			return content.canDo(action,_target)
		else:
			return (Result.create(false,"The vessel is empty."))		
	return (Result.create(false,""))

func doAction(action:String,target)->Result:
	var _res=Result.create(true,"")
	if(action=="drink"):
		if content:
			_res=content.doAction(action,target)	
			#Note: doAction calls destroyMe but fails as its not in Inventory; Need to manage manually
			if(content.amount>=2):
				content.amount-=1
				_res.Msg=_res.Msg+"The vessel now holds "+str(content.amount)+" sips."
			else:
				content=null
				_res.Msg=_res.Msg+"The vessel is now empty."
	return _res
	
func loadData(data:Dictionary):
	super(data)
	if data.has("content"):
		content=GR.createItem(data["content"].ID)
		content.loadData(data["content"])
		
func saveData()->Variant:
	var data=super()
	if content:
		data["content"]=content.saveData()
	return data
