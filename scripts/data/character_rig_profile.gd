class_name CharacterRigProfile
extends Resource
## Rig-specific animation settings applied on top of the shared template AnimationTree.

@export var upper_root_bone: StringName = &"Spine"
@export var excluded_upper_bones: Array[StringName] = []
@export var clip_map: Dictionary[StringName, StringName] = {
    &"run_forward": &"",
    &"walk_forward": &"",
    &"idle": &"",
    &"walk_backward": &"",
    &"run_strafe_left": &"",
    &"run_strafe_right": &"",
    &"pose_pistol": &"",
    &"pose_rifle": &"",
}

@export var tree_override: AnimationRootNode
