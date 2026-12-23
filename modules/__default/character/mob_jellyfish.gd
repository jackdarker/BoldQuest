extends Mob


func _init():
	super()
	getStat(StatEnum.Pain).ul=20
	getStat(StatEnum.Attitude).value=-30
	self.ID="JellyFish"
	self.combatAI=CombatAIBase.new()
	self.combatAI.char=self
	skills.addItem(GR.createSkill("Skill_Paralyse"))

func getBustImage()->Texture2D:
	return load("res://assets/images/chars/JellyFish.png")

		
func decideOnPC()->bool:
	var friendly=getStat(StatEnum.Attitude).value
	var horny=getStat(StatEnum.Lust).value
	var newTask
	if(friendly>20):
		newTask=TaskRest.new()
		assignTask( newTask)
	elif(friendly<-30):
		newTask=TaskAttack.new()
		if(Global.pc.interuptableByTask(newTask)):
			newTask.charB=Global.pc
			Global.pc.interuptTask()
			Global.pc.assignTask(newTask,false)
			assignTask( newTask)
	return(false)
