extends SceneExtension

## scene extension for dungeon scene

const sceneID="map_forest"

var state:int=0


func on_setupScene():
	#Global.pc.location="ForestEntry" #TODO
	parent_scene.startRoom="ForestEntry"
	pass

func on_enterScene():
	parent_scene.set_bg(load("res://assets/images/bg/nav_beach_sun.png"))

## called when a room is entered
func on_move(target:DungeonRoom):
	state=0	
