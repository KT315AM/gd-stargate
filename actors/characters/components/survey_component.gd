class_name SurveyComponent
extends CharacterComponent
## Tracks nearby reactive objects and selects the nearest visible target.

signal target_changed(previous_target: Node3D, current_target: Node3D)


@export_group("Survey")
@export_range(0.1, 1000.0, 0.1)
var survey_range: float = 3.0

@export_range(0.0, 360.0, 1.0)
var survey_angle: float = 120.0

@export_range(0.05, 5.0, 0.05)
var survey_interval: float = 0.2


@export_group("Debug")
@export var debug := false


var target: Node3D:
    get: return _target

var _survey_area: Area3D
var _target: Node3D
var _survey_timer: float = 0.0
var _candidates: Dictionary[int, Node3D] = {}
var _overlap_targets: Dictionary[int, int] = {}


func _ready() -> void:
    _survey_area = _get_or_create_survey_area()

    _survey_area.area_entered.connect(_on_area_entered)
    _survey_area.area_exited.connect(_on_area_exited)
    _survey_area.body_entered.connect(_on_body_entered)
    _survey_area.body_exited.connect(_on_body_exited)

    for area in _survey_area.get_overlapping_areas():
        _add_candidate(area)
    for body in _survey_area.get_overlapping_bodies():
        _add_candidate(body)

    _update_target()


func _process(delta: float) -> void:
    _survey_timer += delta
    if _survey_timer < survey_interval:
        return

    _survey_timer = fmod(_survey_timer, maxf(survey_interval, 0.001))
    _update_target()


func _physics_process(_delta: float) -> void:
    if debug:
        _draw_debug_visualization()


func _get_or_create_survey_area() -> Area3D:
    for child in get_children():
        if child is Area3D:
            child.reparent.call_deferred(character, false)
            return child

    var survey_area := Area3D.new()
    survey_area.name = "SurveyArea"
    survey_area.monitorable = false
    survey_area.monitoring = true
    survey_area.collision_layer = 0
    survey_area.collision_mask = (
        Constants.TRAIT_LAYER_REACTABLE |
        Constants.TRAIT_LAYER_ACTIVATABLE |
        Constants.TRAIT_LAYER_INTERACTABLE
    )

    var collision_shape := CollisionShape3D.new()
    collision_shape.name = "CollisionShape3D"
    var sphere := SphereShape3D.new()
    sphere.radius = survey_range
    collision_shape.shape = sphere
    survey_area.add_child(collision_shape)

    character.add_child.call_deferred(survey_area)
    return survey_area


func _on_area_entered(area: Area3D) -> void:
    _add_candidate(area)


func _on_area_exited(area: Area3D) -> void:
    _remove_candidate(area)


func _on_body_entered(body: Node3D) -> void:
    _add_candidate(body)


func _on_body_exited(body: Node3D) -> void:
    _remove_candidate(body)


func _add_candidate(node: Node) -> void:
    var reactive_object := _find_reactive_object(node)
    if not reactive_object or reactive_object == character:
        return

    var collider_id := node.get_instance_id()
    if _overlap_targets.has(collider_id):
        return

    var target_id := reactive_object.get_instance_id()
    _overlap_targets[collider_id] = target_id

    if not _candidates.has(target_id):
        _candidates[target_id] = reactive_object
        var reactivity := _get_reactivity_component(reactive_object)
        if reactivity and character:
            reactivity.start_reaction(character)


func _remove_candidate(node: Node) -> void:
    var collider_id := node.get_instance_id()
    if not _overlap_targets.has(collider_id):
        return

    var target_id: int = _overlap_targets[collider_id]
    _overlap_targets.erase(collider_id)

    for overlapping_target_id in _overlap_targets.values():
        if overlapping_target_id == target_id:
            return

    var reactive_object: Node3D = _candidates.get(target_id)
    _candidates.erase(target_id)

    if is_instance_valid(reactive_object):
        var reactivity := _get_reactivity_component(reactive_object)
        if reactivity and character:
            reactivity.stop_reaction(character)


func _get_reactivity_component(reactive_object: Node3D) -> ReactivityComponent:
    return reactive_object.get_node_or_null(^"%ReactivityComponent") as ReactivityComponent


func _find_reactive_object(node: Node) -> Node3D:
    var current := node
    while current:
        if current.is_in_group("reactive") and current is Node3D:
            return current as Node3D
        current = current.get_parent()

    return null


func _update_target() -> void:
    if not is_instance_valid(character):
        _set_target(null)
        return

    var nearest_target: Node3D
    var nearest_distance_squared := survey_range * survey_range
    var forward := _get_forward_direction()
    if forward.length_squared() < 0.0001:
        _set_target(null)
        return

    var minimum_dot := cos(deg_to_rad(survey_angle * 0.5))
    var stale_candidates: Array[int] = []

    for candidate_id in _candidates:
        var candidate := _candidates[candidate_id]
        if not is_instance_valid(candidate) or not candidate.is_inside_tree():
            stale_candidates.append(candidate_id)
            continue

        var offset := candidate.global_position - character.global_position
        offset.y = 0.0
        var distance_squared := offset.length_squared()
        if distance_squared <= 0.0001 or distance_squared > nearest_distance_squared:
            continue

        var direction := offset / sqrt(distance_squared)
        if forward.dot(direction) < minimum_dot:
            continue

        nearest_distance_squared = distance_squared
        nearest_target = candidate

    for candidate_id in stale_candidates:
        _candidates.erase(candidate_id)

    _set_target(nearest_target)


func _get_forward_direction() -> Vector3:
    var forward := -character.global_basis.z
    if character.model:
        forward = -character.model.global_basis.z

    forward.y = 0.0
    return forward.normalized()


func _set_target(new_target: Node3D) -> void:
    if new_target == _target:
        return

    var previous_target := _target
    _target = new_target

    if previous_target:
        var rx_comp := _get_reactivity_component(previous_target)
        if rx_comp:
            rx_comp.hide_prompt()
    
    if new_target:
        var rx_comp := _get_reactivity_component(new_target)
        if rx_comp:
            rx_comp.show_prompt()

    target_changed.emit(previous_target, _target)


func _draw_debug_visualization() -> void:
    # skip first frame because of add_child.call_deferred()
    if not _survey_area.is_inside_tree():
        return
    
    DebugDraw.clear(character)

    var survey_radius := survey_range
    var collision_shape := _survey_area.get_node_or_null(^"CollisionShape3D") as CollisionShape3D
    if collision_shape and collision_shape.shape is SphereShape3D:
        var sphere := collision_shape.shape as SphereShape3D
        var center := character.to_local(collision_shape.global_position)
        var scale := collision_shape.global_basis.get_scale()
        survey_radius = sphere.radius * maxf(absf(scale.x), maxf(absf(scale.y), absf(scale.z)))
        DebugDraw.draw_sphere(character, center, survey_radius, 24, Color.GREEN)

    _draw_debug_survey_angle(survey_radius)

    if is_instance_valid(_target) and _target.is_inside_tree():
        var target_position := character.to_local(_target.global_position)
        var origin := Vector3.ZERO
        DebugDraw.draw_line(character, origin, target_position, Color.YELLOW)

        var marker_size := 0.15
        DebugDraw.draw_line(
            character,
            target_position - Vector3.RIGHT * marker_size,
            target_position + Vector3.RIGHT * marker_size,
            Color.YELLOW
        )
        DebugDraw.draw_line(
            character,
            target_position - Vector3.FORWARD * marker_size,
            target_position + Vector3.FORWARD * marker_size,
            Color.YELLOW
        )
        DebugDraw.draw_line(
            character,
            target_position - Vector3.UP * marker_size,
            target_position + Vector3.UP * marker_size,
            Color.YELLOW
        )


func _draw_debug_survey_angle(radius: float) -> void:
    var forward := _get_forward_direction()
    if forward.length_squared() < 0.0001:
        return

    var center := character.global_position + Vector3.UP * 0.05
    var center_angle := atan2(forward.z, forward.x)
    var half_angle := deg_to_rad(survey_angle * 0.5)
    var start_angle := center_angle - half_angle
    var end_angle := center_angle + half_angle

    DebugDraw.draw_arc(character, character.to_local(center), radius, start_angle, end_angle, 12, Color.YELLOW)
