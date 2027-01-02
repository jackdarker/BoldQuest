extends EquipmentBase

func _init():
	super()
	ID="shorts_plain"
	tags=[ItemTagEnum.Wear]
	slotUse=[BodySlotEnum.Legs,BodySlotEnum.Hips]

func getSubversions()->Array[String]:
	return(["shorts_leather","shorts_baggy"])	
