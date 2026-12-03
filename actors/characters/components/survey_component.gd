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
var _debug_mesh_instance: MeshInstance3D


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
    elif is_instance_valid(_debug_mesh_instance):
        _debug_mesh_instance.queue_free()
        _debug_mesh_instance = null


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
    
    if not is_instance_valid(_debug_mesh_instance):
        _create_debug_mesh_instance()

    var immediate_mesh := _debug_mesh_instance.mesh as ImmediateMesh
    immediate_mesh.clear_surfaces()
    immediate_mesh.surface_begin(Mesh.PRIMITIVE_LINES)

    var survey_radius := survey_range
    var collision_shape := _survey_area.get_node_or_null(^"CollisionShape3D") as CollisionShape3D
    if collision_shape and collision_shape.shape is SphereShape3D:
        var sphere := collision_shape.shape as SphereShape3D
        var center := character.to_local(collision_shape.global_position)
        var scale := collision_shape.global_basis.get_scale()
        survey_radius = sphere.radius * maxf(absf(scale.x), maxf(absf(scale.y), absf(scale.z)))
        _draw_debug_sphere(immediate_mesh, center, survey_radius)

    _draw_debug_survey_angle(immediate_mesh, survey_radius)

    if is_instance_valid(_target) and _target.is_inside_tree():
        var target_position := character.to_local(_target.global_position)
        var origin := Vector3.ZERO
        _add_debug_line(immediate_mesh, origin, target_position, Color.YELLOW)

        var marker_size := 0.15
        _add_debug_line(
            immediate_mesh,
            target_position - Vector3.RIGHT * marker_size,
            target_position + Vector3.RIGHT * marker_size,
            Color.YELLOW
        )
        _add_debug_line(
            immediate_mesh,
            target_position - Vector3.FORWARD * marker_size,
            target_position + Vector3.FORWARD * marker_size,
            Color.YELLOW
        )
        _add_debug_line(
            immediate_mesh,
            target_position - Vector3.UP * marker_size,
            target_position + Vector3.UP * marker_size,
            Color.YELLOW
        )

    immediate_mesh.surface_end()


func _create_debug_mesh_instance() -> void:
    _debug_mesh_instance = MeshInstance3D.new()
    _debug_mesh_instance.name = "SurveyDebugMesh"
    _debug_mesh_instance.mesh = ImmediateMesh.new()

    var material := StandardMaterial3D.new()
    material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    material.vertex_color_use_as_albedo = true
    material.no_depth_test = true
    _debug_mesh_instance.material_override = material

    character.add_child(_debug_mesh_instance)


func _draw_debug_sphere(mesh: ImmediateMesh, center: Vector3, radius: float) -> void:
    var segments := 48
    for plane in 3:
        for i in segments:
            var angle_start := TAU * float(i) / float(segments)
            var angle_end := TAU * float(i + 1) / float(segments)
            var point_start: Vector3
            var point_end: Vector3

            match plane:
                0:
                    point_start = center + Vector3(cos(angle_start), 0.0, sin(angle_start)) * radius
                    point_end = center + Vector3(cos(angle_end), 0.0, sin(angle_end)) * radius
                1:
                    point_start = center + Vector3(cos(angle_start), sin(angle_start), 0.0) * radius
                    point_end = center + Vector3(cos(angle_end), sin(angle_end), 0.0) * radius
                2:
                    point_start = center + Vector3(0.0, cos(angle_start), sin(angle_start)) * radius
                    point_end = center + Vector3(0.0, cos(angle_end), sin(angle_end)) * radius

            _add_debug_line(mesh, point_start, point_end, Color.GREEN)


func _add_debug_line(mesh: ImmediateMesh, start: Vector3, end: Vector3, color: Color) -> void:
    mesh.surface_set_color(color)
    mesh.surface_add_vertex(start)
    mesh.surface_add_vertex(end)



func _draw_debug_survey_angle(mesh: ImmediateMesh, radius: float) -> void:
    var forward := _get_forward_direction()
    if forward.length_squared() < 0.0001:
        return

    var center := character.global_position + Vector3.UP * 0.05
    var center_angle := atan2(forward.z, forward.x)
    var half_angle := deg_to_rad(survey_angle * 0.5)
    var start_angle := center_angle - half_angle
    var end_angle := center_angle + half_angle
    var segments := 32
    var previous_point := center + Vector3(cos(start_angle), 0.0, sin(start_angle)) * radius

    _add_debug_line(mesh, character.to_local(center), character.to_local(previous_point), Color.YELLOW)

    for i in range(1, segments + 1):
        var t := float(i) / float(segments)
        var angle := lerpf(start_angle, end_angle, t)
        var point := center + Vector3(cos(angle), 0.0, sin(angle)) * radius
        _add_debug_line(mesh, character.to_local(previous_point), character.to_local(point), Color.YELLOW)
        previous_point = point

    var origin := character.to_local(center)
    _add_debug_line(mesh, origin, character.to_local(previous_point), Color.YELLOW)
