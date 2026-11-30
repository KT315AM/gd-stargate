class_name Armor
extends Equipment
## Base class for armor.


func _init() -> void:
    armable = false
    attachable = true
    supported_slots = [Slot.HEAD]