class_name ItemPickup
extends Pickup
## Adds an item to the consumer's inventory.


@export var item_info: ItemInfo
@export_range(1, 100000, 1)
var count: int = 1


func _enter_tree() -> void:
    if item_info:
        scene = item_info.pickup_scene if item_info.pickup_scene else item_info.scene

    super()


func _apply_effect(consumer: Node) -> bool:
    if count <= 0 or not item_info:
        return false

    var inventory := consumer.get_node_or_null(^"%InventoryComponent") as InventoryComponent
    if not inventory:
        return false

    var added_count := inventory.add_item(item_info.id, count)
    count -= added_count
    return count <= 0
