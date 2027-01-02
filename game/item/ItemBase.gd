class_name ItemBase extends Node

#Note: this is also baseclass for skills and equip !

var uniqueID:int = -1
var ID:String = "Unknown"
var wrefInventory:WeakRef=null
var wrefCharacter:WeakRef=null 
var user:Character:
	set(value):
		wrefCharacter=weakref(value)
	get:
		return(wrefCharacter.get_ref() if wrefCharacter else null)
		
var amount:int = 1:
	set(value):
		amount=value
		if(value<=0):
			destroyMe()
	get:
		return amount

var bonus:Array=[]	#buff or curses
var tags:Array=[]
		
#override this and set ID !
func _init():
	pass

#region subversion
## override this to return subversions of an item: potion_blue, potion_red,... 
func getSubversions()->Array[String]:
	return[]
	
## alters the ID to a subversion; you might need to override to make extra adjustments
## see also GlobalRegistry
func setSubversion(_ID:String):
	if(getSubversions().has(_ID)):
		ID=_ID
#endregion

func isEquipable()->bool:
	return (getEquipable().size()>0)
	
#override this !
func getEquipable()->Array:
	return []

#override this !
func getName()->String:
	return (self.getID())

#override this !
func getDescription()->String:
	return ("some "+getName())

func getUID()-> int:
	return uniqueID
	
func getID()-> String:
	return ID

func getTags()->Array:
	return tags


func hasTags(_tags:Array)->bool:
	var _res=true
	for tag in _tags:
		_res=_res && tags.has(tag)
	return(_res);


#override this !
func getInventoryImage()->String:
	return "res://assets/images/icons/ic_unknown.svg"

#override this !
func canStack()->bool:
	return false

#override this !	
func tryCombine(_otherItem)->bool:
	amount += _otherItem.amount
	return true

func canUseInCombat()->bool:
	return false

# gives a list of actions when in inventory-ui
func getPossibleActions():
	return [ ]
		#{	"name": "Charge it!",
			#"scene": "UseItemLikeInCombatScene",
			#"description": "Charge the thing",
		#}

#TODO target is always Character?
func canDo(_action:String,_target:Character)->Result:
	return (Result.create(false,""))

func doAction(_action:String,_target:Character)->Result:
	return Result.create(false,"")

func getPrice():
	return 30

var __destroyInProcess:int=0
func destroyMe():
	if(wrefInventory == null):
		return
	if __destroyInProcess<=0:
		__destroyInProcess=1
		wrefInventory.get_ref().removeItem(self,self.amount)
		queue_free()
		#__destroyInProcess=0
		

func onTimeChange(now):		#TODO not called yet!
	for n in bonus:
		n.onTimeChange(now)

func useCharge(_amount = 1):
	#charges -= amount
	#if(charges <= 0):
	#	charges = 0
		#destroyMe()
	pass

func getCharges():
	return 0

func getDamageRange():
	return [20, 40]

func loadData(data:Dictionary):
	amount=data["cnt"]
	if data.has("curse"):
		for item in data["curse"].values():
			var _item=Curse.new()	#TODO there will never be different curse-class
			_item.loadData(item)
			bonus.push_back(_item)
			_item.relinkItem(self)
			
func saveData()->Variant:
	var data ={	
		#"item":self.get_script().resource_path,	#get_script().get_global_name(),
		#"scene" : get_scene_file_path(),
		#"parent" : get_parent().get_path(),
		"UID":uniqueID,
		"ID": ID,
		"cnt": amount,
	}
	data["curse"]={}
	var i:int=0
	for curse in bonus:
		if(curse is Curse):
			data["curse"][str(i)]=curse.saveData()
		i+=1
	return(data)
