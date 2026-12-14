class_name WindowComponent
extends CanvasLayer
## Base class for reusable game windows.


@export var window_title: String = "Window"


@onready var title_label: Label = %Title
@onready var content_container: VBoxContainer = %Content


func _ready() -> void:
    title_label.text = window_title


func set_content(node: Control) -> void:
    if not node:
        return

    content_container.add_child(node)
