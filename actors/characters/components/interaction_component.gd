class_name InteractionComponent
extends CharacterComponent
## Handles interaction input for the character's current survey target.


@onready var _survey_component: SurveyComponent = character.get_node_or_null(^"%SurveyComponent")
var _interaction_target: ReactivityComponent


func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed(&"interact"):
        _start_interaction()
        get_viewport().set_input_as_handled()

    elif event.is_action_released(&"interact"):
        _stop_interaction()
        get_viewport().set_input_as_handled()


func _start_interaction() -> void:
    if is_instance_valid(_interaction_target):
        return

    if not is_instance_valid(_survey_component):
        return

    var target := _survey_component.target
    if not is_instance_valid(target):
        return

    var reactivity := _get_reactivity_component(target)
    if not reactivity:
        return

    _interaction_target = reactivity
    _interaction_target.start_interaction(character)


func _stop_interaction() -> void:
    if is_instance_valid(_interaction_target):
        _interaction_target.stop_interaction(character)

    _interaction_target = null


func _get_reactivity_component(target: Node3D) -> ReactivityComponent:
    return target.get_node_or_null(^"%ReactivityComponent") as ReactivityComponent


func _exit_tree() -> void:
    _stop_interaction()
