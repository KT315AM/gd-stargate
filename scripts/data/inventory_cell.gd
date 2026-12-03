class_name InventoryCell
extends RefCounted
## Runtime state of a single inventory cell.


## A negative ID represents an empty cell.
const EMPTY_ITEM_ID: int = -1


var cell_id: int
var item_id: int = EMPTY_ITEM_ID
var count: int = 0
var enabled: bool = true


var is_empty: bool:
	get: return item_id == EMPTY_ITEM_ID or count <= 0


func _init(p_cell_id: int = 0, p_enabled: bool = true) -> void:
	cell_id = p_cell_id
	enabled = p_enabled


func clear() -> void:
	item_id = EMPTY_ITEM_ID
	count = 0
