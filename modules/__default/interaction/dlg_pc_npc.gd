extends SceneExtension

const sceneID="dlg_pc_npc"
var avatar_player
var avatar_other
var force_greet:bool=false
const NPC_Format = {"bgcolor":Color.DARK_ORANGE}

func on_enterScene():
	if(parent_scene.chars[0].isPlayer):
		avatar_player = parent_scene.chars[0].getBustImage()
		avatar_other =  parent_scene.chars[1].getBustImage()
	else:
		force_greet=true
		avatar_other = parent_scene.chars[0].getBustImage()
		avatar_player =  parent_scene.chars[1].getBustImage()
	parent_scene.__displayImage(1,avatar_player)
	parent_scene.__displayImage(2,avatar_other)
	pass

func get_buttons(menuid:String,buttons:Array):
	if(menuid==""):
		if(force_greet):
			Global.hud.say("And who are you?",NPC_Format)
			buttons.push_back(Button_Config.new("Introduce yourself","",cb_menu("introduce",true)))
		else:
			parent_scene.chars[1].getStat(StatEnum.Attitude).modify(-50)
			Global.hud.say("Hi,I am "+parent_scene.chars[0].getName())
			buttons.push_back(Button_Config.new("I have to leave","",cb_menu("leave",true)))
	if(menuid=="introduce"):
		Global.hud.say("I am "+parent_scene.chars[1].getName())
		buttons.push_back(Button_Config.new("I have to leave","",cb_menu("leave",true)))
	if(menuid=="leave"):
		Global.hud.say("I need to leave.")
		buttons.push_back(Button_Config.new("Leave","",Global.main.removeScene.bind(parent_scene)))
	return(buttons)
