class_name CharacterCard
extends VBoxContainer
## Displays character information, a 3D preview, and equipped items.


@onready var character_name_label: Label = %CharacterName
@onready var character_details_label: Label = %CharacterDetails
@onready var preview_world: Node3D = %PreviewWorld

@onready var head_slot_button: Button = %HeadSlotButton
@onready var left_hand_slot_button: Button = %LeftHandSlotButton
@onready var right_hand_slot_button: Button = %RightHandSlotButton


var character: Character
var _equipment_component: EquipmentComponent


func _ready() -> void:
    _refresh_equipment()


func set_character(value: Character) -> void:
    if character == value:
        return

    if _equipment_component and _equipment_component.equipment_changed.is_connected(_on_equipment_changed):
        _equipment_component.equipment_changed.disconnect(_on_equipment_changed)

    character = value
    _equipment_component = character.equipment_component if character else null

    if _equipment_component:
        _equipment_component.equipment_changed.connect(_on_equipment_changed)

    _refresh_character_info()
    call_deferred("_refresh_equipment")
    call_deferred("_refresh_preview")


func _refresh_character_info() -> void:
    if not character:
        character_name_label.text = "Unknown"
        character_details_label.text = ""
        return

    var info := character.info
    character_name_label.text = info.display_name if info and info.display_name else character.name

    if info:
        var class_name_text := str(info.character_class) if info.character_class else "Unassigned"
        character_details_label.text = "LEVEL %d    CLASS %s" % [info.level, class_name_text]
    else:
        character_details_label.text = "LEVEL --    CLASS --"


func _refresh_equipment() -> void:
    _update_equipment_slot(Equipment.Slot.HEAD, head_slot_button, "HEAD")
    _update_equipment_slot(Equipment.Slot.LEFT_HAND, left_hand_slot_button, "LEFT HAND")
    _update_equipment_slot(Equipment.Slot.RIGHT_HAND, right_hand_slot_button, "RIGHT HAND")


func _update_equipment_slot(slot: Equipment.Slot, button: Button, slot_label: String) -> void:
    var equipment: Equipment = _equipment_component.get_equipped(slot) if _equipment_component else null

    button.text = slot_label
    button.icon = equipment.info.icon if equipment and equipment.info else null

    if not equipment:
        button.tooltip_text = "%s SLOT\nEmpty" % slot_label.capitalize()
        return

    var item_info := equipment.info
    var item_name := item_info.name if item_info and item_info.name else equipment.name
    var tooltip := item_name

    if item_info and item_info.description:
        tooltip += "\n" + item_info.description

    button.tooltip_text = tooltip


func _on_equipment_changed(_slot: Equipment.Slot, _equipment: Equipment) -> void:
    _refresh_equipment()
    _refresh_preview()


func _refresh_preview() -> void:
    for child in preview_world.get_children():
        preview_world.remove_child(child)
        child.queue_free()

    if not character or not character.model:
        return

    var model_copy := character.model.duplicate() as Node3D
    if not model_copy:
        return

    model_copy.name = "Model"
    preview_world.add_child(model_copy)

    if character.rig:
        var rig_copy := character.rig.duplicate() as CharacterRig
        if rig_copy:
            rig_copy.name = "Rig"
            preview_world.add_child(rig_copy)
            rig_copy.external_skeleton = NodePath("../Model/Skeleton3D")

    var camera := preview_world.get_node_or_null("PreviewCamera") as Camera3D
    if camera:
        camera.position = Vector3(0.0, 1.0, 3.6)
        camera.look_at(Vector3(0.0, 0.95, 0.0), Vector3.UP)
