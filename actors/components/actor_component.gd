class_name ActorComponent
extends Node
## Base class for all actor components.


var actor: Node


func _enter_tree() -> void:
    actor = owner if owner else get_parent()
