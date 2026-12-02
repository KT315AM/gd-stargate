class_name WorldLabel
extends Label3D
## A camera-facing 3D text label for world objects.


func _init() -> void:
    billboard = BaseMaterial3D.BILLBOARD_ENABLED
    fixed_size = true
