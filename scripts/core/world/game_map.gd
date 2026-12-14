class_name GameMap
extends GameScene
## Base class for all playable game maps


@export var pause_menu_scene: PackedScene

var _pause_menu_instance: GameInterface


func _ready() -> void:
    _setup_pause_menu()


func _setup_pause_menu() -> void:
    if pause_menu_scene:
        _pause_menu_instance = pause_menu_scene.instantiate() as GameInterface
        _pause_menu_instance.visible = false
        _pause_menu_instance.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
        add_child(_pause_menu_instance)


func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("pause") and _pause_menu_instance:
        get_viewport().set_input_as_handled()
        toggle_pause()


func toggle_pause() -> void:
    var is_paused := not get_tree().paused
    get_tree().paused = is_paused
    _pause_menu_instance.visible = is_paused
