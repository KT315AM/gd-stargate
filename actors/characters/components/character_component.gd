class_name CharacterComponent
extends ActorComponent
## Base class for all character components.


var character: Character


func _enter_tree() -> void:
    super()
    character = actor if actor is Character else _find_character()


func _find_character() -> Character:
    var ancestor = get_parent()
    while ancestor is not Character:
        ancestor = ancestor.get_parent()
    
    return ancestor
