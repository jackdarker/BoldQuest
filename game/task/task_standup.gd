class_name TaskStandup extends Task


func _init() -> void:
	super()
	ID="Standup"
	duration=5*60

func getName()->String:
	return ("stand up")

func getResult()->Result:
	var _res:=Result.create(true,"")
	if(result==TASKRESULT.DONE):
		_res.Msg=char.getName()+" is now standing"
	else:
		_res.Msg=char.getName()+" is trying to standup"
		
	return _res

func canRun()->Result:
	var _res:=Result.create(true,"")
	if !char.effects.getItemByID("eff_kneel"):
		_res.OK=false
		_res.Msg="not kneeling"
	elif char.getStat(StatEnum.Fatigue).value>60:
		_res.OK=false
		_res.Msg="You are to fatigued to stand up."
	#TODO situations where we cant standup (swimming, stuck in trap)? 
	# exhausted, bound
	return _res


func onDone():
	char.effects.removeItemID("eff_kneel")
	if char.isPlayer:
		Global.main.getCurrentScene().menu("",true)    #TODO need to move this to processTime
