class_name CharacterComponent
extends Node
## Base class for all character components.


var character: Character


func _enter_tree() -> void:
    character = owner if owner is Character else _find_character()


func _find_character() -> Character:
    var ancestor = get_parent()
    while ancestor is not Character:
        ancestor = ancestor.get_parent()
    
    return ancestor