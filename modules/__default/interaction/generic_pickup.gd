extends SceneExtension

const sceneID="generic_pickup"
var loot:ItemBase
var obj:Pickup

func on_setupScene():
	obj=self.parent_scene.args[0]
	loot=obj.getItem()

func get_buttons(menuid:String,buttons:Array):
	if(menuid==""):
		if(loot):
			Global.hud.say(loot.getDescription())
			buttons.push_back(Button_Config.new(loot.getName(),"",pickup.bind(loot)))
		buttons.push_back(Button_Config.new("Leave","",Global.main.removeScene.bind(parent_scene)))
	return(buttons)

func pickup(item:ItemBase):
	if item.hasTags([ItemTagEnum.Wear]):
		var curse=Curse.new()
		var trg=Cutr_Onequip.new()
		trg.delay=10*60
		curse.configureCurse(item,trg,[Cuef_ClothChange.new()])
	Global.pc.inventory.addItem(item)
	loot=null
	obj.onPickup()
	cb_menu("").call()
