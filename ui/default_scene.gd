class_name DefaultScene extends Control

var sceneID: String = "UNREGISTERED_SCENE"
var uniqueSceneID: int = 0
var parentSceneUniqueID: int = 0

#TODO
func react_scene_end(_savedTag, _args):
	pass

func generateUID():
	if (uniqueSceneID<=0):
		uniqueSceneID = GR.generateUniqueID()

## override this with false if player should not be able to save 
func canSave()->bool:
	return true

func saveData()->Dictionary:
	return {"parentUID":parentSceneUniqueID,
		"UID":uniqueSceneID}
	
func loadData(data):
	parentSceneUniqueID=data["parentUID"]
	uniqueSceneID=data["UID"]
