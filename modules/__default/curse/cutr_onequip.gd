class_name Cutr_Onequip extends CurseTrigger

var minItems:int=0	## number of items for this curse to trigger
var delay:int=0	## additional delay of the trigger

var timeToTrigger:int=0

func _init():
	ID="cutr_onequip"
	self.minItems=0 #//if 0 always trigger onEquip

func get_desc():
	return("triggers on equip")

func onEquip()->bool:
	var now=Global.main.getTime()
	if(delay<=0):
		return(true);
	elif(delay>0 && timeToTrigger==0):
		timeToTrigger=now+delay
	if(now>=timeToTrigger):
		timeToTrigger=0	
		return true
		#let owner=self.parent.parent.parent.parent.Outfit,list = owner.getAllIds();
		#let _c = 0;
		#for(var n of list){
		#	if(owner.getItem(n).hasTag(self.curseName)) _c+=1;
		#}
		#return(_c>=self.minItems); 
	return false

func onTimeChange(_time):
	if(delay<=0 || timeToTrigger<0):
		return false
	if(Global.main.getTime()>=timeToTrigger):
		return self.onEquip()
	return false

func saveData()->Variant:
	var data =super()
	if(minItems>0):
		data["minitems"]=minItems
	if(delay>0):
		data["delay"]=delay
		data["time"]=timeToTrigger
	return data

func loadData(data:Dictionary):
	super(data)
	if data.has("minitems"):
		minItems=data["minitems"]
	if data.has("delay"):
		delay=data["delay"]
		timeToTrigger=data["time"]
