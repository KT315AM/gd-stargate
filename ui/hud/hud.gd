class_name HUD
extends CanvasLayer
## Displays player status and equipped weapon information.


@export var player_path: NodePath


@onready var health_bar: ProgressBar = $UI/HealthPanel/MarginContainer/VBoxContainer/HealthBar
@onready var health_label: Label = $UI/HealthPanel/MarginContainer/VBoxContainer/HealthLabel
@onready var weapon_panel: PanelContainer = $UI/WeaponPanel
@onready var weapon_icon: TextureRect = $UI/WeaponPanel/MarginContainer/HBoxContainer/WeaponIcon
@onready var weapon_icon_placeholder: Label = $UI/WeaponPanel/MarginContainer/HBoxContainer/WeaponIconPlaceholder
@onready var weapon_name_label: Label = $UI/WeaponPanel/MarginContainer/HBoxContainer/WeaponInfo/WeaponName
@onready var ammunition_label: Label = $UI/WeaponPanel/MarginContainer/HBoxContainer/WeaponInfo/AmmoLabel


var _player: PlayerCharacter
var _health_component: HealthComponent
var _equipment_component: EquipmentComponent


func _ready() -> void:
    var player_node: Node = get_node_or_null(player_path) if not player_path.is_empty() else get_tree().get_first_node_in_group("player")
    _player = player_node as PlayerCharacter

    if not _player:
        push_warning("HUD: PlayerCharacter was not found.")
        weapon_panel.hide()
        return

    _health_component = _player.health_component
    _equipment_component = _player.equipment_component

    if _health_component:
        _health_component.health_changed.connect(_on_health_changed)
        _on_health_changed(_health_component.current_health, _health_component.max_health)

    if _equipment_component:
        _equipment_component.equipment_changed.connect(_on_equipment_changed)
        _refresh_weapon()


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

    weapon_name_label.text = weapon.display_name if not weapon.display_name.is_empty() else weapon.name
    weapon_icon.texture = weapon.icon
    weapon_icon.visible = weapon.icon != null
    weapon_icon_placeholder.visible = weapon.icon == null
    ammunition_label.text = "AMMO: --"
