class_name GameScene
extends Node
## Base class for all root game scenes (like maps, menus, cutscenes).


var _logger := GameLogger.new("Scene")


func _enter_tree() -> void:
    _logger.name = name
    _logger.print("Loaded")


func _exit_tree() -> void:
    get_tree().paused = false
    _logger.print("Unloaded")