class_name Curse extends Object

## Items can have bonus/curse(s) that is applied when its condition is met 
 # condition is checked when equipped and on every timechange (no check if not equipped ? )
 # if trigger succeeds, apply-function is called  
 # the curse should be initially hidden to the player but might be revealed by a magican
 # 
 # possible conditions to think of:
 # - is activated if worn for some time
 # - is activated if other certain (cursed) items are worn
 # - is activated if effect is active
 # - is activated if in location
 # 
 # possible actions to think of:
 # - disable unequip/ locking
 # - replace the item with a different one
 # - add an effect
 # - give a skill
 # - destroy item on unequip
 # 
 # use deffered event to show the triggerd curse
 # 
 # ways to remove a curse (not yet triggered)
 # - by magican?
 # 
 # ways to remove active curse
 # - a key to unlock
 # - dissolve the item by a magican
 # - use item/potion that counters the effect
 # - mutate body to remove bodypart (snake -> no wristcuffs) 
 #
# //hidden 0 = visible, 1= name=???, 2= , 4= hidden
var hidden:int=0
var trigger	# when the curseeffects get activated
var list:Array[CurseEffect]	# list of curseeffects

var wrefItem:WeakRef=null 
var item:ItemBase:
	set(value):
		wrefItem=weakref(value)
	get:
		return(wrefItem.get_ref())

func _init()->void:
	trigger = null
	list=[]

func configureCurse(_item:ItemBase,_trigger:CurseTrigger,curses:Array[CurseEffect]):
		self.trigger = _trigger
		self.list=curses
		_item.bonus.push_back(self)
		self.relinkItem(_item);
		#todo: basePrice if bonus/curse is hidden; if bonus/curse is known, increase/lower price; if bonus/curse is not fully known, increase price slightly 
		#item.price=item.basePrice*(1+item.bonus.length);
		#item._updateId();

	#toJSON(){return window.storage.Generic_toJSON("Curse", self); }
	#static fromJSON(value){let x=window.storage.Generic_fromJSON(Curse, value.data);return(x);}

## call after creation to restore references
func relinkItem(parent):
	item=parent
	self.trigger.curse=self;
	for n in self.list:
		n.curse=self;

func saveData()->Variant:
	var data ={	
		"hidden":hidden,
		"trigger":trigger.saveData(),
	}
	var _list=[]
	for _item in list:
		_list.push_back(_item.saveData())
	data["list"]=_list	
	return data

func loadData(data:Dictionary):
	hidden=data["hidden"]
	trigger=GR.createCurseTrigger(data["trigger"]["ID"])	#TODO this fails if module is not present anymore
	trigger.loadData(data["trigger"])
	for _item in data["list"]:
		var eff=GR.createCurseEffect(_item.ID)
		eff.loadData(_item)
		list.push_back(eff)

func onEquip():
	if(self.trigger.onEquip()): 
		self.apply()

func onUnequip():
	if(self.trigger.onUnequip()):
		self.apply(true)

func canUnequip()->Result: #//ask effects if allowed to unequip/not locked
	var res:Result=Result.create(true,"")
	for n in list:
		res = n.canUnequip();
		if(res.OK==false):
			return(res)
			
	return(res)

func onTimeChange(time):
	if(self.trigger.onTimeChange(time)):
		self.apply()
	
func apply(unapply:bool=false):
		self.hidden=0 #reveal
		for n in self.list:
			n.apply(unapply) #//todo 3 effects would generate 3 defferedEvents; instead combine text into single event

func get_desc()->String:
	var msg=''
	if((self.hidden & 0x4)>0):  #//completely hidden
		pass
	elif((self.hidden & 0x1)>0):
		msg = "unknown effect"
	elif(self.hidden==0 ):
		msg = self.trigger.get_desc()
		for n in self.list:
			msg += "; " + n.get_desc();
	return(msg);
