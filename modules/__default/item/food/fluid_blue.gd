class_name FluidBlue extends ItemBase

## requires that FluidMap was setup on gamestart
static func getEffect(color:String)->String:
	var fluids:Dictionary=GR.getModuleFlag("Default","FluidMap",{})
	if !fluids.is_empty():
		return fluids[color]
	return ""

func _init():
	super()
	ID="fluid_blue"
	tags.push_back(ItemTagEnum.Consumable)
	tags.push_back(ItemTagEnum.Puddle)
	tags.push_back(ItemTagEnum.Ingredient)

func getName()->String:
	return "blue fluid"

func getDescription()->String:
	return "Some blue fluid. You need a vessel to carry this."


func getPossibleActions():
	return [ 
		{	"name": "drink",
			"description": "drink it",
		}]
		
func canDo(action,_target)->Result:
	if(action=="drink"):
		return Result.create(true,"")
	else:
		return (Result.create(false,""))

func doAction(action:String,target)->Result:
	if(action=="drink"):
		var eff=getEffect(ID)
		if target is Character:
			GR.createEffect(eff).applyTo(target)
			pass
		self.destroyMe()
		return Result.create(true,"This tastes awkward and applied "+eff)
	return Result.create(true,"")
	
