
class_name SnareTrap extends Trap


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
	#else:
	#	_task= TaskSwitch.new()	#TODO just for test
	#	_task.target=self
	#return [_task]
	return []

func walk(who:Character)->Result:
	var _res=Result.create(true,"")
	#TODO perception and crawling helps to spot the trap
	trigger.call_deferred(who)	#deffered because the move would clearOutput
	
	return _res

func trigger(who:Character):
	
	super(who)

func escaped(who:Character):
	who.effects.removeItemID("eff_trapped")
	GR.createEffect("eff_kneel").applyTo(who)
	#who.abortTask()
	victim=null
	Global.hud.say("You escaped from the trap but are now on your knees.")
	Global.main.getCurrentScene().menu("",true)
