extends EquipmentBase

func _init():
	super()
	ID="panties_plain"
	tags=[ItemTagEnum.Wear]
	slotUse=[BodySlotEnum.Legs,BodySlotEnum.Hips]

func getSubversions()->Array[String]:
	return(["panties_red","panties_lace"])	
