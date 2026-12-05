class_name BuffPickup
extends Pickup
## Base class for pickups that apply temporary or instant character effects.


func _apply_effect(consumer: Node) -> bool:
    return _apply_buff(consumer)


## Override to apply the buff. Return true when the pickup was consumed.
func _apply_buff(_consumer: Node) -> bool:
    return false
