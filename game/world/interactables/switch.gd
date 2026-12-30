## manually operated switch
class_name Switch extends RoomInteractable

## switch can do..
## - toogle variable
## - start interaction scene

@export var can_toogle:=false	## if true switch can be toggled between on&off, otherwise only switch to opposite of initial state
@export var repeatable:=1	## switch can be activated this number times; unlimited if <0
@export var initial:=false ## initial state
@export var GlobalFlag:=""  ## name of the Global Flag this is conencted to "Default.MySwitch1"
var state:=false
var counter:=0

func _ready() -> void:
	super()
	if(label=="" || label=="some action"):
		label= "switch"
	state=initial

func saveData()->Variant:
	var data = super()
	data["state"]=state
	data["counter"]=counter
	return(data)

func postLoad():
	pass

func getIconOffset()->Vector2:
	return Vector2(1,-1)
	
func getAvailableActions(_char:Character)->Array[Task]:
	var tasks:Array[Task]=[]
	var _task
	_task=TaskInspect.new()
	_task.target=self
	if(_char.interuptableByTask(_task) ):
		tasks.push_back(_task)
	_task=TaskSwitch.new()
	_task.target=self
	if(_char.interuptableByTask(_task) ):
		tasks.push_back(_task)
	return tasks

func trigger(who:Character):
	var doit=true
	if who.isPlayer:
		if can_toogle==false && state != initial:
			doit=false
			Global.hud.say("This switch cannot be toggled. It seems to be "+["inactive","activated"][int(state)])
		if repeatable>=0 && repeatable<=counter:
			doit=false
			Global.hud.say("For some reason, this contraption does not react on your attempts.")
		if doit:
			state=!state
			if GlobalFlag!="":
				GR.setFlag(GlobalFlag,state)
			Global.hud.say("The contraption is now "+ ["inactive","activated"][int(state)])
