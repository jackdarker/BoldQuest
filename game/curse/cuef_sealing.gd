class_name Cuef_Sealing extends CurseEffect

var seal:int=1

func get_desc():
	return("The item is sealed magically to its wearer. The magic seal has to be weakened before the item can be removed.")

func canUnequip()->Result:
	var res:=Result.create(false,"the device is seald by magic.")
	if(seal<=0):
		res=Result.create(true,"the items seal is weak enought to be removed.")
	return(res)

func apply(unapply:bool=false):
	if(unapply):
		#window.gm.pushDeferredEvent("GenericDeffered",['The seal was removed!']);
		pass
	else:
		Global.hud.say("This item sealed itself on you !")
		#window.gm.pushDeferredEvent("GenericDeffered",['As soon as you equiped '+self.parent.parent.name+', the item sealed itself on you!'])
