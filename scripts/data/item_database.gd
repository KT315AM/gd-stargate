class_name ItemDatabaseResource
extends Resource
## Stores all item definitions and provides constant-time lookup by ID.


@export var items: Array[Item] = []:
	set(value):
		items = value
		_index_dirty = true


var _items_by_id: Dictionary[int, Item] = {}
var _index_dirty: bool = true


func get_item(item_id: int) -> Item:
	_ensure_index()
	return _items_by_id.get(item_id)


func has_item(item_id: int) -> bool:
	_ensure_index()
	return _items_by_id.has(item_id)


func get_items() -> Array[Item]:
	return items


func rebuild_index() -> void:
	_index_dirty = true
	_ensure_index()


func _ensure_index() -> void:
	if not _index_dirty:
		return

	_items_by_id.clear()

	for item in items:
		if not item:
			push_warning("Item database contains an empty item entry.")
			continue

		if item.id < 0:
			push_warning("Item '%s' has an invalid ID: %d." % [item.name, item.id])
			continue

		if _items_by_id.has(item.id):
			push_error("Duplicate item ID %d found in the item database." % item.id)
			continue

		_items_by_id[item.id] = item

	_index_dirty = false
