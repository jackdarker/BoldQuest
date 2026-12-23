class_name EffEncounter extends Effect

## this marks that the player is midst combat

func _init():
	ID="eff_encounter"

func getName()->String:
	return("encounter")

func processTime(_delta:int):
	timeDelta=timeDelta+_delta
	if(timeDelta>=5):
		@warning_ignore("integer_division")
		timeLast=timeDelta+timeLast
		duration-=timeDelta
		timeDelta=0
		changed.emit(ID)
		
	if duration<=0:
		destroyMe()
		return
	
	
func onApply():
	self.duration=10*60
	changed.emit(ID)

func getDescription()->String:
	return("encounter")
