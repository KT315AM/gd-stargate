class_name WorldLabel
extends Label3D
## A camera-facing 3D text label for world objects.


func _init() -> void:
    pixel_size = 0.001
    font_size = 18
    outline_size = 9
    billboard = BaseMaterial3D.BILLBOARD_ENABLED
    fixed_size = true
