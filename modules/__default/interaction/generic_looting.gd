extends SceneExtension

const sceneID="generic_looting"
var loot:=[]
var fluid:ItemBase
var container
var dispenser:=false
var PickupScene=preload("res://game/world/interactables/pickup.tscn")

func on_setupScene():
	container=self.parent_scene.args[0]
	if(container is Dispenser):
		dispenser=true
	if(container is LootContainer || container is Dispenser):
		loot=container.getLoot()
		container.lootContainer()
	if(dispenser):
		parent_scene.force_exit=false
	elif(true && loot.size()>0): # TODO if no trap we skip scene
		parent_scene.force_exit=true
		var _room=parent_scene.args[0].get_parent() # room node
		for _item:ItemBase in loot:
			var _pickup:=PickupScene.instantiate()
			_pickup.item=_item
			_room.add_child(_pickup)
		
func get_buttons(menuid:String,buttons:Array):
	if(menuid==""):
		if(loot.size()>0):
			Global.hud.say("There is some loot... ")
			for _item:ItemBase in loot:
				if _item.amount<=0:
					continue
				if _item.hasTags([ItemTagEnum.Puddle]):
					buttons.push_back(Button_Config.new("scoope "+_item.getName(),"",selectVessel.bind(_item)))
				else:
					buttons.push_back(Button_Config.new("take "+_item.getName(),"",pickup.bind(_item)))
		else:
			Global.hud.say("There is nothing inside ")
		buttons.push_back(Button_Config.new("Leave","",Global.main.removeScene.bind(parent_scene)))
	if(menuid=="vessel"):
		Global.hud.say("There are "+str(fluid.amount)+" portions of "+fluid.getName()+".")
		Global.hud.say("Which vessel should you fill... ")
		Global.hud.say("Watch out, you will loose the current content of the vessel.")
		for _item:ItemBase in Global.pc.inventory.getItems():
			if _item.hasTags([ItemTagEnum.Tool_Vessel]):
				Global.hud.say("The "+_item.getDescription())
				buttons.push_back(Button_Config.new("scoop with"+_item.getName(),"",scoop.bind(_item)))
	return(buttons)

func pickup(item):
	loot.erase(item)
	Global.pc.inventory.addItem(item)
	cb_menu("").call()

func selectVessel(item):
	fluid=item
	cb_menu("vessel").call()

func scoop(vessel):
	vessel.content=fluid.duplicate()
	vessel.content.amount=mini(fluid.amount,vessel.size)
	fluid.amount=max(0,fluid.amount-vessel.content.amount)
	container.amount=fluid.amount	#see dispenser.amount
	Global.hud.say("The vessel now is filled with "+str(vessel.content.amount)+" sips.")
	cb_menu("").call()
