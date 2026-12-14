class_name CharacterWindow
extends WindowComponent
## Displays the character card inside a reusable window.


@onready var character_card: CharacterCard = %CharacterCard


func _ready() -> void:
    super()
    window_title = "Character"
    title_label.text = window_title

    var player := get_tree().get_first_node_in_group("player") as Character
    if not player:
        logger.warning("Player character was not found.")
        hide()
        return

    character_card.set_character(player)
