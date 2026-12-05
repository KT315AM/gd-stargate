class_name Item
extends Node3D
## Base class for items.


enum ItemType
{
	NONE = 0,
	EQUIPMENT = 1,
	CONSUMABLE = 2,
	RESOURCE = 3,
	QUEST = 4,
}


@export var info: ItemInfo
var item_type := ItemType.NONE