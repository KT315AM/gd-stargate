@tool
class_name CharacterAnimationComponent
extends CharacterComponent
## Default character's animation component. Adapts a shared template AnimationTree to the character's rig profile.


const NODE_LOCOMOTION := &"Locomotion"
const NODE_UPPER_BODY := &"UpperBody"
const NODE_UPPER_BLEND := &"UpperBodyBlend"

const PARAM_UPPER_BLEND := &"parameters/UpperBodyBlend/blend_amount"
const PARAM_UPPER_PLAYBACK := &"parameters/UpperBody/playback"
const PARAM_LOCO_BLEND := &"parameters/Locomotion/blend_position"

const UPPER_STATES: Dictionary[Constants.Stance, StringName] = {
    Constants.Stance.RIFLE: &"Rifle",
    Constants.Stance.PISTOL: &"Pistol",
}


@export var animation_tree: AnimationTree
@export var skeleton: Skeleton3D
@export var rig_profile: CharacterRigProfile:
    set(value):
        rig_profile = value
        if Engine.is_editor_hint() and is_node_ready():
            _setup_animation_tree()

@export_range(0.1, 20.0, 0.1)
var run_speed: float = 5.0

@export_range(0.0, 20.0, 0.1)
var backward_speed: float = 2.0

@export_range(0.0, 1.0, 0.01)
var movement_threshold: float = 0.05

@export_range(0.1, 30.0, 0.1)
var blend_speed: float = 10.0

@warning_ignore("unused_private_class_variable")
@export_tool_button("Rebuild Tree Preview", "AnimationTree")
var _rebuild_preview_action := _setup_animation_tree


var upper_playback: AnimationNodeStateMachinePlayback
var current_stance: Constants.Stance = Constants.Stance.UNARMED
var target_upper_blend: float = 0.0
var _loco_blend: Vector2 = Vector2.ZERO
var _template_tree_root: AnimationRootNode


func _ready() -> void:
    if not animation_tree:
        push_warning("AnimationTree is not assigned.")
        return

    _template_tree_root = animation_tree.tree_root
    _setup_animation_tree()

    if Engine.is_editor_hint():
        return

    if character.equipment_component:
        character.equipment_component.equipment_changed.connect(_on_equipment_changed)
        _update_stance()


func _physics_process(delta: float) -> void:
    if Engine.is_editor_hint() or not animation_tree:
        return

    _update_locomotion(delta)


func _setup_animation_tree() -> void:
    if not animation_tree:
        return

    if not _template_tree_root:
        _template_tree_root = animation_tree.tree_root

    if not _template_tree_root:
        push_warning("AnimationTree has no template tree_root assigned.")
        return

    if rig_profile:
        var source_root: AnimationRootNode = rig_profile.tree_override if rig_profile.tree_override else _template_tree_root
        var instance_root := source_root.duplicate(true) as AnimationRootNode

        _remap_clips(instance_root, rig_profile.clip_map)
        _apply_upper_body_filter(instance_root)
        animation_tree.tree_root = instance_root

    animation_tree.active = true
    upper_playback = animation_tree.get(PARAM_UPPER_PLAYBACK) as AnimationNodeStateMachinePlayback


func _apply_upper_body_filter(root: AnimationRootNode) -> void:
    if not skeleton or not rig_profile:
        return
    if not (root is AnimationNodeBlendTree):
        return

    var blend_tree := root as AnimationNodeBlendTree
    if not blend_tree.has_node(NODE_UPPER_BLEND):
        push_warning("Template tree_root has no '%s' node." % NODE_UPPER_BLEND)
        return

    var blend_node: AnimationNode = blend_tree.get_node(NODE_UPPER_BLEND)
    if not blend_node:
        return

    var root_idx := skeleton.find_bone(rig_profile.upper_root_bone)
    if root_idx == -1:
        push_warning("Upper root bone '%s' not found in Skeleton3D." % rig_profile.upper_root_bone)
        return

    var anim_root := animation_tree.get_node_or_null(animation_tree.root_node)
    var skeleton_path := String(anim_root.get_path_to(skeleton)) if anim_root else String(skeleton.name)

    blend_node.filter_enabled = true

    var stack: Array[int] = [root_idx]
    while not stack.is_empty():
        var bone_idx: int = stack.pop_back()
        var bone_name := skeleton.get_bone_name(bone_idx)
        if bone_name in rig_profile.excluded_upper_bones:
            continue

        var track_path := NodePath("%s:%s" % [skeleton_path, bone_name])
        blend_node.set_filter_path(track_path, true)
        stack.append_array(skeleton.get_bone_children(bone_idx))


func _remap_clips(node: AnimationNode, clip_map: Dictionary[StringName, StringName]) -> void:
    if not node or clip_map.is_empty():
        return

    if node is AnimationNodeAnimation:
        var anim_node := node as AnimationNodeAnimation
        if clip_map.has(anim_node.animation):
            var clip = clip_map[anim_node.animation]
            if clip:
                anim_node.animation = clip

    elif node is AnimationNodeBlendTree:
        var blend_tree := node as AnimationNodeBlendTree
        for node_name: StringName in blend_tree.get_node_list():
            _remap_clips(blend_tree.get_node(node_name), clip_map)
    elif node is AnimationNodeStateMachine:
        var state_machine := node as AnimationNodeStateMachine
        for state_name: StringName in state_machine.get_node_list():
            _remap_clips(state_machine.get_node(state_name), clip_map)
    elif node is AnimationNodeBlendSpace2D:
        var blend_space := node as AnimationNodeBlendSpace2D
        for i: int in blend_space.get_blend_point_count():
            _remap_clips(blend_space.get_blend_point_node(i), clip_map)
    elif node is AnimationNodeBlendSpace1D:
        var blend_space := node as AnimationNodeBlendSpace1D
        for i: int in blend_space.get_blend_point_count():
            _remap_clips(blend_space.get_blend_point_node(i), clip_map)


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
    var current_upper: float = animation_tree.get(PARAM_UPPER_BLEND)
    animation_tree.set(PARAM_UPPER_BLEND, move_toward(current_upper, target_upper_blend, delta * blend_speed))


func set_stance(stance: Constants.Stance) -> void:
    if not upper_playback:
        return

    if current_stance == stance:
        return

    var was_unarmed := current_stance == Constants.Stance.UNARMED
    current_stance = stance

    if stance == Constants.Stance.UNARMED:
        target_upper_blend = 0.0
        return

    target_upper_blend = 1.0
    if was_unarmed:
        upper_playback.start(UPPER_STATES[stance])
    else:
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
