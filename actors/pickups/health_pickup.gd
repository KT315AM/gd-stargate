class_name HealthPickup
extends BuffPickup
## Restores health to the consumer.


@export_range(0.0, 10000.0, 0.1)
var health_amount: float = 25.0


func _apply_effect(consumer: Node) -> bool:
    var health := consumer.get_node_or_null(^"%HealthComponent") as HealthComponent
    if not health:
        return false

    return health.heal(health_amount) > 0.0
