class_name GameInterface
extends CanvasLayer
## Base class for gameplay user interfaces


var _logger: GameLogger = GameLogger.new("UI")

var character: Character


func _ready() -> void:
    character = get_tree().get_first_node_in_group("player") as Character

    if not character:
        _logger.warning("Character was not found.")
        visible = false
        return
