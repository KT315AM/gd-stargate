extends Node
## Global access point for the item database resource.


@export var database: ItemDatabaseResource = preload("res://data/items/item_database.tres")


func get_item(item_id: int) -> Item:
	return database.get_item(item_id) if database else null


func has_item(item_id: int) -> bool:
	return database.has_item(item_id) if database else false


func get_items() -> Array[Item]:
	return database.get_items() if database else []
