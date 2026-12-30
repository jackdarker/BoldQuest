## something someone can interact with in a DungeonRoom
## add SceneObject to Persist-Group and override saveData() & postLoad() !
class_name RoomInteractable extends Node2D

@export var label:="some action"

func getName()->String:
	return label

func _ready() -> void:
	pass

func saveData()->Variant:
	var data ={	
		"scene" : get_scene_file_path(),
		"parent" : get_parent().get_path(),
		"pos_X": position.x,
		"pos_Y": position.y,
		"_hiddenS":_hidden,
	}
	return(data)

func postLoad():
	pass

func getAvailableActions(_char:Character)->Array[Task]:
	return []

# 0= visible, 1=hide label, 255=show nothing
var _hidden:int=0
func get_hidden()->int:
	return _hidden

func set_hidden(value:int):
	_hidden=value
	visible=(_hidden==0)

@warning_ignore("unused_variable")
var _hiddenS:int:	#hack for save/load
	set(value):
		set_hidden(value)
	get():
		return _hidden

func _enter_tree() -> void:
	position=Vector2(8,8)*getIconOffset()

## return normalized vector where the icon should be positioned in the room, f.e. (-1,1) is bottom left
func getIconOffset()->Vector2:
	return Vector2(0,0)

func get_tooltip()->String:
	return ""

func processTime(_delta:int):
	pass
