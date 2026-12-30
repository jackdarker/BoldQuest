## Abstract trap-base for traps in room
class_name Trap extends RoomInteractable

## the trap triggers automatically, the game fires event onEnterRoom and forces a struggle-task on the player

var timeSinceTriggered:=0	## when was the trap triggered; <=0 untriggered, >0 triggered-need to rearm 
@export var primeTime:=60*60	## delay in min. until the trap is re-armed
@export var maxThoughness:=100	## how though it is to escape from the trap
var thougness:=0

var wrefVictim:WeakRef=null
var victim:Character:
	set(value):
		if(value):
			_victimID=value.uniqueID
			wrefVictim=weakref(value)
		else:
			_victimID=""
			wrefVictim=null
	get:
		return(wrefVictim.get_ref() if wrefVictim else null)

var _victimID:=""	#see saveData
var victimID:String:
	set(value):
		victim=Global.pc	#TODO how to get char from ID
	get():
		return _victimID


func _ready() -> void:
	super()
	set_hidden(255)	#traps are hidden
	if(label=="" || label=="some action"):
		label= "trap"

func saveData()->Variant:
	var data = super()
	data["thougness"]=thougness
	if(victim):
		data["victimID"]=victimID
	if(timeSinceTriggered>0):
		data["timeSinceTriggered"]=timeSinceTriggered
	return(data)

func postLoad():
	pass

func getIconOffset()->Vector2:
	return Vector2(1,-1)

func processTime(_delta:int):
	if(timeSinceTriggered>0 && ((Global.main.getTime()-timeSinceTriggered)>primeTime)):
		timeSinceTriggered=-1
		self.set_hidden(255)

func trigger(who:Character):
	GR.createEffect("eff_trapped").applyTo(who)	#the eff is used to block other actions
	thougness=maxThoughness
	victim=who
	timeSinceTriggered=Global.main.getTime()
	self.set_hidden(0)
	Global.hud.say("You triggered a trap")
	Global.main.getCurrentScene().menu("",true)

## called when walking into a room with the trap
func walk(_who:Character)->Result:
	var _res=Result.create(false,"")
	return _res

## called when using some interactable (lootcontainer)
func touch(_who:Character)->Result:
	var _res=Result.create(false,"")
	return _res
