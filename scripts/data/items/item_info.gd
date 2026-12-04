class_name ItemInfo
extends DatabaseItem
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


@export var type: Type = Type.GENERIC
@export var name: String = ""
@export_multiline var description: String = ""
@export var icon: Texture2D
@export_file("*.tscn", "*.scn") var scene_path: String
@export_file("*.tscn", "*.scn") var pickup_scene_path: String
@export_range(0.0, 100000000.0, 0.01, "or_greater")
var cost: float = 0.0

@export_range(0.0, 1000000.0, 0.001, "or_greater")
var weight: float = 0.0

@export var stats: ItemStats


var scene: PackedScene:
	get:
		if not scene and scene_path:
			scene = load(scene_path)
		
		return scene


var pickup_scene: PackedScene:
	get:
		if not pickup_scene and pickup_scene_path:
			pickup_scene = load(pickup_scene_path)
		
		return pickup_scene
