class_name Cutr_Onequip extends CurseTrigger

var minItems:int=0

func _init():
	ID="cutr_onequip"
	self.minItems=0 #//if 0 always trigger onEquip

func get_desc():
	return("triggers on equip")

func onEquip()->bool:
	if(self.minItems<=0):
		return(true);
		#let owner=self.parent.parent.parent.parent.Outfit,list = owner.getAllIds();
		#let _c = 0;
		#for(var n of list){
		#	if(owner.getItem(n).hasTag(self.curseName)) _c+=1;
		#}
		#return(_c>=self.minItems); 
	return false

func onTimeChange(_time):
	#	if(self.minItems<=0) return(false);
	#	return(self.onEquip());
	return false

func saveData()->Variant:
	var data =super()
	data["minitems"]=minItems
	return data

func loadData(data:Dictionary):
	super(data)
	minItems=data["minitems"]
