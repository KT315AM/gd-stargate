class_name GameInterface
extends CanvasLayer
## Base class for gameplay user interfaces


var logger: GameLogger = GameLogger.new("UI")

var character: Character:
    get:
        if not character:
            character = get_tree().get_first_node_in_group("player") as Character
        
        return character
