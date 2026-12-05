class_name Pickup
extends Node3D
## Base class for collectible world objects.


@export var scene: PackedScene
@export var autoconsumable: bool = false
@export_range(0.0, 2.0, 0.01)
var consume_animation_duration: float = 0.25


var _reactivity_component: ReactivityComponent
var _consumed: bool = false


func _enter_tree() -> void:
    _spawn_visual()
    _setup_reactivity()


func _spawn_visual() -> void:
    if scene:
        GameUtils.spawn_from_packed(scene, self)


func _setup_reactivity() -> void:
    _reactivity_component = get_node_or_null(^"%ReactivityComponent") as ReactivityComponent

    if not _reactivity_component:
        _reactivity_component = ReactivityComponent.new()
        _reactivity_component.name = "ReactivityComponent"
        add_child(_reactivity_component)

    if autoconsumable:
        _reactivity_component.reaction_started.connect(_on_reaction_started)
    else:
        _reactivity_component.interaction_started.connect(_on_interaction_started)


func _on_reaction_started(initiator: Node) -> void:
    _try_consume(initiator)


func _on_interaction_started(initiator: Node) -> void:
    _try_consume(initiator)


func _try_consume(consumer: Node) -> void:
    if _consumed or not is_instance_valid(consumer):
        return

    if not _apply_effect(consumer):
        return

    _consumed = true
    TFX.pop_out(self, consume_animation_duration, true)


## Override to apply the pickup effect. Return true when the pickup was consumed.
func _apply_effect(_consumer: Node) -> bool:
    return false
