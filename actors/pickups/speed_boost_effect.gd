class_name SpeedBoostEffect
extends Timer
## Applies a temporary movement speed multiplier.


var movement_component: Node
var original_speed: float = 0.0


func _ready() -> void:
    one_shot = true
    timeout.connect(_on_timeout)


func configure(movement: Node, multiplier: float, duration: float) -> void:
    if is_stopped():
        movement_component = movement
        original_speed = float(movement.get("max_speed"))

    movement_component.set("max_speed", original_speed * multiplier)
    start(duration)


func _on_timeout() -> void:
    if is_instance_valid(movement_component):
        movement_component.set("max_speed", original_speed)

    queue_free()
