class_name Item
extends Resource
## Defines the static data of an item.


enum Type {
	GENERIC,
	EQUIPMENT,
	WEAPON,
	AMMUNITION,
	CONSUMABLE,
	RESOURCE,
	QUEST,
}


@export_group("Identity")
@export var id: int = -1
@export var type: Type = Type.GENERIC

@export_group("Description")
@export var name: String = ""
@export_multiline var description: String = ""
@export var icon: Texture2D

@export_group("Scenes")
@export var scene: PackedScene
@export var pickup_scene: PackedScene

@export_group("Economy")
@export_range(0.0, 100000000.0, 0.01, "or_greater")
var cost: float = 0.0

@export_range(0.0, 1000000.0, 0.001, "or_greater")
var weight: float = 0.0

@export_group("Stats")
@export var stats: Resource
