class_name JumpPickup
extends BuffPickup
## Launches the consumer upward.


@export_range(0.1, 30.0, 0.1)
var launch_velocity: float = 8.0


func _apply_effect(consumer: Node) -> bool:
    var character := consumer as Character
    if not character or launch_velocity <= 0.0:
        return false

    character.velocity.y = maxf(character.velocity.y, launch_velocity)
    return true
