class_name ReactivityComponent
extends Node
## Handles reactions, interactions, and activation state for its owner.

signal reaction_started(initiator: Node)
signal reaction_stopped(initiator: Node)
signal interaction_started(initiator: Node)
signal interaction_stopped(initiator: Node)
signal activation_changed(initiator: Node, active: bool, state: int, state_name: StringName)


var is_active: bool = false
var active_state: int = 0
var active_state_name: StringName = &""

var _reaction_counts: Dictionary[int, int] = {}
var _interaction_counts: Dictionary[int, int] = {}
var _reaction_total: int = 0
var _interaction_total: int = 0


func _ready() -> void:
    var reactive_object := owner if owner else get_parent()
    if not reactive_object:
        return

    reactive_object.add_to_group("reactive")
    _set_reactable_layers(reactive_object)


func _set_reactable_layers(node: Node) -> void:
    if node is CollisionObject3D:
        (node as CollisionObject3D).collision_layer |= Constants.TRAIT_LAYER_REACTABLE

    for child in node.get_children():
        _set_reactable_layers(child)


func start_reaction(initiator: Node) -> void:
    if not is_instance_valid(initiator):
        return

    var was_inactive := _reaction_total == 0
    var initiator_id := initiator.get_instance_id()
    _reaction_counts[initiator_id] = _reaction_counts.get(initiator_id, 0) + 1
    _reaction_total += 1

    if was_inactive:
        reaction_started.emit(initiator)


func stop_reaction(initiator: Node) -> void:
    if not is_instance_valid(initiator):
        return

    var initiator_id := initiator.get_instance_id()
    var count: int = _reaction_counts.get(initiator_id, 0)
    if count <= 0:
        return

    if count == 1:
        _reaction_counts.erase(initiator_id)
    else:
        _reaction_counts[initiator_id] = count - 1

    _reaction_total = maxi(_reaction_total - 1, 0)
    if _reaction_total == 0:
        reaction_stopped.emit(initiator)


func start_interaction(initiator: Node) -> void:
    if not is_instance_valid(initiator):
        return

    var was_inactive := _interaction_total == 0
    var initiator_id := initiator.get_instance_id()
    _interaction_counts[initiator_id] = _interaction_counts.get(initiator_id, 0) + 1
    _interaction_total += 1

    if was_inactive:
        interaction_started.emit(initiator)


func stop_interaction(initiator: Node) -> void:
    if not is_instance_valid(initiator):
        return

    var initiator_id := initiator.get_instance_id()
    var count: int = _interaction_counts.get(initiator_id, 0)
    if count <= 0:
        return

    if count == 1:
        _interaction_counts.erase(initiator_id)
    else:
        _interaction_counts[initiator_id] = count - 1

    _interaction_total = maxi(_interaction_total - 1, 0)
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
