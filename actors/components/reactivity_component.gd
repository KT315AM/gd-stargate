class_name ReactivityComponent
extends ActorComponent
## Handles reactions, interactions, and activation state for its actor.

signal reaction_started(initiator: Node)
signal reaction_stopped(initiator: Node)
signal interaction_started(initiator: Node)
signal interaction_stopped(initiator: Node)
signal activation_changed(initiator: Node, active: bool, state: int, state_name: StringName)


var is_active: bool = false
var active_state: int = 0
var active_state_name: StringName = &""

var _reaction_total: int = 0
var _interaction_total: int = 0
var _prompt_label: WorldLabel


func _ready() -> void:
    if not actor:
        return

    actor.add_to_group("reactive")
    _set_reactable_layers(actor)

    _prompt_label = actor.get_node_or_null(^"PromptLabel")


func _set_reactable_layers(node: Node) -> void:
    if node is CollisionObject3D:
        (node as CollisionObject3D).collision_layer |= Constants.TRAIT_LAYER_REACTABLE

    for child in node.get_children():
        _set_reactable_layers(child)


func start_reaction(initiator: Node) -> void:
    if not is_instance_valid(initiator):
        return

    var was_inactive := _reaction_total == 0
    _reaction_total += 1

    if was_inactive:
        reaction_started.emit(initiator)


func stop_reaction(initiator: Node) -> void:
    if not is_instance_valid(initiator) or _reaction_total <= 0:
        return

    _reaction_total -= 1
    if _reaction_total == 0:
        reaction_stopped.emit(initiator)


func start_interaction(initiator: Node) -> void:
    if not is_instance_valid(initiator):
        return

    var was_inactive := _interaction_total == 0
    _interaction_total += 1

    if was_inactive:
        interaction_started.emit(initiator)


func stop_interaction(initiator: Node) -> void:
    if not is_instance_valid(initiator) or _interaction_total <= 0:
        return

    _interaction_total -= 1
    if _interaction_total == 0:
        interaction_stopped.emit(initiator)


func activate(
    initiator: Node,
    state: int = 0,
    state_name: StringName = &""
) -> bool:
    if is_active and active_state == state and active_state_name == state_name:
        return false

    is_active = true
    active_state = state
    active_state_name = state_name
    activation_changed.emit(initiator, true, active_state, active_state_name)
    return true


func deactivate(initiator: Node) -> bool:
    if not is_active:
        return false

    is_active = false
    active_state = 0
    active_state_name = &""
    activation_changed.emit(initiator, false, active_state, active_state_name)
    return true


func show_prompt() -> void:
    if _prompt_label:
        _prompt_label.show()


func hide_prompt() -> void:
    if _prompt_label:
        _prompt_label.hide()
