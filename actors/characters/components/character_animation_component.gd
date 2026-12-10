class_name CharacterAnimationComponent
extends CharacterComponent
## Default character's animation component. Updates animation tree state.


const PARAM_UPPER_BLEND = &"parameters/UpperBodyBlend/blend_amount"
const PARAM_LOCO_BLEND = &"parameters/Locomotion/blend_position"
const UPPER_STATES: Dictionary[Constants.Stance, StringName] = {
    Constants.Stance.RIFLE: &"Rifle",
    Constants.Stance.PISTOL: &"Pistol",
}


@export var animation_tree: AnimationTree

@export_range(0.1, 20.0, 0.1)
var run_speed: float = 5.0

@export_range(0.0, 20.0, 0.1)
var backward_speed: float = 2.0

@export_range(0.0, 1.0, 0.01)
var movement_threshold: float = 0.05

@export_range(0.1, 30.0, 0.1)
var blend_speed: float = 10.0


var upper_playback: AnimationNodeStateMachinePlayback
var current_stance: Constants.Stance = Constants.Stance.UNARMED
var target_upper_blend: float = 0.0
var _loco_blend: Vector2 = Vector2.ZERO


func _ready() -> void:
    if not animation_tree:
        push_warning("AnimationTree is not assigned.")
        return

    upper_playback = animation_tree.get(&"parameters/UpperBody/playback")
    animation_tree.active = true

    if character.equipment_component:
        character.equipment_component.equipment_changed.connect(_on_equipment_changed)
        _update_stance()


func _physics_process(delta: float) -> void:
    if not animation_tree:
        return

    _update_locomotion(delta)


func _update_locomotion(delta: float) -> void:
    var real_velocity := character.get_real_velocity()
    real_velocity.y = 0.0

    var model_basis := character.global_basis.orthonormalized()
    if character.model:
        model_basis = character.model.global_basis.orthonormalized()

    var local_velocity := model_basis.inverse() * real_velocity
    var target_blend := Vector2(local_velocity.x, -local_velocity.z)

    if target_blend.length() <= movement_threshold:
        target_blend = Vector2.ZERO
    else:
        target_blend.x = clampf(target_blend.x, -run_speed, run_speed)
        target_blend.y = clampf(target_blend.y, -backward_speed, run_speed)

    var weight := 1.0 - exp(-blend_speed * delta)
    _loco_blend = _loco_blend.lerp(target_blend, weight)

    animation_tree.set(PARAM_LOCO_BLEND, _loco_blend)
    animation_tree.set(PARAM_UPPER_BLEND, move_toward(animation_tree[PARAM_UPPER_BLEND], target_upper_blend, delta * blend_speed))


func set_stance(stance: Constants.Stance) -> void:
    if not upper_playback:
        return
    
    if current_stance == stance:
        return
    
    current_stance = stance

    if stance == Constants.Stance.UNARMED:
        target_upper_blend = 0.0
        return

    target_upper_blend = 1.0
    upper_playback.travel(UPPER_STATES[stance])


func _on_equipment_changed(_slot: Equipment.Slot, _equipment: Equipment) -> void:
    _update_stance()


func _update_stance() -> void:
    var weapon: Weapon
    if character.equipment_component:
        weapon = character.equipment_component.get_equipped(Equipment.Slot.RIGHT_HAND) as Weapon
        if not weapon:
            weapon = character.equipment_component.get_equipped(Equipment.Slot.LEFT_HAND) as Weapon

    var stance := weapon.stance if weapon else Constants.Stance.UNARMED
    set_stance(stance)
