extends Node3D


@onready var fan: Node3D = $windturbine_tall2/windturbine_tall/windturbine_tall_fan
@onready var _prompt_label: WorldLabel = $PromptLabel


var fan_rx_tw: Tween
var fan_ix_tw: Tween
var _scale_factor := 1


func _ready() -> void:
    fan_rx_tw = create_tween().set_loops()
    fan_rx_tw.tween_property(fan, "rotation", fan.rotation + Vector3(0, 0, TAU), 1.0)
    fan_rx_tw.tween_property(fan, "rotation", Vector3(0, 0, 0), 1.0)
    fan_rx_tw.pause()

    fan_ix_tw = create_tween()
    fan_ix_tw.pause()


func _on_reaction_started(_initiator: Node) -> void:
    fan_rx_tw.play()


func _on_reaction_stopped(_initiator: Node) -> void:
    fan_rx_tw.pause()


func _on_interaction_started(_initiator: Node) -> void:
    if fan_ix_tw.is_running():
        return
    
    if _scale_factor == 1:
        _scale_factor = 2
        _prompt_label.text = "[E] Deactivate"
    else:
        _scale_factor = 1
        _prompt_label.text = "[E] Activate"

    fan_ix_tw.kill()
    fan_ix_tw = create_tween()
    fan_ix_tw.tween_property(fan, "scale", _scale_factor * Vector3.ONE, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
