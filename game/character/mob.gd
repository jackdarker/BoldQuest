
class_name Mob extends Character

func _init():
	super()
	status.addItem(Status.create(StatEnum.Attitude,0,-100,100))
	status.addItem(Status.create(StatEnum.Boredom,0,0,100))
	status.addItem(Status.create(StatEnum.Sleeping,0,0,100))
	status.addItem(Status.create(StatEnum.Delay,0,0,100))

func think():
	var room=Global.World.getRoomByID(location)
	var newTask
	if(room):
		if(getStat(StatEnum.Pain).atUL):
			GR.createEffect("eff_knockedout").applyTo(self)
			if(!task || !(task is TaskRest)):
				assignTask(TaskRest.new() )
		elif(!task || (task && task is TaskIdle)):
			if(Global.pc.location==(location)):
				decideOnPC()
			else:
				newTask=TaskMove.new()
				newTask.target=Util.pickRandomFromArray(Global.World.getConnectedRooms(location))
				assignTask( newTask)
		elif(prevTask && prevTask is TaskIdle):
			assignTask(TaskRest.new() )
		else:
			assignTask(TaskIdle.new())

func decideOnPC():
	pass
