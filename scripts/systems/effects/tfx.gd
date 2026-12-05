class_name TFX
extends RefCounted
## Predefined Tween animations library.


const TW_POP_IN = &"tfx_tw_pop_in"
const TW_POP_OUT = &"tfx_tw_pop_out"
const TW_PUNCH_SCALE = &"tfx_tw_punch_scale"
const TW_PUNCH_ROTATION = &"tfx_tw_punch_rotation"
const TW_FLOAT_LOOP = &"tfx_tw_float_loop"
const TW_SPIN_LOOP = &"tfx_tw_spin_loop"
const TW_SHAKE = &"tfx_tw_shake"
const TW_ROTATE = &"tfx_tw_rotate"
const TW_FLIP = &"tfx_tw_flip"


## Appear from zero scale
static func pop_in(node: Node3D, duration: float = 0.35, target_scale: Vector3 = Vector3.ONE) -> Tween:
    node.scale = Vector3.ZERO
    var tween := node.create_tween()
    tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
    tween.tween_property(node, "scale", target_scale, duration)

    _set_tween(node, tween, TW_POP_IN)
    return tween


## Disappear to zero scale
static func pop_out(node: Node3D, duration: float = 0.25, free_on_finish: bool = false) -> Tween:
    var tween := node.create_tween()
    tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
    tween.tween_property(node, "scale", Vector3.ZERO, duration)
    if free_on_finish:
        tween.tween_callback(node.queue_free)
    
    _set_tween(node, tween, TW_POP_OUT)
    return tween


## Impact impulse / recoil
static func punch_scale(node: Node3D, strength: float = 0.25, duration: float = 0.25) -> Tween:
    var base_scale := node.scale
    var target_scale := base_scale * (1.0 + strength)
    var tween := node.create_tween()
    tween.tween_property(node, "scale", target_scale, duration * 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
    tween.tween_property(node, "scale", base_scale, duration * 0.65).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
    
    _set_tween(node, tween, TW_PUNCH_SCALE)
    return tween


## Infinite hovering (for loot, coins, markers)
static func float_loop(node: Node3D, height: float = 0.25, duration: float = 1.2) -> Tween:
    var start_y := node.position.y
    var tween := node.create_tween().set_loops()
    tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    tween.tween_property(node, "position:y", start_y + height, duration * 0.5)
    tween.tween_property(node, "position:y", start_y, duration * 0.5)
    
    _set_tween(node, tween, TW_FLOAT_LOOP)
    return tween


## Shaking of an object or camera
static func shake(node: Node3D, intensity: float = 0.15, duration: float = 0.3, steps: int = 8) -> Tween:
    var origin := node.position
    var step_time := duration / float(steps)
    var tween := node.create_tween()
    
    for i in steps:
        var damping := 1.0 - (float(i) / float(steps))
        var offset := Vector3(
            randf_range(-1.0, 1.0),
            randf_range(-1.0, 1.0),
            randf_range(-1.0, 1.0)
        ).normalized() * intensity * damping
        tween.tween_property(node, "position", origin + offset, step_time)
        
    tween.tween_property(node, "position", origin, step_time)
    
    _set_tween(node, tween, TW_SHAKE)
    return tween


## Continuous rotation around an axis (for coins, loot, turrets)
static func spin_loop(node: Node3D, duration: float = 2.0, axis: Vector3 = Vector3.UP) -> Tween:
    var tween := node.create_tween().set_loops()
    tween.tween_property(node, "rotation", axis.normalized() * TAU, duration).as_relative()
    
    _set_tween(node, tween, TW_SPIN_LOOP)
    return tween


## Smooth rotation by a specified angle in degrees (for doors, chests, levers)
static func rotate(node: Node3D, target_deg: Vector3, duration: float = 0.4, trans: Tween.TransitionType = Tween.TRANS_BACK) -> Tween:
    var target_rad := Vector3(
        deg_to_rad(target_deg.x),
        deg_to_rad(target_deg.y),
        deg_to_rad(target_deg.z)
    )
    var tween := node.create_tween()
    tween.set_trans(trans).set_ease(Tween.EASE_OUT)
    tween.tween_property(node, "rotation", target_rad, duration)
    
    _set_tween(node, tween, TW_ROTATE)
    return tween


## Performing rotations without gimbal lock using quaternions (for maps, tiles, and aerobatics)
static func flip(node: Node3D, angle_deg: float = 180.0, axis: Vector3 = Vector3.UP, duration: float = 0.35) -> Tween:
    var start_quat := node.quaternion
    var rot_quat := Quaternion(axis.normalized(), deg_to_rad(angle_deg))
    var target_quat := (start_quat * rot_quat).normalized()
    
    var tween := node.create_tween()
    tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
    tween.tween_property(node, "quaternion", target_quat, duration)
    
    _set_tween(node, tween, TW_FLIP)
    return tween


## Impact tilt / recoil (for weapons, taking damage, buttons)
static func punch_rotation(node: Node3D, kick_deg: Vector3, duration: float = 0.25) -> Tween:
    var base_rot := node.rotation
    var kick_rad := base_rot + Vector3(
        deg_to_rad(kick_deg.x),
        deg_to_rad(kick_deg.y),
        deg_to_rad(kick_deg.z)
    )
    
    var tween := node.create_tween()
    tween.tween_property(node, "rotation", kick_rad, duration * 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
    tween.tween_property(node, "rotation", base_rot, duration * 0.75).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
    
    _set_tween(node, tween, TW_PUNCH_ROTATION)
    return tween


## Stop active tween, if any
static func stop(node: Node, tween_name: StringName) -> void:
    var tween: Tween = get_tween(node, tween_name)
    if tween and tween.is_valid():
        tween.kill()


## Return active tween, if any
static func get_tween(node: Node, tween_name: StringName) -> Tween:
    if not node.has_meta(tween_name):
        return null
    
    return node.get_meta(tween_name)


static func _set_tween(node: Node, tween: Tween, tween_name: StringName) -> void:
    stop(node, tween_name)
    node.set_meta(tween_name, tween)
