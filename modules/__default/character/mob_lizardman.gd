class_name MobLizardman extends Character


func _init():
	super()
	getStat(StatEnum.Pain).ul=10
	status.addItem(Status.create(StatEnum.Attitude,30,-100,100))
	self.ID="Lizardman"
	self.combatAI=CombatAIBase.new()
	self.combatAI.char=self

func getBustImage()->Texture2D:
	return load("res://assets/images/chars/lizardman.png")

func think():
	var room=Global.World.getRoomByID(location)

	var newTask
	if(room):
		if(!task || (task && task is TaskIdle)):
			if(Global.pc.location==(location)):
				decideOnPC()
			else:
				newTask=TaskMove.new()
				#newTask.target=Util.pickRandomFromArray(Global.World.getConnectedRooms(location))
				#assignTask( newTask)
		#if(prevTask && prevTask is TaskIdle):
		#	assignTask(TaskRest.new() )
		#else:
		#	assignTask(TaskIdle.new())

func decideOnPC()->bool:
	var friendly=getStat(StatEnum.Attitude).value
	var horny=getStat(StatEnum.Lust).value
	var newTask
	if(friendly>20):
		newTask=TaskTalk.new()
		if(Global.pc.interuptableByTask(newTask)):
			newTask.charB=Global.pc
			Global.pc.interuptTask()
			Global.pc.assignTask(newTask,false)
			assignTask( newTask)
	elif(friendly<-30):
		newTask=TaskAttack.new()
		if(Global.pc.interuptableByTask(newTask)):
			newTask.charB=Global.pc
			Global.pc.interuptTask()
			Global.pc.assignTask(newTask,false)
			assignTask( newTask)
	return(false)
