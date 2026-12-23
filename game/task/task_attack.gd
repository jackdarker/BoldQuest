class_name TaskAttack extends Task

# player or NPC might call Attack (=initiator)
# NPC have their own attack (whip, grab,slap)
# player can use hands, foot, head, knee, elbow
# can be intercepted by: flee, use item (combat-items), cast magic, submit
# participants cannot start or get involved in other task (move,talk)

# .char is initiator
# .charB is victim

# assign to charB !
var isStarted:=false

func _init() -> void:
	super()
	ID="Attack"
	duration=5*60

func getName()->String:
	return ("Attack "+charB.getName())

func getResult()->Result:
	var _res:=Result.create(true,"")
	if(result==TASKRESULT.DONE):
		_res.Msg=char.getName()+" is done fighting"
	else:
		_res.Msg=char.getName()+" is fighting"
		
	return _res

func onDone():
	if char.isPlayer:
		charB.getStat(StatEnum.Pain).modify(5)
		charB.getStat(StatEnum.Attitude).modify(-50)
		Global.main.getCurrentScene().menu("",true)    #TODO need to move this to processTime
	else:
		charB.getStat(StatEnum.Pain).modify(5)
		GR.createEffect("eff_encounter").applyTo(charB)

func processTime(_delta:int):
	if(result!=TASKRESULT.ONGOING):
		return
	progress=min(duration,progress+_delta)
	if(progress>=duration):
		result=TASKRESULT.DONE
		onDone()
	pass
