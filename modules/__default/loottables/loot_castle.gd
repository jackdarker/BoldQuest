extends LootTable

func _init() -> void:
	ID="loot_castle"
	tier=1
	table=[LootTableEntry.create(10,"shirt_plain"),
		LootTableEntry.create(5,"flint"),
		LootTableEntry.create(10,"shorts_plain"),
	]
