class_name ActorComponent
extends Node
## Base class for all actor components.


var actor: Node


func _init() -> void:
    unique_name_in_owner = true


func _enter_tree() -> void:
    if not actor:
        actor = owner if owner else get_parent()
    
    # for dynamically added components
    if not owner:
        owner = actor
