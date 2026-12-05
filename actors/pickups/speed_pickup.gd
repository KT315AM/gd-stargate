class_name SpeedPickup
extends BuffPickup
## Temporarily increases the consumer's movement speed.


@export_range(1.0, 10.0, 0.1)
var speed_multiplier: float = 1.5

@export_range(0.1, 120.0, 0.1)
var duration: float = 5.0


func _apply_effect(consumer: Node) -> bool:
    if speed_multiplier <= 1.0 or duration <= 0.0:
        return false

    var movement := consumer.get_node_or_null(^"%MovementComponent") as Node
    if not movement or movement.get("max_speed") == null:
        return false

    var effect := movement.get_node_or_null(^"SpeedBoostEffect") as SpeedBoostEffect
    if not effect:
        effect = SpeedBoostEffect.new()
        effect.name = "SpeedBoostEffect"
        movement.add_child(effect)

    effect.configure(movement, speed_multiplier, duration)
    return true
