extends Node3D


@onready var fan: Node3D = $windturbine_tall2/windturbine_tall/windturbine_tall_fan
var fan_tw: Tween


func _ready() -> void:
    fan_tw = create_tween().set_loops()
    fan_tw.tween_property(fan, "rotation", fan.rotation + Vector3(0, 0, TAU), 1.0)
    fan_tw.tween_property(fan, "rotation", Vector3(0, 0, 0), 1.0)
    fan_tw.pause()


func _on_reaction_started(_initiator: Node) -> void:
    fan_tw.play()


func _on_reaction_stopped(_initiator: Node) -> void:
    fan_tw.pause()
