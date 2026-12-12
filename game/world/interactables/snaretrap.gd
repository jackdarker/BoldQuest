class_name SnareTrap extends RoomInteractable

## the trap triggers automatically, the game fires event onEnterRoom and forces a struggle-task on the player

var timeSinceDefused:=0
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
	#set_hidden(255)	TODO traps are hidden
	if(label=="" || label=="some action"):
		label= "trap"

func saveData()->Variant:
	var data = super()
	data["thougness"]=thougness
	if(victim):
		data["victimID"]=victimID
	return(data)

func postLoad():
	pass

func getIconOffset()->Vector2:
	return Vector2(1,-1)
	

func getAvailableActions(_char:Character)->Array[Task]:
	var _task
	var _task2
	if(_char==victim):
		_task= TaskStruggling.new()
		_task.target=self
		_task2= TaskStruggling.new()
		_task2.target=self
		_task.keepQuiet=true
		return [_task,_task2]
	else:
		_task= TaskSwitch.new()
		_task.target=self
	return [_task]

func processTime(_delta:int):
	if(timeSinceDefused>0 && ((Global.main.getTime()-timeSinceDefused)>primeTime)):
		timeSinceDefused=-1
		self.set_hidden(0)

func trigger(who:Character):
	GR.createEffect("eff_trapped").applyTo(who)	#the eff is used to block other actions
	thougness=maxThoughness
	victim=who
	Global.hud.say("You triggered a trap")
	Global.main.getCurrentScene().menu("",true)

func escaped(who:Character):
	who.effects.removeItemID("eff_trapped")
	#who.abortTask()
	victim=null
	Global.hud.say("You escaped from the trap")
	Global.main.getCurrentScene().menu("",true)
