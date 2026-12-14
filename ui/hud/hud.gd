class_name HUD
extends GameInterface
## Displays player status and equipped weapon information.


@onready var character_panel: Control = %CharacterPanel
@onready var character_name_label: Label = %CharacterName
@onready var health_bar: ProgressBar = %HealthBar
@onready var health_label: Label = %HealthLabel
@onready var weapon_panel: PanelContainer = %WeaponPanel
@onready var weapon_icon: TextureRect = %WeaponIcon
@onready var weapon_icon_placeholder: Label = %WeaponIconPlaceholder
@onready var weapon_name_label: Label = %WeaponName
@onready var ammunition_label: Label = %AmmoLabel


var _health_component: HealthComponent
var _equipment_component: EquipmentComponent


func _ready() -> void:
    if not character:
        logger.warning("Character was not found.")
        visible = false
        return

    character_name_label.text = character.info.display_name if character.info else character.name

    _health_component = character.health_component
    _equipment_component = character.equipment_component

    if _health_component:
        _health_component.health_changed.connect(_on_health_changed)
        _on_health_changed(_health_component.current_health, _health_component.max_health)

    if _equipment_component:
        _equipment_component.equipment_changed.connect(_on_equipment_changed)
        _refresh_weapon()
    else:
        weapon_panel.hide()


func _on_health_changed(current_health: float, max_health: float) -> void:
    health_bar.max_value = max_health
    health_bar.value = current_health
    health_label.text = "%d / %d" % [roundi(current_health), roundi(max_health)]


func _on_equipment_changed(slot: Equipment.Slot, _equipment: Equipment) -> void:
    if slot == Equipment.Slot.RIGHT_HAND or slot == Equipment.Slot.LEFT_HAND:
        _refresh_weapon()


func _refresh_weapon() -> void:
    var equipment: Equipment = _equipment_component.get_equipped(Equipment.Slot.RIGHT_HAND)
    if not equipment:
        equipment = _equipment_component.get_equipped(Equipment.Slot.LEFT_HAND)

    var weapon := equipment as Weapon
    weapon_panel.visible = weapon != null

    if not weapon:
        return

    weapon_name_label.text = weapon.info.name if weapon.info.name else str(weapon.name)
    weapon_icon.texture = weapon.info.icon
    weapon_icon.visible = weapon.info.icon != null
    weapon_icon_placeholder.visible = weapon.info.icon == null
    ammunition_label.text = "AMMO: --"
