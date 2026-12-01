class_name CharacterComponent
extends ActorComponent
## Base class for all character components.


var character: Character


func _enter_tree() -> void:
    super._enter_tree()
    character = actor as Character
