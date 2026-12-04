class_name ResourceDatabase
extends RefCounted
## Base class for databases that load resource files from a directory.


var data_path: String
var _allowed_file_types: Array[String] = ["tres", "res"]
var _items: Dictionary[int, DatabaseItem] = {}


func load_items() -> void:
	_items.clear()
	_load_directory(data_path)


func reload() -> void:
	load_items()


func get_item(id: int) -> DatabaseItem:
	return _items.get(id)


func get_all() -> Array[DatabaseItem]:
	var result: Array[DatabaseItem] = []
	result.assign(_items.values())
	return result


func has_item(id: int) -> bool:
	return _items.has(id)


func _load_directory(directory_path: String) -> void:
	for filename in ResourceLoader.list_directory(directory_path):
		if filename.ends_with("/"):
			_load_directory(directory_path.path_join(filename.trim_suffix("/")))
			continue

		if filename.get_extension().to_lower() not in _allowed_file_types:
			continue

		_add_item(directory_path.path_join(filename))


func _add_item(path: String) -> void:
	var item := load(path) as DatabaseItem
	if not _validate_item(item, path):
		return

	_items[item.id] = item


## Override this method to add database-specific validation.
func _validate_item(item: DatabaseItem, path: String) -> bool:
	if not item:
		push_warning("Resource at '%s' is not a valid database item." % path)
		return false

	if item.id <= 0:
		push_warning("Resource at '%s' has an invalid ID. IDs must be positive." % path)
		return false

	if _items.has(item.id):
		push_error("Duplicate database item ID %d found at '%s'." % [item.id, path])
		return false

	return true


func print_stats() -> void:
	print("Database '%s'" % self)
	print("Data source: %s" % data_path)
	print("Total items: %d" % _items.size())