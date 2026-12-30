## floods the room with gas for some time
class_name GasTrap extends Trap

#TODO gives the hold-breath option that you can use to avoid damage; but if you take breather you take big damage
# run out of breath after short time or if strained by something (difficulty to walk, beeing stuck, ) 

#TODO color overlay of room: pink=lust, green=poison, blue=dizzy, red=frenzy

@export var lingersFor:=30*60	## how long does the gas stay
@export var gasEffect:=""	##

func saveData()->Variant:
	var data = super()
	data["lingersFor"]=lingersFor
	if(victim):
		data["gasEffect"]=gasEffect
	return(data)

func getAvailableActions(_char:Character)->Array[Task]:
	#TODO hold breath
	return []

func walk(who:Character)->Result:
	var _res=Result.create(true,"")
	#TODO perception and crawling helps to spot the trap
	trigger.call_deferred(who)
	return _res
