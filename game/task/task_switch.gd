class_name TaskSwitch extends Task

## toogles the state of a switch

var target:RoomInteractable

func getName()->String:
	return ("use "+target.getName())
	
func _init() -> void:
	super()
	ID="Switching"
	duration=5*60

func getResult()->Result:
	var _res:=Result.create(true,"")
	if(result==TASKRESULT.DONE):
		_res.Msg=char.getName()+" is done switching"
	else:
		_res.Msg=char.getName()+" is switching"
		
	return _res
	
func onDone():
	if char.isPlayer:
		target.trigger(char)
			
