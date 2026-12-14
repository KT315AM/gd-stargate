class_name CharacterInfo
extends Resource
## Character description structure.


@export var display_name: StringName
@export_range(1, 1000, 1) var level: int = 1
@export var character_class: StringName
@export var equipment_set: Array[PackedScene]
