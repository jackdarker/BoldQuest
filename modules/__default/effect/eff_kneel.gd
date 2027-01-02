extends Effect

func _init():
	ID="eff_kneel"

func getName()->String:
	return("kneeling")

func processTime(_delta:int):
	timeDelta=timeDelta+_delta
	if(timeDelta>=3600):	#tick every 1h
		@warning_ignore("integer_division")
		timeLast=timeDelta+timeLast
		duration-=timeDelta
		timeDelta=0
		changed.emit(ID)
		
	#if duration<=0:
	#	destroyMe()
		
func onApply():
	self.duration=0
	changed.emit(ID)

func getDescription()->String:
	return("kneeling")
