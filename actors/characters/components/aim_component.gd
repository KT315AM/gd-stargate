class_name AimComponent
extends CharacterComponent


@export var upper_body_aim_modifier: UpperBodyAimModifier

@export_range(1.0, 1000.0, 1.0)
var max_aim_distance: float = 100.0

var aim_position: Vector3
var aim_object: Node


func _ready() -> void:
    pass
    # if not upper_body_aim_modifier:
    #     push_warning("UpperBodyAimModifier is not assigned.")


func _physics_process(_delta: float) -> void:
    _update_aim()


func _update_aim() -> void:
    # if not upper_body_aim_modifier:
    #     return

    var camera := get_viewport().get_camera_3d()
    if not camera:
        # upper_body_aim_modifier.clear_aim_target()
        return

    var mouse_position := get_viewport().get_mouse_position()
    var ray_origin := camera.project_ray_origin(mouse_position)
    var ray_direction := camera.project_ray_normal(mouse_position)
    var ray_end := ray_origin + ray_direction * max_aim_distance

    var query := PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
    query.exclude = [character.get_rid()]

    var hit := character.get_world_3d().direct_space_state.intersect_ray(query)
    if not hit.is_empty():
        aim_position = hit.position
        aim_object = hit.collider
    else:
        aim_position = ray_end
        aim_object = null

    # upper_body_aim_modifier.set_aim_target(aim_target)
