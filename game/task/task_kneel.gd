class_name TaskKneel extends Task


func _init() -> void:
	super()
	ID="Kneel"
	duration=1*60

func getName()->String:
	return ("go on your knees")

func getResult()->Result:
	var _res:=Result.create(true,"")
	if(result==TASKRESULT.DONE):
		_res.Msg=char.getName()+" is now kneeling"
		
	return _res

func canRun()->Result:
	var _res:=Result.create(true,"")
	if char.effects.getItemByID("eff_kneel"):
		_res.OK=false
		_res.Msg="already kneeling"
	#TODO situations where we cant kneel (swimming, stuck in trap)? 
	return _res


func onDone():
	var _eff=GR.createEffect("eff_kneel")
	_eff.applyTo(char)
	if char.isPlayer:
		Global.main.getCurrentScene().menu("",true)    #TODO need to move this to processTime
