extends SceneExtension

## see TaskUnsealing

const sceneID="generic_unsealing"
var altar:Altar

func on_setupScene():
	if(self.parent_scene.args[0] is Altar):
		altar=self.parent_scene.args[0]
		
func get_buttons(menuid:String,buttons:Array):
	if(menuid==""):
		Global.hud.say("Which of your worn items do you want to unseal?")
		var items = getSealedItems()
		for item in items:
			buttons.push_back(Button_Config.new(item.getName(),"",unseal.bind(item)))
		buttons.push_back(Button_Config.new("Leave","",Global.main.removeScene.bind(parent_scene)))
	return(buttons)

func getSealedItems()->Array[EquipmentBase]:
	var _items:Array[EquipmentBase]
	for _item:EquipmentBase in Global.pc.outfit.getItems():
		for curse in _item.bonus:
			if curse is Curse:
				curse = curse as Curse
				for eff in curse.list:
					if eff is Cuef_Sealing && eff.seal>0:
						_items.push_back(_item)
	return _items

func unseal(item:EquipmentBase):
	var unseal:=false
	for k in item.bonus.size():
		k=k-1
		var curse = item.bonus[k]
		if curse is Curse:
			curse = curse as Curse
			for i in (curse.list.size()):
				i=i-1
				var eff=curse.list[i]
				if eff is Cuef_Sealing:
					if(altar.power<=0):
						Global.hud.say("You notice no change in the item. Maybe the altars power is depleted and you have to wait a bit before using it again ?")
					else:
						eff.seal=0
						altar.useCharge()
						Global.hud.say(item.getName()+" got unsealed!")
						curse.list.remove_at(i)
						eff.free()
			if(curse.list.size()<=0):
				curse.free()
				item.bonus.remove_at(k)	#remove curse if no effects present
				Global.hud.say("That curse was removed entirely.")
		
	cb_menu("").call()
