class_name InventoryComponent
extends CharacterComponent
## Stores and manages the items carried by a character.


signal inventory_changed
signal cell_changed(cell: InventoryCell)


@export_group("Inventory")
@export_range(1, 256, 1)
var cell_count: int = 16


var cells: Array[InventoryCell] = []
var _cells_by_item_id: Dictionary[int, InventoryCell] = {}


func _ready() -> void:
	_initialize_cells()


func get_cell(cell_id: int) -> InventoryCell:
	if cell_id < 0 or cell_id >= cells.size():
		return null

	return cells[cell_id]


func get_item_cell(item_id: int) -> InventoryCell:
	return _cells_by_item_id.get(item_id)


func get_item_count(item_id: int) -> int:
	var cell := get_item_cell(item_id)
	return cell.count if cell else 0


func get_item(item_id: int) -> ItemInfo:
	return DB.items.get_item(item_id) as ItemInfo


func has_item(item_id: int, count: int = 1) -> bool:
	return count > 0 and get_item_count(item_id) >= count


## Adds items to an existing stack or the first available empty cell.
## Returns the number of items actually added.
func add_item(item_id: int, count: int = 1) -> int:
	if count <= 0:
		return 0

	if not DB.items.has_item(item_id):
		push_warning("Cannot add unknown item ID %d to the inventory." % item_id)
		return 0

	var cell := get_item_cell(item_id)
	if not cell:
		cell = _find_empty_cell()

	if not cell:
		return 0

	if cell.is_empty:
		cell.item_id = item_id
		cell.count = 0

	cell.count += count
	_cells_by_item_id[item_id] = cell

	cell_changed.emit(cell)
	inventory_changed.emit()
	return count


## Removes items from a stack.
## Returns the number of items actually removed.
func remove_item(item_id: int, count: int = 1) -> int:
	if count <= 0:
		return 0

	var cell := get_item_cell(item_id)
	if not cell:
		return 0

	var removed := mini(count, cell.count)
	cell.count -= removed

	if cell.count <= 0:
		cell.clear()
		_cells_by_item_id.erase(item_id)

	cell_changed.emit(cell)
	inventory_changed.emit()
	return removed


func clear_cell(cell_id: int) -> bool:
	var cell := get_cell(cell_id)
	if not cell or cell.is_empty:
		return false

	_cells_by_item_id.erase(cell.item_id)
	cell.clear()

	cell_changed.emit(cell)
	inventory_changed.emit()
	return true


## Disabling an occupied cell is not allowed.
func set_cell_enabled(cell_id: int, enabled: bool) -> bool:
	var cell := get_cell(cell_id)
	if not cell:
		return false

	if not enabled and not cell.is_empty:
		return false

	if cell.enabled == enabled:
		return true

	cell.enabled = enabled
	cell_changed.emit(cell)
	inventory_changed.emit()
	return true


func _initialize_cells() -> void:
	cells.clear()
	_cells_by_item_id.clear()

	for cell_id in range(maxi(cell_count, 0)):
		cells.append(InventoryCell.new(cell_id))

	inventory_changed.emit()


func _find_empty_cell() -> InventoryCell:
	for cell in cells:
		if cell.enabled and cell.is_empty:
			return cell

	return null
