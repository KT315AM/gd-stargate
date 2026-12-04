extends Node
## Global interface for all game databases.


var items := ItemDatabase.new()


func _init() -> void:
	items.load_items()
	items.print_stats()
