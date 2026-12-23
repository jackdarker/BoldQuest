extends Effect


## used for mob-recovery

func _init():
	ID="eff_knockedout"
	duration=60*60

func getName()->String:
	return("knockedout")

func processTime(_delta:int):
	timeDelta=timeDelta+_delta
	if(timeDelta>=10):
		if user.isPlayer:
			@warning_ignore("integer_division")
			user.status.getItemByID(StatEnum.Pain).modify(-10*timeDelta/3600)
		timeLast=timeDelta+timeLast
		duration-=timeDelta
		timeDelta=0
		changed.emit(ID)
		
	if duration<=0:
		if !user.isPlayer:
			user.status.getItemByID(StatEnum.Pain).modify(-9999)
		destroyMe()
		return
	
func getDescription()->String:
	return("knocked out")
