extends Node3D


@onready var fan: Node3D = $windturbine_tall2/windturbine_tall/windturbine_tall_fan
@onready var _prompt_label: WorldLabel = $PromptLabel


var fan_rx_tw: Tween
var _scale_factor := 1
var _activating := false


func _ready() -> void:
    fan_rx_tw = TFX.spin_loop(fan, 1.0, Vector3(0, 0, 1))
    fan_rx_tw.pause()


func _on_reaction_started(_initiator: Node) -> void:
    fan_rx_tw.play()


func _on_reaction_stopped(_initiator: Node) -> void:
    fan_rx_tw.pause()


func _on_interaction_started(_initiator: Node) -> void:
    if _activating:
        return

    _activating = true

    if _scale_factor == 1:
        _scale_factor = 2
        _prompt_label.text = "[E] Deactivate"
    else:
        _scale_factor = 1
        _prompt_label.text = "[E] Activate"

    TFX.shake(fan)
    await TFX.punch_scale(fan, 0.5, 0.75).finished
    _activating = false
