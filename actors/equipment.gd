class_name Equipment
extends Item
## Base class for equippable actors.


enum EquipmentType
{
    NONE = 0,
    WEAPON = 1,
    ARMOR = 2,
    CLOTHES = 3,
    ACCESSORY = 4,
    AMMUNITION = 5,
    TOOL = 6,
    DECORATION = 7
}


enum Slot
{
    NONE = 0,
    HEAD = 20,
    LEFT_HAND = 40,
    RIGHT_HAND = 41
}


## Can be armed/unarmed when equipped
@export var armable := false

## Can be attached to rig
@export var attachable := false

## Possible equippable slots
@export var supported_slots: Array[Slot] = []


var equipment_type := EquipmentType.NONE
var character: Character
var current_slot: Slot


var default_slot: Slot:
    get: return supported_slots[0] if not supported_slots.is_empty() else Slot.NONE

var current_rig_slot: StringName:
    get: return get_parent().name if is_inside_tree() else &""

var attached: bool:
    get: return is_inside_tree()

var equipped: bool:
    get: return current_slot != Slot.NONE


func _init() -> void:
    item_type = ItemType.EQUIPMENT


func is_slot_supported(slot: Slot):
    return supported_slots.has(slot)


func can_be_equipped(slot: Slot = Slot.NONE):
    if not slot:
        slot = default_slot
    
    return is_slot_supported(slot)
